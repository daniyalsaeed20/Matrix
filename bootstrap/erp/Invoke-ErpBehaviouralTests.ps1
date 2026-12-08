#Requires -Version 5.1
param([string]$KitRoot = "")
$ErrorActionPreference = "Stop"
if (-not $KitRoot) { $KitRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot) }
. "$PSScriptRoot\ErpCommon.ps1"
$fixtures = Join-Path $PSScriptRoot "tests\fixtures"
$temp = Join-Path ([IO.Path]::GetTempPath()) ("m4trix-erp-tests-" + [guid]::NewGuid().ToString("n"))
New-Item -ItemType Directory -Path $temp -Force | Out-Null
$results = @()

function Test-Case([int]$Number, [string]$Name, [scriptblock]$Body, [string]$Mode = "fixture") {
  try {
    & $Body
    $script:results += [ordered]@{ scenario=$Number; name=$Name; mode=$Mode; status="PASS" }
  } catch {
    $script:results += [ordered]@{ scenario=$Number; name=$Name; mode=$Mode; status="FAIL"; detail=$_.Exception.Message }
  }
}
function Assert-True($Condition, [string]$Message) { if (-not $Condition) { throw $Message } }
function Assert-Throws([scriptblock]$Body, [string]$Message) {
  $threw = $false
  try { & $Body | Out-Null } catch { $threw = $true }
  if (-not $threw) { throw $Message }
}

try {
  Test-Case 1 "host OS is normalized" { Assert-True (@("windows","macos","linux") -contains (Get-ErpOS)) "Unknown OS" } "live"
  Test-Case 2 "simple semver accepts compatible" { Assert-True (Test-ErpSemver "1.90.0" ">=1.89") "Compatible version rejected" }
  Test-Case 3 "simple semver rejects incompatible" { Assert-True (-not (Test-ErpSemver "1.80.0" ">=1.89")) "Incompatible version accepted" }
  Test-Case 4 "trusted source accepted" { Assert-True (Test-ErpTrustedSource "winget:Rustlang.Rustup") "Trusted source rejected" }
  Test-Case 5 "untrusted source rejected" { Assert-True (-not (Test-ErpTrustedSource "https://example.invalid/install.ps1")) "Untrusted source accepted" }
  Test-Case 6 "approval metadata does not alter fingerprint" {
    $x = [pscustomobject]@{ approval=[pscustomobject]@{by=$null}; items=@([pscustomobject]@{id="x"}) }
    $a=Get-ErpFingerprint $x; $x.approval.by="captain"; Assert-True ($a -eq (Get-ErpFingerprint $x)) "Approval changed fingerprint"
  }

  $discoveryPath = Join-Path $temp "discovery.json"
  Test-Case 7 "fixture discovery is identified" {
    & "$PSScriptRoot\Invoke-EnvDiscover.ps1" -FixturePath (Join-Path $fixtures "inventory-ready.json") -OutputPath $discoveryPath | Out-Null
    $d=Get-Content $discoveryPath -Raw|ConvertFrom-Json; Assert-True ($d.mode -eq "fixture") "Mode was not fixture"
  }
  Test-Case 8 "discovery excludes secrets" {
    $d=Get-Content $discoveryPath -Raw|ConvertFrom-Json; Assert-True (-not $d.security.secretsCaptured -and -not $d.security.environmentVariableValuesCaptured) "Secret capture flag set"
  }

  $readyState=Join-Path $temp "ready.json"
  Test-Case 9 "compatible requirement is READY" {
    & "$PSScriptRoot\Invoke-EnvAssess.ps1" -KitRoot $KitRoot -PackIds nodejs -Scale module -InventoryPath (Join-Path $fixtures "inventory-ready.json") -OutputPath $readyState | Out-Null
    $s=Get-Content $readyState -Raw|ConvertFrom-Json; Assert-True ($s.requirements[0].status -eq "READY") "Expected READY"
  }
  $missingState=Join-Path $temp "missing.json"
  Test-Case 10 "missing requirement is MISSING" {
    & "$PSScriptRoot\Invoke-EnvAssess.ps1" -KitRoot $KitRoot -PackIds nodejs -Scale module -InventoryPath (Join-Path $fixtures "inventory-missing.json") -OutputPath $missingState | Out-Null
    $s=Get-Content $missingState -Raw|ConvertFrom-Json; Assert-True ($s.requirements[0].status -eq "MISSING") "Expected MISSING"
  }
  Test-Case 11 "old requirement is INCOMPATIBLE" {
    $p=Join-Path $temp "old.json"; & "$PSScriptRoot\Invoke-EnvAssess.ps1" -KitRoot $KitRoot -PackIds rust -Scale module -InventoryPath (Join-Path $fixtures "inventory-incompatible.json") -OutputPath $p | Out-Null
    $s=Get-Content $p -Raw|ConvertFrom-Json; Assert-True (@($s.requirements|Where-Object status -eq "INCOMPATIBLE").Count -ge 1) "Expected INCOMPATIBLE"
  }
  Test-Case 12 "patch assessment stays pack-scoped" {
    $p=Join-Path $temp "patch.json"; & "$PSScriptRoot\Invoke-EnvAssess.ps1" -KitRoot $KitRoot -PackIds nodejs -Scale patch -InventoryPath (Join-Path $fixtures "inventory-ready.json") -OutputPath $p | Out-Null
    $s=Get-Content $p -Raw|ConvertFrom-Json; Assert-True (($s.packIds -join ",") -eq "nodejs") "Patch scope expanded"
  }
  Test-Case 13 "project dependency remains project-scoped" {
    $p=Join-Path $temp "dep.json"; & "$PSScriptRoot\Invoke-EnvAssess.ps1" -KitRoot $KitRoot -PackIds tokio -Scale module -InventoryPath (Join-Path $fixtures "inventory-ready.json") -OutputPath $p | Out-Null
    $s=Get-Content $p -Raw|ConvertFrom-Json
    $planPath=Join-Path $temp "dep-machine-plan.json"; & "$PSScriptRoot\New-EnvInstallPlan.ps1" -EnvStatePath $p -OutputPath $planPath | Out-Null
    $plan=Get-Content $planPath -Raw|ConvertFrom-Json
    Assert-True ($s.requirements[0].scope -eq "project" -and @($plan.items).Count -eq 0) "Project dependency promoted to machine install"
  }
  Test-Case 14 "unsupported host is explicit" {
    $p=Join-Path $temp "unsupported.json"; & "$PSScriptRoot\Invoke-EnvAssess.ps1" -KitRoot $KitRoot -PackIds swift -Scale module -InventoryPath (Join-Path $fixtures "inventory-ready.json") -OutputPath $p | Out-Null
    $s=Get-Content $p -Raw|ConvertFrom-Json; Assert-True ($s.requirements[0].status -eq "UNSUPPORTED") "Expected UNSUPPORTED"
  }

  $machinePlan=Join-Path $temp "machine-plan.json"
  Test-Case 15 "machine plan contains exact trusted command" {
    & "$PSScriptRoot\New-EnvInstallPlan.ps1" -EnvStatePath $missingState -OutputPath $machinePlan | Out-Null
    $p=Get-Content $machinePlan -Raw|ConvertFrom-Json; Assert-True ($p.items.Count -eq 1 -and $p.items[0].source -like "winget:*") "Machine plan absent"
  }
  Test-Case 16 "untrusted plan method is refused" {
    $state=Get-Content $missingState -Raw|ConvertFrom-Json
    $state.requirements[0].requirement.install.methods[0].source="https://untrusted.invalid"
    $badState=Join-Path $temp "untrusted-state.json"; Write-ErpJson $state $badState
    $badPlan=Join-Path $temp "untrusted-plan.json"; & "$PSScriptRoot\New-EnvInstallPlan.ps1" -EnvStatePath $badState -OutputPath $badPlan | Out-Null
    $p=Get-Content $badPlan -Raw|ConvertFrom-Json; Assert-True ($p.items.Count -eq 0 -and $p.refused.Count -eq 1) "Untrusted source not refused"
  }
  Test-Case 17 "modified plan fingerprint is rejected" {
    $p=Get-Content $machinePlan -Raw|ConvertFrom-Json; $p.items[0].commands=@("Write-Output tampered")
    $path=Join-Path $temp "tampered.json"; Write-ErpJson $p $path
    Assert-Throws { & "$PSScriptRoot\Invoke-EnvProvision.ps1" -KitRoot $KitRoot -ApprovedPlanPath $path -CaptainApproved -DryRun } "Tampered plan executed"
  }
  Test-Case 18 "machine plan needs approval switch" {
    Assert-Throws { & "$PSScriptRoot\Invoke-EnvProvision.ps1" -KitRoot $KitRoot -ApprovedPlanPath $machinePlan -DryRun } "Missing approval switch accepted"
  }
  Test-Case 19 "machine plan needs separate approval record" {
    Assert-Throws { & "$PSScriptRoot\Invoke-EnvProvision.ps1" -KitRoot $KitRoot -ApprovedPlanPath $machinePlan -CaptainApproved -DryRun } "Missing ApprovalRecordPath accepted"
  }
  Test-Case 20 "scope changes are rejected" {
    $p=Get-Content $machinePlan -Raw|ConvertFrom-Json; $p.items[0].scope="project"; $p.planFingerprint=Get-ErpFingerprint $p
    $path=Join-Path $temp "scope-change.json"; Write-ErpJson $p $path
    Assert-Throws { & "$PSScriptRoot\Invoke-EnvProvision.ps1" -KitRoot $KitRoot -ApprovedPlanPath $path -ProjectLocalOnly -DryRun } "Scope change accepted"
  }
  $approvalRecordPath = Join-Path $temp "captain-approval.json"
  Test-Case 21 "approved machine dry-run is non-mutating" {
    $p=Get-Content $machinePlan -Raw|ConvertFrom-Json
    $fp = [string]$p.planFingerprint
    $rec = [ordered]@{ by="captain"; approvedAtUtc=[DateTime]::UtcNow.ToString("o"); planFingerprint=$fp; note="fixture dry-run only" }
    Write-ErpJson $rec $approvalRecordPath
    # Forged inline-only approval must still fail without ApprovalRecordPath — covered by 19.
    # Mismatched record fingerprint must fail:
    $badRecPath = Join-Path $temp "bad-approval.json"
    Write-ErpJson ([ordered]@{ by="captain"; approvedAtUtc=[DateTime]::UtcNow.ToString("o"); planFingerprint="deadbeef" }) $badRecPath
    Assert-Throws {
      & "$PSScriptRoot\Invoke-EnvProvision.ps1" -KitRoot $KitRoot -ApprovedPlanPath $machinePlan -CaptainApproved -ApprovalRecordPath $badRecPath -DryRun
    } "Mismatched approval fingerprint accepted"
    Assert-Throws {
      Write-ErpJson ([ordered]@{ by="agent"; approvedAtUtc=[DateTime]::UtcNow.ToString("o"); planFingerprint=$fp }) (Join-Path $temp "agent-approval.json")
      & "$PSScriptRoot\Invoke-EnvProvision.ps1" -KitRoot $KitRoot -ApprovedPlanPath $machinePlan -CaptainApproved -ApprovalRecordPath (Join-Path $temp "agent-approval.json") -DryRun
    } "Forged agent approval accepted"
    $out=& "$PSScriptRoot\Invoke-EnvProvision.ps1" -KitRoot $KitRoot -ApprovedPlanPath $machinePlan -CaptainApproved -ApprovalRecordPath $approvalRecordPath -DryRun
    Assert-True (($out -join "`n") -match "DRY-RUN") "Dry-run output absent"
  }
  Test-Case 22 "project-only rejects machine scope" {
    Assert-Throws { & "$PSScriptRoot\Invoke-EnvProvision.ps1" -KitRoot $KitRoot -ApprovedPlanPath $machinePlan -ProjectLocalOnly -DryRun } "Machine item accepted"
  }

  $fixtureKit=Join-Path $fixtures "kit"; $localState=Join-Path $temp "local-state.json"; $localPlan=Join-Path $temp "local-plan.json"
  Test-Case 23 "project-local discover-plan-provision e2e" {
    & "$PSScriptRoot\Invoke-EnvAssess.ps1" -KitRoot $fixtureKit -PackIds fixture -Scale module -InventoryPath (Join-Path $fixtures "inventory-missing.json") -OutputPath $localState | Out-Null
    & "$PSScriptRoot\New-EnvInstallPlan.ps1" -EnvStatePath $localState -OutputPath $localPlan -IncludeProjectLocal | Out-Null
    $p=Get-Content $localPlan -Raw|ConvertFrom-Json; Assert-True ($p.items.Count -eq 1) "Project plan absent"
    & "$PSScriptRoot\Invoke-EnvProvision.ps1" -KitRoot $fixtureKit -ApprovedPlanPath $localPlan -ProjectLocalOnly -WorkingDirectory $temp | Out-Null
  }
  Test-Case 24 "project-local operational verify e2e" {
    $verifyPath=Join-Path $temp "verify.json"
    & "$PSScriptRoot\Invoke-EnvVerify.ps1" -KitRoot $fixtureKit -PackIds fixture -OutputPath $verifyPath | Out-Null
    $v=Get-Content $verifyPath -Raw|ConvertFrom-Json; Assert-True ($v.ready -and $v.results[0].status -eq "READY") "Fixture verify failed"
  }
} finally {
  Remove-Item -LiteralPath $temp -Recurse -Force -ErrorAction SilentlyContinue
}
$failed=@($results|Where-Object status -eq "FAIL")
[ordered]@{ suite="ERP behavioural scenarios 1-24"; liveScenarios=@($results|Where-Object mode -eq "live").Count; fixtureScenarios=@($results|Where-Object mode -eq "fixture").Count; passed=24-$failed.Count; failed=$failed.Count; results=$results } | ConvertTo-Json -Depth 10
if ($failed.Count -gt 0) { exit 1 }
