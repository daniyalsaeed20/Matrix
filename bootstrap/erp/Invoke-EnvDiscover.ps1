#Requires -Version 5.1
param(
  [string]$OutputPath = "",
  [string]$FixturePath = ""
)
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\ErpCommon.ps1"

if ($FixturePath) {
  $inventory = Get-Content -LiteralPath $FixturePath -Raw -Encoding UTF8 | ConvertFrom-Json
} else {
  $probes = [ordered]@{
    node = @("node", "--version"); npm = @("npm", "--version")
    python = @("python", "--version"); flutter = @("flutter", "--version")
    dart = @("dart", "--version"); rustc = @("rustc", "--version")
    cargo = @("cargo", "--version"); rustup = @("rustup", "--version")
    firebase = @("firebase", "--version"); swift = @("swift", "--version")
    sqlite3 = @("sqlite3", "--version"); vswhere = @("vswhere", "-latest", "-property", "installationVersion")
  }
  $tools = @()
  foreach ($id in $probes.Keys) {
    $args = $probes[$id]
    $cmd = Get-Command $args[0] -ErrorAction SilentlyContinue
    $found = $null -ne $cmd
    $output = ""
    $exitCode = $null
    if ($found) {
      try {
        $output = (& $args[0] $args[1..($args.Count - 1)] 2>&1 | Out-String).Trim()
        $exitCode = $LASTEXITCODE
      } catch {
        $output = $_.Exception.Message
        $exitCode = 1
      }
    }
    $tools += [ordered]@{
      id = $id
      found = $found
      version = Get-ErpVersion $output
      commandPath = if ($found) { $cmd.Source } else { $null }
      probeExitCode = $exitCode
      probeSummary = if ($found -and $output) { ($output -split "`r?`n")[0] } else { $null }
    }
  }
  $inventory = [ordered]@{
    schemaVersion = "1.0.0"
    capturedAtUtc = [DateTime]::UtcNow.ToString("o")
    mode = "live"
    host = [ordered]@{ os = Get-ErpOS; arch = Get-ErpArch }
    tools = $tools
    security = [ordered]@{ environmentVariableValuesCaptured = $false; secretsCaptured = $false }
  }
}
if (-not $OutputPath) { $OutputPath = Join-Path (Get-Location) "ENV_INVENTORY.json" }
Write-ErpJson $inventory $OutputPath
$inventory
