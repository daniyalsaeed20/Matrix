#Requires -Version 5.1
param(
  [Parameter(Mandatory=$true)][string]$KitRoot,
  [Parameter(Mandatory=$true)][string]$ApprovedPlanPath,
  [switch]$CaptainApproved,
  [switch]$ProjectLocalOnly,
  [switch]$DryRun,
  [string]$WorkingDirectory = "",
  # Separate captain approval record (not part of plan content fingerprint).
  # Required for machine-scope installs. Schema: by, approvedAtUtc, planFingerprint [, note].
  [string]$ApprovalRecordPath = ""
)
$ErrorActionPreference = "Stop"
. "$PSScriptRoot\ErpCommon.ps1"
$plan = Get-Content -LiteralPath $ApprovedPlanPath -Raw -Encoding UTF8 | ConvertFrom-Json
$stored = [string](Get-ErpProp $plan "planFingerprint")
$actual = Get-ErpFingerprint $plan
if (-not $stored -or $stored -ne $actual) { throw "Plan fingerprint mismatch; the approved plan was modified." }
$items = @(Get-ErpList (Get-ErpProp $plan "items"))
$hasMachine = @($items | Where-Object { (Get-ErpProp $_ "scope") -eq "machine" }).Count -gt 0
if ($ProjectLocalOnly -and $hasMachine) { throw "ProjectLocalOnly rejects plans containing machine-scope items." }
if ($hasMachine) {
  if (-not $CaptainApproved) { throw "Machine provisioning requires -CaptainApproved." }
  if ([string]::IsNullOrWhiteSpace($ApprovalRecordPath) -or -not (Test-Path -LiteralPath $ApprovalRecordPath -PathType Leaf)) {
    throw "Machine provisioning requires -ApprovalRecordPath (separate captain approval file bound to planFingerprint)."
  }
  $approvalRecord = Get-Content -LiteralPath $ApprovalRecordPath -Raw -Encoding UTF8 | ConvertFrom-Json
  $by = [string](Get-ErpProp $approvalRecord "by")
  $at = [string](Get-ErpProp $approvalRecord "approvedAtUtc")
  if ([string]::IsNullOrWhiteSpace($at)) { $at = [string](Get-ErpProp $approvalRecord "at") }
  $approvedFp = [string](Get-ErpProp $approvalRecord "planFingerprint")
  if ($by -ne "captain") { throw "Approval record must have by=captain (forged/self-approve rejected)." }
  if ([string]::IsNullOrWhiteSpace($at)) { throw "Approval record missing approvedAtUtc." }
  if ($approvedFp -ne $actual) { throw "Approval record planFingerprint mismatch (stale or forged binding)." }
  # If plan also embeds approval metadata, it must not contradict the separate record.
  $embedded = Get-ErpProp $plan "approval"
  if ($null -ne $embedded) {
    $embBy = [string](Get-ErpProp $embedded "by")
    $embFp = [string](Get-ErpProp $embedded "planFingerprint")
    if (-not [string]::IsNullOrWhiteSpace($embBy) -and $embBy -ne "captain") {
      throw "Plan embedded approval.by must be captain when present."
    }
    if (-not [string]::IsNullOrWhiteSpace($embFp) -and $embFp -ne $actual) {
      throw "Plan embedded approval.planFingerprint mismatches plan content fingerprint."
    }
  }
}
foreach ($item in $items) {
  $packId = [string](Get-ErpProp $item "packId")
  $manifestPath = Join-Path $KitRoot ("stacks\packs\" + $packId + "\manifest.json")
  if (-not (Test-Path -LiteralPath $manifestPath)) { throw "Cannot bind plan to live pack '$packId'." }
  $manifest = Get-Content -LiteralPath $manifestPath -Raw -Encoding UTF8 | ConvertFrom-Json
  $environment = Get-ErpProp $manifest "environment"
  $allRequirements = @(Get-ErpList (Get-ErpProp $environment "required")) + @(Get-ErpList (Get-ErpProp $environment "optional"))
  $req = $allRequirements |
    Where-Object { (Get-ErpProp $_ "id") -eq (Get-ErpProp $item "requirementId") } | Select-Object -First 1
  if ($null -eq $req) { throw "Requirement binding no longer exists for '$packId/$($item.requirementId)'." }
  if ((Get-ErpProp $req "scope") -ne (Get-ErpProp $item "scope")) { throw "Scope changed after planning." }
  $method = Get-ErpList (Get-ErpProp (Get-ErpProp $req "install") "methods") |
    Where-Object { (Get-ErpProp $_ "id") -eq (Get-ErpProp $item "methodId") } | Select-Object -First 1
  if ($null -eq $method) { throw "Install method binding no longer exists." }
  if ((Get-ErpProp $method "source") -ne (Get-ErpProp $item "source")) { throw "Install source changed after planning." }
  $expected = @(Get-ErpList (Get-ErpProp $method "commands"))
  $planned = @(Get-ErpList (Get-ErpProp $item "commands"))
  if (($expected -join "`n") -ne ($planned -join "`n")) { throw "Install commands changed after planning." }
  if (-not (Test-ErpTrustedSource ([string](Get-ErpProp $item "source")))) { throw "Untrusted source refused." }
  foreach ($command in $planned) {
    if ($DryRun) { Write-Output "DRY-RUN [$($item.scope)] $command" }
    else { Invoke-ErpCommand -Command $command -Source ([string](Get-ErpProp $item "source")) -WorkingDirectory $WorkingDirectory }
  }
}
Write-Output "ERP provisioning completed. dryRun=$([bool]$DryRun) items=$($items.Count)"
