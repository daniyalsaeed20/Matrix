#Requires -Version 5.1
<#
.SYNOPSIS
  Structural + capability-minimal verify for T18 disposable pilot (manual; PIL-003).
#>
param(
  [string]$PilotRoot = (Split-Path -Parent $PSScriptRoot)
)

$ErrorActionPreference = "Stop"
$failures = New-Object System.Collections.Generic.List[string]
$ok = New-Object System.Collections.Generic.List[string]

function Assert-Path([string]$Rel, [string]$Label) {
  $p = Join-Path $PilotRoot $Rel
  if (-not (Test-Path -LiteralPath $p)) {
    $failures.Add("MISSING: $Label ($Rel)") | Out-Null
  } else {
    $ok.Add("OK: $Label") | Out-Null
  }
}

Assert-Path "src-tauri/tauri.conf.json" "tauri.conf.json"
Assert-Path "src-tauri/capabilities/default.json" "capability-minimal default"
Assert-Path "src-tauri/migrations/001_init.sql" "SQLite+FTS migration"
Assert-Path "src-tauri/src/db.rs" "db module"
Assert-Path "src-tauri/src/jobs.rs" "jobs module"
Assert-Path "src/App.svelte" "Svelte app"
Assert-Path "src/lib/components/Button.svelte" "shared Button"
Assert-Path "src/lib/components/TextField.svelte" "shared TextField"
Assert-Path "src/lib/components/TaskList.svelte" "shared TaskList"
Assert-Path "docs/ipc-contract.md" "IPC contract"
Assert-Path "docs/privacy-fts.md" "FTS privacy AC"
Assert-Path "fixtures/unrestricted-capabilities.FAIL.json" "negative capability fixture"

$capPath = Join-Path $PilotRoot "src-tauri/capabilities/default.json"
$failPath = Join-Path $PilotRoot "fixtures/unrestricted-capabilities.FAIL.json"
if ((Test-Path $capPath) -and (Test-Path $failPath)) {
  $cap = Get-Content -LiteralPath $capPath -Raw | ConvertFrom-Json
  $bad = Get-Content -LiteralPath $failPath -Raw | ConvertFrom-Json
  $capJson = ($cap | ConvertTo-Json -Compress -Depth 20)
  $sha = [System.BitConverter]::ToString(
    [System.Security.Cryptography.SHA256]::Create().ComputeHash(
      [System.Text.Encoding]::UTF8.GetBytes($capJson)
    )
  ).Replace("-", "").ToLowerInvariant()

  # Inspect permission identifiers only (not description prose that may say "no open-external").
  $permIds = New-Object System.Collections.Generic.List[string]
  foreach ($p in @($cap.permissions)) {
    if ($null -eq $p) { continue }
    if ($p -is [string]) {
      $permIds.Add([string]$p) | Out-Null
    } else {
      $id = [string]$p.identifier
      if (-not [string]::IsNullOrWhiteSpace($id)) { $permIds.Add($id) | Out-Null }
      if ($p.commands -and $p.commands.allow) {
        foreach ($c in @($p.commands.allow)) { $permIds.Add("cmd:" + [string]$c) | Out-Null }
      }
    }
  }
  $permJoined = ($permIds -join "|")
  foreach ($forbidden in @("fs:default", "fs:allow", "shell:allow", "http:default", "open-external")) {
    if ($permJoined -match [regex]::Escape($forbidden)) {
      $failures.Add("PIL-002 FAIL: default capabilities contain '$forbidden'") | Out-Null
    }
  }
  $badText = ($bad | ConvertTo-Json -Depth 20)
  if ($badText -notmatch "fs:allow-read-all") {
    $failures.Add("Negative fixture missing expected unrestricted marker") | Out-Null
  } else {
    $ok.Add("OK: negative unrestricted fixture present") | Out-Null
  }
  $ok.Add("OK: capability-set hash sha256=$sha") | Out-Null

  $evidenceDir = Join-Path $PilotRoot "evidence"
  New-Item -ItemType Directory -Force -Path $evidenceDir | Out-Null
  $hashOut = [ordered]@{
    capabilityFile = "src-tauri/capabilities/default.json"
    sha256 = $sha
    riskClass = "minimal"
    highRiskForbidden = $true
    recordedAt = (Get-Date).ToUniversalTime().ToString("o")
  }
  ($hashOut | ConvertTo-Json -Depth 5) | Set-Content -LiteralPath (Join-Path $evidenceDir "capability-hash.json") -Encoding utf8
}

$migration = Join-Path $PilotRoot "src-tauri/migrations/001_init.sql"
if (Test-Path $migration) {
  $sql = Get-Content -LiteralPath $migration -Raw
  if ($sql -notmatch "(?i)USING\s+fts5") {
    $failures.Add("Migration missing FTS5 virtual table") | Out-Null
  } else {
    $ok.Add("OK: FTS5 migration present") | Out-Null
  }
  if ($sql -notmatch "(?i)ON DELETE CASCADE") {
    $failures.Add("Migration missing ON DELETE CASCADE for history retention") | Out-Null
  } else {
    $ok.Add("OK: history cascade retention") | Out-Null
  }
}

$rust = Get-Command rustc -ErrorAction SilentlyContinue
$cargo = Get-Command cargo -ErrorAction SilentlyContinue
$nodeCmd = Get-Command node -ErrorAction SilentlyContinue
$npmCmd = Get-Command npm -ErrorAction SilentlyContinue
$toolchain = [ordered]@{
  node = if ($nodeCmd) { $nodeCmd.Source } else { $null }
  npm = if ($npmCmd) { $npmCmd.Source } else { $null }
  rustc = if ($rust) { & rustc --version } else { $null }
  cargo = if ($cargo) { & cargo --version } else { $null }
  rustAvailable = [bool]$cargo
  recordedAt = (Get-Date).ToUniversalTime().ToString("o")
}
$evidenceDir = Join-Path $PilotRoot "evidence"
New-Item -ItemType Directory -Force -Path $evidenceDir | Out-Null
($toolchain | ConvertTo-Json -Depth 5) | Set-Content -LiteralPath (Join-Path $evidenceDir "toolchain.json") -Encoding utf8

if (-not $cargo) {
  $ok.Add("OK: honest blocked — cargo absent (no auto-install)") | Out-Null
}

$result = [ordered]@{
  ok = ($failures.Count -eq 0)
  passed = @($ok)
  failures = @($failures)
  rustTests = if ($cargo) { "available — run cargo test manually" } else { "blocked — rustc/cargo not installed" }
}
$outPath = Join-Path $evidenceDir "pilot-verify.json"
($result | ConvertTo-Json -Depth 6) | Set-Content -LiteralPath $outPath -Encoding utf8
Write-Output ("RESULT " + ($(if ($result.ok) { "all pilot structural checks passed" } else { "FAIL" })))
Write-Output ("EVIDENCE $outPath")
if (-not $result.ok) {
  $failures | ForEach-Object { Write-Output $_ }
  exit 1
}
exit 0
