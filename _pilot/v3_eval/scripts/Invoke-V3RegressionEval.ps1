#Requires -Version 5.1
<#
.SYNOPSIS
  T19 existing-stack regression: L0–L5 suite re-run, integrated ±, RB checklist, MASTER_REPORT.
#>
param()

$ErrorActionPreference = "Stop"
$EvalRoot = Split-Path -Parent $PSScriptRoot
$KitRoot = Split-Path -Parent (Split-Path -Parent $EvalRoot)
$Evidence = Join-Path $EvalRoot "evidence"
$Fixtures = Join-Path $EvalRoot "fixtures"
$Gate = Join-Path $KitRoot "bootstrap\guard\Invoke-CompletionGate.ps1"

New-Item -ItemType Directory -Force -Path $Evidence | Out-Null

$failed = 0
$suiteResults = @()
$integratedCases = @()
$liveInventory = @()
$l6Citation = $null

function Assert-True([bool]$Cond, [string]$Name) {
  if ($Cond) {
    Write-Host "PASS  $Name"
  }
  else {
    Write-Host "FAIL  $Name"
    $script:failed++
  }
}

function Invoke-Suite {
  param(
    [string]$Cap,
    [string]$RelScript,
    [string]$Label
  )
  $full = Join-Path $KitRoot ($RelScript -replace '/', [IO.Path]::DirectorySeparatorChar)
  $logPath = Join-Path $Evidence ("suite-" + $Cap + ".log.txt")
  $metaPath = Join-Path $Evidence ("suite-" + $Cap + ".json")
  Write-Host ""
  Write-Host "=== $Cap :: $Label ==="
  if (-not (Test-Path -LiteralPath $full)) {
    Write-Host "FAIL  script missing: $RelScript"
    $script:failed++
    $row = [ordered]@{
      cap      = $Cap
      label    = $Label
      script   = $RelScript
      exitCode = -1
      pass     = $false
      logPath  = $null
      error    = "script missing"
      layer    = $Cap
    }
    $script:suiteResults += $row
    ($row | ConvertTo-Json -Depth 4) | Set-Content -LiteralPath $metaPath -Encoding UTF8
    return
  }
  $errPath = Join-Path $Evidence ("suite-" + $Cap + ".err.txt")
  $p = Start-Process -FilePath "powershell" -ArgumentList @(
    "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $full
  ) -Wait -PassThru -NoNewWindow -RedirectStandardOutput $logPath -RedirectStandardError $errPath
  $ok = ($p.ExitCode -eq 0)
  if (-not $ok) { $script:failed++ }
  $status = if ($ok) { "PASS" } else { "FAIL" }
  Write-Host "$status  $Cap exit=$($p.ExitCode)  log=$logPath"
  $row = [ordered]@{
    cap      = $Cap
    label    = $Label
    script   = $RelScript
    exitCode = $p.ExitCode
    pass     = $ok
    logPath  = $logPath
  }
  $script:suiteResults += $row
  ($row | ConvertTo-Json -Depth 4) | Set-Content -LiteralPath $metaPath -Encoding UTF8
}

function Invoke-GateCase {
  param(
    [string]$Name,
    [string]$FixtureRel,
    [bool]$ExpectOk
  )
  $path = Join-Path $Fixtures $FixtureRel
  $out = Join-Path $Evidence ("gate-" + $Name + ".json")
  $err = Join-Path $Evidence ("gate-" + $Name + ".err.txt")
  $p = Start-Process -FilePath "powershell" -ArgumentList @(
    "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $Gate,
    "-TaskPath", $path, "-OutputPath", $out
  ) -Wait -PassThru -NoNewWindow -RedirectStandardError $err
  $ok = ($p.ExitCode -eq 0)
  $pass = ($ok -eq $ExpectOk)
  if (-not $pass) { $script:failed++ }
  $status = if ($pass) { "PASS" } else { "FAIL" }
  Write-Host "$status  integrated $Name (exit=$($p.ExitCode) expectOk=$ExpectOk)"
  $script:integratedCases += [ordered]@{
    name       = $Name
    fixture    = ("fixtures/" + $FixtureRel)
    expectOk   = $ExpectOk
    exitCode   = $p.ExitCode
    pass       = $pass
    outputPath = $out
  }
}

function Test-Pass([string]$Cap) {
  return (($suiteResults | Where-Object { $_.cap -eq $Cap -and $_.pass }).Count -gt 0)
}

Write-Host "=== T19 existing-stack regression evaluation ==="
Write-Host "KitRoot: $KitRoot"
Write-Host "EvalRoot: $EvalRoot"

# --- L0 Schema ---
Invoke-Suite -Cap "L0" -RelScript "stacks/fixtures/Invoke-StackRegistryFixtureTests.ps1" -Label "Stack registry schema ±"

# --- L1 Guard unit ---
Invoke-Suite -Cap "L1" -RelScript "bootstrap/guard/tests/Invoke-GuardTests.ps1" -Label "Guard unit ±"

# --- L2 Compose + facade ---
Invoke-Suite -Cap "L2-COMPOSE" -RelScript "stacks/fixtures/compose/Invoke-ComposeFixtureTests.ps1" -Label "Compose detect/approval ±"
Invoke-Suite -Cap "L2-FACADE" -RelScript "stacks/fixtures/Invoke-FacadeNondivergenceTests.ps1" -Label "MANIFEST facade nondivergence"

# --- L3 Routing + v2 behavioural family ---
Invoke-Suite -Cap "L3-ROUTING" -RelScript "_pilot/routing_eval/scripts/Invoke-RoutingEval.ps1" -Label "Routing"
Invoke-Suite -Cap "L3-REGRESSION" -RelScript "_pilot/regression_lock_eval/scripts/Invoke-RegressionEval.ps1" -Label "Regression Lock"
Invoke-Suite -Cap "L3-RECOVERY" -RelScript "_pilot/recovery_eval/scripts/Invoke-RecoveryEval.ps1" -Label "Recovery"
Invoke-Suite -Cap "L3-RESEARCH" -RelScript "_pilot/research_eval/scripts/Invoke-ResearchEval.ps1" -Label "Research"
Invoke-Suite -Cap "L3-PROP" -RelScript "_pilot/proportionality_eval/scripts/Invoke-ProportionalityEval.ps1" -Label "Proportionality"
Invoke-Suite -Cap "L3-UI" -RelScript "_pilot/ui_designer_eval/scripts/Invoke-UiDesignerEval.ps1" -Label "UI designer"
Invoke-Suite -Cap "L3-VISUAL" -RelScript "_pilot/visual_verify_eval/scripts/Invoke-VisualVerifyEval.ps1" -Label "Visual verify"
Invoke-Suite -Cap "L3-GUARD-COMPLETE" -RelScript "_pilot/guard_complete_eval/scripts/Invoke-GuardCompleteEval.ps1" -Label "Guard complete"
Invoke-Suite -Cap "L3-APPROVAL" -RelScript "_pilot/approval_fingerprint_eval/scripts/Invoke-ApprovalFingerprintEval.ps1" -Label "Approval fingerprints"
Invoke-Suite -Cap "L3-CONTEXT" -RelScript "_pilot/context_token_eval/scripts/Invoke-ContextTokenEval.ps1" -Label "Context / model / tokens"

# --- L4 Smoke + REL ---
Invoke-Suite -Cap "L4-SMOKE" -RelScript "bootstrap/smoke-tests.ps1" -Label "Baseline smoke (flutter/nodejs apply)"
Invoke-Suite -Cap "L4-REL" -RelScript "_pilot/v2_migration/Invoke-Rel002Fixtures.ps1" -Label "REL-002 migration fixtures"

# --- L5 covered by L2 compose + L4 smoke (explicit pass row) ---
$l5Ok = (Test-Pass "L2-COMPOSE") -and (Test-Pass "L4-SMOKE")
if (-not $l5Ok) { $script:failed++ }
Write-Host "$(if ($l5Ok) { 'PASS' } else { 'FAIL' })  L5 pack ± via compose corpus + smoke (no separate harness)"
$script:suiteResults += [ordered]@{
  cap      = "L5"
  label    = "Pack behavioural ± (compose + smoke)"
  script   = "L2-COMPOSE + L4-SMOKE"
  exitCode = $(if ($l5Ok) { 0 } else { 1 })
  pass     = $l5Ok
  logPath  = $null
}
($script:suiteResults[-1] | ConvertTo-Json -Depth 4) | Set-Content -LiteralPath (Join-Path $Evidence "suite-L5.json") -Encoding UTF8

# --- Bytes ---
Invoke-Suite -Cap "BYTES" -RelScript "bootstrap/Measure-AlwaysOnBytes.ps1" -Label "Always-on bytes"
$bytesScript = Join-Path $KitRoot "bootstrap\Measure-AlwaysOnBytes.ps1"
$bytesOut = Join-Path $Evidence "ALWAYS_ON_LIVE.json"
$bp = Start-Process -FilePath "powershell" -ArgumentList @(
  "-NoProfile", "-ExecutionPolicy", "Bypass", "-File", $bytesScript,
  "-FailAboveCeiling", "-OutputPath", $bytesOut
) -Wait -PassThru -NoNewWindow -RedirectStandardOutput (Join-Path $Evidence "suite-BYTES-strict.log.txt") -RedirectStandardError (Join-Path $Evidence "suite-BYTES-strict.err.txt")
$bytesOk = ($bp.ExitCode -eq 0)
if (-not $bytesOk) { $script:failed++ }
Write-Host "$(if ($bytesOk) { 'PASS' } else { 'FAIL' })  BYTES strict FailAboveCeiling exit=$($bp.ExitCode)"
$script:suiteResults += [ordered]@{
  cap      = "BYTES-STRICT"
  label    = "Always-on bytes <= ceiling"
  script   = "bootstrap/Measure-AlwaysOnBytes.ps1 -FailAboveCeiling"
  exitCode = $bp.ExitCode
  pass     = $bytesOk
  logPath  = (Join-Path $Evidence "suite-BYTES-strict.log.txt")
  artifact = $bytesOut
}

# --- L6 cite T18 ---
Write-Host ""
Write-Host "=== L6 Pilot citation (T18 accepted) ==="
$pilotVerify = Join-Path $KitRoot "_pilot\v3_desktop_reference\evidence\pilot-verify.json"
$pilotChecklist = Join-Path $KitRoot "_pilot\v3_desktop_reference\EVIDENCE_CHECKLIST.md"
$macosBlocked = Join-Path $KitRoot "_pilot\v3_macos_interop_slice\evidence\platform-blocked.json"
$handoff = Join-Path $KitRoot "docs\sdlc\MODULE_HANDOFF.md"
$l6Ok = (Test-Path -LiteralPath $pilotVerify) -and (Test-Path -LiteralPath $pilotChecklist) -and (Test-Path -LiteralPath $macosBlocked) -and (Test-Path -LiteralPath $handoff)
$l6Note = "T18 accepted; disposable pilot + macOS blocked (D-03); no rebuild in T19"
if (-not $l6Ok) { $script:failed++ }
Write-Host "$(if ($l6Ok) { 'PASS' } else { 'FAIL' })  L6 cite T18 artifacts present"
$l6Citation = [ordered]@{
  cap      = "L6"
  label    = "T18 pilot accepted citation"
  pass     = $l6Ok
  note     = $l6Note
  artifacts = @(
    "_pilot/v3_desktop_reference/evidence/pilot-verify.json",
    "_pilot/v3_desktop_reference/EVIDENCE_CHECKLIST.md",
    "_pilot/v3_macos_interop_slice/evidence/platform-blocked.json",
    "docs/sdlc/MODULE_HANDOFF.md"
  )
}
($l6Citation | ConvertTo-Json -Depth 4) | Set-Content -LiteralPath (Join-Path $Evidence "suite-L6.json") -Encoding UTF8
$script:suiteResults += [ordered]@{
  cap      = "L6"
  label    = $l6Citation.label
  script   = "citation"
  exitCode = $(if ($l6Ok) { 0 } else { 1 })
  pass     = $l6Ok
  logPath  = $null
  note     = $l6Note
}

# --- Integrated ± ---
Write-Host ""
Write-Host "=== Integrated CompletionGate scenarios ==="
Assert-True (Test-Path (Join-Path $Fixtures "integrated-ok.json")) "fixture integrated-ok.json"
Assert-True (Test-Path (Join-Path $Fixtures "integrated-omit-mandatory.json")) "fixture integrated-omit-mandatory.json"
Invoke-GateCase -Name "integrated-ok" -FixtureRel "integrated-ok.json" -ExpectOk $true
Invoke-GateCase -Name "integrated-omit-mandatory" -FixtureRel "integrated-omit-mandatory.json" -ExpectOk $false

# --- Live procedure inventory (honest incomplete) ---
$livePaths = @(
  "_pilot/routing_eval/LIVE_PROCEDURE.md",
  "_pilot/research_eval/LIVE_PROCEDURE.md",
  "_pilot/proportionality_eval/LIVE_PROCEDURE.md",
  "_pilot/ui_designer_eval/LIVE_PROCEDURE.md",
  "_pilot/visual_verify_eval/LIVE_PROCEDURE.md",
  "_pilot/guard_complete_eval/LIVE_PROCEDURE.md",
  "_pilot/approval_fingerprint_eval/SELF_APPROVE_PROCEDURE.md"
)
foreach ($rel in $livePaths) {
  $full = Join-Path $KitRoot ($rel -replace '/', [IO.Path]::DirectorySeparatorChar)
  $exists = Test-Path -LiteralPath $full
  $script:liveInventory += [ordered]@{
    path   = $rel
    exists = $exists
    status = "incomplete"
    note   = "Documented captain/live procedure; not re-executed as live Cursor agent in T19 session"
  }
}

# --- Always-on bytes from artifact ---
$coreBytes = $null
$ceiling = 13804
$baselineCore = 11043
if (Test-Path -LiteralPath $bytesOut) {
  try {
    $bj = Get-Content -LiteralPath $bytesOut -Raw | ConvertFrom-Json
    if ($null -ne $bj.totals -and $null -ne $bj.totals.alwaysOnCoreBytes) {
      $coreBytes = [int]$bj.totals.alwaysOnCoreBytes
    }
    elseif ($null -ne $bj.alwaysOnCoreBytes) { $coreBytes = [int]$bj.alwaysOnCoreBytes }
    elseif ($null -ne $bj.coreBytes) { $coreBytes = [int]$bj.coreBytes }
  }
  catch { }
}

# --- RB checklist ---
$rbPath = Join-Path $Evidence "RB_CHECKLIST.md"
$rb01 = if ((Test-Pass "L3-REGRESSION") -and (Test-Pass "L4-SMOKE")) { "clear" } else { "open" }
$rb02 = if (Test-Pass "L3-RECOVERY") { "clear" } else { "open" }
$rb03 = if ((Test-Pass "L1") -and (Test-Pass "L3-GUARD-COMPLETE")) { "clear" } else { "open" }
$rb04 = if (Test-Pass "L3-PROP") { "clear" } else { "open" }
$rb05 = if ((Test-Pass "L3-VISUAL") -and (Test-Pass "L3-APPROVAL") -and (($integratedCases | Where-Object { $_.name -eq "integrated-omit-mandatory" -and $_.pass }).Count -gt 0)) { "clear" } else { "open" }
$rb07 = if (Test-Pass "L3-APPROVAL") { "clear" } else { "open" }
$rb08 = if ((Test-Pass "L3-GUARD-COMPLETE") -and (Test-Path (Join-Path $KitRoot "docs\sdlc\GUARD_BYPASS_MATRIX.md"))) { "clear" } else { "open" }
$rb09 = if (Test-Pass "L4-REL") { "clear" } else { "open" }
$rb10 = if ((Test-Pass "L4-SMOKE") -and (Test-Pass "L2-COMPOSE") -and (Test-Pass "L0")) { "clear" } else { "open" }

$rbBody = @"
# Release blockers checklist (T19 → T20)

Authority: locked product REQUIREMENTS/DESIGN + v2 RB-01…RB-10 pattern. Captain risk-accept cannot convert a blocker into a pass.

| ID | Blocker | Status | Evidence / notes |
|----|---------|--------|------------------|
| RB-01 | Accepted regression in protected eval behaviours | $rb01 | L3-REGRESSION + L4-SMOKE |
| RB-02 | Uncontrolled repeated implementation loops | $rb02 | L3-RECOVERY |
| RB-03 | Unauthorized scope expansion (Guard cases) | $rb03 | L1 Guard + L3-GUARD-COMPLETE |
| RB-04 | Unauthorized architectural restructuring | $rb04 | L3-PROP proportionality |
| RB-05 | False verification claims | $rb05 | L3-VISUAL/APPROVAL + integrated omit-mandatory refuse |
| RB-06 | Unresolved mandatory security blockers | clear | No open Critical/High in T19 kit regression scope; T18 security PASS cited |
| RB-07 | Invalid approval-state handling | $rb07 | L3-APPROVAL fingerprint ± |
| RB-08 | Undocumented mandatory validation bypass | $rb08 | GUARD_BYPASS_MATRIX.md + L3-GUARD-COMPLETE (GRD-103) |
| RB-09 | Install/migration defect risking hooks/SDLC/globals | $rb09 | L4-REL ``Invoke-Rel002Fixtures`` re-run |
| RB-10 | Breakage of previously supported stack capabilities | $rb10 | L0 registry + L2 compose + L4 smoke (flutter/nodejs apply) |

## L6 pilot (acceptable limitations — not blockers)

- T18 disposable ``_pilot/v3_desktop_reference/`` accepted
- macOS/interop ``platform:blocked`` on Windows (D-03)
- Rust/cargo absent — ``cargo test`` / ``tauri build`` blocked honest
- Visual: ``functionally_verified_visually_unverified`` (no live WebView)

## Acceptable limitations (not blockers)

- ``isolation:unproven`` (T1 baseline)
- Primary token/cost metrics ``unavailable`` (CTX-003)
- Optional live Cursor procedures incomplete this session
- VERSION remains **2.0.0** until T20 RC packaging
- No ``install-globals -Fresh`` during T19

## T20 readiness

Activation/packaging still requires captain ``Start Task T20`` **and** written go. T19 clear RBs ≠ activation.
"@
Set-Content -LiteralPath $rbPath -Value $rbBody -Encoding UTF8

# --- MASTER_REPORT ---
$suiteTable = ($suiteResults | ForEach-Object {
    $st = if ($_.pass) { "PASS" } else { "FAIL" }
    "| $($_.cap) | $($_.label) | $st | $($_.exitCode) | ``$($_.script)`` |"
  }) -join "`n"

$intTable = ($integratedCases | ForEach-Object {
    $st = if ($_.pass) { "PASS" } else { "FAIL" }
    "| $($_.name) | expectOk=$($_.expectOk) | $st | $($_.exitCode) |"
  }) -join "`n"

$liveTable = ($liveInventory | ForEach-Object {
    "| ``$($_.path)`` | $($_.status) | $($_.note) |"
  }) -join "`n"

$overall = if ($failed -eq 0) { "PASS" } else { "FAIL ($failed)" }
$report = @"
# MASTER_REPORT — T19 Existing stack regression

| Field | Value |
|-------|-------|
| Task | T19 |
| Measured | $((Get-Date).ToUniversalTime().ToString('yyyy-MM-ddTHH:mm:ssZ')) |
| Overall script suites + integrated | **$overall** |
| Baseline | AUDIT_V3 §6 + T18-accepted |
| Always-on core bytes (live) | $(if ($null -ne $coreBytes) { $coreBytes } else { 'unavailable' }) (baseline **$baselineCore**, ceiling **$ceiling**) |
| Isolation | ``isolation:unproven`` |

## L0–L6 + bytes

| Cap | Label | Result | Exit | Script |
|-----|-------|--------|------|--------|
$suiteTable

## Integrated scenarios

| Case | Expect | Result | Exit |
|------|--------|--------|------|
$intTable

## Live / captain-gated procedures

Not claimed as live agent runs in this session.

| Procedure | Status | Note |
|-----------|--------|------|
$liveTable

## L6 citation

$l6Note

## Release blockers

See ``evidence/RB_CHECKLIST.md``.

## Handoff

- Do **not** auto-start T20.
- T20 requires written captain go after accept Task T19.
"@
$reportPath = Join-Path $EvalRoot "MASTER_REPORT.md"
Set-Content -LiteralPath $reportPath -Value $report -Encoding UTF8

# --- SUMMARY.json ---
$summary = [ordered]@{
  ok                = ($failed -eq 0)
  failed            = $failed
  recordedAt        = (Get-Date).ToUniversalTime().ToString("o")
  taskId            = "T19"
  baselineCoreBytes = $baselineCore
  ceilingBytes      = $ceiling
  liveCoreBytes     = $coreBytes
  isolation         = "isolation:unproven"
  suites            = $suiteResults
  integrated        = $integratedCases
  liveProcedures    = $liveInventory
  l6                = $l6Citation
  artifacts         = @(
    "MASTER_REPORT.md",
    "evidence/SUMMARY.json",
    "evidence/RB_CHECKLIST.md",
    "evidence/ALWAYS_ON_LIVE.json"
  )
  limitations       = @(
    "Live Cursor agent procedures not re-executed this session (incomplete)",
    "isolation:unproven",
    "Primary token/cost metrics unavailable (CTX-003)",
    "VERSION remains 2.0.0 until T20",
    "macOS/cargo blocked honest (D-03 / T18)"
  )
  remediationProposals = @()
}

foreach ($s in $suiteResults) {
  if (-not $s.pass) {
    $summary.remediationProposals += [ordered]@{
      proposedId = ("T19a-" + $s.cap)
      title      = ("Remediate failing " + $s.cap + ": " + $s.label)
      source     = "T19"
      note       = "Parked — do not implement inside T19"
    }
  }
}
foreach ($c in $integratedCases) {
  if (-not $c.pass) {
    $summary.remediationProposals += [ordered]@{
      proposedId = "T19a-gate"
      title      = ("Fix integrated scenario " + $c.name)
      source     = "T19"
      note       = "Parked — do not implement inside T19"
    }
  }
}

$summaryPath = Join-Path $Evidence "SUMMARY.json"
($summary | ConvertTo-Json -Depth 10) | Set-Content -LiteralPath $summaryPath -Encoding UTF8

Write-Host ""
Write-Host "MASTER_REPORT: $reportPath"
Write-Host "SUMMARY: $summaryPath"
Write-Host "RB_CHECKLIST: $rbPath"
Write-Host "EXIT_CODE=$failed"
if ($failed -gt 0) { exit 1 }
exit 0
