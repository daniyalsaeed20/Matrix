#Requires -Version 5.1
<#
.SYNOPSIS
  Guard validator: pack rule incorrectly in always-on core (T17). ADVISORY/BLOCK.
#>
param(
  [Parameter(Mandatory = $true)]$Task,
  [string]$TaskPath = "",
  [string]$RawJson = ""
)

$here = $PSScriptRoot
. (Join-Path (Split-Path -Parent $here) "lib\GuardCommon.ps1")

$violations = @(Get-M4trixGuardAsStringList (Get-M4trixGuardProp $Task "ruleScopeViolations"))
$advisoryNotes = @(Get-M4trixGuardAsStringList (Get-M4trixGuardProp $Task "ruleScopeNotes"))

if ($violations.Count -eq 0 -and $advisoryNotes.Count -eq 0) {
  return (New-M4trixGuardCheck -Name "rule-scope" -Ok $true -Severity "ADVISORY" -Warnings @("rule-scope idle — no ruleScopeViolations/notes"))
}

if ($violations.Count -gt 0) {
  $msg = "pack rule placed in always-on core incorrectly: " + ($violations -join "; ")
  $claimed = Get-M4trixGuardProp $Task "ruleScopeBlockClaim"
  $block = $true
  if ($null -ne $claimed) {
    if ($claimed -is [bool]) { $block = [bool]$claimed }
    else { $block = ([string]$claimed -ne "false" -and [string]$claimed -ne "0") }
  }
  if ($block) {
    return (New-M4trixGuardCheck -Name "rule-scope" -Ok $false -Severity "BLOCK" -Errors @($msg))
  }
  return (New-M4trixGuardCheck -Name "rule-scope" -Ok $true -Severity "ADVISORY" -Warnings @($msg))
}

$warn = "rule-scope note: " + ($advisoryNotes -join "; ")
return (New-M4trixGuardCheck -Name "rule-scope" -Ok $true -Severity "ADVISORY" -Warnings @($warn))
