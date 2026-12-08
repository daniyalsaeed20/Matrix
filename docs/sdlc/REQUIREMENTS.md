# Requirements — M4TR!X v3.0 Multi-Stack Engineering Expansion

**Status:** Locked  
**Source PRD:** [PRD.md](PRD.md)  
**Audit / research:** [AUDIT_V3.md](AUDIT_V3.md), [RESEARCH_V3.md](RESEARCH_V3.md)  
**Last updated:** 2026-12-08  
**Locked by:** captain `approve product spec for backlog` (2026-12-08)  
**Baseline preserved:** All locked v2 Must requirements remain in force unless explicitly superseded below (see §Preserved v2).

## Preserved v2 (binding)

Unless a v3 ID explicitly narrows them, the following v2 capability families remain Must: REG-*, REC-*, RSH-*, RTE-* (extended), SOL-*, UI-*, VIS-*, GRD-001…003 (extended), VER-*, CTX-001…003, ISO-*, EVAL-*, REL-* (version targets update to 2.0→3.0), PROG-001, NFR-001…007.

**Explicit supersession:** RTE stack rows and MANIFEST stack schema are extended by STK-* / CMP-*; agent-count non-goal from v2 (“max 2 permanent agents”) is **superseded** by PRD F10 for this epic only — new agents limited to the DESIGN matrix.

---

## Functional requirements

### Universal foundations

| ID | Requirement | Priority | Happy | Fail | Edge |
|----|-------------|----------|-------|------|------|
| UNI-001 | Shared engineering principles document covers simplicity, architecture fitness, readability, reuse, type safety, SoC, secure defaults, testability, resource management, dependency discipline, a11y, backward compatibility, observability, evidence-based change | Must | Packs reference UNI; craft aligns | Speculative abstraction / dependency sprawl without justification → reject | Patch may cite subset |
| UNI-002 | Explicit anti-patterns: speculative layers, unnecessary deps, uncontrolled architecture expansion, fix/regression thrash without Regression Lock | Must | Called out in foundations + verifier | Ignored thrash → recovery/regression validators | Captain may accept documented exception |

### Stack pack contract & registry

| ID | Requirement | Priority | Happy | Fail | Edge |
|----|-------------|----------|-------|------|------|
| STK-001 | Each pack has a validated manifest with required keys: `id`, `version`, `kind`, `compat`, `detect`, `rules`, `agents`, `references` (must include or point to architecture, coding, security, performance, testing, deps, antiPatterns), `verification`, `guardAdapters`, `fixtures` (path or empty array), `licence`; optional: `templates`, `requiresCaptainApprovalToEnable`, `displayName`, `officialSources`, `dependencyPolicy` | Must | Registry validate ok | Missing required fields → BLOCK | Optional templates absent OK |
| STK-002 | Pack **kind** ∈ {language, framework, runtime, persistence, library, platform, interoperability, design} | Must | Correct classification | Mis-kind that breaks composition → fail | One pack one primary kind; `design` = knowledge-only (never forced solely by weak detect) |
| STK-003 | Validated stack registry lists all packs; composition engine is the single detection/apply authority (no divergent hardcoding long-term) | Must | apply/detect use registry | Dual divergent logic without migration plan → fail T04 | Temporary shim documented |
| STK-004 | Existing flutter/firebase/nodejs/python behaviour preserved by default when markers unchanged | Must | v2 smoke/REL still pass | Existing stack missing after upgrade → release blocker | Kit repo may still install all packs for dogfood |
| STK-005 | Future packs addable without rewriting product/module/patch/recovery pipelines | Must | New pack = registry+files+routing rows | Pipeline fork per stack → fail craft | Skill text may mention packs generically |
| STK-006 | Pack knowledge is file-scoped / on-demand; must not dump deep references into always-on 00–05 | Must | Core bytes ≤ ceiling | Core bloat without DECISIONS → CTX fail | Thin pointers OK |

### Detection & composition

| ID | Requirement | Priority | Happy | Fail | Edge |
|----|-------------|----------|-------|------|------|
| CMP-001 | Detection identifies candidate packs from markers/globs defined in pack manifests | Must | Multi-pack apps compose | Unknown stack → advisory + no invent | Conflicting markers → REVIEW |
| CMP-002 | Detection **does not** authorise adding a new runtime, framework, or backend; enabling packs with `requiresCaptainApprovalToEnable=true` needs recorded captain approval fingerprint | Must | Approval present → enable | Auto-enable Tauri/Rust/Swift/etc. on weak markers → BLOCK | Existing v2 stacks may keep auto-apply-on-detect for backward compat (documented) |
| CMP-003 | Multiple compatible packs supported in one app; incompatible sets blocked or REVIEW per registry `compat` | Must | TS+Svelte+Tauri+Rust OK | Forbidden combo applied → fail | Soft conflicts advisory |
| CMP-004 | TypeScript detection independent of Node service architecture. **Locked detect policy:** (1) `typescript` from `tsconfig.json` / `*.ts` / `*.tsx`; (2) `nodejs` only when `package.json` exists **and** at least one of: server/backend markers (`functions|backend|api|server` package.json, Express/Fastify/Nest deps, or captain `-IncludeNode` / explicit enable); (3) Vite/Svelte/Tauri frontend `package.json` without those markers → typescript ± svelte ± tauri, **not** Node backend architecture rules | Must | Svelte+Vite TS app gets typescript(+svelte) without Node service rules dominating | TS frontend forced into Express-style architecture → fail | Approved Node API still gets nodejs pack |
| CMP-005 | Re-apply is idempotent: no duplicate rules/agents; no overwrite of customized captain SDLC without approval | Must | Second apply no-op/safe | Clobber user PRD → blocker | m4trix-* agents overwrite on re-apply (existing policy) |

### Technology packs (summary AC — detail in pack specs at build)

| ID | Pack | Must include | Happy | Fail | Edge |
|----|------|-------------|-------|------|------|
| PKG-TS | typescript | Strict for new projects; explicit contracts; runtime validation at external boundaries; controlled async; structured errors; naming; static analysis; unit tests | Greenfield tsconfig strict | `any` sprawl / unvalidated boundaries shipped as done | Existing loose TS: migrate proportionally |
| PKG-SV | svelte | Svelte 5 + TS idioms; runes where appropriate; feature organisation; reusable components; tokens; a11y; responsive; cleanup; component tests; visual verify when significant | Idiomatic Svelte 5 | Legacy Svelte 4 patterns forced on new work | SvelteKit only with justification |
| PKG-DS | design-web-desktop (design-system expansion) | Preserve M3/Flutter; add web/desktop semantic tokens & patterns informed by HIG/Fluent/WCAG; states; visual evidence; pack id `design-web-desktop` | One coherent system per app surface | Multiple competing UI frameworks installed unused | Native SwiftUI uses platform patterns |
| PKG-RS | rust | Ownership, errors, modularity, safe concurrency, dep discipline, fmt, clippy, tests, benches optional, restricted unsafe | Idiomatic crate | Unnecessary workspace/trait abstraction | `unsafe` requires REVIEW evidence |
| PKG-TA | tauri | Tauri 2 arch; typed IPC; validation; capabilities; least privilege; **restricted CSP** (non-disabled; documented allowlist — empty/permissive/`dangerousDisableAssetCspModification` without justification → BLOCK/REVIEW); scoped native ops; state; plugin governance; window lifecycle; packaging. **High-risk capability class** (unrestricted FS, shell, open-external, broad HTTP, or equivalent) = **BLOCK** until captain capability-expansion fingerprint; narrow scoped expansions may be REVIEW | Capability-minimal app | Unrestricted fs/shell without captain fingerprint | Presentation ≠ authoritative business logic; missing IPC contract when command surface changes → BLOCK (semantic correctness still human REVIEW) |
| PKG-TK | tokio | Bounded concurrency; backpressure; cancel; timeouts; retries; supervised tasks; graceful shutdown; bounded blocking | Shutdown/cancel tests pass | Unbounded spawn storms | Mixed sync/async edges documented |
| PKG-SQL | sqlite | Embedded persistence; parameterised SQL; migrations; FK; transactions; controlled writers; WAL eval; perf; backup/restore; integrity; retention; **`requiresCaptainApprovalToEnable=true`** (not silent-enable via soft compose) | Migrations evidenced | String-concat SQL | Prefer embedded vs server DB when fit |
| PKG-FTS | sqlite-fts5 | Indexing; tokenisation; safe query construction; BM25; source refs; sync; rebuild; update/delete consistency; realistic perf tests; **privacy AC:** define index scope, no secrets/credentials in FTS corpus, retention/deletion with source rows, PII minimisation note; **`requiresCaptainApprovalToEnable=true`**; lexical ≠ semantic | Lexical search correct | Marketed as semantic search; secrets indexed | Empty index / rebuild |
| PKG-SW | swift | Idiomatic Swift; SPM; structured concurrency; actors; ARC; optionals; errors; platform compat; logging; Swift Testing or XCTest | Native app independent of Tauri | Force Tauri for pure Swift apps | Linux Swift subset noted |
| PKG-MAC | macos-native | Documented Apple APIs only; permission check + denied handling; signing/hardened-runtime notes; helper lifecycle; native IPC; platform verify. **Sensitive API classes** (Accessibility, ScreenCapture, Keychain access beyond standard, privileged XPC helpers, broad Apple Events, etc.) require captain fingerprint + permission-check evidence + denied-permission UX evidence before done (**BLOCK** if missing). Never false-pass signing/TCC on unsupported hosts | Denied permission UX evidenced | Bypass OS protections; claimed pass without deny-path proof | Windows host → verify blocked |
| PKG-FFI | swift-rust-interop | Explicit ABI; ownership; alloc/free; pointer validation; thread safety; controlled errors; lifecycle; no cross-boundary unwind; boundary tests. When pack enabled or FFI/Tauri command surface changes: **missing contract artifact + boundary-test evidence = BLOCK**; semantic memory-safety proof remains human REVIEW (Guard honesty) | Simplest safe binding works | Hidden UB / unchecked pointers; done without contract | Prefer helper process when safer |

### Agents & pipelines

| ID | Requirement | Priority | Happy | Fail | Edge |
|----|-------------|----------|-------|------|------|
| AGT-001 | Retain captain-led org; single product/module/patch/recovery pipeline set | Must | Route to min agents | Per-stack pipeline clones → fail | Patch may skip unused stack agents |
| AGT-002 | Specialists per **locked** DESIGN §6.1 (six new implementers; performance optional/parked); routing-policy updated; unnecessary agents marked for trivial patches | Must | Calculate includes new stacks | Mandatory agent missing after intro task → routing fail | Forward-declare until intro milestone; captain may drop optional performance only |
| AGT-003 | Product/requirements/architect/designer/research/security/verifier/recovery understand multi-stack composition | Must | Specs name pack kinds | Specs assume Flutter-only → incomplete | Mixed Flutter+Tauri apps document dual surfaces |
| AGT-004 | EGM + progressive context + Elephant/Goldfish + captain authority preserved | Must | Product EGM runs | Fake same-chat Goldfish → invalid | |

### Guard expansion

| ID | Requirement | Priority | Happy | Fail | Edge |
|----|-------------|----------|-------|------|------|
| GRD-100 | New validators/adapters cover: registry, composition/routing, technology approval, dependency/licence (see DESIGN licence policy), detectable architecture boundaries, IPC/FFI **contract presence**, Tauri capability expansion (high-risk BLOCK), unsafe Rust review flag, migration evidence, concurrency risk flags, native permission **approval+denied-path** evidence, performance evidence, visual, regression, platform-specific verify, rule-scope/context discipline | Must | ± fixtures per adapter | Capability ships instruction-only when mechanical check feasible → incomplete | Semantic-only → REVIEW/ADVISORY |
| GRD-101 | Findings classified BLOCK \| REVIEW \| ADVISORY; never claim semantic guarantee | Must | Classes in JSON result | All issues forced BLOCK incorrectly OR silent pass | High-risk Tauri capabilities never advisory-only |
| GRD-102 | Evidence + approval fingerprints for pack enable **and** capability expansion (`capabilityApprovals` with before/after hash); sensitive macOS API class approvals | Must | Fingerprint mismatch blocks done | Self-approve enable/expansion → fail | |
| GRD-103 | Bypass matrix updated for new validators | Must | Honest holes listed | Undocumented mandatory bypass → release blocker | |

### Pilot, test, release

| ID | Requirement | Priority | Happy | Fail | Edge |
|----|-------------|----------|-------|------|------|
| PIL-001 | Disposable reference app under `_pilot/` using Tauri, Svelte, TS, Rust, Tokio, SQLite, FTS5; separate testable macOS/interop slice (packs T14/T15 available before T18 accept) | Must | Surfaces demo’d with evidence | Pilot becomes production MATRIX app → out of scope fail | macOS slice blocked on Windows with evidence |
| PIL-002 | Pilot shows task dashboard, settings, reusable UI, controlled background jobs, persistence, searchable history (privacy AC), native capability detection, resource measurement; **Must** ship **capability-minimal** Tauri defaults (broad scopes = fixture fail) | Must | AC checklist evidence | Fake screenshots → VIS fail; unrestricted pilot capabilities | |
| PIL-003 | Kit gains **no** automatic build/deploy/workspace-upgrade capability without separate captain approval | Must | Manual scripts only | Silent upgrade hook → blocker | |
| TST-001 | Unit/behaviour fixtures for every pack, detection, composition, deps resolution, rule activation, specialist routing, captain approval, install/apply, upgrade/rollback, missing toolchains, unsupported platforms, unknown stacks, existing stack regression | Must | Suites green or honest skip | Unrun platform tests marked passed → integrity fail | |
| REL-100 | Migration 2.0→3.0 + rollback procedure verified before activation | Must | Fixtures pass | Hooks/SDLC clobber → blocker | |
| REL-101 | Activation (T20) only after captain written go; agent must not self-Fresh unfinished v3 | Must | Same as v2 ISO pattern | WIP Fresh → stop | |

---

## Non-functional requirements

| ID | Category | Requirement | Measure |
|----|----------|-------------|---------|
| NFR-100 | Compatibility | v2 stacks, install, hooks merge, SDLC preservation, delivery voice, Guard completion gate remain | Smoke + REL + Guard suites |
| NFR-101 | Token | Deep pack docs on demand; core always-on ≤ 13804 unless DECISIONS exception | Measure-AlwaysOnBytes |
| NFR-102 | Security | Least privilege defaults for Tauri/native; no secret in research; licence governance | Security + Guard |
| NFR-103 | Performance | Guard/registry checks remain lightweight; no full-repo scan every prompt | Smoke timing budget |
| NFR-104 | Observability | Machine-readable Guard results + ACTIVE_TASK evidence for new fields | JSON schemas |
| NFR-105 | Maintainability | Extend registry/composition; no speculative plugin frameworks beyond folder convention | Craft + EGM |
| NFR-106 | Platform honesty | Unsupported platform tests recorded blocked/skipped with reason | verificationEvidence.limitations |
| NFR-107 | Licence | Pack references OSI-friendly / public-domain / dual MIT-Apache; no embedding Apple Design Resources | RESEARCH_V3 + Guard licence adapter |

## Out of scope

- MATRIX desktop assistant product implementation  
- Unrelated technology stacks  
- Automatic global activation during T01–T19  
- Guaranteeing macOS verification on Windows hosts  

## Open questions

Elephant defaults confirmed by captain lock: agent set (six; performance parked BL-007), CMP-004 node/TS detect, macOS accept bar (blocked evidence OK on Windows), prefer zero always-on core growth. Always-on byte exception only via DECISIONS if measured necessity appears during build.

## Approval

- [x] EGM Blocking resolved  
- [x] Captain locked requirements (`approve product spec for backlog`) — 2026-12-08
