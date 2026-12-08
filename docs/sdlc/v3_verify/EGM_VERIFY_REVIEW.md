# EGM skeptical review — v3 verification exercise

**Role:** Goldfish / independent skeptic (fresh relative to implementer claims)  
**Inputs:** `docs/sdlc/v3_verify/*`, pilot `evidence/verify_rerun/*`, packs/agents/Guard on disk  
**Date:** 2026-12-08

## Challenges to claims

| Claim | Skeptic result |
|-------|----------------|
| “T18 accepted ⇒ native verified” | **Rejected.** Prior acceptance was structural + Vite; native was blocked. **Now** native tests/build/UI evidence exists from this exercise — update evidence, do not rewrite history as if T18 had native proof. |
| “16 packs = deep support” | **Mostly accepted for T05–T15.** **Reject** for v2 stub references. |
| “Guard expanded ⇒ security guaranteed” | **Rejected.** Fixtures PASS; bypass matrix honest; not a sandbox. |
| “Always-on reduced cost” | **Rejected** without CTX-003 metrics. Budget compliance only. |
| “ERP exists via stack detect” | **Rejected.** Detect ≠ provision. |
| “FTS5 verified” | **Partial accept.** rusqlite bundled tests PASS; system sqlite3 CLI FTS5 FAIL — do not conflate. |
| “cargo audit clean” | **Rejected.** 1 medium vulnerability recorded. |
| “Visual verified” | **Accept for prod tauri build screenshot** (`visual-pilot-window-prod.png`). Raw `cargo build --release` alone is **not** visual proof (localhost fail observed). |
| “Performance lightweight because Tauri” | **Rejected.** Only host-specific samples; no universal thresholds. |
| “Ready to activate v3” | **Rejected** until captain approvals (package/Fresh) and DEP-01 disposition. |

## Blocking defects in authorised scope

| Item | Disposition |
|------|-------------|
| Missing pilot icons / empty icon conf | **Fixed** this run |
| Missing `@types/node` | **Fixed** this run |
| Missing Rust/MSVC | **Installed** (authorised) |
| DEP-01 audit vuln | **Open** — needs upgrade or risk-accept |
| ERP missing | **Plan only** — needs approval |

## Residual uncertainties (real-world)

- Live Cursor agent routing with stale globals until Fresh  
- Multi-hour real product loops vs fixture suites  
- Apple stack effectiveness unknown on this host  
- Whether pack depth reduces correction loops in the field — unproven  

## Recommendation

Ship verification pack as **evidence for captain**. Proceed to RC packaging only after DEP-01 decision and Approve plan T20. Treat ERP as **scope amendment** with separate approval. Do not declare v3 “production complete.”

## Isolation note

A fresh Goldfish `Task` spawn was attempted per `egm-review` skill; the session tool invocation failed repeatedly (`toolName` routing error). This document is the skeptical review deliverable with that **isolation limitation** recorded — do not treat same-chat review as full Task-isolated Goldfish proof. Captain may order a fresh-chat Goldfish pass against `docs/sdlc/v3_verify/` before Accept.
