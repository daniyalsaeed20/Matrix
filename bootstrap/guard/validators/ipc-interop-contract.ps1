#Requires -Version 5.1
<#
.SYNOPSIS
  Guard validator: IPC/FFI contract presence (T17). BLOCK. Semantic correctness remains REVIEW elsewhere.
#>
param(
  [Parameter(Mandatory = $true)]$Task,
  [string]$TaskPath = "",
  [string]$RawJson = ""
)

$here = $PSScriptRoot
. (Join-Path (Split-Path -Parent $here) "lib\GuardCommon.ps1")

$needs = $false
if ((Test-M4trixGuardStackEnabled -Task $Task -PackId "swift-rust-interop") -or
    (Test-M4trixGuardStackEnabled -Task $Task -PackId "tauri")) {
  $needs = $true
}
$flag = Get-M4trixGuardProp $Task "interopSurfaceChanged"
if ($null -ne $flag) {
  if ($flag -is [bool]) { if ($flag) { $needs = $true } }
  else { if ([string]$flag -eq "true" -or [string]$flag -eq "1") { $needs = $true } }
}
$contracts = Get-M4trixGuardProp $Task "interopContracts"
if ($null -ne $contracts) { $needs = $true }

if (-not $needs) {
  return (New-M4trixGuardCheck -Name "ipc-interop-contract" -Ok $true -Severity "BLOCK" -Warnings @("ipc-interop-contract idle — no interop/tauri surface"))
}

# Tauri alone without interopSurfaceChanged / contracts: only require when flag or interop pack
$interopPack = Test-M4trixGuardStackEnabled -Task $Task -PackId "swift-rust-interop"
$surface = $false
if ($null -ne $flag) {
  if ($flag -is [bool]) { $surface = [bool]$flag }
  else { $surface = ([string]$flag -eq "true" -or [string]$flag -eq "1") }
}
if (-not $interopPack -and -not $surface -and $null -eq $contracts) {
  return (New-M4trixGuardCheck -Name "ipc-interop-contract" -Ok $true -Severity "BLOCK" -Warnings @("ipc-interop-contract idle — tauri without interop flag"))
}

$errors = New-Object System.Collections.Generic.List[string]
$list = @($contracts)
if ($null -eq $contracts -or $list.Count -eq 0) {
  $errors.Add("interop/FFI surface requires interopContracts with path + boundaryTestsEvidence") | Out-Null
} else {
  $anyValid = $false
  foreach ($c in $list) {
    if ($null -eq $c) { continue }
    $path = [string](Get-M4trixGuardProp $c "path")
    $ev = [string](Get-M4trixGuardProp $c "boundaryTestsEvidence")
    if ([string]::IsNullOrWhiteSpace($path)) {
      $errors.Add("interopContracts entry missing path") | Out-Null
      continue
    }
    if ([string]::IsNullOrWhiteSpace($ev)) {
      $errors.Add("interopContracts '$path' missing boundaryTestsEvidence") | Out-Null
      continue
    }
    $anyValid = $true
  }
  if (-not $anyValid -and $errors.Count -eq 0) {
    $errors.Add("interopContracts present but no valid path+boundaryTestsEvidence pair") | Out-Null
  }
}

if ($errors.Count -gt 0) {
  return (New-M4trixGuardCheck -Name "ipc-interop-contract" -Ok $false -Severity "BLOCK" -Errors @($errors.ToArray()))
}
return (New-M4trixGuardCheck -Name "ipc-interop-contract" -Ok $true -Severity "BLOCK")
