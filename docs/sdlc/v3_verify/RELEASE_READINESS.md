# Release readiness — 3.0.0-rc.1

**Status:** RC packaging authorised; **Fresh executed + post-verify PASS** on this Windows machine; remain **3.0.0-rc.1**; stable v3.0.0 **not** authorised.

## Gate checklist (§12)

| Criterion | Status |
|-----------|--------|
| DEP-01 remediated or escalated | **PASS** — remediated; chrono warning residual |
| Permanent ERP implemented | **PASS** |
| ERP behavioural tests | **PASS** 24/24 |
| Approval-controlled installation demonstrated | **PASS** (dry-run + separate ApprovalRecordPath; fixture project-local e2e) |
| Environment readiness checks operational | **PASS** |
| Existing technology packs functional | **PASS** (compose 52/52, registry) |
| Native Windows verification | **PASS** (`verify_post_erp`) |
| Cross-stack workflows execution evidence | **PASS** (cargo IPC/SQLite/Tokio + WebView render) |
| Regression suites | **PASS** Guard + compose + always-on |
| Guard task-scoped | **PASS** (Swift ignored on Svelte patch fixture) |
| Context discipline | **PASS** 12480≤13804 |
| Performance accurately documented | **PASS** (samples; tree vs main distinguished) |
| Source integrity review | **PASS** (no secrets/large unexpected binaries in scan) |
| Reviewed Git checkpoint | **PASS** — `_pilot/v3_activation/evidence/GIT_CHECKPOINT.json` (package `afe14c88…`) |
| RC metadata consistent | VERSION `3.0.0-rc.1` |
| Packaging + rollback verified | SHA-256 **PASS**; `dist/matrix-kit-2.0.0-src.zip` retained — `_pilot/v3_activation/evidence/` |
| Independent verification | Fresh Task EGM + resolution of RC-B01/B02; prior Goldfish spawn limitation still historical |
| macOS documented outstanding | **PASS** (handoff) |
| No unsupported completion claims | Honest residuals listed |
| Fresh preflight | **PASS** — checklist + `PREFLIGHT_RESULT.json` |
| Fresh on disk | **PASS** — `kit.json` `3.0.0-rc.1`; agents 20 — `_pilot/v3_activation/evidence/POST_FRESH_VERIFY.json` |
| Post-activation suites | **PASS** — smoke, always-on 12480, registry, compose 52/52, Guard, ERP behavioural, disposable smoke |

## Blockers to stable (RC is active on this machine)

- macOS evidence absent for full multi-platform claim  
- Field soak of ERP machine installs incomplete  
- Practical development effectiveness evidence incomplete  
- Representative performance benchmarking incomplete  
- Separate captain decision still required for stable 3.0.0 / public release  
