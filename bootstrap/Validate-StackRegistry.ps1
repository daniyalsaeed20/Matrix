#Requires -Version 5.1
<#
.SYNOPSIS
  Validate stacks/registry.json + pack manifests against the T02 pack contract (STK-001…003).

.DESCRIPTION
  Mechanical checks aligned to stacks/schema/*.schema.json (hand-rolled for Windows PowerShell 5.1 —
  no external JSON Schema runtime required). Exit 0 when ok; non-zero when BLOCK.

.PARAMETER KitRoot
  Kit root (parent of bootstrap/). Default: parent of this script's directory.

.PARAMETER RegistryPath
  Override registry.json path (fixtures). Default: <KitRoot>/stacks/registry.json

.PARAMETER StacksRoot
  Override stacks/ root for resolving pack paths and schemas. Default: directory of RegistryPath's parent when RegistryPath under a fixture tree; else <KitRoot>/stacks

.PARAMETER OutputPath
  Optional JSON result path.

.PARAMETER Quiet
  Suppress human summary on stdout (JSON still written if OutputPath set; exit code always set).
#>
param(
  [string]$KitRoot = "",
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

$allowedKinds = @(
  "language", "framework", "runtime", "persistence",
  "library", "platform", "interoperability", "design"
)
$requiredReferenceTokens = @(
  "architecture", "coding", "security", "performance", "testing", "deps", "antipatterns"
)
$idPattern = '^[a-z][a-z0-9-]*$'
$allowedEnvironmentKinds = @("toolchain", "runtime", "sdk", "packageManager", "projectDependency", "capability")
$trustedEnvironmentSourcePatterns = @(
  '^winget:[A-Za-z0-9._-]+$', '^rustup:[A-Za-z0-9._-]+$',
  '^(npm|pip|cargo):project-local$', '^brew:[A-Za-z0-9@+._-]+$',
  '^apt:(nodejs|npm|python3|python3-pip|sqlite3|cargo|rustc|clang|build-essential|libwebkit2gtk-4.1-dev|libssl-dev|libayatana-appindicator3-dev|librsvg2-dev)$'
)

function New-Result {
  return [ordered]@{
    ok            = $true
    errors        = @()
    warnings      = @()
    checks        = @()
    registryPath  = $null
    packsChecked  = 0
    schemaVersion = "1.0.0"
    runner        = "Validate-StackRegistry.ps1"
  }
}

function Add-Check($Result, [string]$Name, [bool]$Ok, [string[]]$Errors = @(), [string[]]$Warnings = @()) {
  $check = [ordered]@{
    name     = $Name
    ok       = [bool]$Ok
    errors   = @($Errors)
    warnings = @($Warnings)
  }
  $Result.checks = @($Result.checks) + @($check)
  if (-not $Ok) {
    $Result.ok = $false
    foreach ($e in @($Errors)) {
      if (-not [string]::IsNullOrWhiteSpace($e)) {
        $Result.errors = @($Result.errors) + @("${Name}: $e")
      }
    }
  }
  foreach ($w in @($Warnings)) {
    if (-not [string]::IsNullOrWhiteSpace($w)) {
      $Result.warnings = @($Result.warnings) + @("${Name}: $w")
    }
  }
}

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
    foreach ($i in $Value) { $list += [string]$i }
    return $list
  }
  return @([string]$Value)
}

function Test-JsonKey([string]$Raw, [string]$Key) {
  if ([string]::IsNullOrWhiteSpace($Raw)) { return $false }
  return [regex]::IsMatch($Raw, '"' + [regex]::Escape($Key) + '"\s*:')
}

function Test-JsonArrayKey([string]$Raw, [string]$Key) {
  if ([string]::IsNullOrWhiteSpace($Raw)) { return $false }
  return [regex]::IsMatch($Raw, '"' + [regex]::Escape($Key) + '"\s*:\s*\[')
}

function Test-PathExistsRel([string]$BaseDir, [string]$Rel) {
  if ([string]::IsNullOrWhiteSpace($Rel)) { return $false }
  $full = Join-Path $BaseDir ($Rel -replace '/', [IO.Path]::DirectorySeparatorChar)
  return (Test-Path -LiteralPath $full)
}

$result = New-Result

if ([string]::IsNullOrWhiteSpace($RegistryPath)) {
  $RegistryPath = Join-Path $KitRoot "stacks\registry.json"
}
if (-not (Test-Path -LiteralPath $RegistryPath -PathType Leaf)) {
  Add-Check $result "registry-exists" $false @("registry not found: $RegistryPath")
  $json = ($result | ConvertTo-Json -Depth 8)
  if (-not [string]::IsNullOrWhiteSpace($OutputPath)) {
    $dir = Split-Path -Parent $OutputPath
    if (-not [string]::IsNullOrWhiteSpace($dir) -and -not (Test-Path $dir)) {
      New-Item -ItemType Directory -Path $dir -Force | Out-Null
    }
    Set-Content -LiteralPath $OutputPath -Value $json -Encoding UTF8
  }
  if (-not $Quiet) { Write-Output $json }
  exit 2
}

$result.registryPath = (Resolve-Path -LiteralPath $RegistryPath).Path

if ([string]::IsNullOrWhiteSpace($StacksRoot)) {
  $StacksRoot = Split-Path -Parent $RegistryPath
}
$StacksRoot = (Resolve-Path -LiteralPath $StacksRoot).Path

# Prefer schemas beside the registry tree; fall back to kit stacks/schema (fixture trees).
$schemaPack = Join-Path $StacksRoot "schema\pack-manifest.schema.json"
$schemaReg = Join-Path $StacksRoot "schema\registry.schema.json"
$kitSchemaDir = Join-Path $KitRoot "stacks\schema"
if (-not (Test-Path -LiteralPath $schemaPack)) {
  $schemaPack = Join-Path $kitSchemaDir "pack-manifest.schema.json"
}
if (-not (Test-Path -LiteralPath $schemaReg)) {
  $schemaReg = Join-Path $kitSchemaDir "registry.schema.json"
}
$schemaOk = $true
$schemaErr = @()
if (-not (Test-Path -LiteralPath $schemaPack)) {
  $schemaOk = $false
  $schemaErr += "missing pack-manifest.schema.json (checked fixture schema/ and $kitSchemaDir)"
}
if (-not (Test-Path -LiteralPath $schemaReg)) {
  $schemaOk = $false
  $schemaErr += "missing registry.schema.json (checked fixture schema/ and $kitSchemaDir)"
}
Add-Check $result "schema-files" $schemaOk $schemaErr

try {
  $rawReg = Get-Content -LiteralPath $RegistryPath -Raw -Encoding UTF8
  $registry = $rawReg | ConvertFrom-Json -ErrorAction Stop
} catch {
  Add-Check $result "registry-parse" $false @("invalid JSON: $($_.Exception.Message)")
  $json = ($result | ConvertTo-Json -Depth 8)
  if (-not [string]::IsNullOrWhiteSpace($OutputPath)) {
    Set-Content -LiteralPath $OutputPath -Value $json -Encoding UTF8
  }
  if (-not $Quiet) { Write-Output $json }
  exit 2
}

$regErrors = New-Object System.Collections.Generic.List[string]
foreach ($field in @("schemaVersion", "compatibleKit")) {
  $v = Get-Prop $registry $field
  if ($null -eq $v -or [string]::IsNullOrWhiteSpace([string]$v)) {
    $regErrors.Add("missing or empty required field '$field'") | Out-Null
  }
}

$packs = Get-Prop $registry "packs"
if ($null -eq $packs) {
  $regErrors.Add("missing required array 'packs'") | Out-Null
  $packList = @()
} else {
  $packList = @($packs)
  if ($packList.Count -lt 1) {
    $regErrors.Add("'packs' must contain at least one entry") | Out-Null
  }
}

$loadOrderRaw = Get-Prop $registry "loadOrder"
if ($null -eq $loadOrderRaw) {
  $regErrors.Add("missing required array 'loadOrder'") | Out-Null
  $loadOrder = @()
} else {
  $loadOrder = Get-AsStringList $loadOrderRaw
  if ($loadOrder.Count -lt 1) {
    $regErrors.Add("'loadOrder' must contain at least one pack id") | Out-Null
  }
}

Add-Check $result "registry-required" ($regErrors.Count -eq 0) @($regErrors)

$ids = New-Object System.Collections.Generic.List[string]
$idSet = @{}
$pathErrors = New-Object System.Collections.Generic.List[string]
$dupErrors = New-Object System.Collections.Generic.List[string]

foreach ($entry in $packList) {
  $id = [string](Get-Prop $entry "id")
  $path = [string](Get-Prop $entry "path")
  $enabled = Get-Prop $entry "enabled"

  if ([string]::IsNullOrWhiteSpace($id)) {
    $pathErrors.Add("pack entry missing id") | Out-Null
    continue
  }
  if ($id -notmatch $idPattern) {
    $pathErrors.Add("pack id '$id' must match $idPattern") | Out-Null
  }
  if ($idSet.ContainsKey($id)) {
    $dupErrors.Add("duplicate pack id '$id'") | Out-Null
  } else {
    $idSet[$id] = $true
    $ids.Add($id) | Out-Null
  }
  if ([string]::IsNullOrWhiteSpace($path)) {
    $pathErrors.Add("pack '$id' missing path") | Out-Null
  }
  if ($null -eq $enabled) {
    $pathErrors.Add("pack '$id' missing boolean 'enabled'") | Out-Null
  }

  $packDir = Join-Path $StacksRoot ($path -replace '/', [IO.Path]::DirectorySeparatorChar)
  if (-not (Test-Path -LiteralPath $packDir -PathType Container)) {
    $pathErrors.Add("pack '$id' path not found: $path") | Out-Null
  } else {
    $manifestPath = Join-Path $packDir "manifest.json"
    if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) {
      $pathErrors.Add("pack '$id' missing manifest.json at $path") | Out-Null
    }
  }
}

Add-Check $result "registry-unique-ids" ($dupErrors.Count -eq 0) @($dupErrors)
Add-Check $result "registry-pack-paths" ($pathErrors.Count -eq 0) @($pathErrors)

$orderErrors = New-Object System.Collections.Generic.List[string]
$orderSeen = @{}
foreach ($oid in $loadOrder) {
  if ($orderSeen.ContainsKey($oid)) {
    $orderErrors.Add("duplicate loadOrder id '$oid'") | Out-Null
  } else {
    $orderSeen[$oid] = $true
  }
  if (-not $idSet.ContainsKey($oid)) {
    $orderErrors.Add("loadOrder id '$oid' not present in packs[]") | Out-Null
  }
}
foreach ($id in $ids) {
  if (-not $orderSeen.ContainsKey($id)) {
    $orderErrors.Add("pack id '$id' missing from loadOrder") | Out-Null
  }
}
Add-Check $result "registry-loadOrder" ($orderErrors.Count -eq 0) @($orderErrors)

# Validate each pack manifest
foreach ($entry in $packList) {
  $id = [string](Get-Prop $entry "id")
  $path = [string](Get-Prop $entry "path")
  if ([string]::IsNullOrWhiteSpace($id) -or [string]::IsNullOrWhiteSpace($path)) { continue }
  $packDir = Join-Path $StacksRoot ($path -replace '/', [IO.Path]::DirectorySeparatorChar)
  $manifestPath = Join-Path $packDir "manifest.json"
  if (-not (Test-Path -LiteralPath $manifestPath -PathType Leaf)) { continue }

  $checkName = "pack:$id"
  $errs = New-Object System.Collections.Generic.List[string]
  $warns = New-Object System.Collections.Generic.List[string]
  $result.packsChecked = [int]$result.packsChecked + 1

  try {
    $rawManifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8
    $manifest = $rawManifest | ConvertFrom-Json -ErrorAction Stop
  } catch {
    Add-Check $result $checkName $false @("invalid manifest JSON: $($_.Exception.Message)")
    continue
  }

  $requiredTop = @(
    "id", "version", "kind", "compat", "detect", "rules", "agents",
    "references", "verification", "guardAdapters", "fixtures", "licence"
  )
  foreach ($f in $requiredTop) {
    # PS 5.1 ConvertFrom-Json maps JSON [] to $null — require key presence via raw JSON.
    if (-not (Test-JsonKey -Raw $rawManifest -Key $f)) {
      $errs.Add("missing required field '$f'") | Out-Null
    }
  }

  foreach ($af in @("rules", "agents", "references", "verification", "guardAdapters")) {
    if ((Test-JsonKey -Raw $rawManifest -Key $af) -and -not (Test-JsonArrayKey -Raw $rawManifest -Key $af)) {
      # fixtures may be string or array; others must be arrays
      $errs.Add("'$af' must be a JSON array") | Out-Null
    }
  }
  if ((Test-JsonKey -Raw $rawManifest -Key "fixtures") -and
      -not (Test-JsonArrayKey -Raw $rawManifest -Key "fixtures") -and
      -not [regex]::IsMatch($rawManifest, '"fixtures"\s*:\s*"')) {
    $errs.Add("'fixtures' must be a path string or JSON array") | Out-Null
  }

  # Reject parallel compatibility key (DESIGN field alias note)
  if (Test-JsonKey -Raw $rawManifest -Key "compatibility") {
    $errs.Add("forbidden key 'compatibility' — use 'compat' only") | Out-Null
  }

  $mid = [string](Get-Prop $manifest "id")
  if (-not [string]::IsNullOrWhiteSpace($mid) -and $mid -ne $id) {
    $errs.Add("manifest.id '$mid' must equal registry id '$id'") | Out-Null
  }
  if (-not [string]::IsNullOrWhiteSpace($mid) -and $mid -notmatch $idPattern) {
    $errs.Add("manifest.id '$mid' must match $idPattern") | Out-Null
  }

  $kind = [string](Get-Prop $manifest "kind")
  if (-not [string]::IsNullOrWhiteSpace($kind) -and ($allowedKinds -notcontains $kind)) {
    $errs.Add("kind '$kind' not in allowed set (STK-002); design must be included") | Out-Null
  }

  $compat = Get-Prop $manifest "compat"
  if ($null -ne $compat -or (Test-JsonKey -Raw $rawManifest -Key "compat")) {
    foreach ($cf in @("requiresAny", "requiresAll", "recommends", "conflicts", "composesWith")) {
      # Match nested keys inside compat object via required array key presence in whole doc (sufficient for stub manifests).
      if (-not (Test-JsonArrayKey -Raw $rawManifest -Key $cf)) {
        $errs.Add("compat.$cf required (JSON array)") | Out-Null
      }
    }
  }

  $detect = Get-Prop $manifest "detect"
  if ($null -ne $detect -or (Test-JsonKey -Raw $rawManifest -Key "detect")) {
    foreach ($df in @("anyFiles", "allFiles", "globs")) {
      if (-not (Test-JsonArrayKey -Raw $rawManifest -Key $df)) {
        $errs.Add("detect.$df required (JSON array)") | Out-Null
      }
    }
    if (-not (Test-JsonKey -Raw $rawManifest -Key "confidence")) {
      $errs.Add("detect.confidence required") | Out-Null
    }
    $conf = [string](Get-Prop $detect "confidence")
    if (-not [string]::IsNullOrWhiteSpace($conf) -and @("high", "medium", "low", "none") -notcontains $conf) {
      $errs.Add("detect.confidence '$conf' invalid") | Out-Null
    }
  }

  $licence = Get-Prop $manifest "licence"
  if ($null -ne $licence) {
    $spdx = Get-Prop $licence "spdx"
    if ($null -eq $spdx -or [string]::IsNullOrWhiteSpace([string]$spdx)) {
      $errs.Add("licence.spdx required") | Out-Null
    }
  }

  # ERP environment is optional for fixture compatibility, but strictly checked when present.
  if (Test-JsonKey -Raw $rawManifest -Key "environment") {
    $environment = Get-Prop $manifest "environment"
    foreach ($ef in @("required", "optional", "unsupportedOn")) {
      if (-not (Test-JsonArrayKey -Raw $rawManifest -Key $ef)) {
        $errs.Add("environment.$ef required (JSON array)") | Out-Null
      }
    }
    foreach ($bucket in @("required", "optional")) {
      foreach ($req in @(Get-Prop $environment $bucket)) {
        foreach ($rf in @("id", "kind", "semverRange", "scope", "os", "arch", "detect", "install", "verify", "recovery", "limitations")) {
          if ($null -eq (Get-Prop $req $rf)) {
            # Empty JSON arrays become null in Windows PowerShell; key checks below cover array fields.
            if ($rf -notin @("os", "arch", "recovery", "limitations")) {
              $errs.Add("environment.$bucket requirement missing '$rf'") | Out-Null
            }
          }
        }
        $rid = [string](Get-Prop $req "id")
        if ([string]::IsNullOrWhiteSpace($rid)) { $errs.Add("environment.$bucket requirement id must be non-empty") | Out-Null }
        $rkind = [string](Get-Prop $req "kind")
        if ($allowedEnvironmentKinds -notcontains $rkind) {
          $errs.Add("environment.$bucket '$rid' kind '$rkind' is invalid") | Out-Null
        }
        $rscope = [string](Get-Prop $req "scope")
        if (@("machine", "project") -notcontains $rscope) {
          $errs.Add("environment.$bucket '$rid' scope '$rscope' is invalid") | Out-Null
        }
        $install = Get-Prop $req "install"
        if ($null -eq (Get-Prop $install "trustedSourcesOnly")) {
          $errs.Add("environment.$bucket '$rid' install.trustedSourcesOnly required") | Out-Null
        }
        foreach ($method in @(Get-Prop $install "methods")) {
          $source = [string](Get-Prop $method "source")
          $trusted = $false
          foreach ($pattern in $trustedEnvironmentSourcePatterns) {
            if ($source -match $pattern) { $trusted = $true; break }
          }
          if (-not $trusted) {
            $errs.Add("environment.$bucket '$rid' install source '$source' is not allowlisted") | Out-Null
          }
          if ((Get-Prop $method "scope") -ne $rscope) {
            $errs.Add("environment.$bucket '$rid' install method scope must match requirement scope") | Out-Null
          }
        }
      }
    }
    foreach ($unsupported in @(Get-Prop $environment "unsupportedOn")) {
      if (@("windows", "macos", "linux") -notcontains [string](Get-Prop $unsupported "os")) {
        $errs.Add("environment.unsupportedOn has invalid os") | Out-Null
      }
      if ([string]::IsNullOrWhiteSpace([string](Get-Prop $unsupported "reason"))) {
        $errs.Add("environment.unsupportedOn reason required") | Out-Null
      }
    }
  }

  $refs = Get-AsStringList (Get-Prop $manifest "references")
  if ($refs.Count -lt 1) {
    $errs.Add("references must be a non-empty array") | Out-Null
  } else {
    $joined = ($refs -join " ").ToLowerInvariant()
    foreach ($tok in $requiredReferenceTokens) {
      if ($joined -notlike "*$tok*") {
        $errs.Add("references must cover '$tok' (filename or path token)") | Out-Null
      }
    }
    foreach ($rel in $refs) {
      if (-not (Test-PathExistsRel -BaseDir $packDir -Rel $rel)) {
        $errs.Add("references path missing: $rel") | Out-Null
      }
    }
  }

  foreach ($rel in (Get-AsStringList (Get-Prop $manifest "rules"))) {
    if (-not (Test-PathExistsRel -BaseDir $packDir -Rel $rel)) {
      $errs.Add("rules path missing: $rel") | Out-Null
    }
  }

  foreach ($rel in (Get-AsStringList (Get-Prop $manifest "agents"))) {
    if (-not (Test-PathExistsRel -BaseDir $packDir -Rel $rel)) {
      $errs.Add("agents path missing: $rel") | Out-Null
    }
  }

  $depPol = Get-Prop $manifest "dependencyPolicy"
  if ($null -ne $depPol -and -not [string]::IsNullOrWhiteSpace([string]$depPol)) {
    if (-not (Test-PathExistsRel -BaseDir $packDir -Rel ([string]$depPol))) {
      $errs.Add("dependencyPolicy path missing: $depPol") | Out-Null
    }
  }

  # fixtures: path string OR array (incl. empty []). PS 5.1 maps [] → $null — use raw JSON.
  if (-not (Test-JsonKey -Raw $rawManifest -Key "fixtures")) {
    $errs.Add("fixtures required (path or empty array)") | Out-Null
  } elseif (Test-JsonArrayKey -Raw $rawManifest -Key "fixtures") {
    $fixList = Get-AsStringList (Get-Prop $manifest "fixtures")
    foreach ($rel in $fixList) {
      if ([string]::IsNullOrWhiteSpace($rel)) { continue }
      if (-not (Test-PathExistsRel -BaseDir $packDir -Rel $rel)) {
        $errs.Add("fixtures path missing: $rel") | Out-Null
      }
    }
  } elseif ([regex]::IsMatch($rawManifest, '"fixtures"\s*:\s*"([^"]*)"')) {
    $mFix = [regex]::Match($rawManifest, '"fixtures"\s*:\s*"([^"]*)"')
    $relFix = $mFix.Groups[1].Value
    if (-not [string]::IsNullOrWhiteSpace($relFix) -and -not (Test-PathExistsRel -BaseDir $packDir -Rel $relFix)) {
      $errs.Add("fixtures path missing: $relFix") | Out-Null
    }
  } else {
    $errs.Add("'fixtures' must be a path string or JSON array") | Out-Null
  }

  if ($kind -eq "design") {
    $reqApproval = Get-Prop $manifest "requiresCaptainApprovalToEnable"
    $det = Get-Prop $manifest "detect"
    $anyF = @(Get-AsStringList (Get-Prop $det "anyFiles"))
    $allF = @(Get-AsStringList (Get-Prop $det "allFiles"))
    $globs = @(Get-AsStringList (Get-Prop $det "globs"))
    if (($anyF + $allF + $globs | Where-Object { -not [string]::IsNullOrWhiteSpace($_) }).Count -gt 0) {
      $warns.Add("kind=design with non-empty detect markers — ensure composition never auto-forces (STK-002)") | Out-Null
    }
    if ($null -eq $reqApproval -or $reqApproval -eq $false) {
      $warns.Add("kind=design usually sets requiresCaptainApprovalToEnable=true") | Out-Null
    }
  }

  Add-Check $result $checkName ($errs.Count -eq 0) @($errs) @($warns)
}

$jsonOut = ($result | ConvertTo-Json -Depth 8)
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
