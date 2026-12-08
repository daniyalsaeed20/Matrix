#Requires -Version 5.1
<#
.SYNOPSIS
  Guard validator: Tauri CSP policy signals (T17). BLOCK/REVIEW.
#>
param(
  [Parameter(Mandatory = $true)]$Task,
  [string]$TaskPath = "",
  [string]$RawJson = ""
)

$here = $PSScriptRoot
. (Join-Path (Split-Path -Parent $here) "lib\GuardCommon.ps1")

$csp = Get-M4trixGuardProp $Task "cspFinding"
$tauriOn = Test-M4trixGuardStackEnabled -Task $Task -PackId "tauri"
if ($null -eq $csp -and -not $tauriOn) {
  return (New-M4trixGuardCheck -Name "csp-policy" -Ok $true -Severity "BLOCK" -Warnings @("csp-policy idle — no cspFinding/tauri"))
}
if ($null -eq $csp) {
  return (New-M4trixGuardCheck -Name "csp-policy" -Ok $true -Severity "BLOCK" -Warnings @("csp-policy idle — cspFinding absent"))
}

$class = [string](Get-M4trixGuardProp $csp "class")
$msg = [string](Get-M4trixGuardProp $csp "message")
if ([string]::IsNullOrWhiteSpace($msg)) { $msg = "CSP issue: $class" }
$c = $class.Trim().ToLowerInvariant()

if ($c -match '^(missing|disabled|dangerous|dangerous-permissive|block)') {
  $just = [string](Get-M4trixGuardProp $csp "justification")
  if ($c -match 'dangerous' -and -not [string]::IsNullOrWhiteSpace($just)) {
    return (Resolve-M4trixGuardReviewFinding -Name "csp-policy" -Message "$msg (justification present — REVIEW)" -Task $Task)
  }
  return (New-M4trixGuardCheck -Name "csp-policy" -Ok $false -Severity "BLOCK" -Errors @($msg))
}

if ($c -match '^(review|warn|narrow)') {
  return (Resolve-M4trixGuardReviewFinding -Name "csp-policy" -Message $msg -Task $Task)
}

# class=ok / restricted
return (New-M4trixGuardCheck -Name "csp-policy" -Ok $true -Severity "BLOCK")
