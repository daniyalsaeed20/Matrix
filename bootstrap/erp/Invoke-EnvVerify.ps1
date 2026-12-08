#Requires -Version 5.1
param(
  [Parameter(Mandatory=$true)][string]$KitRoot,
  [Parameter(Mandatory=$true)][string[]]$PackIds,
  [string]$OutputPath = ""
)
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\ErpCommon.ps1"
$hostOS = Get-ErpOS
$results = @()
$failed = $false
foreach ($packId in ($PackIds | Select-Object -Unique)) {
  $path = Join-Path $KitRoot ("stacks\packs\" + $packId + "\manifest.json")
  $manifest = Get-Content -LiteralPath $path -Raw -Encoding UTF8 | ConvertFrom-Json
  $envBlock = Get-ErpProp $manifest "environment"
  $unsupported = Get-ErpList (Get-ErpProp $envBlock "unsupportedOn") | Where-Object { (Get-ErpProp $_ "os") -eq $hostOS } | Select-Object -First 1
  foreach ($bucket in @("required", "optional")) {
    foreach ($req in Get-ErpList (Get-ErpProp $envBlock $bucket)) {
      if ($unsupported -or ((Get-ErpList (Get-ErpProp $req "os")).Count -gt 0 -and (Get-ErpList (Get-ErpProp $req "os")) -notcontains $hostOS)) {
        $status = "UNSUPPORTED"
        if ($bucket -eq "required") { $failed = $true }
        $results += [ordered]@{ packId=$packId; id=Get-ErpProp $req "id"; required=($bucket -eq "required"); status=$status; commands=@() }
        continue
      }
      if ((Get-ErpProp $req "kind") -eq "projectDependency") {
        $results += [ordered]@{ packId=$packId; id=Get-ErpProp $req "id"; required=($bucket -eq "required"); status="READY"; commands=@() }
        continue
      }
      $commandResults = @(); $ok = $true
      $commands = @((Get-ErpList (Get-ErpProp (Get-ErpProp $req "verify") "commands")) + (Get-ErpList (Get-ErpProp (Get-ErpProp $req "verify") "smoke")))
      foreach ($command in $commands) {
        try {
          $global:LASTEXITCODE = 0
          $text = (& ([scriptblock]::Create([string]$command)) 2>&1 | Out-String).Trim()
          $code = $LASTEXITCODE
          if ($code -ne 0) { $ok = $false }
          $commandResults += [ordered]@{ command=$command; exitCode=$code; summary=($text -split "`r?`n")[0] }
        } catch {
          $ok = $false
          $commandResults += [ordered]@{ command=$command; exitCode=1; summary=$_.Exception.Message }
        }
      }
      $status = if ($ok) { "READY" } elseif ($bucket -eq "optional") { "OPTIONAL" } else { "MISCONFIGURED" }
      if (-not $ok -and $bucket -eq "required") { $failed = $true }
      $results += [ordered]@{ packId=$packId; id=Get-ErpProp $req "id"; required=($bucket -eq "required"); status=$status; commands=$commandResults }
    }
  }
}
$report = [ordered]@{ schemaVersion="1.0.0"; verifiedAtUtc=[DateTime]::UtcNow.ToString("o"); mode="live"; ready=(-not $failed); results=$results }
if ($OutputPath) { Write-ErpJson $report $OutputPath }
$report | ConvertTo-Json -Depth 20
if ($failed) { exit 1 }
