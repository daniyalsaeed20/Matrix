#Requires -Version 5.1
<#
.SYNOPSIS
  Guard validator: pack enable captain approval fingerprints (T17 / GRD-102). BLOCK.
#>
param(
  [Parameter(Mandatory = $true)]$Task,
  [string]$TaskPath = "",
  [string]$RawJson = ""
)

$here = $PSScriptRoot
. (Join-Path (Split-Path -Parent $here) "lib\GuardCommon.ps1")

$stacks = Get-M4trixGuardProp $Task "stacks"
$pending = @()
if ($null -ne $stacks) {
  $pending = @(Get-M4trixGuardAsStringList (Get-M4trixGuardProp $stacks "pendingApproval"))
}
# Also activate when techApprovals present (verify integrity) or explicit flag
$techApprovals = Get-M4trixGuardProp $Task "techApprovals"
$force = $false
$flag = Get-M4trixGuardProp $Task "requiresTechApproval"
if ($null -ne $flag) {
  if ($flag -is [bool]) { $force = [bool]$flag }
  else { $force = ([string]$flag -eq "true" -or [string]$flag -eq "1") }
}

if ($pending.Count -eq 0 -and $null -eq $techApprovals -and -not $force) {
  return (New-M4trixGuardCheck -Name "technology-approval" -Ok $true -Severity "BLOCK" -Warnings @("technology-approval idle — no pendingApproval/techApprovals"))
}

$errors = New-Object System.Collections.Generic.List[string]

if ($pending.Count -gt 0) {
  $approvedIds = @()
  foreach ($ta in @($techApprovals)) {
    if ($null -eq $ta) { continue }
    $packId = [string](Get-M4trixGuardProp $ta "packId")
    $by = Get-M4trixGuardProp $ta "by"
    $at = Get-M4trixGuardProp $ta "at"
    $fp = [string](Get-M4trixGuardProp $ta "scopeFingerprint")
    if (-not (Test-M4trixGuardCaptainApprovalBy $by)) {
      $errors.Add("techApprovals for '$packId' must have by=captain (self-approve rejected)") | Out-Null
      continue
    }
    if ($null -eq $at -or [string]::IsNullOrWhiteSpace([string]$at)) {
      $errors.Add("techApprovals for '$packId' missing at") | Out-Null
      continue
    }
    if ([string]::IsNullOrWhiteSpace($fp)) {
      $errors.Add("techApprovals for '$packId' missing scopeFingerprint") | Out-Null
      continue
    }
    if (-not [string]::IsNullOrWhiteSpace($packId)) {
      $approvedIds += $packId.ToLowerInvariant()
    }
  }
  foreach ($pendingPack in $pending) {
    $packName = [string]$pendingPack
    if ([string]::IsNullOrWhiteSpace($packName)) { continue }
    if ($approvedIds -notcontains $packName.ToLowerInvariant()) {
      $errors.Add("pendingCaptainApproval pack '$packName' lacks matching techApprovals captain fingerprint") | Out-Null
    }
  }
}

# Validate any techApprovals entries for self-approve even when pending empty
if ($null -ne $techApprovals -and $pending.Count -eq 0) {
  foreach ($ta in @($techApprovals)) {
    if ($null -eq $ta) { continue }
    $packId = [string](Get-M4trixGuardProp $ta "packId")
    $by = Get-M4trixGuardProp $ta "by"
    if (-not (Test-M4trixGuardCaptainApprovalBy $by)) {
      $errors.Add("techApprovals for '$packId' must have by=captain (self-approve rejected)") | Out-Null
    }
    $fp = [string](Get-M4trixGuardProp $ta "scopeFingerprint")
    if ([string]::IsNullOrWhiteSpace($fp)) {
      $errors.Add("techApprovals for '$packId' missing scopeFingerprint") | Out-Null
    }
  }
}

if ($errors.Count -gt 0) {
  return (New-M4trixGuardCheck -Name "technology-approval" -Ok $false -Severity "BLOCK" -Errors @($errors.ToArray()))
}
return (New-M4trixGuardCheck -Name "technology-approval" -Ok $true -Severity "BLOCK")
