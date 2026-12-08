# Captain summary — v3.0.0-rc.1 readiness

**Date:** 2026-12-08  
**Scope:** m4tr!x Cursor org kit (not MATRIX desktop product)  
**Authority:** Captain remediation/ERP/T20-conditional directive  
**Stop:** **No Fresh** in this session. No stable v3.0.0. No remote push/tag without separate approval.

## Verdict

**Release candidate 3.0.0-rc.1 is prepared for captain acceptance of packaging evidence.**  
DEP-01 remediated; permanent ERP implemented with approval-record binding; Windows native re-verified; Guard/compose/always-on green; macOS still outstanding; Fresh remains captain-only.

## Decisions applied

| Item | Disposition |
|------|-------------|
| DEP-01 | **REMEDIATED** (rusqlite 0.41.1 / libsqlite3-sys 0.39.1 / SQLite 3.54.1); audit 0 vulns + chrono unmaintained warning |
| ERP | **IMPLEMENTED** (pack `environment`, scripts, Guard, pipelines) |
| T20 / RC | **3.0.0-rc.1** VERSION + package authorised after gates |
| Fresh | **NOT AUTHORISED** |
| Stable v3.0.0 / public release | **NOT AUTHORISED** |
| Git checkpoint | Authorised after integrity review |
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
4. Globals still v2 until captain Fresh  
5. Performance samples ≠ budgets; tree memory ≫ main WS  
6. chrono unmaintained warning remains  

## Captain next actions

1. Review this summary + RC zip/checksum  
2. Optionally Fresh per `_pilot/v3_activation/ACTIVATION_CHECKLIST.md`  
3. Schedule macOS verification handoff  
4. Separate decision for stable 3.0.0 / push / tags  
