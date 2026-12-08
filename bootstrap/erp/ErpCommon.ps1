#Requires -Version 5.1
Set-StrictMode -Version 2

function Get-ErpProp($Object, [string]$Name, $Default = $null) {
  if ($null -eq $Object) { return $Default }
  $property = $Object.PSObject.Properties[$Name]
  if ($null -eq $property) { return $Default }
  return $property.Value
}

function Get-ErpList($Value) {
  if ($null -eq $Value) { return @() }
  return @($Value)
}

function Get-ErpOS {
  if ($env:OS -eq "Windows_NT") { return "windows" }
  if (Test-Path -LiteralPath "/System/Library/CoreServices/SystemVersion.plist") { return "macos" }
  return "linux"
}

function Get-ErpArch {
  $arch = [System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture.ToString().ToLowerInvariant()
  if ($arch -eq "x64") { return "x64" }
  if ($arch -eq "arm64") { return "arm64" }
  return $arch
}

function Get-ErpVersion([string]$Text, [string]$Regex = '(\d+\.\d+(?:\.\d+)?)') {
  if ([string]::IsNullOrWhiteSpace($Text)) { return $null }
  $match = [regex]::Match($Text, $Regex)
  if (-not $match.Success) { return $null }
  if ($match.Groups.Count -gt 1) { return $match.Groups[1].Value }
  return $match.Value
}

function Test-ErpSemver([string]$Version, [string]$Range) {
  if ([string]::IsNullOrWhiteSpace($Range) -or $Range -eq "*") { return $true }
  if ([string]::IsNullOrWhiteSpace($Version)) { return $false }
  $m = [regex]::Match($Range.Trim(), '^(>=|<=|>|<|=|~|\^)?\s*(\d+(?:\.\d+){0,2})$')
  if (-not $m.Success) { return $false }
  $op = $m.Groups[1].Value
  if ([string]::IsNullOrWhiteSpace($op)) { $op = "=" }
  try {
    $actual = [version]$Version
    $wanted = [version]$m.Groups[2].Value
  } catch { return $false }
  $cmp = $actual.CompareTo($wanted)
  switch ($op) {
    ">=" { return $cmp -ge 0 }; "<=" { return $cmp -le 0 }
    ">" { return $cmp -gt 0 }; "<" { return $cmp -lt 0 }
    "=" { return $cmp -eq 0 }
    "~" { return $actual.Major -eq $wanted.Major -and $actual.Minor -eq $wanted.Minor -and $cmp -ge 0 }
    "^" { return $actual.Major -eq $wanted.Major -and $cmp -ge 0 }
  }
}

function Test-ErpTrustedSource([string]$Source) {
  if ([string]::IsNullOrWhiteSpace($Source)) { return $false }
  if ($Source -match '^winget:[A-Za-z0-9._-]+$') { return $true }
  if ($Source -match '^rustup:[A-Za-z0-9._-]+$') { return $true }
  if ($Source -match '^(npm|pip|cargo):project-local$') { return $true }
  if ($Source -match '^brew:[A-Za-z0-9@+._-]+$') { return $true }
  if ($Source -match '^apt:(nodejs|npm|python3|python3-pip|sqlite3|cargo|rustc|clang|build-essential|libwebkit2gtk-4.1-dev|libssl-dev|libayatana-appindicator3-dev|librsvg2-dev)$') { return $true }
  return $false
}

function Get-ErpFingerprint($Object) {
  $copy = $Object | ConvertTo-Json -Depth 30 | ConvertFrom-Json
  if ($copy.PSObject.Properties["planFingerprint"]) { $copy.PSObject.Properties.Remove("planFingerprint") }
  if ($copy.PSObject.Properties["approval"]) { $copy.PSObject.Properties.Remove("approval") }
  $json = $copy | ConvertTo-Json -Depth 30 -Compress
  $bytes = [Text.Encoding]::UTF8.GetBytes($json)
  $sha = [Security.Cryptography.SHA256]::Create()
  try { return ([BitConverter]::ToString($sha.ComputeHash($bytes))).Replace("-", "").ToLowerInvariant() }
  finally { $sha.Dispose() }
}

function Invoke-ErpCommand([string]$Command, [string]$Source, [string]$WorkingDirectory = "") {
  if (-not (Test-ErpTrustedSource $Source)) { throw "Refusing untrusted source '$Source'." }
  if ([string]::IsNullOrWhiteSpace($WorkingDirectory)) { $WorkingDirectory = (Get-Location).Path }
  Push-Location $WorkingDirectory
  try {
    $global:LASTEXITCODE = 0
    & ([scriptblock]::Create($Command))
    if ($LASTEXITCODE -ne 0) { throw "Command failed with exit code $LASTEXITCODE." }
  } finally { Pop-Location }
}

function Write-ErpJson($Object, [string]$Path, [int]$Depth = 30) {
  $parent = Split-Path -Parent $Path
  if ($parent -and -not (Test-Path -LiteralPath $parent)) { New-Item -ItemType Directory -Path $parent -Force | Out-Null }
  $Object | ConvertTo-Json -Depth $Depth | Set-Content -LiteralPath $Path -Encoding UTF8
}
