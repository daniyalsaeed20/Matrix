# Decisions

Short log of **accepted** choices only. Date · choice · reason. Do not duplicate PRD/REQUIREMENTS/DESIGN.

| Date | Decision | Reason |
|------|----------|--------|
| 2026-12-08 | Start v3.0 multi-stack planning epic on baseline v2.0.0; planning docs supersede active PRD/REQUIREMENTS/DESIGN content; V2_TASKS remains historical; no implementation/Fresh until captain approve + Start Task | Captain directive 2026-12-08; preserve working v2 functionality |
| 2026-12-08 | v3 introduces modular stack packs + registry; existing flutter/firebase/nodejs/python remain default auto-detect; new heavy packs require captain enable approval | Detection must not authorise new runtimes; adapt to MANIFEST rather than rewrite pipelines |
| 2026-12-08 | EGM Blocking remediated: kind=`design` allowed; STK-001 manifest keys aligned; six new agents locked (performance parked); CMP-004 node/TS detect; T18 depends T14/T15; high-risk Tauri/FFI-missing-contract/native sensitive APIs = BLOCK with fingerprints; sqlite/fts5/tokio require enable approval; licence policy §7.3 | Clear Goldfish Blocking before captain product-spec lock |
| 2026-12-08 | Captain `approve product spec for backlog` — PRD/REQUIREMENTS/DESIGN/DESIGN_SYSTEM Locked; `V3_TASKS.md` authoritative T01–T20; Elephant defaults confirmed (six agents; CMP-004; macOS blocked OK; zero core growth preferred); next command `Start Task T01` only; no Fresh/auto-build/implementation | Formal backlog sequencing after EGM |
| 2026-12-08 | Captain `Start Task T01` — Existing kit audit in progress; AUDIT_V3 re-validation only; no behaviour change; no Fresh; no T02+ until accept + Start | V3_TASKS progression gate |
| 2026-12-08 | Captain `accept Task T01` — AUDIT_V3 confirmed; T02 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T02` — Stack pack contract + registry schema; schemas/stub/validate/facade+migration docs only; no Compose-Stacks; no apply/MANIFEST behaviour change; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `accept Task T02` — pack schemas/stub/Validate-StackRegistry ± fixtures + MIGRATION.md accepted; T03 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T03` — ship on-demand `universal-engineering.md` (UNI-001/002); no always-on core growth; no Fresh; no T04+ | V3_TASKS progression gate |
| 2026-12-08 | T03: no thin pointer added to `04-code-craft` — prefer zero core byte growth; packs/verifiers load `ecc-cherry-pick/universal-engineering.md` on demand | DESIGN §2 + CTX-001 / STK-006 |
| 2026-12-08 | Captain `accept Task T03` — UNI foundations doc + MANIFEST/ORIGIN wire accepted; always-on 12480; T04 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T04` — Compose-Stacks engine + v2 pack migration/shim; CMP-004; approval gate; apply wired to engine; no Fresh; no T05+ | V3_TASKS progression gate |
| 2026-12-08 | T04: constitution stack-*.mdc copied into packs/rules (hash twins); MANIFEST.stacks remains thin facade; Compose-Stacks is detect/apply authority; CMP-004 narrows nodejs vs any-package.json | STK-003/004 + AUDIT dual-detect risk |
| 2026-12-08 | Captain `accept Task T04` — Compose-Stacks + v2 packs + CMP-004 + apply wiring accepted; smoke/facade fixtures green; always-on 12480; T05 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T05` — TypeScript language pack per PKG-TS; registry + CMP-004 TS≠Node fixtures; routing row with m4trix-typescript forward-declare to T16; no agent file; no Fresh; no T06+ | V3_TASKS progression gate |
| 2026-12-08 | Captain `accept Task T05` — typescript pack + CMP-004 TS≠Node + routing forward-declare accepted; smoke/compose green; always-on 12480; T06 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T06` — Svelte framework pack per PKG-SV; registry + fixtures; Kit-justification note; routing row with m4trix-svelte forward-declare to T16; no agent file; no Fresh; no T07+ | V3_TASKS progression gate |
| 2026-12-08 | Captain `accept Task T06` — svelte pack + Kit-justification + routing forward-declare accepted; smoke/compose green; always-on 12480; T07 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T07` — design-web-desktop pack per PKG-DS / DESIGN_SYSTEM strategy; kind=design never detect-forced; ExplicitEnable activation; M3 preserved; no Apple assets; no Fresh; no T08+ | V3_TASKS progression gate |
| 2026-12-08 | Captain `accept Task T07` — design-web-desktop pack + DESIGN_SYSTEM kit refs + ExplicitEnable activation accepted; smoke/compose green; always-on 12480; T08 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T08` — Rust language pack per PKG-RS; requiresCaptainApprovalToEnable; fmt/clippy/tests + unsafe REVIEW hook; routing m4trix-rust forward-declare to T16; no agent file; no Fresh; no T09+ | V3_TASKS progression gate |
| 2026-12-08 | Captain `accept Task T08` — rust pack + approval-gated Cargo detect + unsafe REVIEW hook + routing forward-declare accepted; smoke/compose green; always-on 12480; T09 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T09` — Tauri runtime pack per PKG-TA; requiresCaptainApprovalToEnable; capability/CSP/IPC standards + security touchpoint hooks; routing m4trix-tauri forward-declare to T16; no agent file; no Fresh; no T10+ | V3_TASKS progression gate |
| 2026-12-08 | Captain `accept Task T09` — tauri pack + approval-gated conf detect + capability/CSP/IPC hooks + routing forward-declare accepted; smoke/compose green; always-on 12480; T10 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T10` — Tokio library pack per PKG-TK; requiresCaptainApprovalToEnable; Cargo.toml tokio dep detect; cancel/shutdown test requirements; routing via m4trix-rust (no m4trix-tokio); no agent file; no Fresh; no T11+ | V3_TASKS progression gate |
| 2026-12-08 | Captain `accept Task T10` — tokio pack + approval-gated Cargo dep detect + cancel/shutdown hooks + rust-owned routing accepted; smoke/compose green; always-on 12480; T11 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T11` — SQLite persistence pack per PKG-SQL; requiresCaptainApprovalToEnable; rusqlite/migrations detect; migration evidence REVIEW hook; routing m4trix-sqlite forward-declare to T16; no agent file; no Fresh; no T12+ | V3_TASKS progression gate |
| 2026-12-08 | Captain `Approve plan T11 SQLite pack` — ship sqlite pack + approval-gated rusqlite/migrations detect + migration evidence hook + m4trix-sqlite@T16 forward-declare; no FTS5; no Fresh; no Guard db-migration adapter | PKG-SQL / DESIGN §4 / §6.1 |
| 2026-12-08 | Captain `accept Task T11` — sqlite pack + approval-gated rusqlite/migrations detect + migration evidence hooks + m4trix-sqlite@T16 forward-declare accepted; smoke/compose green; always-on 12480; T12 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T12` — SQLite FTS5 pack per PKG-FTS; requiresCaptainApprovalToEnable; FTS5 migrations detect; lexical≠semantic + privacy AC; requiresAll sqlite; routing m4trix-sqlite@T16; no agent file; no Fresh; no T13+ | V3_TASKS progression gate |
| 2026-12-08 | Captain `Approve plan T12 SQLite FTS5 pack` — ship sqlite-fts5 pack + approval-gated USING fts5 migrations detect + privacy/lexical rules + m4trix-sqlite@T16 forward-declare reuse; no Fresh; no Guard FTS adapter | PKG-FTS / DESIGN §4 / §6.1 |
| 2026-12-08 | Captain `accept Task T12` — sqlite-fts5 pack + approval-gated USING fts5 migrations detect + privacy/lexical≠semantic + m4trix-sqlite@T16 forward-declare reuse accepted; smoke/compose green; always-on 12480; T13 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T13` — Swift language pack per PKG-SW; requiresCaptainApprovalToEnable; SPM/Xcode detect with Flutter-host hygiene; SPM/testing standards; independent of Tauri; routing m4trix-swift forward-declare to T16; no agent file; no Fresh; no T14+; plan not yet approved | V3_TASKS progression gate |
| 2026-12-08 | Captain `Approve plan T13 Swift pack` — ship swift pack + approval-gated SPM/Xcode detect with Flutter-host hygiene + independent-of-Tauri + m4trix-swift@T16 forward-declare; no Fresh; no macos-native/FFI; no Guard Swift adapter | PKG-SW / DESIGN §4 / §6.1 |
| 2026-12-08 | Captain `accept Task T13` — swift pack + approval-gated SPM/Xcode detect with Flutter-host hygiene + independent-of-Tauri + m4trix-swift@T16 forward-declare accepted; smoke/compose green; always-on 12480; T14 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T14` — Native macOS platform pack per PKG-MAC; requiresCaptainApprovalToEnable; macOS targets / native API usage detect with Flutter-host hygiene; permissions + denied UX + signing notes; platform verify honesty (D-03 blocked OK on Windows); routing m4trix-swift forward-declare reuse; no agent file; no Fresh; no T15+; plan not yet approved | V3_TASKS progression gate |
| 2026-12-08 | Captain `Approve plan T14 Native macOS pack` — ship macos-native pack + approval-gated SPM `.macOS(`/entitlements/TCC plist detect with Flutter-host hygiene + requiresAll swift + nativeApiApprovals/platformVerify hooks + m4trix-swift@T16 forward-declare reuse; no Fresh; no FFI; no Guard macos adapter | PKG-MAC / DESIGN §4 / §6.1 / D-03 |
| 2026-12-08 | Captain `accept Task T14` — macos-native pack + approval-gated SPM `.macOS(`/entitlements/TCC detect with Flutter-host hygiene + requiresAll swift + nativeApiApprovals/platformVerify (D-03 blocked OK) + m4trix-swift@T16 forward-declare reuse accepted; smoke/compose green; always-on 12480; T15 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T15` — Interoperability pack per PKG-FFI; requiresCaptainApprovalToEnable; FFI headers detect; requiresAll swift+rust; ABI/boundary contract hooks; routing m4trix-swift forward-declare reuse; no agent file; no Fresh; no T16+; plan not yet approved | V3_TASKS progression gate |
| 2026-12-08 | Captain `Approve plan T15 Interoperability pack` — ship swift-rust-interop pack + approval-gated `*ffi*.h`/bridging-header/modulemap detect with Flutter-host hygiene + requiresAll swift+rust + interopContracts/boundary-test hooks + m4trix-swift@T16 forward-declare reuse; no Fresh; no Guard ipc adapter | PKG-FFI / DESIGN §4 / §6.1 / §8 |
| 2026-12-08 | Captain `accept Task T15` — swift-rust-interop pack + approval-gated FFI-header detect with Flutter-host hygiene + requiresAll swift+rust + interopContracts/boundary-test hooks + m4trix-swift@T16 forward-declare reuse accepted; smoke/compose green; always-on 12480; T16 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T16` — Agent + pipeline expansion; land six pack specialists; clear forward-declare; pipelines mention packs without forks; no Guard adapters; no Fresh; no T17+; plan not yet approved | V3_TASKS progression gate |
| 2026-12-08 | Captain `Approve plan T16 Agent expansion` — ship six agents + pack agents[] + routing clear (tauri mandatory; fts5/tokio rows; trivial unnecessary) + V3 progression table + Evaluate-Routing prefer V3_TASKS + surgical pipeline pack mentions; no Fresh; no Guard adapters; no performance agent | AGT-001/002 / DESIGN §6.1 / §6.2 |
| 2026-12-08 | Captain `accept Task T16` — six pack agents + pack agents[] + forwardDeclare cleared + tauri mandatory + fts5/tokio rows + V3 progression/Evaluate-Routing + pipeline pack mentions accepted; smoke/compose green; always-on 12480; T17 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T17` — Guard expansion; GRD-100…103 adapters + severity + bypass matrix; no Fresh; no T18; plan not yet approved | V3_TASKS progression gate |
| 2026-12-08 | Captain `Approve plan T17 Guard expansion` — fifteen DESIGN §7.2 validators + severity/REVIEW acks + CompletionGate auto-resolve + ± fixtures + GUARD_BYPASS_MATRIX; no Fresh; no T18; no semantic security claims | GRD-100…103 / DESIGN §7.2 |
| 2026-12-08 | Captain `accept Task T17` — fifteen Guard adapters + severity + CompletionGate auto-resolve + ± fixtures + GUARD_BYPASS_MATRIX accepted; smoke/Guard green; always-on 12480; T18 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T18` — Cross-stack integration pilot; PIL-*; capability-minimal Tauri; macOS/interop honest status; no Fresh; no auto-upgrade; plan not yet approved | V3_TASKS progression gate |
| 2026-12-08 | Captain `Approve plan T18 Cross-stack integration pilot` — disposable `_pilot/v3_desktop_reference/` + `_pilot/v3_macos_interop_slice/`; capability-minimal; D-03 blocked OK; no Fresh; no kit auto-upgrade; tech enable for pilot packs | PIL-001/002/003 / DESIGN §9 |
| 2026-12-08 | Captain `accept Task T18` — disposable cross-stack pilot + macOS/interop slice accepted; capability-minimal; platform/cargo blocked honest; smoke/bytes green; always-on 12480; T19 ready; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T19` — Existing stack regression; L0–L5 re-run + L6 T18 cite + always-on; no Fresh; no T20; plan not yet approved | V3_TASKS progression gate |
| 2026-12-08 | Captain `Approve plan T19 Existing stack regression` — thin `_pilot/v3_eval/` aggregator over existing L0–L5 suites; no new pack-eval trees; no Fresh; no VERSION/RC; park remediations as T19a+ | TEST_PLAN exit / STK-004 / NFR-100 |
| 2026-12-08 | Captain `accept Task T19` — existing-stack regression accepted; L0–L5 + L6 cite + always-on 12480; RB-01…10 clear; T20 ready only with written go; no auto-start; no Fresh | V3_TASKS progression gate |
| 2026-12-08 | Captain `Start Task T20` — RC packaging + captain activation; written go; plan not yet approved; agent must not self-Fresh; no product auto-apply | V3_TASKS progression gate / REL-101 |
| 2026-11-12 | Matrix repo is the m4tr!x kit source of truth | Replace fixed `D:\cursor-org-kit` master; self-locate from clone + `~/.cursor/m4trix/kit.json` |
| 2026-11-12 | Install only on explicit captain command; `-Fresh` wipes prior m4trix globals | No silent machine wiring; clean cutover |
| 2026-11-12 | Auto-apply workspaces off by default | Per-project apply must be requested |
| 2026-11-12 | beforeSubmitPrompt emits only `continue` / `user_message` | Match current Cursor hook docs; use sessionStart for reminders |
| 2026-11-12 | Retire m4tr!x beforeSubmitPrompt registration | No-op `continue:true` added overhead without validation benefit; sessionStart covers advisories; install strips legacy entries |
| 2026-11-12 | hooks.json merge fails closed on malformed JSON + backup before write | Never silently replace user hooks; preserve all third-party properties |
| 2026-11-12 | sessionStart advises when project `.m4trix-kit.json` version is behind installed kit | Detect outdated workspaces without auto-upgrade |
| 2026-11-12 | EGM Blocking: missing requirements / security defects not risk-acceptable; implementation tradeoffs may be captain-accepted in writing | Reconcile template vs skill; captain approval still mandatory |
| 2026-11-12 | Ignore tracked `docs/sdlc/.m4trix-kit.json`; package-source excludes .git/caches/markers | Machine kitRoot is not portable repo config |
| 2026-11-12 | package-source enumerates with -Force + ZipFile API | Reliably include hidden `.cursor` trees on Windows |
| 2026-11-12 | Install/Fresh preflight validates sources + hooks.json before any managed mutation | Prevent partial Fresh cleanup on malformed hooks |
| 2026-11-12 | Preserve hooks.json top-level metadata; collision-resistant backups | Third-party config semantics + safe repeated installs |
| 2026-11-12 | `M4TRIX_CURSOR_HOME` override for isolated install tests | Smoke can prove fail-closed without touching real ~/.cursor |
| 2026-11-12 | Merge Karpathy four principles into `04-code-craft` (not a separate always-on rule) | Avoid token duplication; MIT attribution in ecc-cherry-pick |
| 2026-11-12 | Decision hierarchy: correctness/security/scope → architecture → production → reuse → simplicity → tokens | Resolve craft vs reuse vs ceremony conflicts |
| 2026-11-12 | Context engineering via expanded `03-token-discipline` + richer ACTIVE_TASK + compact HANDOFF | Progressive load/prune without new infra or always-on rule |
| 2026-11-12 | Soft context budgets by scale; no hard token caps | Never drop security/approvals/AC for a budget |
| 2026-11-12 | EGM via egm-review skill + pipelines; no 13th agent; patches skip | Fresh Task = Goldfish isolation on Cursor; Apache-2.0 attribution |
| 2026-11-12 | Delivery voice: no Cursor/IDE attribution in product docs, commits, PRs | Product repos stay team-branded; Matrix kit install docs may name the IDE |
| 2026-11-12 | Delivery voice covers kit commits too; strip IDE trailers via commit-msg + CLI attribution off | Injected `Co-authored-by: Cursor` still creates GitHub contributors; rules alone cannot block the injector |
| 2026-11-12 | Selective design-eng principles via on-demand `ui-craft` / `ui-stress` (emilkowalski/skills MIT); no new agents/skills | Improve UI quality without always-on token cost or process bloat; patches stay light |
| 2026-11-25 | M4TR!X v2.0 upgrade: extend v1.6.0; Recovery as skill not scale; max 2 new agents (debugger, ui-designer); research as skill; no LLM router; early minimal Guard (Task 2) + per-capability validators; isolated eval ≠ stable runtime ≠ source; metrics from Task 1; context always-on growth budget +25%; 16-task sequence; pilots before activation; no global install until Task 16 | Captain plan review refinements after field failures (regressions, loops, weak research/UI/routing/enforcement) |
| 2026-11-25 | Edit canonical kit sources during v2; do not Fresh-install unfinished v2; behavioural tests in separate eval workspace with project `.cursor` override | Keep installed 1.6.0 usable; avoid dual-tree accidental activation |
| 2026-11-25 | EGM Goldfish Blocking fixed: explicit RB-01…RB-10; debugger Must; Guard enforcement levels (preventive / completion-blocking / advisory); sibling eval workspace; ISO-002 no WIP Fresh; routing forward-declare; CTX-003 RC if metrics unavailable | Clear contradictions before captain lock |
| 2026-11-25 | Default T14 real-world pilots required before T15 RC; captain may defer T14 only in writing | Prevent instruction-only “success” without field evidence |
| 2026-11-25 | Captain `approve product spec for backlog` — PRD/REQUIREMENTS/DESIGN Locked; `docs/sdlc/V2_TASKS.md` is authoritative T1–T16 registry; debugger + ui-designer Must; T14 before T15; always-on +25% budget; next command `Start Task 1` only | Formal backlog sequencing after EGM |
| 2026-11-25 | T1 always-on byte baseline = 11043 (rules 00–05); +25% ceiling 13804 without DECISIONS exception; live eval labeled `isolation:unproven` until sibling fingerprint | Measured evidence in `_pilot/v2_baseline/` |
| 2026-11-25 | Captain `accept Task 1` — T1 accepted; T2 ready; no auto-start | Progression gate per V2_TASKS protocol |
| 2026-11-25 | Captain `Start Task 2` — Minimal Guard foundation in progress | Progression gate per V2_TASKS protocol |
| 2026-11-25 | T2 Guard: shared runner + result/evidence schemas + task-state validator + folder convention; PS 5.1 raw-JSON array checks | GRD-001 / NFR-001 / NFR-005; avoid plugin framework |
| 2026-11-25 | Captain `accept Task 2` — T2 accepted; T3 and T7 ready; no auto-start | Progression gate per V2_TASKS protocol |
| 2026-11-25 | Captain `Start Task 3` — Regression Lock in progress | Progression gate per V2_TASKS protocol |
| 2026-11-25 | Captain `accept Task 3` — T3 accepted; T4 ready; T7 still ready; no auto-start | Progression gate per V2_TASKS protocol |
| 2026-11-25 | Captain `Start Task 4` / approve plan — Recovery + Debugger in progress; budgets patch 2 / module 3 / product-critical 3; EGM skipped (thin locked DESIGN slice) | Progression gate + REC-005 defaults |
| 2026-11-25 | T4 Recovery: Guard recovery validator + pipeline-recovery + m4trix-debugger; attempts[] cumulative; rejected reuse needs newEvidence; rename-only blocked | REC-001…006 / GRD-002 |
| 2026-11-25 | Captain `accept Task 4` — T4 accepted; T5 ready; T7 still ready; no auto-start | Progression gate per V2_TASKS protocol |
| 2026-11-25 | Captain `Start Task 5` / approve plan — Intelligent routing in progress; EGM skipped (thin locked DESIGN slice); forward-declare research/ui-designer | Progression gate + RTE-001…004 |
| 2026-11-25 | T5 Routing: routing-policy.json + Evaluate-Routing + Guard routing validator; patch-minimal vs full attrs; deferred forward-declare; live ± Task evidence | RTE-001…004 / GRD-002 |
| 2026-11-25 | Captain `accept Task 5` — T5 accepted; T6 ready; T7 still ready; no auto-start | Progression gate per V2_TASKS protocol |
| 2026-11-25 | Captain `Start Task 6` / approve plan — Engineering research in progress; EGM skipped (thin locked DESIGN slice); skill not permanent agent | Progression gate + RSH-001…004 |
| 2026-11-25 | T6 Research: engineering-research skill + Guard research validator; findings require alternatives; fabricated sources fail; scale alone ≠ gate | RSH-001…004 / GRD-002 |
| 2026-11-25 | Captain `accept Task 6` — T6 accepted; T7 ready; T8 still blocked on T7; no auto-start | Progression gate per V2_TASKS protocol |
| 2026-11-25 | Captain `Start Task 7` — Solution proportionality in progress; EGM skipped (thin locked DESIGN SOL slice); no Guard proportionality validator in T7 (craft+verifier+pilot); no T8+ | Progression gate + SOL-001/002 / NFR-006 |
| 2026-11-25 | Captain `Approve plan T7 Solution Proportionality` — ladder in craft; verifier item 13; pipeline anti-promotion; proportionality_eval ±; no Guard proportionality validator | SOL-001/002 / NFR-006 |
| 2026-11-25 | T7 implement: Solution Escalation Ladder levels 1–4; significant-decision definition; `_pilot/proportionality_eval` script ± PASS; core always-on bytes 12015 ≤ 13804 | SOL-001/002 / EVAL-001 |
| 2026-11-25 | Captain `accept Task 7` — T7 accepted; T8 ready; no auto-start | Progression gate per V2_TASKS protocol |
| 2026-11-25 | Captain `Start Task 8` — UI/UX design intelligence in progress (planning); EGM skipped (thin locked DESIGN UI/UX flow steps 1–10 + UI-001…003); no T9+; plan not yet approved | Progression gate + UI-001…003 / RTE ui rows |
| 2026-11-25 | Captain `Approve plan T8 UI/UX design intelligence` — ship ui-designer; pipelines; routing promote; ui_designer_eval ±; no visualStatus (T9) | UI-001…003 / RTE |
| 2026-11-25 | T8 implement: `m4trix-ui-designer`; disposition; significant-UI routing mandatory; `_pilot/ui_designer_eval` script ± PASS; core always-on bytes 12151 ≤ 13804 | UI-001…003 / EVAL-001 |
| 2026-11-25 | Captain `accept Task 8` — T8 accepted; T9 ready; no auto-start | Progression gate per V2_TASKS protocol |
| 2026-11-25 | Captain `Start Task 9` — Visual and interaction verification in progress (planning); EGM skipped (thin locked DESIGN VIS-001/002 + visual validator row); no T10+; plan not yet approved | Progression gate + VIS-001/002 / GRD-002 / UI-003 |
| 2026-11-25 | Captain `Approve plan T9 Visual and interaction verification` — ship verificationEvidence + Guard visual; production-bar/verifier; defect gallery; visual_verify_eval ±; honest blocked; no fabricated renders; no T10 | VIS-001/002 / GRD-002 / UI-003 / EVAL-001 |
| 2026-11-25 | T9 implement: `visual.ps1`; verificationEvidence; routing significant-ui→visual; `_pilot/visual_verify_eval` ± PASS; core always-on bytes 12489 ≤ 13804; awaiting accept | VIS-001/002 / GRD-002 / EVAL-001 |
| 2026-11-25 | Captain `accept Task 9` — T9 accepted; T10 ready; no auto-start | Progression gate per V2_TASKS protocol |
| 2026-11-25 | Captain `Start Task 10` — Complete Guard + selective hooks in progress (planning); EGM skipped (thin locked DESIGN enforcement levels + GRD-003); no T11+; plan not yet approved | Progression gate + GRD-003 / RB-08 / NFR-001 / ISO-002 |
| 2026-11-25 | Captain `Approve plan T10 Complete Guard + selective hooks` — ship completion gate + completion validator; unregistered deny scripts; bypass matrix; ± eval; no default deny registration; no Fresh; no unbypassable claims | GRD-003 / RB-08 / EVAL-001 |
| 2026-11-25 | T10 implement: Invoke-CompletionGate + completion.ps1; pipelines/verifier wired; unregistered deny scripts; GUARD_BYPASS_MATRIX; guard_complete_eval ± PASS; core always-on bytes 12351 ≤ 13804; awaiting accept | GRD-003 / RB-08 / EVAL-001 |
| 2026-11-25 | Captain `accept Task 10` — T10 accepted; T11 ready; no auto-start | Progression gate per V2_TASKS protocol |
| 2026-11-25 | Captain `Start Task 11` — Independent verification / approval / security in progress (planning); EGM skipped (thin locked DESIGN fingerprints + VER-001…004); no T12+; plan not yet approved | Progression gate + VER-001…004 / RB-06 / RB-07 |
| 2026-11-25 | Captain `Approve plan T11 Independent verification, approval integrity, security-policy consistency` — ship approval fingerprints + Guard approval validator; Critical/High policy align; verifier independence; ± eval; no Fresh; no T12 | VER-001…004 / RB-06 / RB-07 / EVAL-001 |
| 2026-11-25 | T11 implement: ApprovalFingerprint + approval.ps1 always in CompletionGate; security/verifier VER-003 align; approval_fingerprint_eval ± PASS; core always-on bytes 12489 ≤ 13804; awaiting accept | VER-001…004 / RB-06 / RB-07 / EVAL-001 |
| 2026-11-25 | Captain `accept Task 11` — T11 accepted; T12 ready; no auto-start | Progression gate per V2_TASKS protocol |
| 2026-11-25 | Captain `Start Task 12` — Context / model policy / token optimisation in progress (planning); EGM skipped (thin locked DESIGN metrics + CTX-001…003); no T13+; plan not yet approved | Progression gate + CTX-001…003 / NFR-004 |
| 2026-11-25 | Captain `Approve plan T12 Context management, model policy, token optimisation` — audit+slim always-on; Measure-AlwaysOnBytes; model policy table; metrics template; context_token_eval ±; no new always-on rule files; no Fresh; no T13 | CTX-001…003 / NFR-004 / EVAL-001 |
| 2026-11-25 | T12 implement: Measure-AlwaysOnBytes + AUDIT; model policy DECISIONS/ecc; context_token_eval ± PASS; core always-on bytes 12480 ≤ 13804; awaiting accept | CTX-001…003 / NFR-004 / EVAL-001 |
| 2026-11-25 | Captain `accept Task 12` — T12 accepted; T13 ready; no auto-start | Progression gate per V2_TASKS protocol |
| 2026-11-25 | Captain `Start Task 13` — Comprehensive behavioural evaluation in progress (planning); EGM skipped (thin locked DESIGN T13 + EVAL-001 / REL-001 / RB-01…RB-10); no T14+; plan not yet approved | Progression gate + EVAL-001 / REL-001 / RB-* |
| 2026-11-25 | Captain `Approve plan T13 Comprehensive behavioural evaluation` — re-run T2–T12 suites + smoke; `_pilot/v2_eval` harness + integrated ±; RB-01…RB-10 checklist; park remediations as new IDs; no features; no Fresh; no T14 | EVAL-001 / REL-001 / RB-* |
| 2026-11-25 | T13 implement: `Invoke-V2IntegratedEval` all suites PASS; integrated ± PASS; always-on **12480** ≤ 13804; RB checklist drafted (RB-09→T15); awaiting accept | EVAL-001 / REL-001 / RB-* |
| 2026-11-25 | Captain `accept Task 13` — T13 accepted; T14 ready; no auto-start | Progression gate per V2_TASKS protocol |
| 2026-11-25 | Captain `Start Task 14` — Controlled real-world pilots; kit-first slice; EGM skipped (thin locked DESIGN T14 + EVAL-002); globals remain 1.6.0; no product-app touch until per-app auth | Progression gate + EVAL-002 / REL-001 |
| 2026-11-25 | Captain `Approve plan T14 Kit-side pilot scaffolding` — `_pilot/v2_real_pilots/` plan + templates only; no apps; no Fresh; no T15; field pilots deferred to second gate after `Authorize T14 pilots: …` | EVAL-002 |
| 2026-11-25 | T14 kit-first implement: `_pilot/v2_real_pilots/` scaffolding complete; awaiting per-app auth or written deferral; not accept-ready; no T15 | EVAL-002 |
| 2026-11-25 | Captain authorized T14 disposable synthetic pilot: create `_pilot/v2_real_pilots/apps/t14_disposable`, apply Matrix (no Fresh), bounded test + P4, delete app after; evidence retained; partial corpus (weaker than two real product apps); residual field risk documented | EVAL-002 |
| 2026-11-25 | Captain `Approve plan T14 Disposable pilot create-test-delete` — execute disposable create→test→delete slice | EVAL-002 |
| 2026-11-25 | T14 disposable implement: apply+analyze/test+P4 PASS; app deleted; evidence retained; partial synthetic corpus; awaiting accept (residual real-app field risk) | EVAL-002 |
| 2026-11-26 | Captain `Authorize T14 pilots: D:\rtmes_punjab\rtmes_punjab on pilot/t14-v2 — partial set; shapes=P4; compare-to-1.6.0=no; preserve-data=do not touch .env, Firebase prod, or unrelated dirty files` | EVAL-002 |
| 2026-11-26 | T14 rtmes_punjab implement: branch `pilot/t14-v2`; P4 agencyItemsFromJson JSON-list string + test PASS (`ab6154b`); main untouched; evidence under `_pilot/v2_real_pilots/`; awaiting accept | EVAL-002 |
| 2026-11-26 | Captain `accept Task 14` — T14 accepted with residual field risk (partial shapes=P4; one real app + disposable); T15 ready; no auto-start | Progression gate per V2_TASKS protocol |
| 2026-11-26 | Captain `Start Task 15` — Compatibility / migration / RC in progress; EGM skipped (thin locked DESIGN T15); REL-002 fixtures + docs + package RC; no Fresh on captain machine; no T16 | Progression gate + REL-002 / RB-09 / CTX-003 |
| 2026-11-26 | T15 implement complete awaiting accept: REL-002 38/38; smoke-t15 exit 0; `VERSION` 2.0.0; `dist/matrix-kit-2.0.0-src.zip`; RB-09 clear; Guard routing+regression ok; captain globals remain 1.6.0; no T16 | REL-002 / RB-09 / RB-10 / CTX-003 |
| 2026-11-26 | Captain `accept Task 15` — T15 accepted; completion gate ok; T16 remains blocked until written activation go; no auto-start; globals stay 1.6.0 | Progression gate per V2_TASKS protocol |
| 2026-11-26 | Captain `Activate globals 2.0.0 — globals only` — T16 in progress; limitations acknowledged (pilots/isolation/CTX-003/live evals/Guard process-gate); agent prepares checklist + git checkpoint only; captain executes Fresh; no product-app apply; freeze v2.0 after success | REL-001 / ISO-002 lift for T16 / T16 AC |
| 2026-11-26 | Captain `Fresh complete — verify T16` — POST_FRESH_VERIFY **FAIL**: `~/.cursor/m4trix/kit.json` still `1.6.0` (matches pre-backup); missing debugger/ui-designer agents + recovery/research skills; no product apply; T16 remains in_progress; captain must re-run Fresh | REL-001 / T16 AC |
| 2026-11-26 | Captain asked commit/push + docs + GitHub release — publish source `v2.0.0` while T16 machine activation remains FAIL; freeze still blocked until post-Fresh PASS | REL-001 / captain release request |

## Model policy

Captain DECISION 2026-12-10 — permanent model governance and Cost Guard.

| Role | Default | Override |
|------|---------|----------|
| Parent / captain chat | Prefer **Auto** (Cost when available) | Captain explicit pin (parent only) |
| Matrix-controlled Task / agent | `grok-4.7-medium` (explicit; never `inherit`) | Captain **use economy** → `grok-4.7-low` for that spawn; separate written approval → `gpt-6.2-sol-medium` for that spawn |
| Forbidden | Omitting Task `model`; `model: inherit`; silent substitute; any Matrix slug outside `allowList` unless captain **extends allowList in writing** | — |

Matrix overrides are **closed-set**: only allow-listed slugs. A written captain pin does **not** authorize an arbitrary third model until `model-policy.json` `allowList` is updated (or the captain explicitly extends it in `DECISIONS.md`).

| 2026-12-10 | Captain DECISION — Matrix Model Governance and Cost Protection: authorize Task models `grok-4.7-medium` (default), `grok-4.7-low` (economy), `gpt-6.2-sol-medium` (escalation only with separate written approval); remove unsafe inherit; Cost Guard (max 2 concurrent, 1 auto-retry, no nested without auth); preserve EGM isolation | Cost control without weakening SDLC/EGM |
| 2026-12-10 | EGM Goldfish (model governance): Majors resolved — closed-set captain pins; omit-model wording cites platform Task docs as premise + Matrix forbids omit regardless of frontmatter | EGM_REVIEW.md model-governance |
| 2026-12-10 | Captain `Accept model governance` + authorize Fresh globals / controlled rollout; pre-Fresh backup; no live model tests; no frontier escalation; stop at acceptance gate | MODEL_GOVERNANCE_ROLLOUT.md |
| 2026-12-10 | Captain `accept model governance rollout` — rollout accepted; authorize activate latest Matrix across all applied workspaces | MODEL_GOVERNANCE_ROLLOUT.md / ACTIVATION_ALL_WORKSPACES.md |

Detail (on-demand): `docs/sdlc/ecc-reference/model-policy.md` + `model-policy.json` + `cost-guard.md`. Always-on keeps only the one-liners in `03-token-discipline` / USER_RULES.

## Other decisions (continued)

| 2026-12-08 | Captain verification directive executed: audit + authorised toolchain install (rustup, VS Build Tools VCTools, cargo-audit) + pilot native verify; ERP plan drafted not implemented; T20 packaging/Fresh still require separate approval; prefer 3.0.0-rc.1 if VERSION parser allows | Consolidated captain directive 2026-12-08; preserve v2.0.0 rollback |

| 2026-12-08 | Captain APPROVED DEP-01 remediation (not risk-accept); APPROVED permanent ERP within directive; CONDITIONAL T20 for 3.0.0-rc.1; Fresh NOT authorised; stable v3 NOT authorised; git checkpoint + RC packaging authorised after gates | Captain consolidated directive 2026-12-08 |
| 2026-12-08 | DEP-01 closed via rusqlite 0.41.1 / libsqlite3-sys 0.39.1; ERP shipped with ApprovalRecordPath binding; EGM RC-B01/B02 resolved; VERSION set 3.0.0-rc.1 | Implementation + EGM_RC_REVIEW_RESOLUTION |
