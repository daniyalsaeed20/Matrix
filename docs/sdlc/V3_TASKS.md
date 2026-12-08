# V3_TASKS — M4TR!X v3.0 milestone registry

**Status:** Locked  
**Locked by:** captain `approve product spec for backlog` (2026-12-08)  
**Authoritative registry:** T01–T20 for m4tr!x v3.0  
**Protocol:** Same as v2 — `Start Task Txx` → implement only that task → evidence → stop → `accept Task Txx`. No auto-next. Do not renumber; remediations use suffix ids (e.g. T04a).

**T01 note:** [AUDIT_V3.md](AUDIT_V3.md) re-validated and **accepted** 2026-12-08.

| ID | Title | Depends | Lead | Acceptance criteria (summary) |
|----|-------|---------|------|-------------------------------|
| T01 | Existing kit audit | Spec lock | scrum/docs | AUDIT refreshed/confirmed; versions; map pipelines/agents/Guard/detect; regression baseline listed; risks/decisions preserved; no behaviour change |
| T02 | Stack pack contract + registry schema | T01 | architect/scripts | schema files (incl. kind=`design`); example pack stub; registry validate ± fixtures; MANIFEST facade plan; **stack-rule migration map** constitution→packs; no pipeline rewrite |
| T03 | Universal engineering standards | T01 | architect/craft | `universal-engineering.md` shipped on-demand; UNI-001/002 covered; core always-on bytes not increased without DECISIONS |
| T04 | Stack detection + composition | T02 | scripts | Compose-Stacks engine; CMP-004 node/TS detect locked; approval gate; v2 stacks behaviour preserved; apply uses engine; **smoke proves existing stack rules still apply** after migration/shim; facade↔engine non-divergence fixtures |
| T05 | TypeScript pack | T04 | typescript | Pack complete per PKG-TS; routing row; fixtures; TS≠Node demonstrated |
| T06 | Svelte pack | T05 | svelte | Pack per PKG-SV; fixtures; Kit-justification note |
| T07 | Design system expansion | T03, T06 | design-system | design-web-desktop pack/refs; M3 preserved; no Apple assets; DESIGN_SYSTEM strategy implemented as kit refs |
| T08 | Rust pack | T04 | rust | Pack per PKG-RS; clippy/fmt/test standards; unsafe REVIEW hook |
| T09 | Tauri pack | T08, T05, T06 | tauri | Pack per PKG-TA; capability/CSP/IPC standards; security touchpoints |
| T10 | Tokio pack | T08 | rust | Pack per PKG-TK; cancel/shutdown test requirements |
| T11 | SQLite pack | T04 | sqlite | Pack per PKG-SQL; migration evidence requirements |
| T12 | SQLite FTS5 pack | T11 | sqlite | Pack per PKG-FTS; lexical-not-semantic rule; fixtures |
| T13 | Swift pack | T04 | swift | Pack per PKG-SW; SPM/testing standards; independent of Tauri |
| T14 | Native macOS pack | T13 | swift | Pack per PKG-MAC; permissions; platform verify honesty |
| T15 | Interoperability pack | T08, T13 | swift/rust | Pack per PKG-FFI; ABI/boundary test requirements |
| T16 | Agent + pipeline expansion | T05–T15 (as introduced) | scrum | Agents landed; routing-policy + Evaluate-Routing updated; pipelines mention packs without forks; forward-declare cleared |
| T17 | Guard expansion | T04, T16 | scripts/security | GRD-100…103 adapters + ± fixtures; bypass matrix updated; severity classes |
| T18 | Cross-stack integration pilot | T09, T10, T12, T14, T15, T17 | implementers | Disposable pilot AC (PIL-*); capability-minimal Tauri; macOS/interop slice honest status; no auto-upgrade capability |
| T19 | Existing stack regression | T17, T18 | verifier | All v2 smoke/Guard/REL/routing suites green; flutter/firebase/nodejs/python apply preserved; always-on budget OK |
| T20 | RC packaging + captain activation | T19 + written go | captain + docs | 3.0.0 package + 2.0.0 rollback; limitations doc; captain Fresh; post-verify; no product auto-apply |

## Progression status (machine-readable)

Parsed by `Evaluate-Routing.ps1` (`| Tid | … | accepted |`). Update status only on captain accept / Start.

| ID | Title | Status | Notes |
|----|-------|--------|-------|
| T01 | Existing kit audit | accepted | Spec lock |
| T02 | Stack pack contract + registry schema | accepted | T01 accepted |
| T03 | Universal engineering standards | accepted | T01 accepted |
| T04 | Stack detection + composition | accepted | T02 accepted |
| T05 | TypeScript pack | accepted | T04 accepted |
| T06 | Svelte pack | accepted | T05 accepted |
| T07 | Design system expansion | accepted | T03, T06 accepted |
| T08 | Rust pack | accepted | T04 accepted |
| T09 | Tauri pack | accepted | T08, T05, T06 accepted |
| T10 | Tokio pack | accepted | T08 accepted |
| T11 | SQLite pack | accepted | T04 accepted |
| T12 | SQLite FTS5 pack | accepted | T11 accepted |
| T13 | Swift pack | accepted | T04 accepted |
| T14 | Native macOS pack | accepted | T13 accepted |
| T15 | Interoperability pack | accepted | T08, T13 accepted |
| T16 | Agent + pipeline expansion | accepted | T05–T15 accepted |
| T17 | Guard expansion | accepted | T16 accepted |
| T18 | Cross-stack integration pilot | accepted | Captain accept; no auto-start T19 |
| T19 | Existing stack regression | accepted | Captain accept; RB clear; no auto-start T20 |
| T20 | RC packaging + captain activation | in_progress | Plan not approved; verification pack in docs/sdlc/v3_verify/; revised plan prefers 3.0.0-rc.1; no agent Fresh |

## Task progression rules

1. Captain approves product spec before backlog is “Locked”.  
2. Captain starts each task explicitly.  
3. EGM required for product planning (this pack); per-task EGM only when DESIGN slice materially expands.  
4. Completion gate + approval fingerprints before `done|accepted`.  
5. Agent must not `install-globals -Fresh` unfinished v3 (ISO pattern).

## Approval

- [x] Captain `approve product spec for backlog` locks this registry — 2026-12-08  
- [x] Captain `Start Task T01` — 2026-12-08  
- [x] Captain `accept Task T01` — 2026-12-08 (T02 ready; no auto-start)  
- [x] Captain `Start Task T02` — 2026-12-08  
- [x] Captain `accept Task T02` — 2026-12-08 (T03 ready; no auto-start)  
- [x] Captain `Start Task T03` — 2026-12-08  
- [x] Captain `accept Task T03` — 2026-12-08 (T04 ready; no auto-start)  
- [x] Captain `Start Task T04` — 2026-12-08  
- [x] Captain `accept Task T04` — 2026-12-08 (T05 ready; no auto-start)  
- [x] Captain `Start Task T05` — 2026-12-08  
- [x] Captain `accept Task T05` — 2026-12-08 (T06 ready; no auto-start)  
- [x] Captain `Start Task T06` — 2026-12-08  
- [x] Captain `accept Task T06` — 2026-12-08 (T07 ready; no auto-start)
- [x] Captain `Start Task T07` — 2026-12-08
- [x] Captain `accept Task T07` — 2026-12-08 (T08 ready; no auto-start)
- [x] Captain `Start Task T08` — 2026-12-08
- [x] Captain `accept Task T08` — 2026-12-08 (T09 ready; no auto-start)
- [x] Captain `Start Task T09` — 2026-12-08
- [x] Captain `accept Task T09` — 2026-12-08 (T10 ready; no auto-start)
- [x] Captain `Start Task T10` — 2026-12-08
- [x] Captain `accept Task T10` — 2026-12-08 (T11 ready; no auto-start)
- [x] Captain `Start Task T11` — 2026-12-08
- [x] Captain `Approve plan T11 SQLite pack` — 2026-12-08
- [x] Captain `accept Task T11` — 2026-12-08 (T12 ready; no auto-start)
- [x] Captain `Start Task T12` — 2026-12-08
- [x] Captain `Approve plan T12 SQLite FTS5 pack` — 2026-12-08
- [x] Captain `accept Task T12` — 2026-12-08 (T13 ready; no auto-start)
- [x] Captain `Start Task T13` — 2026-12-08
- [x] Captain `Approve plan T13 Swift pack` — 2026-12-08
- [x] Captain `accept Task T13` — 2026-12-08 (T14 ready; no auto-start)
- [x] Captain `Start Task T14` — 2026-12-08
- [x] Captain `Approve plan T14 Native macOS pack` — 2026-12-08
- [x] Captain `accept Task T14` — 2026-12-08 (T15 ready; no auto-start)
- [x] Captain `Start Task T15` — 2026-12-08
- [x] Captain `Approve plan T15 Interoperability pack` — 2026-12-08
- [x] Captain `accept Task T15` — 2026-12-08 (T16 ready; no auto-start)
- [x] Captain `Start Task T16` — 2026-12-08
- [x] Captain `Approve plan T16 Agent expansion` — 2026-12-08
- [x] Captain `accept Task T16` — 2026-12-08 (T17 ready; no auto-start)
- [x] Captain `Start Task T17` — 2026-12-08
- [x] Captain `Approve plan T17 Guard expansion` — 2026-12-08
- [x] Captain `accept Task T17` — 2026-12-08 (T18 ready; no auto-start)
- [x] Captain `Start Task T18` — 2026-12-08
- [x] Captain `Approve plan T18 Cross-stack integration pilot` — 2026-12-08
- [x] Captain `accept Task T18` — 2026-12-08 (T19 ready; no auto-start)
- [x] Captain `Start Task T19` — 2026-12-08
- [x] Captain `Approve plan T19 Existing stack regression` — 2026-12-08
- [x] Captain `accept Task T19` — 2026-12-08 (T20 ready only with written go; no auto-start)
- [x] Captain `Start Task T20` — 2026-12-08 (written go; plan not yet approved; no agent Fresh)

