#Requires -Version 5.1
<#
.SYNOPSIS
  Guard validator: unsafe Rust REVIEW flag (T17). REVIEW.
#>
param(
  [Parameter(Mandatory = $true)]$Task,
  [string]$TaskPath = "",
  [string]$RawJson = ""
)

$here = $PSScriptRoot
. (Join-Path (Split-Path -Parent $here) "lib\GuardCommon.ps1")

$added = Get-M4trixGuardProp $Task "unsafeRustAdded"
$isAdded = $false
if ($null -ne $added) {
  if ($added -is [bool]) { $isAdded = [bool]$added }
  else { $isAdded = ([string]$added -eq "true" -or [string]$added -eq "1") }
}

$rustish = (Test-M4trixGuardStackEnabled -Task $Task -PackId "rust") -or (Test-M4trixGuardStackEnabled -Task $Task -PackId "tokio")
if (-not $isAdded) {
  return (New-M4trixGuardCheck -Name "unsafe-rust" -Ok $true -Severity "REVIEW" -Warnings @("unsafe-rust idle — unsafeRustAdded not set"))
}

$note = [string](Get-M4trixGuardProp $Task "unsafeRustNote")
if ([string]::IsNullOrWhiteSpace($note)) {
  $msg = "unsafe Rust added without ACTIVE_TASK unsafeRustNote + REVIEW ack"
  return (Resolve-M4trixGuardReviewFinding -Name "unsafe-rust" -Message $msg -Task $Task)
}

$msg = "unsafe Rust added — note recorded; requires REVIEW ack"
return (Resolve-M4trixGuardReviewFinding -Name "unsafe-rust" -Message $msg -Task $Task)
