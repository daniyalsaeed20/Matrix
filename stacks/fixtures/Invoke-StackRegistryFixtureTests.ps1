#Requires -Version 5.1
<#
.SYNOPSIS
  ± fixture runner for Validate-StackRegistry.ps1 (T02).
#>
param(
  [string]$KitRoot = ""
)

$ErrorActionPreference = "Stop"
$FixturesRoot = $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($KitRoot)) {
  $KitRoot = Split-Path -Parent (Split-Path -Parent $FixturesRoot)
}
$Validator = Join-Path $KitRoot "bootstrap\Validate-StackRegistry.ps1"
if (-not (Test-Path -LiteralPath $Validator)) {
  throw "Validator not found: $Validator"
}

$failures = New-Object System.Collections.Generic.List[string]
$passed = 0

function Invoke-Case {
  param(
    [string]$Name,
    [string]$RegistryPath,
    [bool]$ExpectOk
  )
  $outFile = Join-Path $env:TEMP ("m4trix-stack-reg-" + $Name + ".json")
  $p = Start-Process -FilePath "powershell.exe" -ArgumentList @(
    "-NoProfile", "-ExecutionPolicy", "Bypass",
    "-File", $Validator,
    "-KitRoot", $KitRoot,
    "-RegistryPath", $RegistryPath,
    "-OutputPath", $outFile,
    "-Quiet"
  ) -Wait -PassThru -NoNewWindow
  $exit = $p.ExitCode
  $obj = $null
  if (Test-Path -LiteralPath $outFile) {
    try { $obj = Get-Content -LiteralPath $outFile -Raw | ConvertFrom-Json } catch { $obj = $null }
  }
  $ok = $false
  if ($null -ne $obj) { $ok = [bool]$obj.ok }
  $matched = ($ExpectOk -and $ok -and $exit -eq 0) -or ((-not $ExpectOk) -and (-not $ok) -and $exit -ne 0)
  if ($matched) {
    $script:passed++
    Write-Host "PASS $Name (exit=$exit ok=$ok)"
  } else {
    $msg = "FAIL $Name expectOk=$ExpectOk exit=$exit ok=$ok"
    $script:failures.Add($msg) | Out-Null
    Write-Host $msg
    if ($null -ne $obj -and $obj.errors) {
      foreach ($e in @($obj.errors)) { Write-Host "  - $e" }
    }
  }
}

# Positives
Invoke-Case -Name "live-registry" -RegistryPath (Join-Path $KitRoot "stacks\registry.json") -ExpectOk $true
Invoke-Case -Name "valid-empty-fixtures" -RegistryPath (Join-Path $FixturesRoot "valid-empty-fixtures\registry.json") -ExpectOk $true

# Negatives
Invoke-Case -Name "invalid-missing-required" -RegistryPath (Join-Path $FixturesRoot "invalid-missing-required\registry.json") -ExpectOk $false
Invoke-Case -Name "invalid-kind" -RegistryPath (Join-Path $FixturesRoot "invalid-kind\registry.json") -ExpectOk $false
Invoke-Case -Name "invalid-missing-file" -RegistryPath (Join-Path $FixturesRoot "invalid-missing-file\registry.json") -ExpectOk $false

Write-Host ""
Write-Host "Passed: $passed  Failed: $($failures.Count)"
if ($failures.Count -gt 0) {
  exit 1
}
exit 0
