#Requires -Version 5.1
<#
.SYNOPSIS
  Guard validator: concurrency risk heuristic flag (T17). REVIEW.
#>
param(
  [Parameter(Mandatory = $true)]$Task,
  [string]$TaskPath = "",
  [string]$RawJson = ""
)

$here = $PSScriptRoot
. (Join-Path (Split-Path -Parent $here) "lib\GuardCommon.ps1")

$flag = Get-M4trixGuardProp $Task "concurrencyRiskFlag"
$isRisk = $false
if ($null -ne $flag) {
  if ($flag -is [bool]) { $isRisk = [bool]$flag }
  else { $isRisk = ([string]$flag -eq "true" -or [string]$flag -eq "1") }
}

if (-not $isRisk) {
  return (New-M4trixGuardCheck -Name "concurrency-risk" -Ok $true -Severity "REVIEW" -Warnings @("concurrency-risk idle — concurrencyRiskFlag not set"))
}

$note = [string](Get-M4trixGuardProp $Task "concurrencyRiskNote")
$msg = if ([string]::IsNullOrWhiteSpace($note)) {
  "concurrency risk flag set (e.g. unbounded spawn) without REVIEW ack"
} else {
  "concurrency risk: $note"
}
return (Resolve-M4trixGuardReviewFinding -Name "concurrency-risk" -Message $msg -Task $Task)
