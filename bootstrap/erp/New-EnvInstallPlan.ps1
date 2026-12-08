#Requires -Version 5.1
param(
  [Parameter(Mandatory=$true)][string]$EnvStatePath,
  [Parameter(Mandatory=$true)][string]$OutputPath,
  [switch]$IncludeProjectLocal
)
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\ErpCommon.ps1"
$state = Get-Content -LiteralPath $EnvStatePath -Raw -Encoding UTF8 | ConvertFrom-Json
$hostOS = [string](Get-ErpProp (Get-ErpProp $state "host") "os")
$items = @()
$refused = @()
foreach ($assessed in Get-ErpList (Get-ErpProp $state "requirements")) {
  if ((Get-ErpProp $assessed "status") -eq "READY") { continue }
  $scope = [string](Get-ErpProp $assessed "scope")
  if ($scope -ne "machine" -and -not $IncludeProjectLocal) { continue }
  $req = Get-ErpProp $assessed "requirement"
  $methods = Get-ErpList (Get-ErpProp (Get-ErpProp $req "install") "methods")
  $method = $methods | Where-Object {
    (Get-ErpList (Get-ErpProp $_ "os")) -contains $hostOS -and
    [string](Get-ErpProp $_ "scope") -eq $scope
  } | Select-Object -First 1
  if ($null -eq $method) { continue }
  $source = [string](Get-ErpProp $method "source")
  if (-not (Test-ErpTrustedSource $source)) {
    $refused += [ordered]@{ id = Get-ErpProp $assessed "id"; source = $source; reason = "Untrusted source" }
    continue
  }
  $items += [ordered]@{
    packId = Get-ErpProp $assessed "packId"; requirementId = Get-ErpProp $assessed "id"
    scope = $scope; methodId = Get-ErpProp $method "id"; source = $source
    commands = @(Get-ErpList (Get-ErpProp $method "commands"))
    privilege = Get-ErpProp $method "privilege"; restart = [bool](Get-ErpProp $method "restart" $false)
  }
}
$plan = [ordered]@{
  schemaVersion = "1.0.0"; createdAtUtc = [DateTime]::UtcNow.ToString("o")
  host = Get-ErpProp $state "host"; envStatePath = (Resolve-Path $EnvStatePath).Path
  approval = [ordered]@{ by = $null; approvedAtUtc = $null }
  items = $items; refused = $refused
}
$plan.planFingerprint = Get-ErpFingerprint $plan
Write-ErpJson $plan $OutputPath
$plan
