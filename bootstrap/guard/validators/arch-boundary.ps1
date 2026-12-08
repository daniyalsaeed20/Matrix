#Requires -Version 5.1
<#
.SYNOPSIS
  Guard validator: detectable architecture boundary violations (T17). REVIEW.
#>
param(
  [Parameter(Mandatory = $true)]$Task,
  [string]$TaskPath = "",
  [string]$RawJson = ""
)

$here = $PSScriptRoot
. (Join-Path (Split-Path -Parent $here) "lib\GuardCommon.ps1")

$violations = @(Get-M4trixGuardAsStringList (Get-M4trixGuardProp $Task "archBoundaryViolations"))
if ($violations.Count -eq 0) {
  return (New-M4trixGuardCheck -Name "arch-boundary" -Ok $true -Severity "REVIEW" -Warnings @("arch-boundary idle — archBoundaryViolations absent"))
}

$msg = "arch boundary violation(s): " + ($violations -join "; ")
return (Resolve-M4trixGuardReviewFinding -Name "arch-boundary" -Message $msg -Task $Task)
