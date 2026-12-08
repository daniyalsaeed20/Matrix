#Requires -Version 5.1
# Shared helpers for m4tr!x Guard runner and validators. Dot-source only.

$script:M4trixGuardSchemaVersion = "1.0.0"

function New-M4trixGuardCheck {
  param(
    [Parameter(Mandatory = $true)][string]$Name,
    [bool]$Ok = $true,
    [string[]]$Errors = @(),
    [string[]]$Warnings = @(),
    [ValidateSet("BLOCK", "REVIEW", "ADVISORY", "")]
    [string]$Severity = ""
  )
  $check = [ordered]@{
    name     = $Name
    ok       = [bool]$Ok
    errors   = @($Errors)
    warnings = @($Warnings)
  }
  if (-not [string]::IsNullOrWhiteSpace($Severity)) {
    $check["severity"] = $Severity.ToUpperInvariant()
  }
  return $check
}

function Test-M4trixGuardReviewAck {
  <#
  .SYNOPSIS
    True when ACTIVE_TASK.guardReviewAcks has a matching check with by=captain|verifier.
  #>
  param(
    $Task,
    [Parameter(Mandatory = $true)][string]$CheckName,
    [string[]]$AllowedBy = @("captain", "verifier")
  )
  if ($null -eq $Task) { return $false }
  $acks = Get-M4trixGuardProp $Task "guardReviewAcks"
  if ($null -eq $acks) { return $false }
  $want = $CheckName.Trim().ToLowerInvariant()
  $allowed = @($AllowedBy | ForEach-Object { $_.ToLowerInvariant() })
  foreach ($ack in @($acks)) {
    if ($null -eq $ack) { continue }
    $c = [string](Get-M4trixGuardProp $ack "check")
    $by = [string](Get-M4trixGuardProp $ack "by")
    $at = Get-M4trixGuardProp $ack "at"
    if ([string]::IsNullOrWhiteSpace($c)) { continue }
    if ($c.Trim().ToLowerInvariant() -ne $want) { continue }
    if ([string]::IsNullOrWhiteSpace($by)) { continue }
    if ($allowed -notcontains $by.Trim().ToLowerInvariant()) { continue }
    if ($null -eq $at -or [string]::IsNullOrWhiteSpace([string]$at)) { continue }
    return $true
  }
  return $false
}

function Resolve-M4trixGuardReviewFinding {
  <#
  .SYNOPSIS
    Apply REVIEW severity: fail unless guardReviewAcks match; with ack → ok + warning.
  #>
  param(
    [Parameter(Mandatory = $true)][string]$Name,
    [Parameter(Mandatory = $true)][string]$Message,
    $Task,
    [string[]]$AllowedBy = @("captain", "verifier")
  )
  if (Test-M4trixGuardReviewAck -Task $Task -CheckName $Name -AllowedBy $AllowedBy) {
    return (New-M4trixGuardCheck -Name $Name -Ok $true -Severity "REVIEW" -Warnings @("REVIEW acknowledged: $Message"))
  }
  return (New-M4trixGuardCheck -Name $Name -Ok $false -Severity "REVIEW" -Errors @($Message))
}

function Get-M4trixGuardEnabledStacks {
  param($Task)
  $stacks = Get-M4trixGuardProp $Task "stacks"
  if ($null -eq $stacks) { return @() }
  $enabled = Get-M4trixGuardProp $stacks "enabled"
  return @(Get-M4trixGuardAsStringList $enabled)
}

function Test-M4trixGuardStackEnabled {
  param($Task, [string]$PackId)
  $list = Get-M4trixGuardEnabledStacks -Task $Task
  $want = $PackId.ToLowerInvariant()
  foreach ($s in $list) {
    if ([string]$s.ToLowerInvariant() -eq $want) { return $true }
  }
  return $false
}

function Test-M4trixGuardCaptainApprovalBy {
  param($ByValue)
  if ($null -eq $ByValue) { return $false }
  return ([string]$ByValue).Trim().ToLowerInvariant() -eq "captain"
}

function New-M4trixGuardResult {
  param(
    [string]$TaskPath = $null,
    [string]$Runner = "Invoke-M4trixGuard.ps1"
  )
  return [ordered]@{
    ok            = $true
    errors        = @()
    warnings      = @()
    checks        = @()
    taskPath      = $TaskPath
    runner        = $Runner
    schemaVersion = $script:M4trixGuardSchemaVersion
  }
}

function Add-M4trixGuardCheck {
  param(
    [Parameter(Mandatory = $true)]$Result,
    [Parameter(Mandatory = $true)]$Check
  )
  $Result.checks = @($Result.checks) + @($Check)
  if (-not $Check.ok) {
    $Result.ok = $false
    foreach ($e in @($Check.errors)) {
      if (-not [string]::IsNullOrWhiteSpace($e)) {
        $Result.errors = @($Result.errors) + @("$($Check.name): $e")
      }
    }
  }
  foreach ($w in @($Check.warnings)) {
    if (-not [string]::IsNullOrWhiteSpace($w)) {
      $Result.warnings = @($Result.warnings) + @("$($Check.name): $w")
    }
  }
}

function Complete-M4trixGuardResult {
  param([Parameter(Mandatory = $true)]$Result)
  $hasCheckFail = $false
  foreach ($c in @($Result.checks)) {
    if (-not $c.ok) { $hasCheckFail = $true; break }
  }
  $Result.ok = (-not $hasCheckFail) -and (@($Result.errors).Count -eq 0)
  return $Result
}

function ConvertTo-M4trixGuardJson {
  param([Parameter(Mandatory = $true)]$Result)
  return ($Result | ConvertTo-Json -Depth 8)
}

function Test-M4trixGuardCompletionClaim {
  param($Task)
  if ($null -eq $Task) { return $false }
  $status = [string]$Task.status
  $phase = [string]$Task.phase
  $completionStatuses = @("done", "accepted")
  $completionPhases = @("done", "accepted")
  return ($completionStatuses -contains $status.ToLowerInvariant()) -or
         ($completionPhases -contains $phase.ToLowerInvariant())
}

function Get-M4trixGuardProp {
  param($Object, [string]$Name)
  if ($null -eq $Object) { return $null }
  $p = $Object.PSObject.Properties[$Name]
  if ($null -eq $p) { return $null }
  return $p.Value
}

function Test-M4trixGuardIsArray {
  param($Value)
  if ($null -eq $Value) { return $false }
  # Note: Windows PowerShell 5.1 ConvertFrom-Json unwraps single-element arrays to scalars.
  # Prefer Test-M4trixGuardJsonArrayField on raw JSON for schema checks.
  return $Value -is [System.Array] -or $Value -is [System.Collections.IList]
}

function Test-M4trixGuardJsonArrayField {
  param(
    [Parameter(Mandatory = $true)][string]$RawJson,
    [Parameter(Mandatory = $true)][string]$FieldName
  )
  if ([string]::IsNullOrWhiteSpace($RawJson)) { return $false }
  $pattern = '"' + [regex]::Escape($FieldName) + '"\s*:\s*\['
  return [regex]::IsMatch($RawJson, $pattern)
}

function Get-M4trixGuardAsStringList {
  param($Value)
  if ($null -eq $Value) { return @() }
  if ($Value -is [string]) {
    if ([string]::IsNullOrWhiteSpace($Value)) { return @() }
    return @([string]$Value)
  }
  $list = @($Value)
  $out = @()
  foreach ($item in $list) {
    if ($null -ne $item -and -not [string]::IsNullOrWhiteSpace([string]$item)) {
      $out += [string]$item
    }
  }
  return $out
}
