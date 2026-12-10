#Requires -Version 5.1
<#
.SYNOPSIS
  Static / mocked regression for Matrix model governance and Cost Guard (no live-model spend).

.DESCRIPTION
  Covers Captain DECISION scenarios 1–10 with file/policy assertions only.
#>
param()

$ErrorActionPreference = "Stop"
$KitRoot = Split-Path -Parent $PSScriptRoot
$failed = 0

function Assert-True($cond, $msg) {
  if ($cond) {
    Write-Host "PASS  $msg"
  } else {
    Write-Host "FAIL  $msg"
    $script:failed++
  }
}

Write-Host "=== m4tr!x Test-ModelPolicy (static) ==="
Write-Host "KitRoot: $KitRoot"

$policyPath = Join-Path $KitRoot "ecc-cherry-pick\model-policy.json"
Assert-True (Test-Path $policyPath) "model-policy.json exists"
$policy = Get-Content $policyPath -Raw | ConvertFrom-Json
Assert-True ($policy.authorizedModels.defaultBalanced -eq "grok-4.7-medium") "default balanced = grok-4.7-medium"
Assert-True ($policy.authorizedModels.economy -eq "grok-4.7-low") "economy = grok-4.7-low"
Assert-True ($policy.authorizedModels.escalationCandidate -eq "gpt-6.2-sol-medium") "escalation = gpt-6.2-sol-medium"
Assert-True ($policy.rules.neverInherit -eq $true) "neverInherit"
Assert-True ($policy.rules.noSilentSubstitute -eq $true) "noSilentSubstitute"
Assert-True ($policy.costGuard.maxConcurrentMatrixSubagents -eq 2) "Cost Guard max concurrent = 2"
Assert-True ($policy.costGuard.maxAutomaticRetriesPerFailedTask -eq 1) "Cost Guard max auto-retry = 1"
Assert-True ($policy.costGuard.nestedSubagentsRequireCaptainAuth -eq $true) "nested requires captain"
Assert-True ($policy.costGuard.neverSkipQualityGatesForCost -eq $true) "never skip quality gates"
Assert-True ($policy.enforcement.subagentStartHook -eq "deny_candidate_unregistered") "hook honesty: unregistered"
Assert-True ($policy.enforcement.executedModelProof -eq "platform_dependent_honest_limitation") "executed-model proof limitation recorded"

$md = Get-Content (Join-Path $KitRoot "ecc-cherry-pick\model-policy.md") -Raw
Assert-True ($md -match "grok-4\.7-medium") "model-policy.md names default"
Assert-True ($md -match "never ``inherit``|never inherit|Forbidden.*inherit") "model-policy.md forbids inherit"
$cg = Get-Content (Join-Path $KitRoot "ecc-cherry-pick\cost-guard.md") -Raw
Assert-True ($cg -match "Maximum two concurrent|max \*\*2\*\*|Concurrent Matrix-controlled subagents") "cost-guard.md concurrency"
Assert-True ($cg -match "Do \*\*not\*\* replace independent EGM|not replace independent EGM") "cost-guard preserves EGM"

# Scenario 1–3: parent Auto / Composer / frontier still require explicit Task model
$egm = Get-Content (Join-Path $KitRoot "skills\egm-review\SKILL.md") -Raw
Assert-True ($egm -match "model: grok-4\.7-medium") "S1–4 EGM requires explicit model"
Assert-True ($egm -match "never omit|Never omit") "EGM forbids omit"
Assert-True ($egm -match "never ``inherit``|never inherit|never ``inherit``") "EGM forbids inherit"
Assert-True ($egm -match "do \*\*not\*\* fake independence") "S4 EGM isolation (no fake independence)"
Assert-True ($egm -match "Do \*\*not\*\* replace Goldfish with parent self-review") "S4 EGM no parent self-review"

$modPipe = Get-Content (Join-Path $KitRoot "skills\pipeline-module\SKILL.md") -Raw
Assert-True ($modPipe -match "model: grok-4\.7-medium") "pipeline-module explicit model"
Assert-True ($modPipe -match "Cost Guard|≤2 concurrent|max 2 concurrent") "S5 Cost Guard concurrency in module pipeline"

# Scenario 6–8: unavailable / escalation / unexpected
Assert-True ($md -match "stop.*ask the captain|Unavailable") "S6 unavailable → stop"
Assert-True ($md -match "gpt-6\.2-sol-medium") "S7 escalation candidate named"
Assert-True ($md -match "separate.*written|separate written") "S7 separate written approval"
Assert-True ($md -match "do \*\*not\*\* claim enforcement as guaranteed|not claim enforcement") "S8 honesty on platform substitute"

# Scenario 9: retry limit
Assert-True ($cg -match "1\*\* max|Max \*\*1\*\*|1 auto-retry|One automatic retry") "S9 retry limit documented"

# Scenario 10: upgrade path exists
$install = Get-Content (Join-Path $KitRoot "INSTALL.md") -Raw
Assert-True ($install -match "Model governance / Cost Guard upgrade") "S10 INSTALL upgrade section"

# Agents: no inherit; default slug present
$agentFiles = Get-ChildItem (Join-Path $KitRoot "agents") -Filter "m4trix-*.md"
Assert-True ($agentFiles.Count -ge 10) "agent files present"
foreach ($f in $agentFiles) {
  $raw = Get-Content $f.FullName -Raw
  Assert-True ($raw -match '(?m)^model:\s*grok-4\.7-medium\s*$') "agent $($f.Name) frontmatter grok-4.7-medium"
  Assert-True ($raw -notmatch '(?m)^model:\s*inherit\s*$') "agent $($f.Name) no inherit"
}

# Skills must not teach inherit for Matrix Tasks
$skillsHit = Select-String -Path (Join-Path $KitRoot "skills\*\SKILL.md") -Pattern "model:\s*inherit" -SimpleMatch:$false -ErrorAction SilentlyContinue
Assert-True (-not $skillsHit) "no skills prescribe model: inherit"

# Mocked allow-list check helper (scenario 6/8 static)
function Test-AuthorizedSlug([string]$slug, $allow) {
  return $allow -contains $slug
}
$allow = @($policy.allowList)
Assert-True (Test-AuthorizedSlug "grok-4.7-medium" $allow) "allow-list accepts default"
Assert-True (Test-AuthorizedSlug "grok-4.7-low" $allow) "allow-list accepts economy"
Assert-True (Test-AuthorizedSlug "gpt-6.2-sol-medium" $allow) "allow-list accepts escalation"
Assert-True (-not (Test-AuthorizedSlug "claude-opus-secret" $allow)) "S6/S8 unauthorized slug rejected by allow-list mock"
Assert-True (-not (Test-AuthorizedSlug "inherit" $allow)) "inherit not on allow-list"

# Deny-candidate hook exists and mentions allow-list (still unregistered)
$hook = Get-Content (Join-Path $KitRoot "hooks\m4trix-subagent-start.ps1") -Raw
Assert-True ($hook -match "allowList|model-policy\.json|authorized") "subagent-start deny-candidate references allow-list"
$hooksJson = Get-Content (Join-Path $KitRoot "hooks\hooks.json") -Raw
Assert-True ($hooksJson -notmatch "subagentStart") "S8/honesty: subagentStart not registered by default"

if ($failed -gt 0) {
  Write-Host "=== FAILED: $failed assertion(s) ==="
  exit 1
}
Write-Host "=== ALL Test-ModelPolicy assertions passed ==="
exit 0
