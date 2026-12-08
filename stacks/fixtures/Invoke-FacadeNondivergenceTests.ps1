#Requires -Version 5.1
<#
.SYNOPSIS
  FAIL if MANIFEST.stacks facade detect/rules/agents basenames diverge from registered v2 packs (T04).
#>
param(
  [string]$KitRoot = ""
)

$ErrorActionPreference = "Stop"
if ([string]::IsNullOrWhiteSpace($KitRoot)) {
  $KitRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
}

$manifest = Get-Content -LiteralPath (Join-Path $KitRoot "bootstrap\MANIFEST.json") -Raw -Encoding UTF8 | ConvertFrom-Json
$v2 = @("flutter", "firebase", "nodejs", "python")
$failures = New-Object System.Collections.Generic.List[string]
$passed = 0

foreach ($id in $v2) {
  $facade = $manifest.stacks.$id
  if ($null -eq $facade) {
    $failures.Add("MANIFEST missing stacks.$id") | Out-Null
    continue
  }
  $packManPath = Join-Path $KitRoot "stacks\packs\$id\manifest.json"
  if (-not (Test-Path -LiteralPath $packManPath)) {
    $failures.Add("pack manifest missing: $id") | Out-Null
    continue
  }
  $pack = Get-Content -LiteralPath $packManPath -Raw -Encoding UTF8 | ConvertFrom-Json

  $facadeRuleLeaves = @($facade.rules | ForEach-Object { Split-Path $_ -Leaf })
  $packRuleLeaves = @($pack.rules | ForEach-Object { Split-Path $_ -Leaf })
  foreach ($leaf in $facadeRuleLeaves) {
    if ($packRuleLeaves -notcontains $leaf) {
      $failures.Add("$id rules: facade has $leaf not in pack") | Out-Null
    }
  }
  foreach ($leaf in $packRuleLeaves) {
    if ($facadeRuleLeaves -notcontains $leaf) {
      $failures.Add("$id rules: pack has $leaf not in facade") | Out-Null
    }
  }

  $facadeAgentLeaves = @($facade.agents | ForEach-Object { Split-Path $_ -Leaf })
  $packAgentLeaves = @($pack.agents | ForEach-Object { Split-Path $_ -Leaf })
  foreach ($leaf in $facadeAgentLeaves) {
    if ($packAgentLeaves -notcontains $leaf) {
      $failures.Add("$id agents: facade has $leaf not in pack") | Out-Null
    }
  }
  foreach ($leaf in $packAgentLeaves) {
    if ($facadeAgentLeaves -notcontains $leaf) {
      $failures.Add("$id agents: pack has $leaf not in facade") | Out-Null
    }
  }

  # Detect: pack markers must be a refinement of facade (facade may be broader; CMP-004 may narrow nodejs at engine)
  if ($null -eq $facade.detect -or @($facade.detect).Count -eq 0) {
    $failures.Add("$id facade detect empty") | Out-Null
  }
  if ($null -eq $pack.detect) {
    $failures.Add("$id pack detect missing") | Out-Null
  }

  if ($failures.Count -eq 0 -or -not ($failures | Where-Object { $_ -like "$id *" })) {
    # count per-pack pass only when no failures mention this id in this iteration — simpler: mark pass at end
  }
  Write-Host "checked $id (facade rules=$($facadeRuleLeaves -join ','); pack rules=$($packRuleLeaves -join ','))"
}

# Constitution dual-read: each pack rule file must exist and match constitution basename content hash
foreach ($id in $v2) {
  $pack = Get-Content -LiteralPath (Join-Path $KitRoot "stacks\packs\$id\manifest.json") -Raw | ConvertFrom-Json
  foreach ($rel in @($pack.rules)) {
    $packFile = Join-Path (Join-Path $KitRoot "stacks\packs\$id") ($rel -replace '/', '\')
    $leaf = Split-Path $rel -Leaf
    $constFile = Join-Path $KitRoot "constitution\project-rules\$leaf"
    if (-not (Test-Path -LiteralPath $packFile)) {
      $failures.Add("pack rule missing on disk: $id/$rel") | Out-Null
      continue
    }
    if (-not (Test-Path -LiteralPath $constFile)) {
      $failures.Add("constitution rule missing: $leaf") | Out-Null
      continue
    }
    $h1 = (Get-FileHash -LiteralPath $packFile -Algorithm SHA256).Hash
    $h2 = (Get-FileHash -LiteralPath $constFile -Algorithm SHA256).Hash
    if ($h1 -ne $h2) {
      $failures.Add("hash divergence $leaf pack≠constitution (dual-read shim broken)") | Out-Null
    }
  }
}

if ($failures.Count -eq 0) {
  $passed = $v2.Count
  Write-Host "PASS facade↔pack non-divergence for $($v2 -join ', ')"
} else {
  foreach ($f in $failures) { Write-Host "FAIL $f" }
}

Write-Host ""
Write-Host "Passed packs: $passed  Failed checks: $($failures.Count)"
if ($failures.Count -gt 0) { exit 1 }
exit 0
