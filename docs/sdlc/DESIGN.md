# Design — M4TR!X v3.0 Multi-Stack Architecture

**Status:** Locked  
**Last updated:** 2026-12-08  
**Locked by:** captain `approve product spec for backlog` (2026-12-08)  
**Sources:** PRD.md, REQUIREMENTS.md, AUDIT_V3.md, RESEARCH_V3.md  
**Baseline:** v2.0.0 locked design (evolution, not replacement)

## 1. Architecture overview

```text
Captain
  → Pipeline (product | module | patch | recovery)   [UNCHANGED]
      → Classify attributes (incl. stacks[] / packIds[])
          → Evaluate-Routing.ps1 + routing-policy.json
              → Specialists (existing + pack-scoped)
                  → ACTIVE_TASK (+ techApprovals, platformEvidence, …)
                      → Guard (existing + stack adapters)
                          → Verifier → Captain accept

Stack layer (NEW):
  stacks/registry.json
    → packs/<id>/manifest.json + rules + refs + fixtures + guardAdapters
        → Compose-Stacks.ps1 (single composition engine)
            → apply-to-workspace / detect / routing attributes
```

**Preserved:** captain gates, EGM, progressive context, Guard process-gate honesty, install/apply safety, delivery voice, craft ladder, Flutter/M3, Firebase-first posture, four existing stacks by default.

**Added:** pack contract, registry, composition, new technology packs, agent/routing rows, Guard adapters, disposable pilot, 2.0→3.0 migration.

## 2. Universal engineering foundations

Ship on-demand doc: `ecc-cherry-pick/universal-engineering.md` (and workspace copy under `docs/sdlc/ecc-reference/`). Thin pointer from `04-code-craft` only if needed (prefer **no** core byte growth).

Principles (normative for packs): simplicity; proportionate architecture; readability; reuse before create; type safety; separation of concerns; secure defaults; testability; explicit resource lifetimes; dependency discipline; accessibility; backward compatibility; observability; evidence before claims.

Hard stops: speculative abstractions; unused framework installs; silent architecture promotion; regression thrash without Regression Lock.

## 3. Stack pack contract

### 3.1 On-disk layout (adapts to repo — new tree)

```text
stacks/
  registry.json                 # validated index
  schema/
    pack-manifest.schema.json
    registry.schema.json
  packs/
    flutter/                    # migrated from MANIFEST flat entries
    firebase/
    nodejs/
    python/
    typescript/
    svelte/
    design-web-desktop/         # design knowledge pack (not a detect-forced runtime)
    rust/
    tauri/
    tokio/
    sqlite/
    sqlite-fts5/
    swift/
    macos-native/
    swift-rust-interop/
```

Each pack directory (minimum):

| Path | Purpose |
|------|---------|
| `manifest.json` | Contract metadata |
| `rules/*.mdc` | File-scoped Cursor rules |
| `references/*.md` | On-demand architecture/coding/security/perf/test/deps/anti-patterns |
| `agents/` | Optional agent markdown if pack owns a specialist |
| `guard/` | Optional adapter scripts or check definitions |
| `fixtures/` | Detect/compose/negative fixtures |
| `templates/` | Optional snippets (not auto-installed app scaffolds unless captain asks) |

### 3.2 Manifest fields (normative)

```json
{
  "id": "tauri",
  "version": "1.0.0",
  "kind": "runtime",
  "displayName": "Tauri 2",
  "requiresCaptainApprovalToEnable": true,
  "compat": {
    "requiresAny": [],
    "requiresAll": ["rust"],
    "recommends": ["typescript", "svelte"],
    "conflicts": [],
    "composesWith": ["tokio", "sqlite", "sqlite-fts5"]
  },
  "detect": {
    "anyFiles": ["src-tauri/tauri.conf.json", "src-tauri/Cargo.toml"],
    "allFiles": [],
    "globs": [],
    "confidence": "high"
  },
  "rules": ["rules/stack-tauri.mdc"],
  "agents": ["../../../agents/m4trix-tauri.md"],
  "references": [
    "references/architecture.md",
    "references/coding.md",
    "references/security.md",
    "references/performance.md",
    "references/testing.md",
    "references/deps.md",
    "references/antiPatterns.md"
  ],
  "dependencyPolicy": "references/deps.md",
  "verification": ["capabilities-reviewed", "csp-restricted", "ipc-contract-present"],
  "guardAdapters": ["capability-expansion", "ipc-contract"],
  "fixtures": ["fixtures/"],
  "officialSources": ["https://v2.tauri.app/"],
  "licence": { "spdx": "MIT OR Apache-2.0", "notes": "See RESEARCH_V3" }
}
```

Kinds: `language` | `framework` | `runtime` | `persistence` | `library` | `platform` | `interoperability` | `design` (knowledge-only; matches STK-002).

**Field alias note:** `compat` is the normative key (STK-001). Do not use a parallel `compatibility` key.

### 3.3 Registry

`stacks/registry.json` lists pack ids, schema version, kitSemver compatibility (`"compatibleKit": ">=3.0.0-0"`), and load order. Guard `stack-registry` validator: schema + unique ids + referenced files exist.

### 3.4 Composition engine

New `bootstrap/Compose-Stacks.ps1` (name flexible at implement):

1. Load registry + pack manifests  
2. Detect candidates  
3. Apply compat (requires/conflicts)  
4. Split results: `autoApplicable[]` vs `pendingCaptainApproval[]`  
5. Emit JSON consumed by apply-to-workspace + ACTIVE_TASK.stacks  

**Migration:** `MANIFEST.json` `stacks` becomes a **generated or thin facade** during T02–T04, then apply script calls composition engine (eliminate divergent detect logic — AUDIT risk).

**Stack-rule file migration (STK-004):** T02 defines mapping from `constitution/project-rules/stack-*.mdc` → `stacks/packs/<id>/rules/`. T04 AC requires apply/smoke still resolve flutter/firebase/nodejs/python rules (copy or symlink strategy documented); no behaviour change for existing markers. Dual-read shim allowed only within T02–T04 with fixtures proving non-divergence.

**Backward compat:** flutter/firebase/nodejs/python keep `requiresCaptainApprovalToEnable=false` (detect→apply as today). New heavy packs default `true`. **sqlite**, **sqlite-fts5**, and **tokio** also `requiresCaptainApprovalToEnable=true` (soft `composesWith` never silent-enables persistence/async runtime packs).

## 4. Detection rules (initial)

| Pack | High-confidence markers (indicative) |
|------|--------------------------------------|
| flutter | pubspec.yaml + dart |
| firebase | firebase.json / .firebaserc / firestore.rules / firebase_options.dart |
| python | requirements.txt / pyproject.toml / non-ephemeral py |
| nodejs | **Locked (CMP-004):** `package.json` **and** (server/backend path package.json OR Express/Fastify/Nest-class deps OR captain `-IncludeNode` / explicit enable). Pure Vite/Svelte/Tauri frontend package.json → **not** nodejs backend rules |
| typescript | tsconfig.json / *.ts / *.tsx (language) |
| svelte | svelte.config.* / *.svelte |
| tauri | src-tauri/tauri.conf.json |
| rust | Prefer `src-tauri/Cargo.toml` when Tauri present; else nearest app `Cargo.toml` (exclude nested dependency checkouts / `target/`); tauri enable implies rust candidate |
| tokio | Detect as candidate via `tokio` dep; **enable only** with captain approval (or explicit ACTIVE_TASK enable) |
| sqlite | Candidate via migrations / rusqlite; **enable only** with captain approval |
| sqlite-fts5 | Candidate via FTS5 migrations; **enable only** with captain approval |
| swift | Package.swift / *.xcodeproj / *.swift |
| macos-native | macOS targets + pack enable / native API usage evidence |
| swift-rust-interop | FFI headers / explicit pack enable |
| design-web-desktop | Never forced by detect; activated when UI significant on web/desktop stacks |

Unknown stacks → ADVISORY (`unknown-stack`), do not invent packs.

## 5. Design system strategy

See [DESIGN_SYSTEM.md](DESIGN_SYSTEM.md). Summary:

- **Preserve** Flutter Material 3 path and `m4trix-design-system` ownership of tokens.  
- **Add** semantic token vocabulary + pattern catalog for web/desktop (Svelte/Tauri) informed by Apple HIG, Fluent 2, WCAG — **citations only**, no Apple Design Resource files.  
- One app chooses one primary visual system; do not install multiple competing component libraries unused.  
- Significant UI still uses ui-designer → render → critique → visualStatus.

## 6. Agent responsibility & routing matrix

### 6.1 Locked specialists (Elephant default for captain confirm)

**Ship (6):**

| Agent | Owns | Does not own |
|-------|------|--------------|
| m4trix-typescript | TS language engineering, tsconfig strict, boundary validation | Node server architecture (→ node) |
| m4trix-svelte | Svelte 5 UI architecture & components | Tokens (design-system); Tauri Rust core |
| m4trix-rust | Idiomatic Rust, unsafe review prep, Tokio pack guidance with rust | Product UX |
| m4trix-tauri | Tauri 2 app shell, capabilities, IPC surface | Frontend component styling details |
| m4trix-sqlite | SQLite + FTS5 persistence & search | Choosing server Postgres when embedded fits |
| m4trix-swift | Swift, macos-native APIs, FFI coordination | Tauri webview apps |

**Parked:** `m4trix-performance` → BACKLOG BL-007 (invoke only if captain enables later). Perf risks route to verifier + pack references + optional research until then.

**Enhance in place (no clone pipelines):** product, requirements, architect, design-system, ui-designer, research skill, security, verifier, debugger, scrum, docs-deploy, flutter, firebase, node, python.

**Rejected alternative:** one mega `m4trix-desktop` agent (too coarse for routing evidence).  
**Rejected alternative:** separate pipeline-product-tauri (violates AGT-001).

### 6.2 Routing policy additions

Extend `routing-policy.json`:

- `stacksContains: "typescript"` → conditional `m4trix-typescript`  
- svelte → `m4trix-svelte`  
- rust → `m4trix-rust`  
- tauri → mandatory `m4trix-tauri` + conditional rust/typescript/svelte as present  
- sqlite / sqlite-fts5 → `m4trix-sqlite`  
- swift / macos-native / swift-rust-interop → `m4trix-swift`  
- `securityRisk` or tauri capability expansion → `m4trix-security`  
- `perfRisk: true` → research/verifier + pack perf refs (performance agent only if BL-007 activated)  
- Forward-declare until intro tasks (mirror v2 T5 pattern)

Trivial patches: mark new implementers unnecessary unless stack file touch requires them.

## 7. Guard enforcement specification

### 7.1 Levels (unchanged honesty)

Preventive (hooks, when verified) · Completion-blocking · Advisory.

### 7.2 New checks (adapters under `bootstrap/guard/validators/` or `stacks/packs/*/guard/`)

| Check id | Class | Mechanical signal (examples) |
|----------|-------|------------------------------|
| stack-registry | BLOCK | Schema/files invalid |
| stack-composition | BLOCK/REVIEW | Conflict; missing requiresAll |
| technology-approval | BLOCK | pendingCaptainApproval without fingerprint |
| dependency-licence | REVIEW/BLOCK | See §7.3 licence policy |
| arch-boundary | REVIEW | Detected forbidden import path patterns when configured |
| ipc-interop-contract | **BLOCK** | Missing contract artifact or boundary-test evidence when interop pack enabled or Tauri/FFI command surface changes; semantic correctness → separate REVIEW |
| tauri-capability | **BLOCK** for high-risk class; REVIEW for narrow scoped expansions with ack | Capability set hash changed without matching `capabilityApprovals` fingerprint; high-risk = unrestricted FS/shell/open-external/broad HTTP/equivalent |
| unsafe-rust | REVIEW | `unsafe` added without ACTIVE_TASK note |
| db-migration | BLOCK | Schema change without migration evidence when pack active |
| concurrency-risk | REVIEW | Unbounded spawn patterns (heuristic) |
| native-permission | **BLOCK** | Sensitive macOS API class used without captain fingerprint + permission-check + denied-UX evidence |
| performance-evidence | REVIEW | perfRisk claims without measurements |
| platform-verify | BLOCK | Claimed pass on unsupported platform |
| csp-policy | BLOCK/REVIEW | CSP missing, disabled, or matches dangerous-permissive patterns without justification |
| rule-scope | ADVISORY/BLOCK | Pack rule placed in always-on core incorrectly |
| visual / regression | existing | unchanged |

Result JSON gains `severity` per check. Completion gate: any BLOCK with `ok=false`; REVIEW requires verifier/captain acknowledgment fields when policy says so.

**Non-claim:** adapters do not prove absence of vulnerabilities or correct FFI memory safety.

Update [GUARD_BYPASS_MATRIX.md](GUARD_BYPASS_MATRIX.md) in T17 — **release blocker** if new validators ship with undocumented mandatory bypasses (GRD-103 / REL).

### 7.3 Licence / dependency governance policy

| Class | Action |
|-------|--------|
| OSI-friendly / public domain / MIT / Apache-2.0 / BSD / dual MIT-Apache into **app** deps | Allow with record in research/deps note |
| Strong copyleft (GPL/AGPL) into **kit guidance templates** that would contaminate kit licensing | **BLOCK** unless captain written exception in DECISIONS |
| Strong copyleft in **pilot/app** deps | **REVIEW** + document obligations; captain ack for kit-shipped pilot |
| Proprietary UI asset packs (incl. Apple Design Resources) embedded in kit | **BLOCK** |
| Unknown / missing licence on newly recommended dep | **REVIEW** until identified |
| Medium licence ambiguity | May backlog with note after captain/security ack; not “passed” |

## 8. ACTIVE_TASK extensions

Additive fields (backward compatible):

```json
"stacks": {
  "detected": ["typescript", "svelte", "tauri", "rust"],
  "enabled": ["typescript", "svelte", "tauri", "rust"],
  "pendingApproval": [],
  "compositionArtifact": "_pilot/.../compose.json"
},
"techApprovals": [
  { "packId": "tauri", "by": "captain", "at": "...", "scopeFingerprint": "..." }
],
"capabilityApprovals": [
  {
    "packId": "tauri",
    "beforeHash": "...",
    "afterHash": "...",
    "diffSummary": ["fs:allow-app-read scoped"],
    "riskClass": "narrow|high",
    "by": "captain",
    "at": "..."
  }
],
"nativeApiApprovals": [
  {
    "apiClass": "ScreenCaptureKit",
    "by": "captain",
    "at": "...",
    "permissionCheckEvidence": "...",
    "deniedPathEvidence": "..."
  }
],
"interopContracts": [
  {
    "id": "swift-rust-abi-v1",
    "path": "docs/sdlc/evidence/ffi-contract.md",
    "boundaryTestsEvidence": "..."
  }
],
"platformVerification": {
  "macos": { "status": "blocked", "reason": "no macOS runner" }
}
```

## 9. Integration pilot (T18)

Location: `_pilot/v3_desktop_reference/` (disposable).

Stack: Tauri 2 + Svelte 5 + TypeScript + Rust + Tokio + SQLite + FTS5.  
Separate folder/slice: `_pilot/v3_macos_interop_slice/` (buildable only on macOS).

Features: task dashboard, settings, shared components, background jobs, persistence, FTS history search, capability detection stub, resource measurement hooks.

**Not** wired into install-globals. **Not** auto-applied to workspaces.

## 10. Migration & rollback

| Phase | Action |
|-------|--------|
| Dev | Edit canonical sources only; no Fresh of unfinished v3 |
| T02–T04 | Introduce stacks/*; facade MANIFEST; keep apply behaviour for v2 stacks |
| T05–T15 | Add packs/agents/validators incrementally; forward-declare routing |
| T19 | Full regression vs v2 suites |
| T20 | Package `matrix-kit-3.0.0-src.zip`; retain `2.0.0` rollback zip; captain Fresh only after written go |

Rollback: reinstall globals from `dist/matrix-kit-2.0.0-src.zip` per documented procedure (mirror `ROLLBACK_2.0.0.md` → `ROLLBACK_3.0.0.md`).

Customized `docs/sdlc` in product apps: never overwrite without approval (existing mergePolicy).

## 11. Testing strategy

See [TEST_PLAN.md](TEST_PLAN.md). Layers: schema → unit fixtures → compose detect ± → routing ± → Guard ± → smoke/REL → pack fixtures → pilot manual/platform → captain live procedures as needed.

## 12. Milestone registry

Authoritative task list: [V3_TASKS.md](V3_TASKS.md) (T01–T20). Do not renumber; remediations get suffix ids.

## 13. Risks & unresolved decisions

| ID | Item | Resolution path |
|----|------|-----------------|
| D-01 | Exact new agent count | **Locked:** six specialists; performance parked (BL-007) — confirmed by captain product-spec approval |
| D-02 | nodejs detect refinement heuristics | **Locked** CMP-004 / §4; T04 implements + fixtures |
| D-03 | macOS accept bar for T14/T18 | **Locked:** blocked evidence OK on Windows |
| D-04 | Tokio as separate pack vs rust reference chapter | Separate pack (composable) per directive; enable requires approval |
| D-05 | design-web-desktop as pack kind `design` | Yes — knowledge pack; kind enum includes `design` |

## 14. Approval

- [x] EGM Blocking resolved  
- [x] Captain locked design (`approve product spec for backlog`) — 2026-12-08
