# EGM RC review — resolution of RC-B01 / RC-B02

**Date:** 2026-12-08  
**Parent:** `EGM_RC_REVIEW.md` (fresh Task Goldfish)

## RC-B01 — separate approval record

**Fix:** Machine provisioning now requires `-ApprovalRecordPath` in addition to `-CaptainApproved`. The record must include `by=captain`, `approvedAtUtc`, and `planFingerprint` exactly matching the recomputed plan content fingerprint. Embedded plan `approval` alone is insufficient. Behavioural tests cover missing record, forged `by=agent`, mismatched fingerprint, and successful dry-run with a valid record.

**Residual (honest):** Still a process gate, not cryptographic captain identity / OS sandbox (same class as Guard `approval` / `technology-approval`).

## RC-B02 — UNKNOWN false-pass

**Fix:** `env-readiness` now rejects any mandatory classification other than `READY`/`OPTIONAL` when `claimsEnvironmentVerified=true`, including `UNKNOWN`. Overall `UNKNOWN` also blocks. Negative fixture `invalid-env-readiness-unknown.json` added.

## Re-verification

- ERP behavioural suite: 24/24 PASS after approval-record changes  
- Guard env-readiness fixtures: MISSING, UNKNOWN, missing approvalRecord, valid approvalRecord, patch-scoped  

## Remaining from Goldfish (not claimed fixed as blockers)

- RC-M01 live machine provision cycle (dry-run + fixture project-local only)  
- RC-M02 source-label vs command trust boundary  
- RC-M03…M05 source packaging / globals / macOS — addressed in RC packaging + limitations docs  
- Fresh remains captain-controlled and blocked in this session  
