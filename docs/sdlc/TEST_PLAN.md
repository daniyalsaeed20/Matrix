# Test Plan — M4TR!X v3.0

**Status:** Locked (baseline reference with product spec)  
**Last updated:** 2026-12-08  
**Locked by:** captain `approve product spec for backlog` (2026-12-08)  
**Baseline regression:** v2 suites under `bootstrap/` and `_pilot/` (see AUDIT_V3 §6)

## Objectives

1. Prove stack registry/composition correctness.  
2. Prove each technology pack activates rules/agents as designed.  
3. Prove captain approval gates for new runtimes.  
4. Prove install/apply/upgrade/rollback safety.  
5. Prove **no regression** of v2 behaviours.  
6. Prove pilot surfaces with **honest** platform skips (never false pass).

## Layers

| Layer | What | Where |
|-------|------|-------|
| L0 Schema | pack/registry JSON schema | `stacks/schema` + Guard stack-registry |
| L1 Unit | validators ± | `bootstrap/guard/tests`, pack `fixtures/` |
| L2 Compose | detect/compose/approval | `_pilot/v3_compose_eval/` (to create) |
| L3 Routing | new stack rows ± | extend `_pilot/routing_eval/` |
| L4 Smoke/REL | install, hooks, SDLC | `smoke-tests.ps1`, `_pilot/v2_migration` + v3 migration fixtures |
| L5 Pack behavioural | per-pack positive/negative | `_pilot/v3_pack_eval/` |
| L6 Pilot | desktop reference + macOS slice | `_pilot/v3_desktop_reference/`, `_pilot/v3_macos_interop_slice/` |
| L7 Live Cursor | optional captain procedures | Documented; BL-style parking if incomplete |

## Required fixture matrix (TST-001)

| Scenario | Expect |
|----------|--------|
| Each pack manifest valid | PASS |
| Registry missing file | BLOCK |
| Multi-stack compose TS+Svelte+Tauri+Rust | PASS enable after approvals |
| Conflict set | BLOCK/REVIEW per policy |
| Detect without approval (new runtime) | pendingApproval, not enabled |
| Vite/Svelte package.json without server markers | typescript±svelte; **not** nodejs backend rules |
| High-risk Tauri capability without fingerprint | BLOCK |
| Missing FFI/IPC contract when surface changes | BLOCK |
| Sensitive macOS API without nativeApiApprovals | BLOCK |
| Pilot unrestricted capabilities | FAIL fixture |
| MANIFEST facade vs Compose-Stacks divergence (T02–T04) | FAIL if divergent |
| Dependency/licence deny | REVIEW/BLOCK |
| Rule activation globs | correct rules copied on apply |
| Specialist routing omit mandatory | FAIL routing validator |
| Captain approval fingerprint mismatch | FAIL |
| Fresh install / reapply idempotent | PASS |
| Upgrade 2.0→3.0 preserves third-party hooks | PASS |
| Rollback to 2.0.0 zip | PASS procedure dry-run |
| Missing toolchain | honest fail/skip, not silent |
| Unsupported platform macOS tests on Windows | `blocked`, not passed |
| Unknown stack | ADVISORY |
| Flutter+Firebase+Node+Python regression | PASS existing suites |

## Pilot verification (PIL-001/002)

Checklist (evidence artifacts required) — T18 `_pilot/v3_desktop_reference/EVIDENCE_CHECKLIST.md`:

- [x] Task dashboard renders  
- [x] Settings round-trip  
- [x] Reusable UI components used (no duplicate one-offs without reason)  
- [x] Background job bounded + cancellable  
- [x] SQLite persistence  
- [x] FTS5 searchable history (lexical)  
- [x] Native capability detection stub  
- [x] Resource measurement recorded  
- [x] macOS/interop slice: pass on macOS **or** blocked with reason on Windows  

## Integrity rules

- Do not mark unexecuted platform tests passed.  
- Do not weaken v2 tests to obtain green.  
- Fabricated screenshots / fake Guard JSON → fail verifier.  
- Measure-AlwaysOnBytes on T03/T16/T19.

## Exit criteria for T19

All mandatory L0–L5 regression suites green; L6 pilot accepted with documented limitations; always-on ≤ budget; RB-style release blockers clear for T20.

**T19 evidence (2026-12-08):** `_pilot/v3_eval/MASTER_REPORT.md` + `evidence/SUMMARY.json` + `evidence/RB_CHECKLIST.md` — overall PASS; always-on 12480 ≤ 13804; RB-01…10 clear. Captain `accept Task T19` — 2026-12-08.
