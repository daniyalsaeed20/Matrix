# Release readiness — 3.0.0-rc.1

**Status:** RC packaging authorised; **Fresh blocked**; stable v3.0.0 **not** authorised.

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
| Reviewed Git checkpoint | See CAPTAIN_SUMMARY / git log after commit |
| RC metadata consistent | VERSION `3.0.0-rc.1` |
| Packaging + rollback verified | After `package-source.ps1`; 2.0.0 zip retained |
| Independent verification | Fresh Task EGM + resolution of RC-B01/B02; prior Goldfish spawn limitation still historical |
| macOS documented outstanding | **PASS** (handoff) |
| No unsupported completion claims | Honest residuals listed |

## Blockers to Fresh / stable

- Captain has not authorised Fresh  
- macOS evidence absent for full multi-platform claim  
- Field soak of ERP machine installs incomplete  
