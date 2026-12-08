#Requires -Version 5.1
<#
.SYNOPSIS
  Guard validator: stack composition conflicts / requiresAll (T17). BLOCK/REVIEW.
.DESCRIPTION
  Reads Task.stacks + optional compositionConflicts / missingRequiresAll fields (fixture-oriented).
#>
param(
  [Parameter(Mandatory = $true)]$Task,
  [string]$TaskPath = "",
  [string]$RawJson = ""
)

$here = $PSScriptRoot
. (Join-Path (Split-Path -Parent $here) "lib\GuardCommon.ps1")

$stacks = Get-M4trixGuardProp $Task "stacks"
if ($null -eq $stacks) {
  return (New-M4trixGuardCheck -Name "stack-composition" -Ok $true -Severity "BLOCK" -Warnings @("stack-composition idle — Task.stacks absent"))
}

$enabled = Get-M4trixGuardEnabledStacks -Task $Task
$artifact = Get-M4trixGuardProp $stacks "compositionArtifact"
$pending = @(Get-M4trixGuardAsStringList (Get-M4trixGuardProp $stacks "pendingApproval"))
$hasSignal = ($enabled.Count -gt 0) -or (-not [string]::IsNullOrWhiteSpace([string]$artifact)) -or ($pending.Count -gt 0)
if (-not $hasSignal) {
  return (New-M4trixGuardCheck -Name "stack-composition" -Ok $true -Severity "BLOCK" -Warnings @("stack-composition idle — no enabled/artifact/pending"))
}

$conflicts = @(Get-M4trixGuardAsStringList (Get-M4trixGuardProp $Task "compositionConflicts"))
if ($conflicts.Count -eq 0) {
  $conflicts = @(Get-M4trixGuardAsStringList (Get-M4trixGuardProp $stacks "conflicts"))
}
$missingReq = @(Get-M4trixGuardAsStringList (Get-M4trixGuardProp $Task "missingRequiresAll"))
if ($missingReq.Count -eq 0) {
  $missingReq = @(Get-M4trixGuardAsStringList (Get-M4trixGuardProp $stacks "missingRequiresAll"))
}

if ($conflicts.Count -gt 0) {
  $msg = "composition conflict(s): " + ($conflicts -join "; ")
  return (New-M4trixGuardCheck -Name "stack-composition" -Ok $false -Severity "BLOCK" -Errors @($msg))
}

if ($missingReq.Count -gt 0) {
  $msg = "missing requiresAll: " + ($missingReq -join "; ")
  return (Resolve-M4trixGuardReviewFinding -Name "stack-composition" -Message $msg -Task $Task)
}

return (New-M4trixGuardCheck -Name "stack-composition" -Ok $true -Severity "BLOCK")
