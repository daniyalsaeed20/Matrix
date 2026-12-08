#Requires -Version 5.1
<#
.SYNOPSIS
  Guard validator: stack registry schema/files (T17 / GRD-100 stack-registry). BLOCK.
.DESCRIPTION
  Wraps bootstrap/Validate-StackRegistry.ps1. Idle when Task.stacks is absent.
  Kit root defaults from Guard install path (parent of bootstrap/). Optional
  Task.stackRegistryPath / stacks.registryPath overrides for fixtures.
#>
param(
  [Parameter(Mandatory = $true)]$Task,
  [string]$TaskPath = "",
  [string]$RawJson = "",
  [string]$WorkspaceRoot = ""
)

$here = $PSScriptRoot
$guardRoot = Split-Path -Parent $here
. (Join-Path $guardRoot "lib\GuardCommon.ps1")

$stacks = Get-M4trixGuardProp $Task "stacks"
if ($null -eq $stacks) {
  return (New-M4trixGuardCheck -Name "stack-registry" -Ok $true -Severity "BLOCK" -Warnings @("stack-registry idle — Task.stacks absent"))
}

$kitRoot = $WorkspaceRoot
if ([string]::IsNullOrWhiteSpace($kitRoot)) {
  # bootstrap/guard → kit root
  $kitRoot = Split-Path -Parent (Split-Path -Parent $guardRoot)
}

$registryPath = [string](Get-M4trixGuardProp $Task "stackRegistryPath")
if ([string]::IsNullOrWhiteSpace($registryPath) -and $null -ne $stacks) {
  $registryPath = [string](Get-M4trixGuardProp $stacks "registryPath")
}

$validateScript = Join-Path $kitRoot "bootstrap\Validate-StackRegistry.ps1"
if (-not (Test-Path -LiteralPath $validateScript -PathType Leaf)) {
  return (New-M4trixGuardCheck -Name "stack-registry" -Ok $false -Severity "BLOCK" -Errors @("Validate-StackRegistry.ps1 not found: $validateScript"))
}

$tmpOut = Join-Path ([System.IO.Path]::GetTempPath()) ("m4trix-stack-registry-" + [guid]::NewGuid().ToString("n") + ".json")
try {
  $argList = @(
    "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $validateScript,
    "-KitRoot", $kitRoot, "-OutputPath", $tmpOut, "-Quiet"
  )
  if (-not [string]::IsNullOrWhiteSpace($registryPath)) {
    $argList += @("-RegistryPath", $registryPath)
  }
  $null = & powershell @argList 2>&1
  $exit = $LASTEXITCODE
  $obj = $null
  if (Test-Path -LiteralPath $tmpOut) {
    try { $obj = Get-Content -LiteralPath $tmpOut -Raw | ConvertFrom-Json } catch { $obj = $null }
  }
  if ($exit -eq 0 -and $null -ne $obj -and $obj.ok -eq $true) {
    return (New-M4trixGuardCheck -Name "stack-registry" -Ok $true -Severity "BLOCK")
  }
  $errs = New-Object System.Collections.Generic.List[string]
  if ($null -ne $obj) {
    foreach ($e in @(Get-M4trixGuardAsStringList (Get-M4trixGuardProp $obj "errors"))) {
      $errs.Add($e) | Out-Null
    }
    if ($errs.Count -eq 0 -and $obj.ok -ne $true) {
      $errs.Add("Validate-StackRegistry reported ok=false") | Out-Null
    }
  }
  if ($errs.Count -eq 0) {
    $errs.Add("Validate-StackRegistry exit=$exit (registry/schema/files invalid)") | Out-Null
  }
  return (New-M4trixGuardCheck -Name "stack-registry" -Ok $false -Severity "BLOCK" -Errors @($errs.ToArray()))
} catch {
  return (New-M4trixGuardCheck -Name "stack-registry" -Ok $false -Severity "BLOCK" -Errors @("Validate-StackRegistry failed: $($_.Exception.Message)"))
} finally {
  Remove-Item -LiteralPath $tmpOut -Force -ErrorAction SilentlyContinue
}
