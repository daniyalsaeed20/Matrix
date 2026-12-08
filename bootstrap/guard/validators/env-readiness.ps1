#Requires -Version 5.1
<#
.SYNOPSIS
  Guard validator: task-aware environment readiness + install-plan approval (ERP). BLOCK.

.DESCRIPTION
  Activates when ACTIVE_TASK claims environment verification / machine provisioning,
  or when envReadiness / envInstallPlan evidence is present.
  Task-aware: only stacks listed on the task are considered; unrelated toolchains idle.
#>
param(
  [Parameter(Mandatory = $true)]$Task,
  [string]$TaskPath = "",
  [string]$RawJson = ""
)

$here = $PSScriptRoot
. (Join-Path (Split-Path -Parent $here) "lib\GuardCommon.ps1")

function Get-TaskStackIds($TaskObj) {
  $ids = New-Object System.Collections.Generic.List[string]
  $stacks = Get-M4trixGuardProp $TaskObj "stacks"
  if ($null -eq $stacks) { return @() }
  foreach ($key in @("enabled", "detected", "required", "pendingApproval")) {
    foreach ($id in @(Get-M4trixGuardAsStringList (Get-M4trixGuardProp $stacks $key))) {
      if (-not [string]::IsNullOrWhiteSpace($id)) {
        $ids.Add($id.ToLowerInvariant()) | Out-Null
      }
    }
  }
  return @($ids | Select-Object -Unique)
}

$envReadiness = Get-M4trixGuardProp $Task "envReadiness"
$envPlan = Get-M4trixGuardProp $Task "envInstallPlan"
$claimsEnvVerified = $false
$claimFlag = Get-M4trixGuardProp $Task "claimsEnvironmentVerified"
if ($null -ne $claimFlag) {
  if ($claimFlag -is [bool]) { $claimsEnvVerified = [bool]$claimFlag }
  else { $claimsEnvVerified = ([string]$claimFlag -eq "true" -or [string]$claimFlag -eq "1") }
}
$status = [string](Get-M4trixGuardProp $Task "status")
$phase = [string](Get-M4trixGuardProp $Task "phase")
$doneLike = @("done", "accepted", "verified") -contains $status.Trim().ToLowerInvariant() `
  -or @("done", "accepted", "verified") -contains $phase.Trim().ToLowerInvariant()

if ($null -eq $envReadiness -and $null -eq $envPlan -and -not $claimsEnvVerified) {
  return (New-M4trixGuardCheck -Name "env-readiness" -Ok $true -Severity "BLOCK" -Warnings @("env-readiness idle — no envReadiness/envInstallPlan/claimsEnvironmentVerified"))
}

$errors = New-Object System.Collections.Generic.List[string]
$taskStacks = Get-TaskStackIds $Task
$scale = [string](Get-M4trixGuardProp $Task "scale")
if ([string]::IsNullOrWhiteSpace($scale)) { $scale = "module" }

# Unauthorised machine install attempt
$unauth = Get-M4trixGuardProp $Task "unauthorisedMachineInstall"
if ($null -ne $unauth) {
  $isUnauth = $false
  if ($unauth -is [bool]) { $isUnauth = [bool]$unauth }
  else { $isUnauth = ([string]$unauth -eq "true" -or [string]$unauth -eq "1") }
  if ($isUnauth) {
    $errors.Add("unauthorisedMachineInstall=true — machine-level install without captain-approved plan") | Out-Null
  }
}

# Install plan approval binding
if ($null -ne $envPlan) {
  $fp = [string](Get-M4trixGuardProp $envPlan "planFingerprint")
  $approval = Get-M4trixGuardProp $envPlan "approval"
  $by = Get-M4trixGuardProp $approval "by"
  $approvedFp = [string](Get-M4trixGuardProp $approval "planFingerprint")
  $scope = [string](Get-M4trixGuardProp $envPlan "scope")
  $executeClaim = Get-M4trixGuardProp $envPlan "executed"
  $executed = $false
  if ($null -ne $executeClaim) {
    if ($executeClaim -is [bool]) { $executed = [bool]$executeClaim }
    else { $executed = ([string]$executeClaim -eq "true" -or [string]$executeClaim -eq "1") }
  }

  if ([string]::IsNullOrWhiteSpace($fp)) {
    $errors.Add("envInstallPlan missing planFingerprint") | Out-Null
  }
  $approvedAt = [string](Get-M4trixGuardProp $approval "approvedAtUtc")
  if ([string]::IsNullOrWhiteSpace($approvedAt)) {
    $approvedAt = [string](Get-M4trixGuardProp $approval "at")
  }
  $hasSeparateRecord = $false
  $sep = Get-M4trixGuardProp $envPlan "approvalRecord"
  if ($null -ne $sep) {
    $hasSeparateRecord = $true
    $sepBy = Get-M4trixGuardProp $sep "by"
    $sepFp = [string](Get-M4trixGuardProp $sep "planFingerprint")
    $sepAt = [string](Get-M4trixGuardProp $sep "approvedAtUtc")
    if ([string]::IsNullOrWhiteSpace($sepAt)) { $sepAt = [string](Get-M4trixGuardProp $sep "at") }
    if (-not (Test-M4trixGuardCaptainApprovalBy $sepBy)) {
      $errors.Add("envInstallPlan.approvalRecord must have by=captain") | Out-Null
    }
    if ([string]::IsNullOrWhiteSpace($sepAt)) {
      $errors.Add("envInstallPlan.approvalRecord missing approvedAtUtc") | Out-Null
    }
    if ([string]::IsNullOrWhiteSpace($sepFp) -or $sepFp -ne $fp) {
      $errors.Add("envInstallPlan.approvalRecord.planFingerprint must match planFingerprint") | Out-Null
    }
  }

  if ($executed -or ($scope -eq "machine" -and ($claimsEnvVerified -or $doneLike))) {
    if (-not $hasSeparateRecord) {
      $errors.Add("machine envInstallPlan execution requires separate approvalRecord bound to planFingerprint") | Out-Null
    }
    if ($null -ne $approval) {
      if (-not (Test-M4trixGuardCaptainApprovalBy $by)) {
        $errors.Add("envInstallPlan embedded approval.by must be captain when present") | Out-Null
      }
      if (-not [string]::IsNullOrWhiteSpace($approvedFp) -and $approvedFp -ne $fp) {
        $errors.Add("envInstallPlan approval.planFingerprint must match planFingerprint") | Out-Null
      }
      if (-not [string]::IsNullOrWhiteSpace([string]$by) -and [string]::IsNullOrWhiteSpace($approvedAt)) {
        $errors.Add("envInstallPlan approval missing approvedAtUtc/at when by is set") | Out-Null
      }
    }
  }
}

# Readiness classifications for task stacks only
if ($null -ne $envReadiness) {
  $items = Get-M4trixGuardProp $envReadiness "items"
  if ($null -eq $items) { $items = Get-M4trixGuardProp $envReadiness "requirements" }
  $blockingStatuses = @("MISSING", "INCOMPATIBLE", "MISCONFIGURED", "UNSUPPORTED")
  foreach ($item in @($items)) {
    if ($null -eq $item) { continue }
    $packId = [string](Get-M4trixGuardProp $item "packId")
    $reqId = [string](Get-M4trixGuardProp $item "id")
    $classification = [string](Get-M4trixGuardProp $item "classification")
    if ([string]::IsNullOrWhiteSpace($classification)) {
      $classification = [string](Get-M4trixGuardProp $item "status")
    }
    $classification = $classification.Trim().ToUpperInvariant()
    $mandatory = $true
    $opt = Get-M4trixGuardProp $item "optional"
    if ($null -ne $opt) {
      if ($opt -is [bool]) { $mandatory = -not [bool]$opt }
      else { $mandatory = -not ([string]$opt -eq "true" -or [string]$opt -eq "1") }
    }
    if ($classification -eq "OPTIONAL") { $mandatory = $false }

    # Task-aware: ignore packs not on this task (e.g. Swift on a Flutter patch)
    if (-not [string]::IsNullOrWhiteSpace($packId) -and $taskStacks.Count -gt 0) {
      if ($taskStacks -notcontains $packId.ToLowerInvariant()) { continue }
    }

    if ($mandatory -and ($blockingStatuses -contains $classification) -and ($claimsEnvVerified -or $doneLike)) {
      $errors.Add("env readiness '$reqId' (pack=$packId) is $classification while environment/completion is claimed") | Out-Null
    }
    # Mandatory UNKNOWN (or any non-READY) cannot support claimsEnvironmentVerified
    if ($claimsEnvVerified -and $mandatory -and $classification -ne "READY" -and $classification -ne "OPTIONAL") {
      $errors.Add("claimsEnvironmentVerified but '$reqId' (pack=$packId) is $classification (mandatory items must be READY)") | Out-Null
    }
  }

  $overall = [string](Get-M4trixGuardProp $envReadiness "overall")
  if ($claimsEnvVerified -and -not [string]::IsNullOrWhiteSpace($overall)) {
    $o = $overall.Trim().ToUpperInvariant()
    if (@("MISSING", "INCOMPATIBLE", "MISCONFIGURED", "UNSUPPORTED", "NOT_READY", "UNKNOWN") -contains $o) {
      $errors.Add("claimsEnvironmentVerified but envReadiness.overall=$overall") | Out-Null
    }
  }
} elseif ($claimsEnvVerified) {
  $errors.Add("claimsEnvironmentVerified without envReadiness evidence") | Out-Null
}

# Patch scale must not require full-machine audit claim
if ($scale.Trim().ToLowerInvariant() -eq "patch") {
  $fullAudit = Get-M4trixGuardProp $Task "fullEnvironmentAudit"
  $isFull = $false
  if ($null -ne $fullAudit) {
    if ($fullAudit -is [bool]) { $isFull = [bool]$fullAudit }
    else { $isFull = ([string]$fullAudit -eq "true" -or [string]$fullAudit -eq "1") }
  }
  if ($isFull) {
    $errors.Add("patch scale must not claim fullEnvironmentAudit=true (task-scoped ERP only)") | Out-Null
  }
}

if ($errors.Count -gt 0) {
  return (New-M4trixGuardCheck -Name "env-readiness" -Ok $false -Severity "BLOCK" -Errors @($errors.ToArray()))
}
return (New-M4trixGuardCheck -Name "env-readiness" -Ok $true -Severity "BLOCK")
