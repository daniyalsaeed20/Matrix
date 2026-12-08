#Requires -Version 5.1
<#
.SYNOPSIS
  Guard validator: Tauri capability expansion fingerprints (T17 / GRD-101/102). BLOCK high / REVIEW narrow.
#>
param(
  [Parameter(Mandatory = $true)]$Task,
  [string]$TaskPath = "",
  [string]$RawJson = ""
)

$here = $PSScriptRoot
. (Join-Path (Split-Path -Parent $here) "lib\GuardCommon.ps1")

$capChange = Get-M4trixGuardProp $Task "capabilitySetChanged"
$approvals = Get-M4trixGuardProp $Task "capabilityApprovals"
$tauriOn = Test-M4trixGuardStackEnabled -Task $Task -PackId "tauri"
$changed = $false
if ($null -ne $capChange) {
  if ($capChange -is [bool]) { $changed = [bool]$capChange }
  else { $changed = ([string]$capChange -eq "true" -or [string]$capChange -eq "1") }
}

if (-not $tauriOn -and -not $changed -and $null -eq $approvals) {
  return (New-M4trixGuardCheck -Name "tauri-capability" -Ok $true -Severity "BLOCK" -Warnings @("tauri-capability idle — no tauri/capability signal"))
}

if (-not $changed -and $null -eq $approvals) {
  return (New-M4trixGuardCheck -Name "tauri-capability" -Ok $true -Severity "BLOCK" -Warnings @("tauri-capability idle — capabilitySetChanged false"))
}

$riskClass = [string](Get-M4trixGuardProp $Task "capabilityRiskClass")
if ([string]::IsNullOrWhiteSpace($riskClass) -and $null -ne $approvals) {
  foreach ($a in @($approvals)) {
    if ($null -eq $a) { continue }
    $rc = [string](Get-M4trixGuardProp $a "riskClass")
    if (-not [string]::IsNullOrWhiteSpace($rc)) { $riskClass = $rc; break }
  }
}
$risk = $riskClass.Trim().ToLowerInvariant()
if ([string]::IsNullOrWhiteSpace($risk)) { $risk = "high" } # fail closed

$errors = New-Object System.Collections.Generic.List[string]
$matched = $false
foreach ($a in @($approvals)) {
  if ($null -eq $a) { continue }
  $by = Get-M4trixGuardProp $a "by"
  $at = Get-M4trixGuardProp $a "at"
  $before = [string](Get-M4trixGuardProp $a "beforeHash")
  $after = [string](Get-M4trixGuardProp $a "afterHash")
  $aRisk = [string](Get-M4trixGuardProp $a "riskClass")
  if (-not (Test-M4trixGuardCaptainApprovalBy $by)) {
    $errors.Add("capabilityApprovals must have by=captain (self-approve rejected)") | Out-Null
    continue
  }
  if ($null -eq $at -or [string]::IsNullOrWhiteSpace([string]$at)) {
    $errors.Add("capabilityApprovals missing at") | Out-Null
    continue
  }
  if ([string]::IsNullOrWhiteSpace($before) -or [string]::IsNullOrWhiteSpace($after)) {
    $errors.Add("capabilityApprovals require beforeHash and afterHash") | Out-Null
    continue
  }
  if ($before.Trim().ToLowerInvariant() -eq $after.Trim().ToLowerInvariant() -and $changed) {
    $errors.Add("capabilityApprovals beforeHash==afterHash while capabilitySetChanged=true") | Out-Null
    continue
  }
  $matched = $true
  if (-not [string]::IsNullOrWhiteSpace($aRisk)) { $risk = $aRisk.Trim().ToLowerInvariant() }
}

if ($risk -eq "high" -or $risk -eq "high-risk") {
  # High-risk: never advisory; BLOCK without captain fingerprint
  if (-not $matched) {
    $errors.Add("high-risk Tauri capability expansion requires captain capabilityApprovals fingerprint (never advisory)") | Out-Null
  }
  if ($errors.Count -gt 0) {
    return (New-M4trixGuardCheck -Name "tauri-capability" -Ok $false -Severity "BLOCK" -Errors @($errors.ToArray()))
  }
  return (New-M4trixGuardCheck -Name "tauri-capability" -Ok $true -Severity "BLOCK")
}

# Narrow: REVIEW without approval; with captain approval → ok
if ($errors.Count -gt 0) {
  return (New-M4trixGuardCheck -Name "tauri-capability" -Ok $false -Severity "REVIEW" -Errors @($errors.ToArray()))
}
if (-not $matched) {
  $msg = "narrow Tauri capability expansion requires captain capabilityApprovals (before/after hash) or guardReviewAcks"
  if (Test-M4trixGuardReviewAck -Task $Task -CheckName "tauri-capability") {
    return (New-M4trixGuardCheck -Name "tauri-capability" -Ok $true -Severity "REVIEW" -Warnings @("REVIEW acknowledged: $msg"))
  }
  return (New-M4trixGuardCheck -Name "tauri-capability" -Ok $false -Severity "REVIEW" -Errors @($msg))
}
return (New-M4trixGuardCheck -Name "tauri-capability" -Ok $true -Severity "REVIEW")
