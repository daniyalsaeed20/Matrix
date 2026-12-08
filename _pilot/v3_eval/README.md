# v3_eval (T19) — Existing stack regression

Aggregated re-run of mandatory L0–L5 suites against live kit scripts, plus CompletionGate ± fixtures, always-on byte ceiling, L6 T18 citation, and an RB-01…RB-10 checklist for T20 readiness.

## Run

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File _pilot/v3_eval/scripts/Invoke-V3RegressionEval.ps1
```

## Layer map

| Layer | Script |
|-------|--------|
| L0 | `stacks/fixtures/Invoke-StackRegistryFixtureTests.ps1` |
| L1 | `bootstrap/guard/tests/Invoke-GuardTests.ps1` |
| L2 | `stacks/fixtures/compose/Invoke-ComposeFixtureTests.ps1` + `Invoke-FacadeNondivergenceTests.ps1` |
| L3 | `_pilot/*_eval` behavioural family (routing, regression, recovery, …) |
| L4 | `bootstrap/smoke-tests.ps1` + `_pilot/v2_migration/Invoke-Rel002Fixtures.ps1` |
| L5 | Compose corpus + smoke (no separate pack-eval tree) |
| L6 | Cite T18 accepted + documented limitations |
| Bytes | `bootstrap/Measure-AlwaysOnBytes.ps1 -FailAboveCeiling` |

## Outputs

| Path | Purpose |
|------|---------|
| `MASTER_REPORT.md` | Human SoT |
| `evidence/SUMMARY.json` | Machine aggregate |
| `evidence/RB_CHECKLIST.md` | Release-blocker checklist for T20 |
| `evidence/suite-*.json` / logs | Per-suite exit records |
| `evidence/gate-integrated-*.json` | Integrated ± gate results |

## Non-scope

No feature remediations inside T19. Failures → proposed T19a+ / BACKLOG. No Fresh. No VERSION/RC (T20). No fabricated live agent runs.
