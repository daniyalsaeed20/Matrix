#Requires -Version 5.1
<#
.SYNOPSIS
  Guard validator: performance evidence when perfRisk claimed (T17). REVIEW.
#>
param(
  [Parameter(Mandatory = $true)]$Task,
  [string]$TaskPath = "",
  [string]$RawJson = ""
)

$here = $PSScriptRoot
. (Join-Path (Split-Path -Parent $here) "lib\GuardCommon.ps1")

$perfRisk = Get-M4trixGuardProp $Task "perfRisk"
$isRisk = $false
if ($null -ne $perfRisk) {
  if ($perfRisk -is [bool]) { $isRisk = [bool]$perfRisk }
  else {
    $s = [string]$perfRisk
    $isRisk = ($s -eq "true" -or $s -eq "1" -or ($s.Length -gt 0 -and $s.ToLowerInvariant() -ne "false" -and $s.ToLowerInvariant() -ne "none"))
  }
}

if (-not $isRisk) {
  return (New-M4trixGuardCheck -Name "performance-evidence" -Ok $true -Severity "REVIEW" -Warnings @("performance-evidence idle — perfRisk not claimed"))
}

$measurements = [string](Get-M4trixGuardProp $Task "perfMeasurements")
if ([string]::IsNullOrWhiteSpace($measurements)) {
  $ve = Get-M4trixGuardProp $Task "verificationEvidence"
  if ($null -ne $ve) {
    $measurements = [string](Get-M4trixGuardProp $ve "perfMeasurements")
  }
}

if (-not [string]::IsNullOrWhiteSpace($measurements)) {
  return (New-M4trixGuardCheck -Name "performance-evidence" -Ok $true -Severity "REVIEW" -Warnings @("perfRisk claimed with measurements recorded"))
}

$msg = "perfRisk claimed without perfMeasurements evidence"
return (Resolve-M4trixGuardReviewFinding -Name "performance-evidence" -Message $msg -Task $Task)
