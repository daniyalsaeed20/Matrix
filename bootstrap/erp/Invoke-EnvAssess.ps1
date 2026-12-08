#Requires -Version 5.1
param(
  [Parameter(Mandatory=$true)][string]$KitRoot,
  [string[]]$PackIds = @(),
  [string]$Workspace = "",
  [ValidateSet("product","module","patch")][string]$Scale = "module",
  [string]$InventoryPath = "",
  [string]$OutputPath = ""
)
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\ErpCommon.ps1"

if ($PackIds.Count -eq 0 -and $Workspace) {
  $taskPath = Join-Path $Workspace "docs\sdlc\ACTIVE_TASK.json"
  if (Test-Path -LiteralPath $taskPath) {
    $task = Get-Content -LiteralPath $taskPath -Raw -Encoding UTF8 | ConvertFrom-Json
    $stacks = Get-ErpProp $task "stacks"
    $PackIds = @((Get-ErpList (Get-ErpProp $stacks "enabled")) + (Get-ErpList (Get-ErpProp $stacks "detected")) | Select-Object -Unique)
  }
}
if ($PackIds.Count -eq 0) { throw "No pack ids supplied or found in workspace ACTIVE_TASK.json." }
if ($Scale -eq "patch" -and $PackIds.Count -eq 0) { throw "Patch assessment requires explicit PackIds." }

if (-not $InventoryPath) {
  $InventoryPath = Join-Path ([IO.Path]::GetTempPath()) ("m4trix-erp-inventory-" + [guid]::NewGuid().ToString("n") + ".json")
  & "$PSScriptRoot\Invoke-EnvDiscover.ps1" -OutputPath $InventoryPath | Out-Null
}
$inventory = Get-Content -LiteralPath $InventoryPath -Raw -Encoding UTF8 | ConvertFrom-Json
$hostInfo = Get-ErpProp $inventory "host"
$hostOS = [string](Get-ErpProp $hostInfo "os")
$hostArch = [string](Get-ErpProp $hostInfo "arch")
$toolMap = @{}
foreach ($tool in Get-ErpList (Get-ErpProp $inventory "tools")) { $toolMap[[string](Get-ErpProp $tool "id")] = $tool }

$items = @()
foreach ($packId in ($PackIds | Select-Object -Unique)) {
  $manifestPath = Join-Path $KitRoot ("stacks\packs\" + $packId + "\manifest.json")
  if (-not (Test-Path -LiteralPath $manifestPath)) { throw "Unknown pack '$packId'." }
  $manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
  $environment = Get-ErpProp $manifest "environment"
  if ($null -eq $environment) { continue }
  $unsupported = Get-ErpList (Get-ErpProp $environment "unsupportedOn") | Where-Object { (Get-ErpProp $_ "os") -eq $hostOS } | Select-Object -First 1
  foreach ($bucket in @("required", "optional")) {
    foreach ($req in Get-ErpList (Get-ErpProp $environment $bucket)) {
      $id = [string](Get-ErpProp $req "id")
      $kind = [string](Get-ErpProp $req "kind")
      $scope = [string](Get-ErpProp $req "scope")
      $supportedOS = @(Get-ErpList (Get-ErpProp $req "os"))
      $supportedArch = @(Get-ErpList (Get-ErpProp $req "arch"))
      $status = "UNKNOWN"; $reason = "No conclusive probe result."
      $tool = if ($toolMap.ContainsKey($id)) { $toolMap[$id] } else { $null }
      if ($unsupported) {
        $status = "UNSUPPORTED"; $reason = [string](Get-ErpProp $unsupported "reason")
      } elseif ($supportedOS.Count -gt 0 -and $supportedOS -notcontains $hostOS) {
        $status = "UNSUPPORTED"; $reason = "Requirement does not support host OS '$hostOS'."
      } elseif ($supportedArch.Count -gt 0 -and $supportedArch -notcontains $hostArch) {
        $status = "UNSUPPORTED"; $reason = "Requirement does not support host architecture '$hostArch'."
      } elseif ($null -eq $tool) {
        $status = if ($bucket -eq "optional") { "OPTIONAL" } else { "UNKNOWN" }
        $reason = "No inventory adapter exists for '$id'."
      } elseif (-not [bool](Get-ErpProp $tool "found" $false)) {
        $hints = @(Get-ErpList (Get-ErpProp (Get-ErpProp $req "detect") "pathHints"))
        $hintFound = @($hints | Where-Object { Test-Path -LiteralPath ([Environment]::ExpandEnvironmentVariables([string]$_)) }).Count -gt 0
        if ($hintFound) { $status = "MISCONFIGURED"; $reason = "Installation path exists but command is not available on PATH." }
        else { $status = if ($bucket -eq "optional") { "OPTIONAL" } else { "MISSING" }; $reason = "Command was not found." }
      } else {
        $version = [string](Get-ErpProp $tool "version")
        $range = [string](Get-ErpProp $req "semverRange")
        if ($range -and -not (Test-ErpSemver $version $range)) {
          $status = "INCOMPATIBLE"; $reason = "Detected version '$version' does not satisfy '$range'."
        } elseif ((Get-ErpProp $tool "probeExitCode") -ne 0) {
          $status = "MISCONFIGURED"; $reason = "Probe command failed."
        } else { $status = "READY"; $reason = "Detected and compatible." }
      }
      $items += [ordered]@{
        packId = $packId; id = $id; kind = $kind; scope = $scope
        required = ($bucket -eq "required"); status = $status; reason = $reason
        detectedVersion = if ($null -ne $tool) { Get-ErpProp $tool "version" } else { $null }
        semverRange = Get-ErpProp $req "semverRange"
        requirement = $req
      }
    }
  }
}
$blocking = @($items | Where-Object { $_.required -and $_.status -notin @("READY") }).Count
$state = [ordered]@{
  schemaVersion = "1.0.0"; assessedAtUtc = [DateTime]::UtcNow.ToString("o")
  mode = [string](Get-ErpProp $inventory "mode" "live"); scale = $Scale
  host = $hostInfo; packIds = @($PackIds); summary = [ordered]@{ ready = ($blocking -eq 0); blocking = $blocking }
  requirements = $items; security = [ordered]@{ secretsCaptured = $false }
}
if (-not $OutputPath) {
  $base = if ($Workspace) { $Workspace } else { $KitRoot }
  $OutputPath = Join-Path $base "docs\sdlc\ENV_STATE.json"
}
Write-ErpJson $state $OutputPath
$state
