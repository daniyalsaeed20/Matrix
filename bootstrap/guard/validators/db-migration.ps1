#Requires -Version 5.1
<#
.SYNOPSIS
  Guard validator: DB schema change migration evidence (T17). BLOCK.
#>
param(
  [Parameter(Mandatory = $true)]$Task,
  [string]$TaskPath = "",
  [string]$RawJson = ""
)

$here = $PSScriptRoot
. (Join-Path (Split-Path -Parent $here) "lib\GuardCommon.ps1")

$schemaChanged = Get-M4trixGuardProp $Task "schemaChanged"
$changed = $false
if ($null -ne $schemaChanged) {
  if ($schemaChanged -is [bool]) { $changed = [bool]$schemaChanged }
  else { $changed = ([string]$schemaChanged -eq "true" -or [string]$schemaChanged -eq "1") }
}

$sqliteOn = (Test-M4trixGuardStackEnabled -Task $Task -PackId "sqlite") -or (Test-M4trixGuardStackEnabled -Task $Task -PackId "sqlite-fts5")
$migFlag = Get-M4trixGuardProp $Task "migrationRequired"
$required = $false
if ($null -ne $migFlag) {
  if ($migFlag -is [bool]) { $required = [bool]$migFlag }
  else { $required = ([string]$migFlag -eq "true" -or [string]$migFlag -eq "1") }
}

if (-not $changed -and -not $required) {
  return (New-M4trixGuardCheck -Name "db-migration" -Ok $true -Severity "BLOCK" -Warnings @("db-migration idle — schemaChanged/migrationRequired not set"))
}

if (-not $sqliteOn -and -not $changed -and -not $required) {
  return (New-M4trixGuardCheck -Name "db-migration" -Ok $true -Severity "BLOCK" -Warnings @("db-migration idle"))
}

$evidence = [string](Get-M4trixGuardProp $Task "migrationEvidence")
if ([string]::IsNullOrWhiteSpace($evidence)) {
  return (New-M4trixGuardCheck -Name "db-migration" -Ok $false -Severity "BLOCK" -Errors @("schema change / migrationRequired without migrationEvidence"))
}
return (New-M4trixGuardCheck -Name "db-migration" -Ok $true -Severity "BLOCK")
