# Captain summary — v3.0.0-rc.1 readiness

**Date:** 2026-12-08  
**Scope:** m4tr!x Cursor org kit (not MATRIX desktop product)  
**Authority:** Captain remediation/ERP/T20-conditional directive  
**Stop:** Stable v3.0.0 / public push-tag remain **not** authorised. Fresh **executed and verified** on this Windows machine; remain **3.0.0-rc.1**.

## Verdict

**Release candidate 3.0.0-rc.1 is active on machine globals (Windows).**  
Fresh installed `3.0.0-rc.1` (20 agents; autoApply false). Post-activation verify **PASS** (`_pilot/v3_activation/evidence/POST_FRESH_VERIFY.json`). DEP-01/ERP/Windows native evidence unchanged. macOS still outstanding. **Not** promoted to stable 3.0.0. No production workspace apply.

## Decisions applied

| Item | Disposition |
|------|-------------|
| DEP-01 | **REMEDIATED** (rusqlite 0.41.1 / libsqlite3-sys 0.39.1 / SQLite 3.54.1); audit 0 vulns + chrono unmaintained warning |
| ERP | **IMPLEMENTED** (pack `environment`, scripts, Guard, pipelines) |
| T20 / RC | **3.0.0-rc.1** VERSION + package authorised after gates |
| Fresh | **EXECUTED + VERIFIED** — globals `3.0.0-rc.1`, 20 agents; `POST_FRESH_VERIFY.json` **PASS** |
| Stable v3.0.0 / public release | **NOT AUTHORISED** |
| Production workspace apply | **NOT AUTHORISED** this activation |
| Git checkpoint | Authorised after integrity review (package `afe14c88…`; HEAD integrity refresh `b9fea7f…`) |
| macOS | Documented handoff; not claimed PASSED |

## Evidence index

| Deliverable | Path |
|-------------|------|
| DEP-01 | `docs/sdlc/v3_verify/06_DEP01_REMEDIATION.md`, `_pilot/.../evidence/dep01/` |
| ERP architecture | `docs/sdlc/v3_verify/05_ERP_IMPLEMENTATION.md`, `03_ERP_AUDIT_AND_PLAN.md` |
| ERP behavioural | `docs/sdlc/v3_verify/erp-behavioural-tests.out.txt` (24/24) |
| Guard (+ ERP) | `docs/sdlc/v3_verify/guard-tests-erp.out.txt` |
| Windows native | `_pilot/v3_desktop_reference/evidence/verify_post_erp/` |
| Performance samples | `.../perf-baseline-release.json` (handle startup + process-tree memory) |
| macOS handoff | `docs/sdlc/v3_verify/07_MACOS_VERIFICATION_HANDOFF.md` |
| EGM | `EGM_RC_REVIEW.md` + `EGM_RC_REVIEW_RESOLUTION.md` (RC-B01/B02 fixed) |
| RC limitations | `dist/RC_LIMITATIONS_3.0.0-rc.1.md` |
| Rollback | `dist/ROLLBACK_3.0.0-rc.1.md` (+ retain `matrix-kit-2.0.0-src.zip`) |
| Fresh checklist | `_pilot/v3_activation/ACTIVATION_CHECKLIST.md` |

## Regression (this run)

| Suite | Result |
|-------|--------|
| Compose fixtures | 52/52 PASS |
| Guard fixtures | PASS (incl. env-readiness UNKNOWN + approvalRecord) |
| Always-on core | 12480 ≤ 13804 |
| Registry validate | PASS |
| Pilot cargo test/clippy/audit | PASS |
| Tauri native build + WebView screenshot | PASS |

## Residual risks

1. macOS/Swift/FFI unverified  
2. ERP machine installs: process-gated; live machine cycle mostly dry-run/fixture-proven  
3. Trusted source = allowlisted **labels** + live manifest bind (not full supply-chain attestation)  
4. Production workspace apply still captain-gated (not part of this activation)  
5. Performance samples ≠ budgets; tree memory ≫ main WS  
6. chrono unmaintained warning remains  

## Captain next actions

1. ~~Review + Fresh~~ — done; post-verify **PASS**  
2. Reload Cursor; paste `~/.cursor/m4trix/USER_RULES.md` if needed; keep Attribution off  
3. Schedule macOS verification handoff (outstanding limitation)  
4. Use RC on real work; gather field evidence before any stable decision  
5. Separate later decision for stable 3.0.0 / push / tags  
6. Do **not** auto-apply to production workspaces — DryRun + explicit apply only when intended  
