# EGM Review — M4TR!X v3.0 planning pack

**Date:** 2026-12-08  
**Scale:** product  
**Goldfish agents:** [m4trix-architect](f97a31d5-02ee-4239-a177-91838b72f319), [m4trix-security](b6c352b4-37d9-48de-bff6-4610071dee18)  
**Review paths:** PRD, REQUIREMENTS, DESIGN, DESIGN_SYSTEM, AUDIT_V3, RESEARCH_V3, V3_TASKS, TEST_PLAN (+ GUARD_BYPASS_MATRIX for security)

## Verdict

Initial Goldfish: **not ready** (Blocking open).  
After Elephant remediation in the same planning pass: **Blocking cleared in docs** — ready for captain product-spec review/lock. Review ≠ implementation approval.

`egm.blockingOpen` → **false** after remediation below.

---

## Architect Goldfish — Blocking

| ID | Finding | Resolution |
|----|---------|------------|
| A-B1 | STK-002 kind enum missing `design` vs DESIGN D-05 | **Fixed:** STK-002 includes `design`; DESIGN notes match |

## Architect Goldfish — Major (remediated)

| ID | Finding | Resolution |
|----|---------|------------|
| A-M1 | Manifest field name mismatch | **Fixed:** STK-001 aligned to `compat`, references set, `fixtures`, `licence` |
| A-M2 | T18 missing T14/T15 deps | **Fixed:** V3_TASKS T18 depends on T14, T15 |
| A-M3 | Agent count unlocked | **Fixed:** DESIGN §6.1 locked six; performance → BL-007 |
| A-M4 | Stack-rule migration underspecified | **Fixed:** DESIGN migration + T02/T04 AC |
| A-M5 | Licence policy missing | **Fixed:** DESIGN §7.3 |
| A-M6 | Node/TS detect open | **Fixed:** CMP-004 locked policy |

Minor/Observations accepted; no Blocking remain from architect list.

---

## Security Goldfish — Blocking

| ID | Finding | Resolution |
|----|---------|------------|
| S-B1 | High-risk Tauri capability could stay REVIEW | **Fixed:** high-risk class always BLOCK until captain `capabilityApprovals` fingerprint; PKG-TA/GRD updated |
| S-B2 | Capability expansion fingerprint schema missing | **Fixed:** DESIGN §8 `capabilityApprovals` fields |
| S-B3 | FFI/IPC missing contract only REVIEW | **Fixed:** missing contract/boundary evidence = BLOCK when surface in play; semantic REVIEW retained |
| S-B4 | TCC/native APIs REVIEW-only | **Fixed:** `nativeApiApprovals` + BLOCK without permission/denied evidence; PKG-MAC updated |

## Security Goldfish — Major (remediated)

| ID | Finding | Resolution |
|----|---------|------------|
| S-M1 | FTS privacy underspecified | **Fixed:** PKG-FTS privacy AC |
| S-M2 | Licence deny-list undefined | **Fixed:** DESIGN §7.3 |
| S-M3 | Pilot not least-privilege reference | **Fixed:** PIL-002 capability-minimal Must |
| S-M4 | sqlite/fts5 soft-compose enable risk | **Fixed:** requiresCaptainApprovalToEnable=true |
| S-M5 | Weak `csp-present` | **Fixed:** `csp-restricted` / csp-policy validator |

---

## Residual risks (non-Blocking)

- Mechanical Guard still cannot prove FFI memory safety or Tauri Rust correctness (documented honesty).  
- macOS verification blocked on Windows hosts.  
- GUARD_BYPASS_MATRIX update deferred to T17 but is a **release blocker** if skipped.  
- Captain may override locked agent/detect defaults at approve time.

## Elephant statement

All Blocking findings from both Goldfish passes are addressed in REQUIREMENTS/DESIGN/V3_TASKS/PRD. No Blocking left open. Product spec locked 2026-12-08. Implementation remains **forbidden** until captain `Start Task Txx`.

## Captain

- [x] Accept EGM remediation — 2026-12-08 (via product-spec approval)  
- [x] `approve product spec for backlog` — 2026-12-08  
- [x] Or request further doc changes before lock — not requested; lock proceeds
