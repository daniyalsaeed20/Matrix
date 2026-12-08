# Audit — M4TR!X v3.0 multi-stack epic (T01)

**Status:** Accepted (T01)  
**Audit date (planning baseline):** 2026-12-08  
**Re-validated:** 2026-12-08 (Start Task T01)  
**Locked planning baseline by:** captain `approve product spec for backlog` (2026-12-08)  
**T01 started by:** captain `Start Task T01` (2026-12-08)  
**Auditor:** m4tr!x delivery org  
**Canonical kit root:** `E:\development\Matrix`  
**Git HEAD:** `90e44a3e1213636f6e2188c9dcd61e9647ffc44a` · tag `v2.0.0` · branch `main` tracking `origin/main`

## 1. Version inventory

| Layer | Version / state | Evidence |
|-------|-----------------|----------|
| Source `VERSION` | `2.0.0` | `VERSION` |
| Packaged RC zip | `dist/matrix-kit-2.0.0-src.zip` present | Disk 2026-12-08 |
| Rollback zip | `dist/matrix-kit-1.6.0-src.zip` present | Disk |
| Older archive | `dist/matrix-kit-1.5.3-src.zip` present | Disk (historical; not rollback target) |
| Git tag | `v2.0.0` @ `90e44a3` | `git describe` / `git rev-parse` |
| Installed globals `~/.cursor/m4trix/kit.json` | `version` **2.0.0**, `kitRoot` → this clone, `autoApplyWorkspaces` false | Live read 2026-12-08 T01 |
| Workspace marker `docs/sdlc/.m4trix-kit.json` | `version` **2.0.0**, stacks flutter/firebase/nodejs/python | Live read 2026-12-08 T01 |
| Planning ACTIVE_TASK | Was **V3-PLAN** `accepted` / `backlog_locked` | Superseded by T01 ACTIVE_TASK on Start Task T01 |
| Historical T16 residual | `_pilot/v2_activation/` still records POST_FRESH_VERIFY FAIL vs 1.6.0 era | Historical; live `kit.json` 2.0.0 is SoT — see §7 |

**Conclusion:** Canonical source and machine globals remain **v2.0.0**. T01 re-validation matches planning inventory. Historical T16 activation evidence stays residual documentation only.

## 2. Repository map (actual layout)

```text
Matrix/
  VERSION, README.md, INSTALL.md, HOW_MATRIX_WORKS.md
  agents/                 # canonical agent defs (14)
  skills/                 # 7 skills
  constitution/project-rules/   # always-on 00–05 + stack-*
  bootstrap/              # install, apply, MANIFEST, smoke, guard/, Measure-AlwaysOnBytes
  hooks/                  # advisory + unregistered deny candidates
  templates/sdlc/         # PRD…ACTIVE_TASK, routing-policy
  ecc-cherry-pick/        # on-demand references
  docs/sdlc/              # source of truth for kit dogfood
  docs/releases/
  dist/                   # gitignored packages
  _pilot/                 # smoke + v2 eval suites
  .cursor/                # applied copy of rules/agents/skills (dogfood)
```

There is **no** `stacks/` or `packs/` tree, **no** stack registry schema beyond flat `MANIFEST.json` `stacks`, and **no** TypeScript/Svelte/Tauri/Rust/Swift pack directories. Confirmed on T01 re-validation.

## 3. Pipelines, skills, agents

### Skills (7) — confirmed

| Skill | Role |
|-------|------|
| bootstrap-org | Apply kit after captain ask |
| pipeline-product / module / patch | Scale pipelines |
| pipeline-recovery | Investigation-first recovery (not a fourth scale) |
| egm-review | Elephant→Goldfish |
| engineering-research | Conditional research |

### Agents (14) — confirmed

| Class | Agents |
|-------|--------|
| Delivery / product | product, requirements, architect, design-system, scrum, docs-deploy |
| Quality | verifier, security, debugger, ui-designer |
| Stack implementers | flutter, firebase, node, python |

**Gap vs v3 directive (implementation later):** no typescript / svelte / tauri / rust / sqlite / swift / macos / interop specialists on disk yet. Product lock: **six** new pack agents planned; **performance** parked (BL-007).

### Always-on rules — re-measured T01

| Set | Files | Bytes (UTF-8 file length sum) |
|-----|-------|--------------------------------|
| Core 00–05 | `00`…`05-*.mdc` | **12480** (within v2 CTX-001 ceiling 13804; headroom 1324) |
| Stack (file-scoped) | flutter×2, firebase, nodejs, python | **4560**; not CTX-001 numerator |

Command: `bootstrap/Measure-AlwaysOnBytes.ps1` → `withinBudget=true` at 2026-12-08T10:04:10Z.

## 4. Stack detection & composition (current)

**Source of truth:** `bootstrap/MANIFEST.json` + duplicated logic in `bootstrap/apply-to-workspace.ps1`.

| Stack ID | Detect | Rules | Agent | Notes |
|----------|--------|-------|-------|-------|
| flutter | `pubspec.yaml`, `**/*.dart` | stack-flutter(+reusability) | m4trix-flutter | Primary mobile/desktop Flutter |
| firebase | firebase.json / .firebaserc / firestore.rules / `**/firebase_options.dart` | stack-firebase | m4trix-firebase | Additive |
| nodejs | package.json (root or functions/backend/api/server) | stack-nodejs | m4trix-node | `additive: true`; **TS conflated with Node** |
| python | requirements.txt / pyproject.toml / `**/*.py` | stack-python | m4trix-python | Flutter ephemeral py filtered |

**Composition today:** multi-detect allowed (smoke proves flutter+nodejs). Kit repo itself forces **all** MANIFEST stacks. Detection **applies** rules/agents — it does **not** ask captain before adding a stack pack to a workspace (acceptable for existing markers; unsafe as a pattern when adding optional heavy runtimes).

**Routing:** `docs/sdlc/routing-policy.json` + `bootstrap/guard/Evaluate-Routing.ps1` — stack rows only for flutter/nodejs/python/firebase.

## 5. Guard inventory — confirmed

| Validator | File |
|-----------|------|
| task-state | `validators/task-state.ps1` |
| regression | `validators/regression.ps1` |
| recovery | `validators/recovery.ps1` |
| routing | `validators/routing.ps1` |
| research | `validators/research.ps1` |
| visual | `validators/visual.ps1` |
| completion | `validators/completion.ps1` |
| approval | `validators/approval.ps1` |

Shared runner: `Invoke-M4trixGuard.ps1`; completion gate: `Invoke-CompletionGate.ps1`; fingerprints: `Get-ApprovalFingerprints.ps1`.  
Bypass honesty: `GUARD_BYPASS_MATRIX.md`.  
**T17 shipped:** stack-registry, stack-composition, technology-approval, dependency-licence, arch-boundary, ipc-interop-contract, tauri-capability, csp-policy, unsafe-rust, db-migration, concurrency-risk, native-permission, performance-evidence, platform-verify, rule-scope (+ severity classes; GUARD_BYPASS_MATRIX updated). visual/regression/routing pre-existed.

## 6. Regression baseline (preserve)

| Suite / capability | Location | Role |
|--------------------|----------|------|
| Smoke | `bootstrap/smoke-tests.ps1` | Install, hooks merge, mixed-stack detect |
| Guard unit fixtures | `bootstrap/guard/tests/` | Positive/negative validators |
| REL-002 migration | `_pilot/v2_migration/` | Fresh/reapply/hooks/SDLC safety |
| Routing / research / recovery / regression / visual / approval / completion evals | `_pilot/*_eval/` | Behavioural ± |
| Integrated v2 eval | `_pilot/v2_eval/` | T13 corpus |
| Real pilots scaffolding | `_pilot/v2_real_pilots/` | Field residual risk documented |
| Always-on bytes | `Measure-AlwaysOnBytes.ps1` | CTX-001 |
| Context / craft / EGM / UI / proportionality evals | `_pilot/context_*`, `craft_scenarios`, `egm_eval`, `ui_*`, `proportionality_eval` | Supporting suites |

**Protected behaviours for v3:** all of the above must remain green (or explicitly rebaselined with captain accept). Flutter/Firebase/Node/Python stack apply + routing must not regress.

**T01 baselineRev:** `v2.0.0` tag `90e44a3` + live globals `2.0.0`.

## 7. Reusable assets vs upgrade risks

### Reuse (prefer extend)

- MANIFEST apply model + merge policy (no silent SDLC overwrite)
- install-globals / Fresh preflight / hooks fail-closed merge
- Guard runner + completion/approval fingerprints
- routing-policy attribute → calculate → invoke → validate
- ACTIVE_TASK memory fields (routing, regression, recovery, research, egm, approval)
- EGM, pipelines, craft hierarchy, delivery voice, token discipline
- Measure-AlwaysOnBytes (stack rules already excluded from core budget)
- Pilot/smoke fixture patterns under `_pilot/`

### Risks

| Risk | Severity | Mitigation direction |
|------|----------|----------------------|
| Flat MANIFEST stacks insufficient for pack contract | High | Introduce registry + packs; migrate existing 4 stacks without behaviour change |
| `package.json` → nodejs will false-positive Svelte/Tauri/TS frontends | High | Split language vs runtime detection; refined markers + composition rules (CMP-004) |
| Always-on bloat if pack knowledge dumped into 00–05 | High | File-scoped stack rules + on-demand references only |
| New pack agents vs historical “max 2 permanent agents” note | Med | **Resolved at product lock:** six pack agents; performance parked (BL-007) |
| Windows host cannot fully verify Swift/macOS/native packs | High | Honest platform fixtures; mark macOS tests blocked unless runner available |
| Detection auto-applying new heavy stacks | High | `requiresCaptainApprovalToEnable` for new packs |
| Historical T16 ACTIVE_TASK vs live 2.0.0 globals | Med | Live markers SoT; optional hygiene BL-006; do not re-run Fresh for audit |
| Pilot smoke trees dirty/untracked vs source | Low | Do not treat `_pilot/*_smoke` dirty files as kit defects; keep out of v3 commits unless intentional |
| Dual detection logic (MANIFEST patterns vs apply-to-workspace.ps1) | Med | Single composition engine reading registry (T04) |

## 8. Architectural decisions that must be preserved

From `DECISIONS.md` / v2 locked design + v3 product lock (non-exhaustive, binding):

1. Captain owns approval gates; agents never self-activate globals or silent workspace apply  
2. Self-locating kit root (`M4TRIX_KIT_ROOT` / `kit.json`) — no fixed machine path  
3. Product / module / patch pipelines; recovery is a skill not a scale  
4. EGM required for product/module design; patches skip; Blocking classes as defined  
5. Guard is a **process gate**, not an OS sandbox — document bypasses  
6. No LLM router — deterministic routing-policy calculation  
7. Progressive context; always-on growth budget discipline  
8. Delivery voice: no IDE attribution in commits/PRs/product docs  
9. Solution Escalation Ladder + anti-promotion  
10. Existing Flutter + Material 3 design-system path remains valid  
11. Firebase-first; Node/Python only when approved for custom backends  
12. Dirty user SDLC / third-party hooks preservation on re-apply  
13. v3 pack evolution without pipeline rewrite; MANIFEST facade until composition engine lands  
14. Six new stack agents locked; performance agent parked until separate order  

## 9. Implementation blockers & platform limits

| ID | Blocker / limitation | Impact | Status |
|----|----------------------|--------|--------|
| B-01 | No Apple Silicon / macOS CI assumed on captain Windows machine | Swift, native macOS, signing, Accessibility/ScreenCapture tests cannot be marked passed here | Open (accepted) |
| B-02 | Rust/Tauri native toolchain not part of kit; must not global-install without approval | Pilot builds need explicit captain toolchain approval | Open |
| B-03 | Apple Design Resources cannot be embedded in kit (licence) | Design system may **reference** HIG principles only — no Apple asset redistribution | Open (policy) |
| B-04 | Lexical FTS5 ≠ semantic search | Pack must forbid marketing FTS as embeddings/RAG | Open (policy) |
| B-05 | Mechanical Guard cannot prove semantic IPC/FFI correctness | Classify REVIEW/ADVISORY where only human/security review works | Open (policy) |
| B-06 | Final permanent-agent count for new stacks | Was open in planning audit | **Resolved** — six agents; performance parked |

## 10. Audit verdict (T01)

m4tr!x **v2.0.0 is confirmed** as the correct baseline for modular stack-pack evolution (**v3.0**). Live inventory matches the planning AUDIT: delivery OS, Guard (8 validators), routing, four stacks, and always-on budget are solid reuse targets. Structural gaps (pack contract, detection/composition, TS≠Node, desktop/native packs, Guard adapters) remain **unimplemented by design** until later V3 tasks.

**T01 scope complete when:** this document is accepted as the refreshed baseline. **No kit behaviour change** in T01.

**T02 accepted** (2026-12-08): stack pack contract + registry under `stacks/` — see `stacks/MIGRATION.md`.

**T03 accepted** (2026-12-08): on-demand `ecc-cherry-pick/universal-engineering.md` (UNI-001/002); always-on core still **12480 ≤ 13804**.

**T04 accepted** (2026-12-08): `Compose-Stacks.ps1` is detect/compose authority; v2 packs registered; CMP-004 locked; apply wired; facade non-divergence + smoke green; always-on **12480 ≤ 13804**. Next only on captain `Start Task T05`.

**T05 accepted** (2026-12-08): `typescript` language pack registered (PKG-TS); Vite/TS ≠ Node fixtures green; routing row + `m4trix-typescript` forward-declare to T16; always-on **12480 ≤ 13804**. Next only on captain `Start Task T06`.

**T06 accepted** (2026-12-08): `svelte` framework pack registered (PKG-SV) with Kit-justification note; Svelte+Vite fixtures green (svelte+typescript ≠ nodejs); routing row + `m4trix-svelte` forward-declare to T16; always-on **12480 ≤ 13804**. Next only on captain `Start Task T07`.

**T07 accepted** (2026-12-08): `design-web-desktop` design knowledge pack registered (PKG-DS); DESIGN_SYSTEM strategy as kit refs; never detect-forced; ExplicitEnable activation fixtures green; M3/flutter preserved; no Apple assets; routing → `m4trix-design-system`; always-on **12480 ≤ 13804**. Next only on captain `Start Task T08`.

**T08 accepted** (2026-12-08): `rust` language pack registered (PKG-RS); `requiresCaptainApprovalToEnable`; fmt/clippy/tests + unsafe REVIEW hook; Cargo detect exclude target/vendor/.cargo; compose pkg-rs-* green; routing → `m4trix-rust` deferred T16; always-on **12480 ≤ 13804**. Next only on captain `Start Task T09`.

**T09 accepted** (2026-12-08): `tauri` runtime pack registered (PKG-TA); `requiresCaptainApprovalToEnable`; capability/CSP/IPC instruction hooks; detect `src-tauri/tauri.conf.json` + requiresAll rust; compose pkg-ta-* green; routing → `m4trix-tauri` deferred T16; always-on **12480 ≤ 13804**. Next only on captain `Start Task T10`.

**T10 accepted** (2026-12-08): `tokio` library pack registered (PKG-TK); `requiresCaptainApprovalToEnable`; Cargo.toml `tokio` crate dep detect + requiresAll rust; cancel/shutdown REVIEW hook; compose pkg-tk-* green (Passed:25); routing via `m4trix-rust` (no m4trix-tokio); always-on **12480 ≤ 13804**. Next only on captain `Start Task T11`.

**T11 accepted** (2026-12-08): `sqlite` persistence pack registered (PKG-SQL); `requiresCaptainApprovalToEnable`; rusqlite crate dep **or** `migrations/*.sql` detect; migration evidence REVIEW hook; compose pkg-sql-* green (Passed:30); routing → `m4trix-sqlite` deferred T16; always-on **12480 ≤ 13804**. Next only on captain `Start Task T12`.

**T12 accepted** (2026-12-08): `sqlite-fts5` pack registered (PKG-FTS); `requiresCaptainApprovalToEnable`; `requiresAll=["sqlite"]`; detect `migrations/*.sql` with `USING fts5`; lexical≠semantic + privacy AC; compose pkg-fts-* green (Passed:35); routing → `m4trix-sqlite` deferred T16; always-on **12480 ≤ 13804**. Next only on captain `Start Task T13`.

**T13 accepted** (2026-12-08): `swift` language pack registered (PKG-SW); `requiresCaptainApprovalToEnable`; Package.swift/Xcode/`*.swift` detect with Flutter-host hygiene; independent of Tauri; compose pkg-sw-* green (Passed:41); routing → `m4trix-swift` deferred T16; always-on **12480 ≤ 13804**. Next only on captain `Start Task T14`.

**T14 accepted** (2026-12-08): `macos-native` platform pack registered (PKG-MAC); `requiresCaptainApprovalToEnable`; `requiresAll=["swift"]`; SPM `.macOS(` / entitlements / TCC plist detect with Flutter-host hygiene; permission/denied + `nativeApiApprovals` + platform-verify honesty (D-03 blocked on Windows); compose pkg-mac-* green (Passed:47); routing → `m4trix-swift` deferred T16; always-on **12480 ≤ 13804**. Next only on captain `Start Task T15`.

**T15 accepted** (2026-12-08): `swift-rust-interop` interoperability pack registered (PKG-FFI); `requiresCaptainApprovalToEnable`; `requiresAll=["swift","rust"]`; `*ffi*.h` / bridging-header / `module.modulemap` detect with Flutter-host hygiene; ABI + `interopContracts` / boundary-test BLOCK hooks (semantic REVIEW honesty); compose pkg-ffi-* green (Passed:52); routing → `m4trix-swift` deferred T16; always-on **12480 ≤ 13804**. Next only on captain `Start Task T16`.

**T16 accepted** (2026-12-08): six pack agents landed (typescript/svelte/rust/tauri/sqlite/swift); pack `agents[]` wired; T16 `forwardDeclare` cleared; tauri mandatory; fts5/tokio routing rows; V3 progression table + Evaluate-Routing prefer V3_TASKS; pipelines mention packs without forks; smoke agent count **20**; always-on **12480 ≤ 13804**. Next only on captain `Start Task T17`.

**T17 accepted** (2026-12-08): fifteen DESIGN §7.2 Guard adapters + severity classes + CompletionGate auto-resolve + ± fixtures; `GUARD_BYPASS_MATRIX` updated (GRD-103); smoke/Guard green; always-on **12480 ≤ 13804**. Next only on captain `Start Task T18`.

**T18 accepted** (2026-12-08): disposable `_pilot/v3_desktop_reference/` + `_pilot/v3_macos_interop_slice/`; capability-minimal Tauri; PIL checklist evidence; macOS/cargo blocked honest; Vite build green; smoke/bytes green; always-on **12480 ≤ 13804**. Next only on captain `Start Task T19`.

**T19 accepted** (2026-12-08): `_pilot/v3_eval/` aggregator L0–L5 + L6 T18 cite + BYTES-STRICT all PASS; RB-01…10 clear; flutter/nodejs smoke + REL preserved; always-on **12480 ≤ 13804**. Next only on captain written go + `Start Task T20`.
