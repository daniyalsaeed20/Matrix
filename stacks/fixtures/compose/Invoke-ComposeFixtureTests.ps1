#Requires -Version 5.1
<#
.SYNOPSIS
  Compose-Stacks ± fixtures (T04): CMP-004, approval gate, mixed detect, facade rule basenames.
#>
param(
  [string]$KitRoot = ""
)

$ErrorActionPreference = "Stop"
$FixturesRoot = $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($KitRoot)) {
  $KitRoot = Split-Path -Parent (Split-Path -Parent (Split-Path -Parent $FixturesRoot))
}
$Compose = Join-Path $KitRoot "bootstrap\Compose-Stacks.ps1"
if (-not (Test-Path -LiteralPath $Compose)) { throw "Compose-Stacks.ps1 missing: $Compose" }

$failures = New-Object System.Collections.Generic.List[string]
$passed = 0

function Invoke-Compose {
  param(
    [string]$Workspace,
    [string]$RegistryPath = "",
    [string]$StacksRoot = "",
    [switch]$IncludeNode,
    [string[]]$ApprovedPacks = @(),
    [string[]]$ExplicitEnable = @()
  )
  $outFile = Join-Path $env:TEMP ("m4trix-compose-fix-" + [guid]::NewGuid().ToString("n") + ".json")
  $argList = @(
    "-NoProfile", "-ExecutionPolicy", "Bypass",
    "-File", $Compose,
    "-Workspace", $Workspace,
    "-KitRoot", $KitRoot,
    "-OutputPath", $outFile,
    "-Quiet"
  )
  if ($IncludeNode) { $argList += "-IncludeNode" }
  if (-not [string]::IsNullOrWhiteSpace($RegistryPath)) {
    $argList += @("-RegistryPath", $RegistryPath)
  }
  if (-not [string]::IsNullOrWhiteSpace($StacksRoot)) {
    $argList += @("-StacksRoot", $StacksRoot)
  }
  # PowerShell -File rejects repeated -ApprovedPacks/-ExplicitEnable switches.
  # Pass one comma-separated argument so [string[]] params bind as arrays (PKG-FFI needs 3 enables).
  $approvedJoined = @($ApprovedPacks | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
  if ($approvedJoined.Count -gt 0) {
    $argList += @("-ApprovedPacks", ($approvedJoined -join ','))
  }
  $explicitJoined = @($ExplicitEnable | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
  if ($explicitJoined.Count -gt 0) {
    $argList += @("-ExplicitEnable", ($explicitJoined -join ','))
  }
  $p = Start-Process -FilePath "powershell.exe" -ArgumentList $argList -Wait -PassThru -NoNewWindow
  if ($p.ExitCode -ne 0) {
    throw "Compose exit $($p.ExitCode) for $Workspace"
  }
  $obj = Get-Content -LiteralPath $outFile -Raw -Encoding UTF8 | ConvertFrom-Json
  Remove-Item -LiteralPath $outFile -Force -ErrorAction SilentlyContinue
  return $obj
}

function Assert-Case {
  param(
    [string]$Name,
    [scriptblock]$Body
  )
  try {
    & $Body
    $script:passed++
    Write-Host "PASS $Name"
  } catch {
    $msg = "FAIL $Name — $($_.Exception.Message)"
    $script:failures.Add($msg) | Out-Null
    Write-Host $msg
  }
}

function Has-Stack($Result, [string]$Id) {
  return (@($Result.autoApplicable) -contains $Id)
}

$ws = Join-Path $FixturesRoot "workspaces"

Assert-Case "cmp004-vite-frontend-no-nodejs" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "vite-frontend")
  if (Has-Stack $r "nodejs") { throw "nodejs should be suppressed for Vite frontend" }
  if (-not $r.cmp004.typescriptMarkers) { throw "typescriptMarkers should be true" }
  $notes = @($r.detectNotes)
  $advCodes = @()
  foreach ($a in @($r.advisory)) {
    if ($null -ne $a -and $a.PSObject.Properties["code"]) { $advCodes += [string]$a.code }
  }
  # T05+: typescript pack registered → expect autoApplicable typescript (TS≠Node)
  if (Has-Stack $r "typescript") {
    if ($advCodes -contains "typescript-markers-no-pack") {
      throw "typescript-markers-no-pack advisory must not fire when typescript pack is registered"
    }
  } else {
    $hasTsSignal = ($advCodes -contains "typescript-markers-no-pack") -or ($notes -contains "typescript-markers")
    if (-not $hasTsSignal) {
      throw "expected typescript CMP-004 signal (advisory or detectNotes); codes=$($advCodes -join ',') notes=$($notes -join ',')"
    }
  }
}

Assert-Case "cmp004-vite-frontend-typescript-not-nodejs" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "vite-frontend")
  if (-not (Has-Stack $r "typescript")) { throw "Vite/TS frontend must autoApply typescript (T05 PKG-TS)" }
  if (Has-Stack $r "nodejs") { throw "Vite/TS frontend must not autoApply nodejs (CMP-004 TS≠Node)" }
  if (Has-Stack $r "svelte") { throw "plain Vite/TS fixture must not autoApply svelte" }
  $basenames = @($r.packs.typescript.ruleBasenames)
  if ($basenames -notcontains "stack-typescript.mdc") { throw "missing stack-typescript.mdc on typescript pack" }
}

Assert-Case "pkg-sv-svelte-vite-frontend" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "svelte-vite-frontend")
  if (-not (Has-Stack $r "svelte")) { throw "Svelte+Vite frontend must autoApply svelte (T06 PKG-SV)" }
  if (-not (Has-Stack $r "typescript")) { throw "Svelte+Vite TS frontend must autoApply typescript" }
  if (Has-Stack $r "nodejs") { throw "Svelte+Vite frontend must not autoApply nodejs (CMP-004)" }
  $basenames = @($r.packs.svelte.ruleBasenames)
  if ($basenames -notcontains "stack-svelte.mdc") { throw "missing stack-svelte.mdc on svelte pack" }
}

Assert-Case "pkg-ds-never-auto-from-detect" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "svelte-vite-frontend")
  if (Has-Stack $r "design-web-desktop") {
    throw "design-web-desktop must never autoApply from detect alone (PKG-DS / STK-002)"
  }
  if (@($r.pendingCaptainApproval) -contains "design-web-desktop") {
    throw "design-web-desktop must not appear pending without ExplicitEnable/ApprovedPacks"
  }
  if (@($r.candidates) -contains "design-web-desktop") {
    throw "design-web-desktop must not be a candidate from empty detect"
  }
}

Assert-Case "pkg-ds-explicit-enable" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "svelte-vite-frontend") -ExplicitEnable @("design-web-desktop")
  if (-not (Has-Stack $r "design-web-desktop")) {
    throw "ExplicitEnable design-web-desktop should autoApply (PKG-DS activation)"
  }
  if (-not (Has-Stack $r "svelte")) { throw "svelte still required on svelte-vite fixture" }
  if (Has-Stack $r "nodejs") { throw "nodejs must stay suppressed (CMP-004)" }
  $notes = @($r.detectNotes)
  if ($notes -notcontains "explicit-enable:design-web-desktop") {
    throw "expected detectNotes explicit-enable:design-web-desktop; notes=$($notes -join ',')"
  }
  $basenames = @($r.packs.'design-web-desktop'.ruleBasenames)
  if ($basenames -notcontains "stack-design-web-desktop.mdc") {
    throw "missing stack-design-web-desktop.mdc on design-web-desktop pack"
  }
}

Assert-Case "pkg-rs-cargo-pending" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "rust-crate")
  if (@($r.candidates) -notcontains "rust") { throw "rust-crate must detect rust candidate (PKG-RS)" }
  if (@($r.pendingCaptainApproval) -notcontains "rust") {
    throw "rust must be pendingCaptainApproval without ApprovedPacks (CMP-002 heavy pack)"
  }
  if (Has-Stack $r "rust") { throw "rust must not autoApply without captain approval" }
  $notes = @($r.detectNotes)
  if ($notes -notcontains "rust-cargo-markers") {
    throw "expected detectNotes rust-cargo-markers; notes=$($notes -join ',')"
  }
}

Assert-Case "pkg-rs-cargo-approved" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "rust-crate") -ApprovedPacks @("rust")
  if (-not (Has-Stack $r "rust")) { throw "ApprovedPacks rust should autoApply (PKG-RS)" }
  if (@($r.pendingCaptainApproval) -contains "rust") {
    throw "approved rust must not remain pendingCaptainApproval"
  }
  $basenames = @($r.packs.rust.ruleBasenames)
  if ($basenames -notcontains "stack-rust.mdc") { throw "missing stack-rust.mdc on rust pack" }
}

Assert-Case "pkg-rs-tauri-layout-pending" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "rust-tauri-layout")
  if (@($r.candidates) -notcontains "rust") {
    throw "src-tauri/Cargo.toml must detect rust candidate"
  }
  if (Has-Stack $r "rust") { throw "tauri-layout rust must stay pending without approval" }
}

Assert-Case "pkg-rs-ignore-target-vendor" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "rust-noise-only")
  if (@($r.candidates) -contains "rust") {
    throw "target/vendor Cargo.toml must not detect rust (PKG-RS exclude paths)"
  }
  if (Has-Stack $r "rust") { throw "noise-only must not autoApply rust" }
}

Assert-Case "pkg-ta-conf-pending" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "tauri-app")
  if (@($r.candidates) -notcontains "tauri") { throw "tauri-app must detect tauri candidate (PKG-TA)" }
  if (@($r.candidates) -notcontains "rust") { throw "tauri-app must also detect rust (requiresAll)" }
  if (@($r.pendingCaptainApproval) -notcontains "tauri") {
    throw "tauri must be pendingCaptainApproval without ApprovedPacks (CMP-002 heavy pack)"
  }
  if (Has-Stack $r "tauri") { throw "tauri must not autoApply without captain approval" }
  $notes = @($r.detectNotes)
  if ($notes -notcontains "tauri-conf-markers") {
    throw "expected detectNotes tauri-conf-markers; notes=$($notes -join ',')"
  }
}

Assert-Case "pkg-ta-conf-approved" {
  # ApprovedPacks + ExplicitEnable both feed the captain enable set (multi -ApprovedPacks breaks under -File).
  $r = Invoke-Compose -Workspace (Join-Path $ws "tauri-app") -ApprovedPacks @("tauri") -ExplicitEnable @("rust")
  if (-not (Has-Stack $r "tauri")) { throw "ApprovedPacks tauri (+ ExplicitEnable rust) should autoApply tauri (PKG-TA)" }
  if (-not (Has-Stack $r "rust")) { throw "ExplicitEnable rust should autoApply with tauri" }
  if (@($r.pendingCaptainApproval) -contains "tauri") {
    throw "approved tauri must not remain pendingCaptainApproval"
  }
  $basenames = @($r.packs.tauri.ruleBasenames)
  if ($basenames -notcontains "stack-tauri.mdc") { throw "missing stack-tauri.mdc on tauri pack" }
}

Assert-Case "pkg-ta-blocked-without-rust" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "tauri-conf-only")
  if (@($r.candidates) -notcontains "tauri") {
    throw "tauri.conf.json alone must still detect tauri candidate"
  }
  if (@($r.candidates) -contains "rust") {
    throw "tauri-conf-only must not detect rust without Cargo.toml"
  }
  if (Has-Stack $r "tauri") { throw "tauri without rust must not autoApply" }
  if (@($r.pendingCaptainApproval) -contains "tauri") {
    throw "tauri missing requiresAll rust must not sit in pendingCaptainApproval (blocked)"
  }
  $blockedIds = @($r.blocked | ForEach-Object { [string]$_.id })
  if ($blockedIds -notcontains "tauri") {
    throw "expected tauri in blocked for requiresAll rust; blocked=$($blockedIds -join ',')"
  }
}

Assert-Case "pkg-ta-rust-crate-no-tauri" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "rust-crate")
  if (@($r.candidates) -contains "tauri") {
    throw "plain Cargo.toml rust-crate must not detect tauri"
  }
}

Assert-Case "pkg-tk-dep-pending" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "rust-tokio-crate")
  if (@($r.candidates) -notcontains "tokio") { throw "rust-tokio-crate must detect tokio candidate (PKG-TK)" }
  if (@($r.candidates) -notcontains "rust") { throw "rust-tokio-crate must also detect rust (requiresAll)" }
  if (@($r.pendingCaptainApproval) -notcontains "tokio") {
    throw "tokio must be pendingCaptainApproval without ApprovedPacks (CMP-002 heavy pack)"
  }
  if (Has-Stack $r "tokio") { throw "tokio must not autoApply without captain approval" }
  $notes = @($r.detectNotes)
  if ($notes -notcontains "tokio-cargo-dep") {
    throw "expected detectNotes tokio-cargo-dep; notes=$($notes -join ',')"
  }
}

Assert-Case "pkg-tk-dep-approved" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "rust-tokio-crate") -ApprovedPacks @("tokio") -ExplicitEnable @("rust")
  if (-not (Has-Stack $r "tokio")) { throw "ApprovedPacks tokio (+ ExplicitEnable rust) should autoApply tokio (PKG-TK)" }
  if (-not (Has-Stack $r "rust")) { throw "ExplicitEnable rust should autoApply with tokio" }
  if (@($r.pendingCaptainApproval) -contains "tokio") {
    throw "approved tokio must not remain pendingCaptainApproval"
  }
  $basenames = @($r.packs.tokio.ruleBasenames)
  if ($basenames -notcontains "stack-tokio.mdc") { throw "missing stack-tokio.mdc on tokio pack" }
}

Assert-Case "pkg-tk-rust-without-tokio" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "rust-crate")
  if (@($r.candidates) -contains "tokio") {
    throw "plain Cargo.toml rust-crate without tokio dep must not detect tokio"
  }
}

Assert-Case "pkg-tk-no-silent-compose" {
  # Soft composesWith from rust/tauri must never silent-enable tokio (DESIGN).
  $r = Invoke-Compose -Workspace (Join-Path $ws "tauri-app") -ApprovedPacks @("tauri") -ExplicitEnable @("rust")
  if (-not (Has-Stack $r "tauri")) { throw "expected tauri autoApply for silent-compose control" }
  if (-not (Has-Stack $r "rust")) { throw "expected rust autoApply for silent-compose control" }
  if (Has-Stack $r "tokio") { throw "soft composesWith must not silent-enable tokio" }
  if (@($r.candidates) -contains "tokio") {
    throw "tauri-app Cargo.toml without tokio dep must not detect tokio candidate"
  }
}

Assert-Case "pkg-sql-dep-pending" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "rust-rusqlite-crate")
  if (@($r.candidates) -notcontains "sqlite") { throw "rust-rusqlite-crate must detect sqlite candidate (PKG-SQL)" }
  if (@($r.candidates) -notcontains "rust") { throw "rust-rusqlite-crate must also detect rust" }
  if (@($r.pendingCaptainApproval) -notcontains "sqlite") {
    throw "sqlite must be pendingCaptainApproval without ApprovedPacks (CMP-002 heavy pack)"
  }
  if (Has-Stack $r "sqlite") { throw "sqlite must not autoApply without captain approval" }
  $notes = @($r.detectNotes)
  if ($notes -notcontains "sqlite-rusqlite-dep") {
    throw "expected detectNotes sqlite-rusqlite-dep; notes=$($notes -join ',')"
  }
}

Assert-Case "pkg-sql-dep-approved" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "rust-rusqlite-crate") -ApprovedPacks @("sqlite") -ExplicitEnable @("rust")
  if (-not (Has-Stack $r "sqlite")) { throw "ApprovedPacks sqlite (+ ExplicitEnable rust) should autoApply sqlite (PKG-SQL)" }
  if (-not (Has-Stack $r "rust")) { throw "ExplicitEnable rust should autoApply with sqlite" }
  if (@($r.pendingCaptainApproval) -contains "sqlite") {
    throw "approved sqlite must not remain pendingCaptainApproval"
  }
  $basenames = @($r.packs.sqlite.ruleBasenames)
  if ($basenames -notcontains "stack-sqlite.mdc") { throw "missing stack-sqlite.mdc on sqlite pack" }
}

Assert-Case "pkg-sql-migration-pending" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "sqlite-migrations-only")
  if (@($r.candidates) -notcontains "sqlite") {
    throw "sqlite-migrations-only must detect sqlite candidate via migrations/*.sql (PKG-SQL)"
  }
  if (@($r.pendingCaptainApproval) -notcontains "sqlite") {
    throw "sqlite must be pendingCaptainApproval without ApprovedPacks (migrations path)"
  }
  if (Has-Stack $r "sqlite") { throw "sqlite must not autoApply without captain approval (migrations path)" }
  $notes = @($r.detectNotes)
  if ($notes -notcontains "sqlite-migrations") {
    throw "expected detectNotes sqlite-migrations; notes=$($notes -join ',')"
  }
}

Assert-Case "pkg-sql-rust-without-sqlite" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "rust-crate")
  if (@($r.candidates) -contains "sqlite") {
    throw "plain Cargo.toml rust-crate without rusqlite/migrations must not detect sqlite"
  }
}

Assert-Case "pkg-sql-no-silent-compose" {
  # Soft composesWith from rust/tauri must never silent-enable sqlite (DESIGN).
  $r = Invoke-Compose -Workspace (Join-Path $ws "tauri-app") -ApprovedPacks @("tauri") -ExplicitEnable @("rust")
  if (-not (Has-Stack $r "tauri")) { throw "expected tauri autoApply for silent-compose control" }
  if (-not (Has-Stack $r "rust")) { throw "expected rust autoApply for silent-compose control" }
  if (Has-Stack $r "sqlite") { throw "soft composesWith must not silent-enable sqlite" }
  if (@($r.candidates) -contains "sqlite") {
    throw "tauri-app without rusqlite/migrations must not detect sqlite candidate"
  }
}

Assert-Case "pkg-fts-migration-pending" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "sqlite-fts5-migrations")
  if (@($r.candidates) -notcontains "sqlite-fts5") {
    throw "sqlite-fts5-migrations must detect sqlite-fts5 candidate (PKG-FTS)"
  }
  if (@($r.candidates) -notcontains "sqlite") {
    throw "sqlite-fts5-migrations must also detect sqlite (migrations + requiresAll)"
  }
  if (@($r.pendingCaptainApproval) -notcontains "sqlite-fts5") {
    throw "sqlite-fts5 must be pendingCaptainApproval without ApprovedPacks (CMP-002 heavy pack)"
  }
  if (@($r.pendingCaptainApproval) -notcontains "sqlite") {
    throw "sqlite must be pendingCaptainApproval alongside sqlite-fts5"
  }
  if (Has-Stack $r "sqlite-fts5") { throw "sqlite-fts5 must not autoApply without captain approval" }
  $notes = @($r.detectNotes)
  if ($notes -notcontains "sqlite-fts5-migrations") {
    throw "expected detectNotes sqlite-fts5-migrations; notes=$($notes -join ',')"
  }
}

Assert-Case "pkg-fts-approved" {
  # ApprovedPacks + ExplicitEnable both feed the captain enable set (multi -ApprovedPacks breaks under -File).
  $r = Invoke-Compose -Workspace (Join-Path $ws "sqlite-fts5-migrations") -ApprovedPacks @("sqlite-fts5") -ExplicitEnable @("sqlite")
  if (-not (Has-Stack $r "sqlite-fts5")) { throw "ApprovedPacks sqlite-fts5 (+ ExplicitEnable sqlite) should autoApply sqlite-fts5 (PKG-FTS)" }
  if (-not (Has-Stack $r "sqlite")) { throw "ExplicitEnable sqlite should autoApply with sqlite-fts5" }
  if (@($r.pendingCaptainApproval) -contains "sqlite-fts5") {
    throw "approved sqlite-fts5 must not remain pendingCaptainApproval"
  }
  $basenames = @($r.packs.'sqlite-fts5'.ruleBasenames)
  if ($basenames -notcontains "stack-sqlite-fts5.mdc") { throw "missing stack-sqlite-fts5.mdc on sqlite-fts5 pack" }
}

Assert-Case "pkg-fts-sqlite-without-fts" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "sqlite-migrations-only")
  if (@($r.candidates) -notcontains "sqlite") {
    throw "sqlite-migrations-only must still detect sqlite"
  }
  if (@($r.candidates) -contains "sqlite-fts5") {
    throw "plain migrations without USING fts5 must not detect sqlite-fts5"
  }
}

Assert-Case "pkg-fts-no-silent-compose" {
  # Soft composesWith from tauri/sqlite must never silent-enable sqlite-fts5 (DESIGN).
  $r = Invoke-Compose -Workspace (Join-Path $ws "tauri-app") -ApprovedPacks @("tauri") -ExplicitEnable @("rust")
  if (-not (Has-Stack $r "tauri")) { throw "expected tauri autoApply for silent-compose control" }
  if (Has-Stack $r "sqlite-fts5") { throw "soft composesWith must not silent-enable sqlite-fts5" }
  if (@($r.candidates) -contains "sqlite-fts5") {
    throw "tauri-app without FTS migrations must not detect sqlite-fts5 candidate"
  }
}

Assert-Case "pkg-fts-requires-sqlite" {
  # Migration-based FTS detect always co-detects sqlite; requiresAll must be satisfied (not blocked).
  $r = Invoke-Compose -Workspace (Join-Path $ws "sqlite-fts5-migrations")
  if (@($r.candidates) -notcontains "sqlite-fts5") { throw "expected sqlite-fts5 candidate" }
  if (@($r.candidates) -notcontains "sqlite") {
    throw "FTS migrations must co-detect sqlite so requiresAll is satisfiable"
  }
  $blockedIds = @($r.blocked | ForEach-Object { [string]$_.id })
  if ($blockedIds -contains "sqlite-fts5") {
    throw "sqlite-fts5 must not be blocked when sqlite candidate is present; blocked=$($blockedIds -join ',')"
  }
  $manPath = Join-Path $KitRoot "stacks\packs\sqlite-fts5\manifest.json"
  $man = Get-Content -LiteralPath $manPath -Raw -Encoding UTF8 | ConvertFrom-Json
  $req = @($man.compat.requiresAll)
  if ($req -notcontains "sqlite") {
    throw "sqlite-fts5 manifest must declare requiresAll sqlite"
  }
}

Assert-Case "pkg-sw-spm-pending" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "swift-spm")
  if (@($r.candidates) -notcontains "swift") { throw "swift-spm must detect swift candidate (PKG-SW)" }
  if (@($r.pendingCaptainApproval) -notcontains "swift") {
    throw "swift must be pendingCaptainApproval without ApprovedPacks (CMP-002 heavy pack)"
  }
  if (Has-Stack $r "swift") { throw "swift must not autoApply without captain approval" }
  $notes = @($r.detectNotes)
  if ($notes -notcontains "swift-package-swift") {
    throw "expected detectNotes swift-package-swift; notes=$($notes -join ',')"
  }
}

Assert-Case "pkg-sw-spm-approved" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "swift-spm") -ApprovedPacks @("swift")
  if (-not (Has-Stack $r "swift")) { throw "ApprovedPacks swift should autoApply (PKG-SW)" }
  if (@($r.pendingCaptainApproval) -contains "swift") {
    throw "approved swift must not remain pendingCaptainApproval"
  }
  $basenames = @($r.packs.swift.ruleBasenames)
  if ($basenames -notcontains "stack-swift.mdc") { throw "missing stack-swift.mdc on swift pack" }
}

Assert-Case "pkg-sw-xcode-pending" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "swift-xcode-native")
  if (@($r.candidates) -notcontains "swift") {
    throw "root App.xcodeproj must detect swift candidate (PKG-SW)"
  }
  if (@($r.pendingCaptainApproval) -notcontains "swift") {
    throw "xcode-native swift must be pendingCaptainApproval without ApprovedPacks"
  }
  if (Has-Stack $r "swift") { throw "xcode-native swift must not autoApply without approval" }
  $notes = @($r.detectNotes)
  if ($notes -notcontains "swift-xcodeproj") {
    throw "expected detectNotes swift-xcodeproj; notes=$($notes -join ',')"
  }
}

Assert-Case "pkg-sw-flutter-ios-negative" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "flutter-ios-swift")
  if (-not (Has-Stack $r "flutter")) { throw "flutter-ios-swift must still detect flutter" }
  if (@($r.candidates) -contains "swift") {
    throw "Flutter ios Runner Swift/xcodeproj must not detect swift candidate (PKG-SW hygiene)"
  }
  if (Has-Stack $r "swift") { throw "flutter-ios-swift must not autoApply swift" }
}

Assert-Case "pkg-sw-tauri-without-swift" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "tauri-app")
  if (@($r.candidates) -contains "swift") {
    throw "tauri-app without Swift markers must not detect swift"
  }
  if (Has-Stack $r "swift") { throw "tauri-app must not autoApply swift" }
}

Assert-Case "pkg-sw-no-silent-compose" {
  # Soft composesWith from rust/tauri must never silent-enable swift.
  $r = Invoke-Compose -Workspace (Join-Path $ws "tauri-app") -ApprovedPacks @("tauri") -ExplicitEnable @("rust")
  if (-not (Has-Stack $r "tauri")) { throw "expected tauri autoApply for silent-compose control" }
  if (-not (Has-Stack $r "rust")) { throw "expected rust autoApply for silent-compose control" }
  if (Has-Stack $r "swift") { throw "soft composesWith must not silent-enable swift" }
  if (@($r.candidates) -contains "swift") {
    throw "tauri-app without Swift markers must not detect swift candidate"
  }
}

Assert-Case "pkg-mac-spm-pending" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "macos-spm")
  if (@($r.candidates) -notcontains "swift") { throw "macos-spm must detect swift candidate (PKG-MAC requiresAll)" }
  if (@($r.candidates) -notcontains "macos-native") { throw "macos-spm must detect macos-native candidate (PKG-MAC)" }
  if (@($r.pendingCaptainApproval) -notcontains "swift") {
    throw "swift must be pendingCaptainApproval without ApprovedPacks"
  }
  if (@($r.pendingCaptainApproval) -notcontains "macos-native") {
    throw "macos-native must be pendingCaptainApproval without ApprovedPacks (CMP-002)"
  }
  if (Has-Stack $r "swift") { throw "swift must not autoApply without captain approval" }
  if (Has-Stack $r "macos-native") { throw "macos-native must not autoApply without captain approval" }
  $notes = @($r.detectNotes)
  if ($notes -notcontains "macos-spm-platform") {
    throw "expected detectNotes macos-spm-platform; notes=$($notes -join ',')"
  }
  $blockedIds = @($r.blocked | ForEach-Object { [string]$_.id })
  if ($blockedIds -contains "macos-native") {
    throw "macos-native must not be blocked when swift candidate is present; blocked=$($blockedIds -join ',')"
  }
}

Assert-Case "pkg-mac-spm-approved" {
  # Pass second pack via ExplicitEnable — Start-Process cannot repeat -ApprovedPacks (same as pkg-fts-approved).
  $r = Invoke-Compose -Workspace (Join-Path $ws "macos-spm") -ApprovedPacks @("macos-native") -ExplicitEnable @("swift")
  if (-not (Has-Stack $r "swift")) { throw "ExplicitEnable swift should autoApply" }
  if (-not (Has-Stack $r "macos-native")) { throw "ApprovedPacks macos-native should autoApply (PKG-MAC)" }
  if (@($r.pendingCaptainApproval) -contains "macos-native") {
    throw "approved macos-native must not remain pendingCaptainApproval"
  }
  $basenames = @($r.packs.'macos-native'.ruleBasenames)
  if ($basenames -notcontains "stack-macos-native.mdc") { throw "missing stack-macos-native.mdc on macos-native pack" }
}

Assert-Case "pkg-mac-flutter-macos-negative" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "flutter-macos-native")
  if (-not (Has-Stack $r "flutter")) { throw "flutter-macos-native must still detect flutter" }
  if (@($r.candidates) -contains "macos-native") {
    throw "Flutter macos entitlements/plist must not detect macos-native candidate (PKG-MAC hygiene)"
  }
  if (@($r.candidates) -contains "swift") {
    throw "Flutter macos Runner noise must not detect swift candidate (PKG-SW hygiene)"
  }
  if (Has-Stack $r "macos-native") { throw "flutter-macos-native must not autoApply macos-native" }
}

Assert-Case "pkg-mac-swift-without-macos" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "swift-spm")
  if (@($r.candidates) -notcontains "swift") { throw "swift-spm must still detect swift" }
  if (@($r.candidates) -contains "macos-native") {
    throw "swift-spm without macOS markers must not detect macos-native"
  }
  if (Has-Stack $r "macos-native") { throw "swift-spm must not autoApply macos-native" }
}

Assert-Case "pkg-mac-no-silent-compose" {
  # Approving swift alone must never silent-enable macos-native (soft composesWith).
  $r = Invoke-Compose -Workspace (Join-Path $ws "macos-spm") -ApprovedPacks @("swift")
  if (-not (Has-Stack $r "swift")) { throw "expected swift autoApply for silent-compose control" }
  if (Has-Stack $r "macos-native") { throw "soft composesWith must not silent-enable macos-native" }
  if (@($r.pendingCaptainApproval) -notcontains "macos-native") {
    throw "macos-native must remain pendingCaptainApproval when only swift approved"
  }
}

Assert-Case "pkg-mac-platform-verify-honesty" {
  # D-03 / PKG-MAC: pack must document blocked verify on non-macOS hosts (instruction hook).
  $verifyPath = Join-Path $KitRoot "stacks\packs\macos-native\references\platformVerify.md"
  if (-not (Test-Path -LiteralPath $verifyPath -PathType Leaf)) {
    throw "platformVerify.md missing at $verifyPath"
  }
  $raw = Get-Content -LiteralPath $verifyPath -Raw -Encoding UTF8
  if ($raw -notmatch 'platformVerification') {
    throw "platformVerify.md must mention platformVerification"
  }
  if ($raw -notmatch 'blocked') {
    throw "platformVerify.md must document blocked status for non-macOS hosts (D-03)"
  }
  if ($raw -notmatch 'no macOS runner' -and $raw -notmatch 'non-macOS' -and $raw -notmatch 'Windows') {
    throw "platformVerify.md must explain non-macOS / no-runner honesty"
  }
  $approvalsPath = Join-Path $KitRoot "stacks\packs\macos-native\references\nativeApiApprovals.md"
  if (-not (Test-Path -LiteralPath $approvalsPath -PathType Leaf)) {
    throw "nativeApiApprovals.md missing"
  }
  $apRaw = Get-Content -LiteralPath $approvalsPath -Raw -Encoding UTF8
  if ($apRaw -notmatch 'BLOCK') {
    throw "nativeApiApprovals.md must require BLOCK for sensitive APIs"
  }
  if ($apRaw -notmatch 'nativeApiApprovals') {
    throw "nativeApiApprovals.md must name nativeApiApprovals fingerprint field"
  }
}

Assert-Case "pkg-ffi-headers-pending" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "swift-rust-ffi")
  if (@($r.candidates) -notcontains "swift") { throw "swift-rust-ffi must detect swift candidate (PKG-FFI requiresAll)" }
  if (@($r.candidates) -notcontains "rust") { throw "swift-rust-ffi must detect rust candidate (PKG-FFI requiresAll)" }
  if (@($r.candidates) -notcontains "swift-rust-interop") {
    throw "swift-rust-ffi must detect swift-rust-interop candidate (PKG-FFI)"
  }
  if (@($r.pendingCaptainApproval) -notcontains "swift") {
    throw "swift must be pendingCaptainApproval without ApprovedPacks"
  }
  if (@($r.pendingCaptainApproval) -notcontains "rust") {
    throw "rust must be pendingCaptainApproval without ApprovedPacks"
  }
  if (@($r.pendingCaptainApproval) -notcontains "swift-rust-interop") {
    throw "swift-rust-interop must be pendingCaptainApproval without ApprovedPacks (CMP-002)"
  }
  if (Has-Stack $r "swift") { throw "swift must not autoApply without captain approval" }
  if (Has-Stack $r "rust") { throw "rust must not autoApply without captain approval" }
  if (Has-Stack $r "swift-rust-interop") { throw "swift-rust-interop must not autoApply without captain approval" }
  $notes = @($r.detectNotes)
  if ($notes -notcontains "interop-ffi-header") {
    throw "expected detectNotes interop-ffi-header; notes=$($notes -join ',')"
  }
  $blockedIds = @($r.blocked | ForEach-Object { [string]$_.id })
  if ($blockedIds -contains "swift-rust-interop") {
    throw "swift-rust-interop must not be blocked when swift+rust candidates present; blocked=$($blockedIds -join ',')"
  }
}

Assert-Case "pkg-ffi-headers-approved" {
  # ApprovedPacks + ExplicitEnable feed the captain enable set (multi -ApprovedPacks breaks under -File).
  $r = Invoke-Compose -Workspace (Join-Path $ws "swift-rust-ffi") -ApprovedPacks @("swift-rust-interop") -ExplicitEnable @("swift", "rust")
  if (-not (Has-Stack $r "swift")) { throw "ExplicitEnable swift should autoApply" }
  if (-not (Has-Stack $r "rust")) { throw "ExplicitEnable rust should autoApply" }
  if (-not (Has-Stack $r "swift-rust-interop")) {
    throw "ApprovedPacks swift-rust-interop should autoApply (PKG-FFI)"
  }
  if (@($r.pendingCaptainApproval) -contains "swift-rust-interop") {
    throw "approved swift-rust-interop must not remain pendingCaptainApproval"
  }
  $basenames = @($r.packs.'swift-rust-interop'.ruleBasenames)
  if ($basenames -notcontains "stack-swift-rust-interop.mdc") {
    throw "missing stack-swift-rust-interop.mdc on swift-rust-interop pack"
  }
}

Assert-Case "pkg-ffi-swift-rust-without-headers" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "swift-rust-no-ffi")
  if (@($r.candidates) -notcontains "swift") { throw "swift-rust-no-ffi must still detect swift" }
  if (@($r.candidates) -notcontains "rust") { throw "swift-rust-no-ffi must still detect rust" }
  if (@($r.candidates) -contains "swift-rust-interop") {
    throw "swift+rust without FFI headers must not detect swift-rust-interop"
  }
  if (Has-Stack $r "swift-rust-interop") { throw "swift-rust-no-ffi must not autoApply swift-rust-interop" }
}

Assert-Case "pkg-ffi-no-silent-compose" {
  # Approving swift+rust alone must never silent-enable swift-rust-interop (soft composesWith).
  $r = Invoke-Compose -Workspace (Join-Path $ws "swift-rust-ffi") -ApprovedPacks @("swift") -ExplicitEnable @("rust")
  if (-not (Has-Stack $r "swift")) { throw "expected swift autoApply for silent-compose control" }
  if (-not (Has-Stack $r "rust")) { throw "expected rust autoApply for silent-compose control" }
  if (Has-Stack $r "swift-rust-interop") { throw "soft composesWith must not silent-enable swift-rust-interop" }
  if (@($r.pendingCaptainApproval) -notcontains "swift-rust-interop") {
    throw "swift-rust-interop must remain pendingCaptainApproval when only swift+rust approved"
  }
}

Assert-Case "pkg-ffi-contract-hook" {
  # PKG-FFI: pack must document BLOCK for missing contract/boundary evidence + REVIEW honesty.
  $contractPath = Join-Path $KitRoot "stacks\packs\swift-rust-interop\references\interopContract.md"
  if (-not (Test-Path -LiteralPath $contractPath -PathType Leaf)) {
    throw "interopContract.md missing at $contractPath"
  }
  $raw = Get-Content -LiteralPath $contractPath -Raw -Encoding UTF8
  if ($raw -notmatch 'BLOCK') {
    throw "interopContract.md must require BLOCK for missing contract/boundary evidence"
  }
  if ($raw -notmatch 'interopContracts') {
    throw "interopContract.md must name interopContracts fingerprint field"
  }
  if ($raw -notmatch 'REVIEW') {
    throw "interopContract.md must document semantic memory-safety as REVIEW"
  }
  $boundaryPath = Join-Path $KitRoot "stacks\packs\swift-rust-interop\references\boundaryTests.md"
  if (-not (Test-Path -LiteralPath $boundaryPath -PathType Leaf)) {
    throw "boundaryTests.md missing"
  }
  $bRaw = Get-Content -LiteralPath $boundaryPath -Raw -Encoding UTF8
  if ($bRaw -notmatch '(?i)happy') {
    throw "boundaryTests.md must cover happy path"
  }
  if ($bRaw -notmatch '(?i)invalid') {
    throw "boundaryTests.md must cover invalid/malformed path"
  }
  if ($bRaw -notmatch '(?i)error' -and $bRaw -notmatch '(?i)deny') {
    throw "boundaryTests.md must cover error or deny path"
  }
}

Assert-Case "cmp004-root-package-only-no-nodejs" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "root-package-only")
  if (Has-Stack $r "nodejs") { throw "root package.json alone must not enable nodejs (CMP-004)" }
}

Assert-Case "cmp004-include-node-forces" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "vite-frontend") -IncludeNode
  if (-not (Has-Stack $r "nodejs")) { throw "-IncludeNode should force nodejs" }
}

Assert-Case "cmp004-functions-backend-nodejs" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "flutter-functions")
  if (-not (Has-Stack $r "flutter")) { throw "expected flutter" }
  if (-not (Has-Stack $r "nodejs")) { throw "functions/package.json should enable nodejs" }
}

Assert-Case "cmp004-express-root-nodejs" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "express-root")
  if (-not (Has-Stack $r "nodejs")) { throw "express dependency should enable nodejs" }
}

Assert-Case "flutter-only" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "flutter-only")
  if (-not (Has-Stack $r "flutter")) { throw "expected flutter" }
  if (Has-Stack $r "nodejs") { throw "unexpected nodejs" }
  if (Has-Stack $r "example") { throw "design example must not auto-apply" }
}

Assert-Case "approval-gate-pending" {
  $reg = Join-Path $FixturesRoot "approval-registry\registry.json"
  $sroot = Join-Path $FixturesRoot "approval-registry"
  $r = Invoke-Compose -Workspace (Join-Path $ws "approval-marker") -RegistryPath $reg -StacksRoot $sroot
  if (@($r.pendingCaptainApproval) -notcontains "approvalprobe") {
    throw "approvalprobe should be pendingCaptainApproval"
  }
  if (@($r.autoApplicable) -contains "approvalprobe") {
    throw "approvalprobe must not auto-apply without approval"
  }
}

Assert-Case "approval-gate-approved" {
  $reg = Join-Path $FixturesRoot "approval-registry\registry.json"
  $sroot = Join-Path $FixturesRoot "approval-registry"
  $r = Invoke-Compose -Workspace (Join-Path $ws "approval-marker") -RegistryPath $reg -StacksRoot $sroot -ApprovedPacks @("approvalprobe")
  if (@($r.autoApplicable) -notcontains "approvalprobe") {
    throw "ApprovedPacks should move approvalprobe to autoApplicable"
  }
}

Assert-Case "facade-rule-basenames-flutter-nodejs" {
  $r = Invoke-Compose -Workspace (Join-Path $ws "flutter-functions")
  $flutterRules = @($r.packs.flutter.ruleBasenames)
  foreach ($need in @("stack-flutter.mdc", "stack-flutter-reusability.mdc")) {
    if ($flutterRules -notcontains $need) { throw "missing flutter rule basename $need" }
  }
  $nodeRules = @($r.packs.nodejs.ruleBasenames)
  if ($nodeRules -notcontains "stack-nodejs.mdc") { throw "missing stack-nodejs.mdc" }
  # Facade basenames must match pack basenames for v2 stacks
  foreach ($id in @("flutter", "nodejs")) {
    $facade = @($r.facade.$id.ruleBasenames)
    $pack = @($r.packs.$id.ruleBasenames)
    foreach ($b in $facade) {
      if ($pack -notcontains $b) { throw "facade basename $b missing from pack $id" }
    }
    foreach ($b in $pack) {
      if ($facade -notcontains $b) { throw "pack basename $b missing from facade $id" }
    }
  }
}

Write-Host ""
Write-Host "Passed: $passed  Failed: $($failures.Count)"
if ($failures.Count -gt 0) { exit 1 }
exit 0
