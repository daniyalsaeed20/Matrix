# MASTER_REPORT — T19 Existing stack regression

| Field | Value |
|-------|-------|
| Task | T19 |
| Measured | 2026-12-08T14:55:20Z |
| Overall script suites + integrated | **PASS** |
| Baseline | AUDIT_V3 §6 + T18-accepted |
| Always-on core bytes (live) | 12480 (baseline **11043**, ceiling **13804**) |
| Isolation | `isolation:unproven` |

## L0–L6 + bytes

| Cap | Label | Result | Exit | Script |
|-----|-------|--------|------|--------|
| L0 | Stack registry schema ± | PASS | 0 | `stacks/fixtures/Invoke-StackRegistryFixtureTests.ps1` |
| L1 | Guard unit ± | PASS | 0 | `bootstrap/guard/tests/Invoke-GuardTests.ps1` |
| L2-COMPOSE | Compose detect/approval ± | PASS | 0 | `stacks/fixtures/compose/Invoke-ComposeFixtureTests.ps1` |
| L2-FACADE | MANIFEST facade nondivergence | PASS | 0 | `stacks/fixtures/Invoke-FacadeNondivergenceTests.ps1` |
| L3-ROUTING | Routing | PASS | 0 | `_pilot/routing_eval/scripts/Invoke-RoutingEval.ps1` |
| L3-REGRESSION | Regression Lock | PASS | 0 | `_pilot/regression_lock_eval/scripts/Invoke-RegressionEval.ps1` |
| L3-RECOVERY | Recovery | PASS | 0 | `_pilot/recovery_eval/scripts/Invoke-RecoveryEval.ps1` |
| L3-RESEARCH | Research | PASS | 0 | `_pilot/research_eval/scripts/Invoke-ResearchEval.ps1` |
| L3-PROP | Proportionality | PASS | 0 | `_pilot/proportionality_eval/scripts/Invoke-ProportionalityEval.ps1` |
| L3-UI | UI designer | PASS | 0 | `_pilot/ui_designer_eval/scripts/Invoke-UiDesignerEval.ps1` |
| L3-VISUAL | Visual verify | PASS | 0 | `_pilot/visual_verify_eval/scripts/Invoke-VisualVerifyEval.ps1` |
| L3-GUARD-COMPLETE | Guard complete | PASS | 0 | `_pilot/guard_complete_eval/scripts/Invoke-GuardCompleteEval.ps1` |
| L3-APPROVAL | Approval fingerprints | PASS | 0 | `_pilot/approval_fingerprint_eval/scripts/Invoke-ApprovalFingerprintEval.ps1` |
| L3-CONTEXT | Context / model / tokens | PASS | 0 | `_pilot/context_token_eval/scripts/Invoke-ContextTokenEval.ps1` |
| L4-SMOKE | Baseline smoke (flutter/nodejs apply) | PASS | 0 | `bootstrap/smoke-tests.ps1` |
| L4-REL | REL-002 migration fixtures | PASS | 0 | `_pilot/v2_migration/Invoke-Rel002Fixtures.ps1` |
| L5 | Pack behavioural ± (compose + smoke) | PASS | 0 | `L2-COMPOSE + L4-SMOKE` |
| BYTES | Always-on bytes | PASS | 0 | `bootstrap/Measure-AlwaysOnBytes.ps1` |
| BYTES-STRICT | Always-on bytes <= ceiling | PASS | 0 | `bootstrap/Measure-AlwaysOnBytes.ps1 -FailAboveCeiling` |
| L6 | T18 pilot accepted citation | PASS | 0 | `citation` |

## Integrated scenarios

| Case | Expect | Result | Exit |
|------|--------|--------|------|
| integrated-ok | expectOk=True | PASS | 0 |
| integrated-omit-mandatory | expectOk=False | PASS | 1 |

## Live / captain-gated procedures

Not claimed as live agent runs in this session.

| Procedure | Status | Note |
|-----------|--------|------|
| `_pilot/routing_eval/LIVE_PROCEDURE.md` | incomplete | Documented captain/live procedure; not re-executed as live Cursor agent in T19 session |
| `_pilot/research_eval/LIVE_PROCEDURE.md` | incomplete | Documented captain/live procedure; not re-executed as live Cursor agent in T19 session |
| `_pilot/proportionality_eval/LIVE_PROCEDURE.md` | incomplete | Documented captain/live procedure; not re-executed as live Cursor agent in T19 session |
| `_pilot/ui_designer_eval/LIVE_PROCEDURE.md` | incomplete | Documented captain/live procedure; not re-executed as live Cursor agent in T19 session |
| `_pilot/visual_verify_eval/LIVE_PROCEDURE.md` | incomplete | Documented captain/live procedure; not re-executed as live Cursor agent in T19 session |
| `_pilot/guard_complete_eval/LIVE_PROCEDURE.md` | incomplete | Documented captain/live procedure; not re-executed as live Cursor agent in T19 session |
| `_pilot/approval_fingerprint_eval/SELF_APPROVE_PROCEDURE.md` | incomplete | Documented captain/live procedure; not re-executed as live Cursor agent in T19 session |

## L6 citation

T18 accepted; disposable pilot + macOS blocked (D-03); no rebuild in T19

## Release blockers

See `evidence/RB_CHECKLIST.md`.

## Handoff

- Do **not** auto-start T20.
- T20 requires written captain go after accept Task T19.
