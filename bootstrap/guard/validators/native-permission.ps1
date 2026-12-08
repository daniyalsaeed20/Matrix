#Requires -Version 5.1
<#
.SYNOPSIS
  Guard validator: sensitive macOS API approvals + denied-path evidence (T17 / GRD-102). BLOCK.
#>
param(
  [Parameter(Mandatory = $true)]$Task,
  [string]$TaskPath = "",
  [string]$RawJson = ""
)

$here = $PSScriptRoot
. (Join-Path (Split-Path -Parent $here) "lib\GuardCommon.ps1")

$apis = @(Get-M4trixGuardAsStringList (Get-M4trixGuardProp $Task "sensitiveNativeApis"))
$approvals = Get-M4trixGuardProp $Task "nativeApiApprovals"
$macosOn = Test-M4trixGuardStackEnabled -Task $Task -PackId "macos-native"

if ($apis.Count -eq 0 -and $null -eq $approvals -and -not $macosOn) {
  return (New-M4trixGuardCheck -Name "native-permission" -Ok $true -Severity "BLOCK" -Warnings @("native-permission idle — no sensitive APIs"))
}
if ($apis.Count -eq 0 -and $null -eq $approvals) {
  return (New-M4trixGuardCheck -Name "native-permission" -Ok $true -Severity "BLOCK" -Warnings @("native-permission idle — no sensitiveNativeApis"))
}

$errors = New-Object System.Collections.Generic.List[string]
$approvedClasses = @{}
foreach ($a in @($approvals)) {
  if ($null -eq $a) { continue }
  $apiClass = [string](Get-M4trixGuardProp $a "apiClass")
  $by = Get-M4trixGuardProp $a "by"
  $at = Get-M4trixGuardProp $a "at"
  $perm = [string](Get-M4trixGuardProp $a "permissionCheckEvidence")
  $denied = [string](Get-M4trixGuardProp $a "deniedPathEvidence")
  if (-not (Test-M4trixGuardCaptainApprovalBy $by)) {
    $errors.Add("nativeApiApprovals '$apiClass' must have by=captain (self-approve rejected)") | Out-Null
    continue
  }
  if ($null -eq $at -or [string]::IsNullOrWhiteSpace([string]$at)) {
    $errors.Add("nativeApiApprovals '$apiClass' missing at") | Out-Null
    continue
  }
  if ([string]::IsNullOrWhiteSpace($perm)) {
    $errors.Add("nativeApiApprovals '$apiClass' missing permissionCheckEvidence") | Out-Null
    continue
  }
  if ([string]::IsNullOrWhiteSpace($denied)) {
    $errors.Add("nativeApiApprovals '$apiClass' missing deniedPathEvidence") | Out-Null
    continue
  }
  if (-not [string]::IsNullOrWhiteSpace($apiClass)) {
    $approvedClasses[$apiClass.ToLowerInvariant()] = $true
  }
}

foreach ($api in $apis) {
  $key = ([string]$api).ToLowerInvariant()
  if (-not $approvedClasses.ContainsKey($key)) {
    $errors.Add("sensitive native API '$api' lacks captain nativeApiApprovals (permission+denied evidence)") | Out-Null
  }
}

if ($errors.Count -gt 0) {
  return (New-M4trixGuardCheck -Name "native-permission" -Ok $false -Severity "BLOCK" -Errors @($errors.ToArray()))
}
return (New-M4trixGuardCheck -Name "native-permission" -Ok $true -Severity "BLOCK")
