# Stack pack migration — MANIFEST facade + rule map (T02→T04)

**Status:** T04 composition cutover complete (engine authority; constitution rules retained as dual-read twin)  
**Owner task:** T02 (contract) → **T04 (engine + smoke non-divergence)**  
**Baseline:** v2.0.0 `bootstrap/MANIFEST.json` `stacks` + `constitution/project-rules/stack-*.mdc`

## 1. Goals

1. Introduce pack contract under `stacks/` without rewriting product/module/patch/recovery pipelines (STK-005).  
2. Keep flutter / firebase / nodejs / python **behaviour preserved** on detect/apply with CMP-004 node refine (STK-004).  
3. Eliminate dual detect logic: `Compose-Stacks.ps1` is the single detection/compose authority; apply consumes its JSON (STK-003).

## 2. MANIFEST facade plan

| Phase | MANIFEST `stacks` role | Apply / detect authority |
|-------|------------------------|--------------------------|
| T02 | Authoritative for live apply | `apply-to-workspace.ps1` + MANIFEST detect arrays |
| T02–T04 shim | Thin facade | Dual-read allowed with non-divergence fixtures |
| **T04 done** | Thin facade for the four v2 stacks (detect/rules/agents shape) | **`bootstrap/Compose-Stacks.ps1`** → apply uses `autoApplicable` + pack-resolved rules/agents |

### Facade rules (binding)

- MANIFEST `stacks` stays the **four v2 stacks** (flutter/firebase/nodejs/python). New packs (typescript+) register in `stacks/registry.json` only unless a later task explicitly expands the facade.  
- Facade fields for v2 stacks stay: `detect`, `rules`, `agents`, optional `additive`.  
- Pack-rich fields live only in `stacks/packs/<id>/manifest.json`.  
- Fixture **FAIL** if facade rules/agents basenames diverge from pack manifests (`stacks/fixtures/Invoke-FacadeNondivergenceTests.ps1`).  
- CMP-004 may **narrow** nodejs vs historical “any package.json” MANIFEST detect array — intentional; engine owns truth.  
- **T05:** `typescript` pack is registry + Compose authority; apply copies its rules when `autoApplicable` includes `typescript`.
- **T06:** `svelte` pack is registry + Compose authority; apply copies its rules when `autoApplicable` includes `svelte`. Kit-only-with-justification note ships in pack refs.
- **T07:** `design-web-desktop` pack is registry-only, kind=`design`; never detect-forced; captain `ExplicitEnable` / `ApprovedPacks` activates when UI significant on web/desktop. DESIGN_SYSTEM strategy lives as pack refs (M3 preserved; no Apple assets).
- **T08:** `rust` pack is registry-only, kind=`language`, `requiresCaptainApprovalToEnable=true`; Cargo detect (prefer `src-tauri/Cargo.toml`, exclude `target`/`vendor`/`.cargo`) → pending until ApprovedPacks/ExplicitEnable; fmt/clippy/tests + unsafe REVIEW hook in pack refs.
- **T09:** `tauri` pack is registry-only, kind=`runtime`, `requiresCaptainApprovalToEnable=true`; detect `src-tauri/tauri.conf.json`; `requiresAll: ["rust"]`; capability/CSP/IPC instruction hooks in pack refs; agent deferred to T16.
- **T10:** `tokio` pack is registry-only, kind=`library`, `requiresCaptainApprovalToEnable=true`; detect exact `tokio` crate dep in app `Cargo.toml` (prefer `src-tauri/Cargo.toml`; exclude `target`/`vendor`/`.cargo`); `requiresAll: ["rust"]`; cancel/shutdown test REVIEW hook; soft `composesWith` never silent-enables; guidance via `m4trix-rust` (no `m4trix-tokio` agent).
- **T11:** `sqlite` pack is registry-only, kind=`persistence`, `requiresCaptainApprovalToEnable=true`; detect exact `rusqlite` crate dep **or** `*.sql` under a `migrations` directory; `requiresAll` empty; migration evidence REVIEW hook; soft `composesWith` never silent-enables; agent `m4trix-sqlite` deferred to T16.
- **T12:** `sqlite-fts5` pack is registry-only, kind=`persistence`, `requiresCaptainApprovalToEnable=true`; detect `migrations/*.sql` containing case-insensitive `USING fts5`; `requiresAll: ["sqlite"]`; lexical≠semantic + privacy AC; soft `composesWith` never silent-enables; guidance via `m4trix-sqlite` (T16; no separate FTS agent).
- **T13:** `swift` pack is registry-only, kind=`language`, `requiresCaptainApprovalToEnable=true`; detect `Package.swift` / native `*.xcodeproj`|`*.xcworkspace` / `*.swift` with noise excludes (`.build/`, `.swiftpm/`, `DerivedData/`) and Flutter-host hygiene (ignore Flutter platform dirs when `pubspec.yaml` present); independent of Tauri; soft `composesWith` names `macos-native` / `swift-rust-interop` (packs land T14/T15); agent `m4trix-swift` deferred to T16.
- **T14:** `macos-native` pack is registry-only, kind=`platform`, `requiresCaptainApprovalToEnable=true`; detect SPM `.macOS(`, `*.entitlements`, or `*.plist` with `NS*UsageDescription` with Flutter-host hygiene; `requiresAll: ["swift"]`; permission/denied + signing notes + `nativeApiApprovals` / platform-verify honesty hooks; soft `composesWith` names `swift-rust-interop`; guidance via `m4trix-swift` (T16; no separate macos agent).
- **T15:** `swift-rust-interop` pack is registry-only, kind=`interoperability`, `requiresCaptainApprovalToEnable=true`; detect `*ffi*.h` / `*bridging-header*.h` / `module.modulemap` with noise excludes + Flutter-host hygiene; `requiresAll: ["swift", "rust"]`; ABI/ownership/boundary-test + `interopContracts` instruction hooks; soft `composesWith` names `macos-native`; never silent-enable from both-languages-alone; guidance via `m4trix-swift` (T16; no separate interop agent).

### Copy strategy (chosen in T04)

Constitution `stack-*.mdc` files were **copied** into `stacks/packs/<id>/rules/` (Windows-friendly). Constitution paths remain on disk; apply prefers pack paths from Compose. Hashes must match during dual-read (`Invoke-FacadeNondivergenceTests.ps1`).

## 3. Stack-rule migration map (STK-004)

| Pack id | Constitution twin (retained) | Pack path (apply authority) |
|---------|------------------------------|-----------------------------|
| `flutter` | `constitution/project-rules/stack-flutter.mdc` | `stacks/packs/flutter/rules/stack-flutter.mdc` |
| `flutter` | `constitution/project-rules/stack-flutter-reusability.mdc` | `stacks/packs/flutter/rules/stack-flutter-reusability.mdc` |
| `firebase` | `constitution/project-rules/stack-firebase.mdc` | `stacks/packs/firebase/rules/stack-firebase.mdc` |
| `nodejs` | `constitution/project-rules/stack-nodejs.mdc` | `stacks/packs/nodejs/rules/stack-nodejs.mdc` |
| `python` | `constitution/project-rules/stack-python.mdc` | `stacks/packs/python/rules/stack-python.mdc` |

### Agents

Kit `agents/m4trix-*.md` remain canonical; pack manifests reference them via `../../../agents/...`.

### Shim invariant (verified in T04)

1. Detect for flutter/firebase/python equivalent to pre-T04; nodejs follows **CMP-004**.  
2. Applied rule basenames match today’s set (flutter includes reusability).  
3. Smoke (`bootstrap/smoke-tests.ps1`, mixed_stack_smoke) still plans/copies those rules into `.cursor/rules`.

## 4. Composition entrypoints

| Path | Role |
|------|------|
| `bootstrap/Compose-Stacks.ps1` | Detect + compat + approval split + JSON |
| `bootstrap/apply-to-workspace.ps1` | Calls Compose; copies pack rules/agents |
| `stacks/registry.json` | Registered packs + load order |
| `stacks/fixtures/compose/Invoke-ComposeFixtureTests.ps1` | CMP-004 + approval ± fixtures |
| `stacks/fixtures/Invoke-FacadeNondivergenceTests.ps1` | Facade↔pack basename + hash twins |

## 5. Out of scope (later tasks)

- `m4trix-typescript` / `m4trix-svelte` / `m4trix-rust` / `m4trix-tauri` / `m4trix-sqlite` / `m4trix-swift` agent files (T16; routing forward-declared; tokio guidance via rust — no m4trix-tokio)  
- Guard `stack-registry` / composition / `unsafe-rust` / `tauri-capability` / `csp-policy` / `ipc-interop-contract` / concurrency / `db-migration` adapters — **shipped in T17** (see `bootstrap/guard/validators/` + `GUARD_BYPASS_MATRIX.md`)  
- Pipeline skill edits  
- `install-globals -Fresh`  
- Deleting constitution `stack-*.mdc` (keep until a later prune task with captain OK)  
- Expanding MANIFEST facade to include typescript/svelte/design-web-desktop/rust/tauri/tokio/sqlite/sqlite-fts5 (registry-only unless captain later expands)
