#Requires -Version 5.1
<#
.SYNOPSIS
  m4tr!x stack composition engine (T04) — single detect/compose authority (STK-003).

.DESCRIPTION
  Loads stacks/registry.json + pack manifests, detects candidates in a workspace,
  applies compat, splits autoApplicable vs pendingCaptainApproval (CMP-002),
  and emits JSON for apply-to-workspace + ACTIVE_TASK.stacks.

  CMP-004 (locked): typescript markers are independent of nodejs. nodejs requires
  package.json AND (server/backend path package.json OR Express/Fastify/Nest-class
  deps OR -IncludeNode / ExplicitEnable). Pure Vite/Svelte/Tauri frontend
  package.json → not nodejs.

.PARAMETER Workspace
  Target project root to scan.

.PARAMETER KitRoot
  Kit root (parent of bootstrap/). Default: parent of this script.

.PARAMETER IncludeNode
  Force nodejs into autoApplicable (captain / apply switch).

.PARAMETER ApprovedPacks
  Pack ids with recorded captain approval (may enable requiresCaptainApprovalToEnable).

.PARAMETER ExplicitEnable
  Pack ids explicitly enabled for this apply (same effect as ApprovedPacks for gate).

.PARAMETER InstallAllFacadeStacks
  Kit-repo dogfood: force all MANIFEST facade stack ids (flutter/firebase/nodejs/python).

.PARAMETER RegistryPath
  Override registry.json (fixtures). Default: <KitRoot>/stacks/registry.json

.PARAMETER StacksRoot
  Override stacks/ root for pack path resolution. Default: directory containing RegistryPath, else <KitRoot>/stacks

.PARAMETER OutputPath
  Optional path to write JSON result.

.PARAMETER Quiet
  Suppress stdout JSON (still writes OutputPath; exit code set).
#>
param(
  [Parameter(Mandatory = $true)][string]$Workspace,
  [string]$KitRoot = "",
  [switch]$IncludeNode,
  [string[]]$ApprovedPacks = @(),
  [string[]]$ExplicitEnable = @(),
  [switch]$InstallAllFacadeStacks,
  [string]$RegistryPath = "",
  [string]$StacksRoot = "",
  [string]$OutputPath = "",
  [switch]$Quiet
)

$ErrorActionPreference = "Stop"

$BootstrapRoot = $PSScriptRoot
if ([string]::IsNullOrWhiteSpace($KitRoot)) {
  $KitRoot = Split-Path -Parent $BootstrapRoot
}
$KitRoot = (Resolve-Path -LiteralPath $KitRoot).Path
$Workspace = (Resolve-Path -LiteralPath $Workspace).Path

$platformPs1 = Join-Path (Split-Path -Parent $BootstrapRoot) "hooks\m4trix-platform.ps1"
if (-not (Test-Path -LiteralPath $platformPs1)) {
  $platformPs1 = Join-Path $BootstrapRoot "m4trix-platform.ps1"
}
if (Test-Path -LiteralPath $platformPs1) { . $platformPs1 }

$ManifestPath = Join-Path $KitRoot "bootstrap\MANIFEST.json"
if ([string]::IsNullOrWhiteSpace($RegistryPath)) {
  $RegistryPath = Join-Path $KitRoot "stacks\registry.json"
} else {
  $RegistryPath = (Resolve-Path -LiteralPath $RegistryPath).Path
}
if ([string]::IsNullOrWhiteSpace($StacksRoot)) {
  $regParent = Split-Path -Parent $RegistryPath
  if ((Split-Path -Leaf $regParent) -ieq "stacks" -or (Test-Path -LiteralPath (Join-Path $regParent "packs"))) {
    $StacksRoot = $regParent
  } else {
    $StacksRoot = Join-Path $KitRoot "stacks"
  }
} else {
  $StacksRoot = (Resolve-Path -LiteralPath $StacksRoot).Path
}

$nodeServerDeps = @(
  "express", "fastify", "@nestjs/core", "@nestjs/common", "koa", "hapi", "@hapi/hapi"
)
$frontendOnlyHints = @("vite", "svelte", "@sveltejs/kit", "@tauri-apps/cli", "@tauri-apps/api")

function Get-Prop($Obj, [string]$Name) {
  if ($null -eq $Obj) { return $null }
  $p = $Obj.PSObject.Properties[$Name]
  if ($null -eq $p) { return $null }
  return $p.Value
}

function Get-AsStringList($Value) {
  if ($null -eq $Value) { return @() }
  if ($Value -is [System.Array]) {
    $list = @()
    foreach ($i in $Value) {
      if (-not [string]::IsNullOrWhiteSpace([string]$i)) { $list += [string]$i }
    }
    return $list
  }
  $s = [string]$Value
  if ([string]::IsNullOrWhiteSpace($s)) { return @() }
  return @($s)
}

function Test-ExcludedPath([string]$fullPath) {
  $n = $fullPath.Replace("\", "/").ToLowerInvariant()
  return (
    $n -match '/\.dart_tool/' -or
    $n -match '/build/' -or
    $n -match '/\.git/' -or
    $n -match '/_pilot/' -or
    $n -match '/node_modules/' -or
    $n -match '/target/' -or
    $n -match '/vendor/' -or
    $n -match '/\.cargo/' -or
    $n -match '/\.build/' -or
    $n -match '/\.swiftpm/' -or
    $n -match '/deriveddata/' -or
    $n -match '/ios/flutter/ephemeral/' -or
    $n -match '/android/\.gradle/' -or
    $n -match '/windows/flutter/ephemeral/' -or
    $n -match '/linux/flutter/ephemeral/' -or
    $n -match '/macos/flutter/ephemeral/'
  )
}

function Test-MarkerFile([string]$fileName) {
  return [bool](Get-ChildItem -Path $Workspace -Recurse -File -Filter $fileName -ErrorAction SilentlyContinue |
    Where-Object { -not (Test-ExcludedPath $_.FullName) } |
    Select-Object -First 1)
}

function Test-Ext([string]$ext) {
  return [bool](Get-ChildItem -Path $Workspace -Recurse -File -Filter "*.$ext" -ErrorAction SilentlyContinue |
    Where-Object { -not (Test-ExcludedPath $_.FullName) } |
    Select-Object -First 1)
}

function Test-RealPython {
  if ((Test-MarkerFile "requirements.txt") -or (Test-MarkerFile "pyproject.toml")) { return $true }
  if (-not (Test-Ext "py")) { return $false }
  $realPy = Get-ChildItem -Path $Workspace -Recurse -File -Filter "*.py" -ErrorAction SilentlyContinue |
    Where-Object {
      -not (Test-ExcludedPath $_.FullName) -and
      ($_.FullName.Replace("\", "/") -notmatch '/ios/') -and
      ($_.FullName.Replace("\", "/") -notmatch '/android/') -and
      ($_.FullName.Replace("\", "/") -notmatch '/macos/') -and
      ($_.FullName.Replace("\", "/") -notmatch '/windows/') -and
      ($_.FullName.Replace("\", "/") -notmatch '/linux/')
    } | Select-Object -First 1
  return [bool]$realPy
}

function Get-PackageJsonPaths {
  $paths = New-Object System.Collections.Generic.List[string]
  $candidates = @(
    (Join-Path $Workspace "package.json"),
    (Join-Path $Workspace "functions\package.json"),
    (Join-Path $Workspace "backend\package.json"),
    (Join-Path $Workspace "api\package.json"),
    (Join-Path $Workspace "server\package.json")
  )
  foreach ($c in $candidates) {
    if (Test-Path -LiteralPath $c -PathType Leaf) { $paths.Add($c) | Out-Null }
  }
  Get-ChildItem -Path $Workspace -Recurse -File -Filter "package.json" -ErrorAction SilentlyContinue |
    Where-Object { -not (Test-ExcludedPath $_.FullName) } |
    ForEach-Object {
      if (-not ($paths -contains $_.FullName)) { $paths.Add($_.FullName) | Out-Null }
    }
  return @($paths)
}

function Test-ServerBackendPackagePath([string]$pkgPath) {
  $norm = $pkgPath.Replace("\", "/").ToLowerInvariant()
  $ws = $Workspace.Replace("\", "/").TrimEnd("/").ToLowerInvariant()
  if ($norm.StartsWith($ws + "/")) {
    $rel = $norm.Substring($ws.Length + 1)
  } else {
    $rel = $norm
  }
  return ($rel -match '^(functions|backend|api|server)/package\.json$')
}

function Get-PkgDepNames([string]$pkgPath) {
  $names = New-Object System.Collections.Generic.HashSet[string] ([StringComparer]::OrdinalIgnoreCase)
  try {
    $pkg = Get-Content -LiteralPath $pkgPath -Raw -Encoding UTF8 | ConvertFrom-Json
  } catch {
    return @()
  }
  foreach ($section in @("dependencies", "devDependencies", "peerDependencies", "optionalDependencies")) {
    $block = Get-Prop $pkg $section
    if ($null -eq $block) { continue }
    foreach ($prop in $block.PSObject.Properties) {
      [void]$names.Add([string]$prop.Name)
    }
  }
  return @($names)
}

function Test-NodejsCmp004 {
  param([switch]$ForceInclude)
  if ($ForceInclude) { return $true }

  $pkgs = @(Get-PackageJsonPaths)
  if ($pkgs.Count -eq 0) { return $false }

  foreach ($pkg in $pkgs) {
    if (Test-ServerBackendPackagePath $pkg) { return $true }
  }

  foreach ($pkg in $pkgs) {
    $deps = @(Get-PkgDepNames $pkg)
    foreach ($d in $nodeServerDeps) {
      if ($deps -contains $d) { return $true }
    }
  }
  return $false
}

function Test-TypescriptMarkers {
  if (Test-Path -LiteralPath (Join-Path $Workspace "tsconfig.json") -PathType Leaf) { return $true }
  if (Test-MarkerFile "tsconfig.json") { return $true }
  if (Test-Ext "ts") { return $true }
  if (Test-Ext "tsx") { return $true }
  return $false
}

function Test-RustMarkers {
  # Prefer Tauri layout when present (DESIGN §4).
  if (Test-Path -LiteralPath (Join-Path $Workspace "src-tauri\Cargo.toml") -PathType Leaf) { return $true }
  if (Test-Path -LiteralPath (Join-Path $Workspace "Cargo.toml") -PathType Leaf) { return $true }
  # Nearest app Cargo.toml — exclude target/vendor/.cargo via Test-ExcludedPath.
  return (Test-MarkerFile "Cargo.toml")
}

function Get-CargoTomlPaths {
  $paths = New-Object System.Collections.Generic.List[string]
  $prefer = @(
    (Join-Path $Workspace "src-tauri\Cargo.toml"),
    (Join-Path $Workspace "Cargo.toml")
  )
  foreach ($c in $prefer) {
    if (Test-Path -LiteralPath $c -PathType Leaf) { $paths.Add($c) | Out-Null }
  }
  Get-ChildItem -Path $Workspace -Recurse -File -Filter "Cargo.toml" -ErrorAction SilentlyContinue |
    Where-Object { -not (Test-ExcludedPath $_.FullName) } |
    ForEach-Object {
      if (-not ($paths -contains $_.FullName)) { $paths.Add($_.FullName) | Out-Null }
    }
  return @($paths)
}

function Test-CargoTomlHasCrateDep([string]$CargoPath, [string]$CrateName) {
  # Lightweight TOML scan: exact crate key in dependency sections (not tokio-util etc.).
  if (-not (Test-Path -LiteralPath $CargoPath -PathType Leaf)) { return $false }
  $raw = Get-Content -LiteralPath $CargoPath -Raw -Encoding UTF8
  if ([string]::IsNullOrWhiteSpace($raw)) { return $false }

  $depSections = @(
    'dependencies',
    'dev-dependencies',
    'build-dependencies',
    'workspace.dependencies'
  )
  $inDepSection = $false
  foreach ($line in ($raw -split "`r?`n")) {
    $trimmed = $line.Trim()
    if ($trimmed.StartsWith('#')) { continue }
    if ($trimmed -match '^\[(.+)\]\s*$') {
      $section = $Matches[1].Trim()
      if ($depSections -contains $section) {
        $inDepSection = $true
      } elseif ($section -eq ("dependencies." + $CrateName) -or
                $section -eq ("dev-dependencies." + $CrateName) -or
                $section -eq ("build-dependencies." + $CrateName)) {
        return $true
      } else {
        $inDepSection = $false
      }
      continue
    }
    if (-not $inDepSection) { continue }
    # Exact key: tokio = "…" or tokio = { … } — not tokio-util / tokio_stream.
    if ($trimmed -match ('^' + [regex]::Escape($CrateName) + '\s*=')) {
      return $true
    }
  }
  return $false
}

function Test-TokioMarkers {
  # DESIGN §4: candidate via tokio crate dep; enable still requires captain approval.
  foreach ($cargo in @(Get-CargoTomlPaths)) {
    if (Test-CargoTomlHasCrateDep -CargoPath $cargo -CrateName "tokio") {
      return $true
    }
  }
  return $false
}

function Test-SqliteRusqliteDep {
  # DESIGN §4 / PKG-SQL: exact rusqlite crate dep in Cargo.toml.
  foreach ($cargo in @(Get-CargoTomlPaths)) {
    if (Test-CargoTomlHasCrateDep -CargoPath $cargo -CrateName "rusqlite") {
      return $true
    }
  }
  return $false
}

function Test-SqliteMigrationMarkers {
  # DESIGN §4 / PKG-SQL: at least one *.sql under a directory named migrations.
  $sqlFiles = @(Get-ChildItem -Path $Workspace -Recurse -File -Filter "*.sql" -ErrorAction SilentlyContinue |
    Where-Object { -not (Test-ExcludedPath $_.FullName) })
  foreach ($f in $sqlFiles) {
    $n = $f.FullName.Replace("\", "/").ToLowerInvariant()
    if ($n -match '/migrations/') {
      return $true
    }
  }
  return $false
}

function Test-SqliteMarkers {
  # Returns note tag when hit: sqlite-rusqlite-dep | sqlite-migrations | $null
  if (Test-SqliteRusqliteDep) { return "sqlite-rusqlite-dep" }
  if (Test-SqliteMigrationMarkers) { return "sqlite-migrations" }
  return $null
}

function Test-SqliteFts5Markers {
  # DESIGN §4 / PKG-FTS: migrations/*.sql containing case-insensitive USING fts5.
  $sqlFiles = @(Get-ChildItem -Path $Workspace -Recurse -File -Filter "*.sql" -ErrorAction SilentlyContinue |
    Where-Object { -not (Test-ExcludedPath $_.FullName) })
  foreach ($f in $sqlFiles) {
    $n = $f.FullName.Replace("\", "/").ToLowerInvariant()
    if ($n -notmatch '/migrations/') { continue }
    $raw = Get-Content -LiteralPath $f.FullName -Raw -ErrorAction SilentlyContinue
    if ([string]::IsNullOrWhiteSpace($raw)) { continue }
    if ($raw -match '(?i)USING\s+fts5') { return $true }
  }
  return $false
}

function Test-FlutterHost {
  # Flutter host marker at workspace root (pubspec.yaml).
  return (Test-Path -LiteralPath (Join-Path $Workspace "pubspec.yaml") -PathType Leaf)
}

function Test-SwiftFlutterPlatformPath([string]$fullPath) {
  # When Flutter host is present, ignore ios/macos/android/linux/windows platform trees
  # so Runner/*.swift and *.xcodeproj do not force a swift language-pack candidate (PKG-SW hygiene).
  if (-not (Test-FlutterHost)) { return $false }
  $n = $fullPath.Replace("\", "/").ToLowerInvariant()
  $root = $Workspace.Replace("\", "/").TrimEnd('/').ToLowerInvariant()
  if ($n.StartsWith($root + "/")) {
    $rel = $n.Substring($root.Length + 1)
  } else {
    $rel = $n
  }
  return (
    $rel -match '^ios(/|$)' -or
    $rel -match '^macos(/|$)' -or
    $rel -match '^android(/|$)' -or
    $rel -match '^linux(/|$)' -or
    $rel -match '^windows(/|$)'
  )
}

function Test-SwiftMarkers {
  # DESIGN §4 / PKG-SW: Package.swift | native *.xcodeproj/*.xcworkspace | *.swift
  # with noise excludes + Flutter-host platform hygiene. Returns note tag or $null.
  $pkg = Get-ChildItem -Path $Workspace -Recurse -File -Filter "Package.swift" -ErrorAction SilentlyContinue |
    Where-Object {
      -not (Test-ExcludedPath $_.FullName) -and
      -not (Test-SwiftFlutterPlatformPath $_.FullName)
    } | Select-Object -First 1
  if ($pkg) { return "swift-package-swift" }

  $xcodeDirs = Get-ChildItem -Path $Workspace -Recurse -Directory -ErrorAction SilentlyContinue |
    Where-Object {
      ($_.Name -like "*.xcodeproj" -or $_.Name -like "*.xcworkspace") -and
      -not (Test-ExcludedPath $_.FullName) -and
      -not (Test-SwiftFlutterPlatformPath $_.FullName)
    } | Select-Object -First 1
  if ($xcodeDirs) { return "swift-xcodeproj" }

  $swiftFile = Get-ChildItem -Path $Workspace -Recurse -File -Filter "*.swift" -ErrorAction SilentlyContinue |
    Where-Object {
      -not (Test-ExcludedPath $_.FullName) -and
      -not (Test-SwiftFlutterPlatformPath $_.FullName)
    } | Select-Object -First 1
  if ($swiftFile) { return "swift-sources" }

  return $null
}

function Test-MacosNativeMarkers {
  # DESIGN §4 / PKG-MAC: SPM .macOS( | *.entitlements | NS*UsageDescription plists
  # with noise excludes + Flutter-host platform hygiene. Returns note tag or $null.
  $pkgFiles = @(Get-ChildItem -Path $Workspace -Recurse -File -Filter "Package.swift" -ErrorAction SilentlyContinue |
    Where-Object {
      -not (Test-ExcludedPath $_.FullName) -and
      -not (Test-SwiftFlutterPlatformPath $_.FullName)
    })
  foreach ($pkg in $pkgFiles) {
    $raw = Get-Content -LiteralPath $pkg.FullName -Raw -ErrorAction SilentlyContinue
    if ($null -ne $raw -and $raw -match '\.macOS\s*\(') {
      return "macos-spm-platform"
    }
  }

  $ent = Get-ChildItem -Path $Workspace -Recurse -File -Filter "*.entitlements" -ErrorAction SilentlyContinue |
    Where-Object {
      -not (Test-ExcludedPath $_.FullName) -and
      -not (Test-SwiftFlutterPlatformPath $_.FullName)
    } | Select-Object -First 1
  if ($ent) { return "macos-entitlements" }

  $plists = @(Get-ChildItem -Path $Workspace -Recurse -File -Filter "*.plist" -ErrorAction SilentlyContinue |
    Where-Object {
      -not (Test-ExcludedPath $_.FullName) -and
      -not (Test-SwiftFlutterPlatformPath $_.FullName)
    })
  foreach ($pl in $plists) {
    $raw = Get-Content -LiteralPath $pl.FullName -Raw -ErrorAction SilentlyContinue
    if ($null -ne $raw -and $raw -match 'NS[A-Za-z0-9]*UsageDescription') {
      return "macos-tcc-plist"
    }
  }

  return $null
}

function Test-SwiftRustInteropMarkers {
  # DESIGN §4 / PKG-FFI: *ffi*.h | *bridging-header*.h | module.modulemap
  # with noise excludes + Flutter-host platform hygiene. Returns note tag or $null.
  # Presence of both languages alone is NOT a marker (CMP-002 / silent-enable guard).
  $ffiHeaders = @(Get-ChildItem -Path $Workspace -Recurse -File -Filter "*ffi*.h" -ErrorAction SilentlyContinue |
    Where-Object {
      -not (Test-ExcludedPath $_.FullName) -and
      -not (Test-SwiftFlutterPlatformPath $_.FullName)
    })
  if ($ffiHeaders.Count -gt 0) { return "interop-ffi-header" }

  $bridging = @(Get-ChildItem -Path $Workspace -Recurse -File -Filter "*bridging-header*.h" -ErrorAction SilentlyContinue |
    Where-Object {
      -not (Test-ExcludedPath $_.FullName) -and
      -not (Test-SwiftFlutterPlatformPath $_.FullName)
    })
  if ($bridging.Count -gt 0) { return "interop-bridging-header" }

  $moduleMaps = @(Get-ChildItem -Path $Workspace -Recurse -File -Filter "module.modulemap" -ErrorAction SilentlyContinue |
    Where-Object {
      -not (Test-ExcludedPath $_.FullName) -and
      -not (Test-SwiftFlutterPlatformPath $_.FullName)
    })
  if ($moduleMaps.Count -gt 0) { return "interop-modulemap" }

  return $null
}

function Test-PackDetectGeneric($PackId, $Detect) {
  $anyFiles = @(Get-AsStringList (Get-Prop $Detect "anyFiles"))
  $allFiles = @(Get-AsStringList (Get-Prop $Detect "allFiles"))
  $globs = @(Get-AsStringList (Get-Prop $Detect "globs"))

  if ($allFiles.Count -gt 0) {
    foreach ($f in $allFiles) {
      $leaf = Split-Path $f -Leaf
      if ($f -match '[\\/]' -and (Test-Path -LiteralPath (Join-Path $Workspace $f) -PathType Leaf)) { continue }
      if (Test-MarkerFile $leaf) { continue }
      return $false
    }
  }

  $anyHit = $false
  if ($anyFiles.Count -eq 0 -and $globs.Count -eq 0 -and $allFiles.Count -gt 0) {
    $anyHit = $true
  }
  foreach ($f in $anyFiles) {
    if ([string]::IsNullOrWhiteSpace($f)) { continue }
    if ($f -match '[\\/]') {
      if (Test-Path -LiteralPath (Join-Path $Workspace $f) -PathType Leaf) { $anyHit = $true; break }
    }
    $leaf = Split-Path $f -Leaf
    if (Test-MarkerFile $leaf) { $anyHit = $true; break }
  }
  if (-not $anyHit) {
    foreach ($g in $globs) {
      if ($g -match '\*\*\./?\*\.(\w+)$' -or $g -match '\*\.(\w+)$') {
        $ext = $Matches[1]
        if (Test-Ext $ext) { $anyHit = $true; break }
      } elseif ($g -match '^\*\*/(.+)$') {
        $leaf = Split-Path $Matches[1] -Leaf
        if (Test-MarkerFile $leaf) { $anyHit = $true; break }
      }
    }
  }

  if ($anyFiles.Count -eq 0 -and $globs.Count -eq 0 -and $allFiles.Count -eq 0) {
    return $false
  }
  if ($anyFiles.Count -gt 0 -or $globs.Count -gt 0) {
    return $anyHit
  }
  return $true
}

function Resolve-KitRelFromPack([string]$PackDir, [string]$Rel) {
  $full = Join-Path $PackDir ($Rel -replace '/', [IO.Path]::DirectorySeparatorChar)
  $full = [IO.Path]::GetFullPath($full)
  $kitNorm = $KitRoot.TrimEnd('\', '/')
  if ($full.StartsWith($kitNorm, [StringComparison]::OrdinalIgnoreCase)) {
    $relOut = $full.Substring($kitNorm.Length).TrimStart('\', '/')
    return ($relOut -replace '\\', '/')
  }
  return ($Rel -replace '\\', '/')
}

# --- load registry + packs ---
if (-not (Test-Path -LiteralPath $RegistryPath -PathType Leaf)) {
  throw "Registry not found: $RegistryPath"
}
$registry = Get-Content -LiteralPath $RegistryPath -Raw -Encoding UTF8 | ConvertFrom-Json
$manifestFacade = $null
if (Test-Path -LiteralPath $ManifestPath -PathType Leaf) {
  $manifestFacade = Get-Content -LiteralPath $ManifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
}

$packEntries = @($registry.packs)
$loadOrder = @(Get-AsStringList (Get-Prop $registry "loadOrder"))
$approvedSet = New-Object System.Collections.Generic.HashSet[string] ([StringComparer]::OrdinalIgnoreCase)
# -File invocation cannot repeat -ApprovedPacks/-ExplicitEnable; fixtures may pass "a,b,c" as one token.
foreach ($a in (@($ApprovedPacks) + @($ExplicitEnable))) {
  if ([string]::IsNullOrWhiteSpace($a)) { continue }
  foreach ($part in @($a -split ',')) {
    $tok = $part.Trim()
    if (-not [string]::IsNullOrWhiteSpace($tok)) { [void]$approvedSet.Add($tok) }
  }
}
if ($IncludeNode) { [void]$approvedSet.Add("nodejs") }

$packsById = @{}
foreach ($entry in $packEntries) {
  $id = [string](Get-Prop $entry "id")
  if ([string]::IsNullOrWhiteSpace($id)) { continue }
  $enabled = Get-Prop $entry "enabled"
  if ($null -ne $enabled -and $enabled -eq $false) { continue }
  $relPath = [string](Get-Prop $entry "path")
  if ([string]::IsNullOrWhiteSpace($relPath)) { $relPath = "packs/$id" }
  $packDir = Join-Path $StacksRoot ($relPath -replace '/', [IO.Path]::DirectorySeparatorChar)
  $manPath = Join-Path $packDir "manifest.json"
  if (-not (Test-Path -LiteralPath $manPath -PathType Leaf)) {
    throw "Pack manifest missing for ${id}: $manPath"
  }
  $packMan = Get-Content -LiteralPath $manPath -Raw -Encoding UTF8 | ConvertFrom-Json
  $packsById[$id] = [ordered]@{
    id        = $id
    dir       = $packDir
    manifest  = $packMan
    registry  = $entry
  }
}

$orderedIds = @()
foreach ($id in $loadOrder) {
  if ($packsById.ContainsKey($id) -and ($orderedIds -notcontains $id)) { $orderedIds += $id }
}
foreach ($id in @($packsById.Keys)) {
  if ($orderedIds -notcontains $id) { $orderedIds += $id }
}

$candidates = @()
$detectNotes = @()
$advisory = @()

# CMP-004 typescript hint (advisory only when pack missing from registry)
$tsHit = Test-TypescriptMarkers
if ($tsHit -and -not $packsById.ContainsKey("typescript")) {
  $advisory += ,([pscustomobject]@{
      code    = "typescript-markers-no-pack"
      message = "TypeScript markers found (tsconfig/*.ts/*.tsx); typescript pack not in registry. Not treated as nodejs (CMP-004)."
    })
  $detectNotes += "typescript-markers"
} elseif ($tsHit) {
  $detectNotes += "typescript-markers"
}

foreach ($id in $orderedIds) {
  $pack = $packsById[$id]
  $man = $pack.manifest
  $kind = [string](Get-Prop $man "kind")
  $detect = Get-Prop $man "detect"
  $hit = $false

  switch ($id) {
    "flutter" {
      $hit = (Test-Path -LiteralPath (Join-Path $Workspace "pubspec.yaml") -PathType Leaf) -or (Test-Ext "dart")
    }
    "firebase" {
      $hit = (Test-MarkerFile "firebase.json") -or (Test-MarkerFile ".firebaserc") -or
        (Test-MarkerFile "firestore.rules") -or (Test-MarkerFile "firebase_options.dart")
    }
    "python" {
      $hit = Test-RealPython
    }
    "nodejs" {
      $hit = Test-NodejsCmp004 -ForceInclude:$IncludeNode
      if (-not $hit -and @(Get-PackageJsonPaths).Count -gt 0) {
        $detectNotes += "package.json-present-nodejs-suppressed-cmp004"
      }
    }
    "typescript" {
      $hit = $tsHit
    }
    "rust" {
      $hit = Test-RustMarkers
      if ($hit) { $detectNotes += "rust-cargo-markers" }
    }
    "tauri" {
      # DESIGN §4 high-confidence marker (PKG-TA).
      $hit = Test-Path -LiteralPath (Join-Path $Workspace "src-tauri\tauri.conf.json") -PathType Leaf
      if ($hit) { $detectNotes += "tauri-conf-markers" }
    }
    "tokio" {
      # DESIGN §4 / PKG-TK: tokio crate dep in Cargo.toml (exact key; not tokio-util alone).
      $hit = Test-TokioMarkers
      if ($hit) { $detectNotes += "tokio-cargo-dep" }
    }
    "sqlite" {
      # DESIGN §4 / PKG-SQL: rusqlite crate dep OR migrations/*.sql; enable still needs approval.
      $sqliteNote = Test-SqliteMarkers
      $hit = $null -ne $sqliteNote
      if ($hit) { $detectNotes += $sqliteNote }
    }
    "sqlite-fts5" {
      # DESIGN §4 / PKG-FTS: FTS5 migrations (USING fts5); enable still needs approval.
      $hit = Test-SqliteFts5Markers
      if ($hit) { $detectNotes += "sqlite-fts5-migrations" }
    }
    "swift" {
      # DESIGN §4 / PKG-SW: Package.swift | native Xcode | *.swift with Flutter-host hygiene.
      $swiftNote = Test-SwiftMarkers
      $hit = $null -ne $swiftNote
      if ($hit) { $detectNotes += $swiftNote }
    }
    "macos-native" {
      # DESIGN §4 / PKG-MAC: .macOS( / entitlements / TCC UsageDescription; Flutter-host hygiene.
      $macNote = Test-MacosNativeMarkers
      $hit = $null -ne $macNote
      if ($hit) { $detectNotes += $macNote }
    }
    "swift-rust-interop" {
      # DESIGN §4 / PKG-FFI: *ffi*.h / bridging-header / module.modulemap; not both-languages-alone.
      $ffiNote = Test-SwiftRustInteropMarkers
      $hit = $null -ne $ffiNote
      if ($hit) { $detectNotes += $ffiNote }
    }
    default {
      if ($kind -eq "design") {
        # Never force design packs from weak/empty detect (STK-002)
        $hit = $false
      } else {
        $hit = Test-PackDetectGeneric -PackId $id -Detect $detect
      }
    }
  }

  if ($hit) {
    if ($candidates -notcontains $id) { $candidates += $id }
  }
}

# Kit dogfood: all MANIFEST facade stacks
$facadeIds = @()
if ($null -ne $manifestFacade -and $null -ne (Get-Prop $manifestFacade "stacks")) {
  $facadeIds = @($manifestFacade.stacks.PSObject.Properties.Name)
}
if ($InstallAllFacadeStacks) {
  foreach ($fid in $facadeIds) {
    if ($packsById.ContainsKey($fid) -and ($candidates -notcontains $fid)) {
      $candidates += $fid
      $detectNotes += "facade-force:$fid"
    }
  }
}

# Design packs are never detect-forced (STK-002 / PKG-DS). Captain ExplicitEnable /
# ApprovedPacks may activate design packs and preserve previously applied
# approval-gated packs on workspace re-apply when detect markers are weak/missing.
foreach ($enId in @($approvedSet)) {
  if ([string]::IsNullOrWhiteSpace($enId)) { continue }
  if (-not $packsById.ContainsKey($enId)) { continue }
  if ($candidates -contains $enId) { continue }
  $enKind = [string](Get-Prop $packsById[$enId].manifest "kind")
  $candidates += $enId
  if ($enKind -eq "design") {
    $detectNotes += "explicit-enable:$enId"
  } else {
    $detectNotes += "marker-preserve:$enId"
  }
}

# Compat pass
$blocked = @()
$active = @($candidates | ForEach-Object { [string]$_ })

foreach ($id in @($active)) {
  if (-not $packsById.ContainsKey($id)) { continue }
  $compat = Get-Prop $packsById[$id].manifest "compat"
  if ($null -eq $compat) { continue }
  $requiresAll = @(Get-AsStringList (Get-Prop $compat "requiresAll"))
  foreach ($req in $requiresAll) {
    if ($active -notcontains $req) {
      $blocked += ,([pscustomobject]@{ id = $id; reason = "requiresAll missing: $req" })
      $active = @($active | Where-Object { $_ -ne $id })
      break
    }
  }
}
foreach ($id in @($active)) {
  if (-not $packsById.ContainsKey($id)) { continue }
  $compat = Get-Prop $packsById[$id].manifest "compat"
  $conflicts = @(Get-AsStringList (Get-Prop $compat "conflicts"))
  foreach ($c in $conflicts) {
    if ($active -contains $c) {
      $blocked += ,([pscustomobject]@{ id = $id; reason = "conflicts with: $c" })
      $active = @($active | Where-Object { $_ -ne $id })
      break
    }
  }
  $requiresAny = @(Get-AsStringList (Get-Prop $compat "requiresAny"))
  if ($requiresAny.Count -gt 0) {
    $anyOk = $false
    foreach ($r in $requiresAny) { if ($active -contains $r) { $anyOk = $true; break } }
    if (-not $anyOk) {
      $blocked += ,([pscustomobject]@{ id = $id; reason = "requiresAny none present: $($requiresAny -join ',')" })
      $active = @($active | Where-Object { $_ -ne $id })
    }
  }
}

$autoApplicable = @()
$pendingCaptainApproval = @()

foreach ($id in @($active)) {
  $man = $packsById[$id].manifest
  $needsApproval = $false
  $flag = Get-Prop $man "requiresCaptainApprovalToEnable"
  if ($null -ne $flag -and [bool]$flag) { $needsApproval = $true }
  if ($needsApproval -and -not $approvedSet.Contains($id)) {
    $pendingCaptainApproval += $id
  } else {
    $autoApplicable += $id
  }
}

# Resolve apply payloads (rules/agents as kit-relative paths)
$resolved = [ordered]@{}
foreach ($id in (@($autoApplicable) + @($pendingCaptainApproval))) {
  if (-not $packsById.ContainsKey($id)) { continue }
  $pack = $packsById[$id]
  $man = $pack.manifest
  $ruleRels = @()
  foreach ($r in @(Get-AsStringList (Get-Prop $man "rules"))) {
    $ruleRels += (Resolve-KitRelFromPack -PackDir $pack.dir -Rel $r)
  }
  $agentRels = @()
  foreach ($a in @(Get-AsStringList (Get-Prop $man "agents"))) {
    $agentRels += (Resolve-KitRelFromPack -PackDir $pack.dir -Rel $a)
  }
  # Dual-read shim: if pack rule missing, fall back to MANIFEST facade constitution path
  $finalRules = @()
  foreach ($rr in $ruleRels) {
    $full = Join-Path $KitRoot ($rr -replace '/', [IO.Path]::DirectorySeparatorChar)
    if (Test-Path -LiteralPath $full) {
      $finalRules += $rr
    } elseif ($null -ne $manifestFacade -and $null -ne (Get-Prop $manifestFacade.stacks $id)) {
      $facadeRules = @(Get-AsStringList (Get-Prop $manifestFacade.stacks.$id "rules"))
      $leaf = Split-Path $rr -Leaf
      foreach ($fr in $facadeRules) {
        if ((Split-Path $fr -Leaf) -eq $leaf) { $finalRules += ($fr -replace '\\', '/'); break }
      }
    }
  }
  $resolved[$id] = [ordered]@{
    id                               = $id
    kind                             = [string](Get-Prop $man "kind")
    requiresCaptainApprovalToEnable  = [bool](Get-Prop $man "requiresCaptainApprovalToEnable")
    rules                            = @($finalRules)
    agents                           = @($agentRels)
    ruleBasenames                    = @($finalRules | ForEach-Object { Split-Path $_ -Leaf })
  }
}

# Facade snapshot for non-divergence consumers
$facadeSnapshot = [ordered]@{}
foreach ($fid in $facadeIds) {
  if ($null -eq (Get-Prop $manifestFacade.stacks $fid)) { continue }
  $cfg = $manifestFacade.stacks.$fid
  $facadeSnapshot[$fid] = [ordered]@{
    detect = @(Get-AsStringList (Get-Prop $cfg "detect"))
    rules  = @((Get-AsStringList (Get-Prop $cfg "rules")) | ForEach-Object { ($_ -replace '\\', '/') })
    agents = @((Get-AsStringList (Get-Prop $cfg "agents")) | ForEach-Object { ($_ -replace '\\', '/') })
    ruleBasenames = @((Get-AsStringList (Get-Prop $cfg "rules")) | ForEach-Object { Split-Path $_ -Leaf })
  }
}

$nodejsPresent = $false
if ($autoApplicable -contains "nodejs") { $nodejsPresent = $true }
if ($pendingCaptainApproval -contains "nodejs") { $nodejsPresent = $true }

$cmp004 = [pscustomobject]@{
  typescriptMarkers = [bool]$tsHit
  nodejs            = [bool]$nodejsPresent
  includeNode       = [bool]$IncludeNode
}

$result = [pscustomobject]@{
  ok                     = $true
  schemaVersion          = "1.0.0"
  runner                 = "Compose-Stacks.ps1"
  workspace              = $Workspace
  kitRoot                = $KitRoot
  candidates             = @($candidates)
  autoApplicable         = @($autoApplicable)
  pendingCaptainApproval = @($pendingCaptainApproval)
  blocked                = @($blocked)
  advisory               = @($advisory)
  detectNotes            = @($detectNotes)
  packs                  = [pscustomobject]$resolved
  facade                 = [pscustomobject]$facadeSnapshot
  cmp004                 = $cmp004
  errors                 = @()
  warnings               = @()
}

$jsonOut = ($result | ConvertTo-Json -Depth 10)
if (-not [string]::IsNullOrWhiteSpace($OutputPath)) {
  $dir = Split-Path -Parent $OutputPath
  if (-not [string]::IsNullOrWhiteSpace($dir) -and -not (Test-Path $dir)) {
    New-Item -ItemType Directory -Path $dir -Force | Out-Null
  }
  Set-Content -LiteralPath $OutputPath -Value $jsonOut -Encoding UTF8
}
if (-not $Quiet) {
  Write-Output $jsonOut
}

if ($result.ok) { exit 0 } else { exit 1 }
