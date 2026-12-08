# Post-activation verification — 3.0.0-rc.1

**Trigger:** Captain authorised agent Fresh after prior blocked attempt.  
**Fresh:** Agent executed `install-globals.ps1 -Fresh` (no `-AutoApplyWorkspaces`).  
**Do not** promote to stable 3.0.0. Production workspaces were **not** applied.

## Status

| Field | Value |
|-------|-------|
| Captain trigger / authorisation | YES |
| Fresh effective on disk | **YES** — `kit.json` **3.0.0-rc.1** |
| Post-verify run | **PASS** 2026-12-08 — `evidence/POST_FRESH_VERIFY.json` |
| Global agents | **20** |
| Auto-apply | **false** |
| Disposable smoke | **PASS** |
| Stable promotion | **not** done |

## Results (this run)

| Check | Result |
|-------|--------|
| Installed Matrix version | PASS `3.0.0-rc.1` |
| Global agents | PASS 20 |
| Global skills | PASS 7 (bootstrap/egm/research + 4 pipelines) |
| Stack registry | PASS 16 packs |
| Compose fixtures | PASS 52/52 |
| Guard fixtures | PASS (incl. ERP env-readiness / approval) |
| ERP behavioural | PASS (24 scenarios; captain approval gates enforced) |
| Always-on core | PASS 12480 ≤ 13804 |
| smoke-tests.ps1 | PASS |
| Existing flutter/firebase/nodejs/python packs | PASS present |
| New tech packs available | PASS (rust/tauri/svelte/swift/sqlite/…) |
| Disposable workspace smoke | PASS; cleaned up |
| Unrelated machine toolchain install | PASS none observed |
| Production workspace apply | PASS none |
| Rollback zip retained | PASS `matrix-kit-2.0.0-src.zip` |
| Remains RC (not stable 3.0.0) | PASS |

## Blocking regression

None this run. Rollback procedure remains `dist/ROLLBACK_3.0.0-rc.1.md` if needed later.
