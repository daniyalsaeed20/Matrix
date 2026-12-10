#Requires -Version 5.1
<#
.SYNOPSIS
  Apply m4tr!x kit files into a workspace (used by pilot smoke and optional captain use).
.PARAMETER Workspace
  Target project root.
.PARAMETER KitRoot
  Kit root (default: parent of bootstrap/, else M4TRIX_KIT_ROOT / ~/.cursor/m4trix/kit.json).
.PARAMETER DryRun
  List actions only.
.PARAMETER IncludeNode
  Force include Node stack agents/rules.
#>
param(
  [Parameter(Mandatory = $true)][string]$Workspace,
  [string]$KitRoot = "",
  [switch]$DryRun,
  [switch]$IncludeNode,
  # Re-apply / upgrade: keep approval-gated packs already recorded on the workspace marker.
  [string[]]$ApprovedPacks = @(),
  [string[]]$ExplicitEnable = @()
)

$ErrorActionPreference = "Stop"

$platformPs1 = Join-Path (Split-Path -Parent $PSScriptRoot) "hooks"
$platformPs1 = Join-Path $platformPs1 "m4trix-platform.ps1"
if (-not (Test-Path $platformPs1)) {
  $platformPs1 = Join-Path $PSScriptRoot "m4trix-platform.ps1"
}
. $platformPs1

if ([string]::IsNullOrWhiteSpace($KitRoot)) {
  $fromBootstrap = Split-Path -Parent $PSScriptRoot
  if (Test-M4trixKitRootCandidate $fromBootstrap) {
    $KitRoot = $fromBootstrap
  } else {
    $KitRoot = Get-M4trixKitRoot
  }
}
$Workspace = (Resolve-Path $Workspace).Path
$KitRoot = (Resolve-Path $KitRoot).Path
if (-not (Test-M4trixKitRootCandidate $KitRoot)) {
  throw "Invalid kit root: $KitRoot"
}
$manifestPath = Join-M4trixPath -Base $KitRoot -Parts @("bootstrap", "MANIFEST.json")
$manifest = Get-Content $manifestPath -Raw | ConvertFrom-Json
$version = (Get-Content (Join-Path $KitRoot "VERSION") -Raw).Trim()

$isKitRepo = (Normalize-M4trixPath $Workspace) -eq (Normalize-M4trixPath $KitRoot)

# Preserve captain-approved packs + marker notes on re-apply / version upgrade.
$markerPath = Join-M4trixPath -Base $Workspace -Parts @("docs", "sdlc", ".m4trix-kit.json")
$priorMarker = $null
$preservedDeferred = @()
$preservedEnableNote = $null
if (Test-Path -LiteralPath $markerPath) {
  try {
    $priorMarker = Get-Content -LiteralPath $markerPath -Raw -Encoding UTF8 | ConvertFrom-Json
    if ($priorMarker.pendingStacksDeferred) { $preservedDeferred = @($priorMarker.pendingStacksDeferred) }
    if ($priorMarker.stackEnableNote) { $preservedEnableNote = [string]$priorMarker.stackEnableNote }
    if ((@($ApprovedPacks).Count -eq 0) -and $priorMarker.stacks) {
      $ApprovedPacks = @($priorMarker.stacks | Where-Object { $_ -and ($preservedDeferred -notcontains $_) })
    }
    if ((@($ExplicitEnable).Count -eq 0) -and $priorMarker.stacks) {
      # Design / force-enabled packs need ExplicitEnable; reuse prior stacks for upgrade continuity.
      $ExplicitEnable = @($ApprovedPacks)
    }
  } catch {
    Write-Host "Advisory: could not parse existing marker; continuing without pack preservation"
  }
}

# T04: Compose-Stacks is the single detect/compose authority (STK-003).
$composeScript = Join-Path $PSScriptRoot "Compose-Stacks.ps1"
if (-not (Test-Path -LiteralPath $composeScript)) {
  throw "Compose-Stacks.ps1 missing: $composeScript"
}
$composeOut = Join-Path ([IO.Path]::GetTempPath()) ("m4trix-compose-" + [guid]::NewGuid().ToString("n") + ".json")
$composeArgs = @{
  Workspace = $Workspace
  KitRoot   = $KitRoot
  OutputPath = $composeOut
  Quiet     = $true
}
if ($IncludeNode) { $composeArgs["IncludeNode"] = $true }
if ($isKitRepo) { $composeArgs["InstallAllFacadeStacks"] = $true }
if (@($ApprovedPacks).Count -gt 0) {
  $composeArgs["ApprovedPacks"] = @($ApprovedPacks)
  Write-Host "Preserving / applying ApprovedPacks: $($ApprovedPacks -join ', ')"
}
if (@($ExplicitEnable).Count -gt 0) {
  $composeArgs["ExplicitEnable"] = @($ExplicitEnable)
}
& $composeScript @composeArgs
if ($LASTEXITCODE -ne 0) {
  throw "Compose-Stacks failed (exit $LASTEXITCODE)"
}
$compose = Get-Content -LiteralPath $composeOut -Raw -Encoding UTF8 | ConvertFrom-Json
Remove-Item -LiteralPath $composeOut -Force -ErrorAction SilentlyContinue

$stacks = @($compose.autoApplicable)
# Drop design stubs / non-facade packs that MANIFEST does not know how to copy via legacy shape
# (engine resolves pack rules/agents below).
Write-Host "Workspace: $Workspace"
Write-Host "Kit: $KitRoot v$version"
Write-Host "Detected stacks: $($stacks -join ', ')"
if ($compose.pendingCaptainApproval -and @($compose.pendingCaptainApproval).Count -gt 0) {
  Write-Host "Pending captain approval: $($compose.pendingCaptainApproval -join ', ')"
}
foreach ($adv in @($compose.advisory)) {
  if ($null -ne $adv -and $adv.message) {
    Write-Host "Advisory: $($adv.message)"
  }
}

$actions = New-Object System.Collections.Generic.List[string]

function Resolve-KitRel([string]$srcRel) {
  $parts = @($srcRel -split "[\\/]+" | Where-Object { $_ })
  return (Join-M4trixPath -Base $KitRoot -Parts $parts)
}

function Queue-Copy($srcRel, $destFull) {
  $src = Resolve-KitRel $srcRel
  if (-not (Test-Path $src)) { throw "Missing source: $src" }
  $exists = Test-Path $destFull
  $action = if ($exists) { "overwrite" } else { "create" }
  $actions.Add("$action`t$srcRel`t->`t$destFull") | Out-Null
  if (-not $DryRun) {
    $destDir = Split-Path $destFull -Parent
    New-Item -ItemType Directory -Force -Path $destDir | Out-Null
    if (Test-Path $src -PathType Container) {
      if (Test-Path $destFull) { Remove-Item -Recurse -Force $destFull }
      Copy-Item -Path $src -Destination $destFull -Recurse -Force
    } else {
      Copy-Item -Path $src -Destination $destFull -Force
    }
  }
}

foreach ($r in $manifest.common.rules) {
  $name = Split-Path $r -Leaf
  Queue-Copy $r (Join-M4trixPath -Base $Workspace -Parts @(".cursor", "rules", $name))
}
foreach ($a in $manifest.common.agents) {
  $name = Split-Path $a -Leaf
  Queue-Copy $a (Join-M4trixPath -Base $Workspace -Parts @(".cursor", "agents", $name))
}
foreach ($s in $manifest.common.skills) {
  $name = Split-Path $s -Leaf
  Queue-Copy $s (Join-M4trixPath -Base $Workspace -Parts @(".cursor", "skills", $name))
}
foreach ($t in $manifest.common.templates) {
  $name = Split-Path $t -Leaf
  $dest = Join-M4trixPath -Base $Workspace -Parts @("docs", "sdlc", $name)
  # Never overwrite SDLC docs inside the kit repo itself; skip any non-empty existing doc.
  if ($isKitRepo -and (Test-Path $dest)) {
    $actions.Add("skip`t$t`t->`t$dest (kit repo keeps existing docs)") | Out-Null
    continue
  }
  if (Test-Path $dest) {
    $content = Get-Content $dest -Raw -ErrorAction SilentlyContinue
    $looksLikeBlankTemplate = $content -and (
      $content -match "<Product / Epic Name>" -or
      $content -match "<App Name>" -or
      $content -match "<Name / Module>" -or
      $content -match "<Module Name>" -or
      $content -match '"taskId":\s*""'
    )
    if ($content -and -not $looksLikeBlankTemplate -and $content.Trim().Length -gt 80) {
      $actions.Add("skip`t$t`t->`t$dest (existing content)") | Out-Null
      continue
    }
  }
  Queue-Copy $t $dest
}

foreach ($stack in $stacks) {
  $packInfo = $null
  if ($null -ne $compose.packs -and $null -ne $compose.packs.PSObject.Properties[$stack]) {
    $packInfo = $compose.packs.$stack
  }
  $ruleList = @()
  $agentList = @()
  if ($null -ne $packInfo) {
    $ruleList = @($packInfo.rules)
    $agentList = @($packInfo.agents)
  }
  # Dual-read shim: fall back to MANIFEST facade if compose omitted paths
  $cfg = $manifest.stacks.$stack
  if ($ruleList.Count -eq 0 -and $null -ne $cfg) { $ruleList = @($cfg.rules) }
  if ($agentList.Count -eq 0 -and $null -ne $cfg) { $agentList = @($cfg.agents) }
  if ($ruleList.Count -eq 0 -and $null -eq $cfg) { continue }
  foreach ($r in $ruleList) {
    Queue-Copy $r (Join-M4trixPath -Base $Workspace -Parts @(".cursor", "rules", (Split-Path $r -Leaf)))
  }
  foreach ($a in $agentList) {
    Queue-Copy $a (Join-M4trixPath -Base $Workspace -Parts @(".cursor", "agents", (Split-Path $a -Leaf)))
  }
}

$eccParts = @($manifest.eccReference.workspaceTarget -split "[\\/]+" | Where-Object { $_ })
$eccDestRoot = Join-M4trixPath -Base $Workspace -Parts $eccParts
foreach ($e in $manifest.eccReference.optionalCopy) {
  Queue-Copy $e (Join-Path $eccDestRoot (Split-Path $e -Leaf))
}

$marker = $markerPath
$markerObj = [ordered]@{
  kit         = "m4trix"
  version     = $version
  installedAt = (Get-Date).ToString("o")
  kitRoot     = $KitRoot
  stacks      = @($stacks)
}
if ($preservedDeferred.Count -gt 0) {
  $markerObj["pendingStacksDeferred"] = @($preservedDeferred)
}
if ($preservedEnableNote) {
  $markerObj["stackEnableNote"] = $preservedEnableNote
}
$markerJson = $markerObj | ConvertTo-Json -Depth 6
$actions.Add("$(if (Test-Path $marker) {'overwrite'} else {'create'})`tMARKER`t->`t$marker") | Out-Null

$gitDirPresent = Test-Path (Join-Path $Workspace ".git")
if ($gitDirPresent) {
  $actions.Add("install`tbootstrap/git-hooks/commit-msg`t->`t.git/hooks/commit-msg (strip IDE trailers)") | Out-Null
} else {
  $actions.Add("skip`tcommit-msg hook`t->`tno .git in workspace") | Out-Null
}

if (-not $DryRun) {
  New-Item -ItemType Directory -Force -Path (Split-Path $marker) | Out-Null
  Set-Content -Path $marker -Value $markerJson -Encoding UTF8
  if ($gitDirPresent) {
    $null = Install-M4trixGitCommitMsgHook -Workspace $Workspace -KitRoot $KitRoot
  }
}

Write-Host ""
Write-Host "---- plan ----"
$actions | ForEach-Object { Write-Host $_ }
if ($DryRun) {
  Write-Host ""
  Write-Host "Dry-run only. Re-run without -DryRun to apply."
} else {
  Write-Host ""
  Write-Host "Applied."
}
