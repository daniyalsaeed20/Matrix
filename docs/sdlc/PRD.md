# PRD — M4TR!X v3.0 Multi-Stack Engineering Expansion

**Status:** Locked  
**Owner:** m4tr!x captain  
**Scale:** product (kit upgrade epic)  
**Last updated:** 2026-12-08  
**Locked by:** captain `approve product spec for backlog` (2026-12-08)  
**Baseline:** m4tr!x **v2.0.0** (source + installed globals)  
**Target:** m4tr!x **v3.0.0**  
**Audit:** [AUDIT_V3.md](AUDIT_V3.md) · Research: [RESEARCH_V3.md](RESEARCH_V3.md)  
**Supersedes for active planning:** v2.0 PRD content (historical lock retained in git tag `v2.0.0` / `V2_TASKS.md`)

## Problem

v2.0.0 delivers a reliable captain-led org (pipelines, Guard, routing, recovery, research, UI designer) for **Flutter, Firebase, Node.js, and Python**. Field demand now includes first-class **TypeScript-as-language**, **Svelte 5**, **Tauri 2**, **Rust/Tokio**, **SQLite/FTS5**, **Swift**, and **native macOS / FFI** engineering. Today those concerns are either missing or incorrectly folded into Node/Flutter guidance. Without a **modular stack-pack architecture**, every new technology risks rewriting pipelines, duplicating rules, bloating always-on context, or auto-authorising heavy runtimes via naive detection.

## Audience

- Captain operating m4tr!x across multi-stack apps  
- Kit maintainers extending packs without pipeline forks  
- Applied workspaces after **explicit** v3 activation (not automatic)

## Goals

1. Establish a **stack pack contract + registry + composition** so languages, frameworks, runtimes, persistence, libraries, platform APIs, and interoperability layers are first-class and composable.
2. Ship deep packs for the named technologies with architecture, coding, security, performance, testing, dependency, anti-pattern, verification, and official references — not generic slogans.
3. Separate **TypeScript language** engineering from **Node.js runtime** engineering.
4. Expand design-system knowledge for web/desktop (HIG/Fluent/WCAG-informed) while preserving Material 3 / Flutter.
5. Add/enhance **minimum necessary specialists** and routing rows; **do not** duplicate product/module/patch pipelines per stack.
6. Expand Guard with objective checks (BLOCK / REVIEW / ADVISORY) for registry, composition, approvals, IPC/FFI, Tauri capabilities, unsafe Rust, migrations, concurrency, native permissions, performance/visual/platform evidence — without claiming semantic omniscience.
7. Preserve all v2 accepted behaviour (Flutter/Firebase/Node/Python, gates, EGM, Guard, recovery, install/apply, attribution controls, context discipline).
8. Provide a **disposable** multi-stack desktop pilot under `_pilot/` proving composition; no automatic workspace upgrade or deploy capability.
9. Activate v3 only after regression + captain authorisation (T20).

## Non-goals

- Implementing the MATRIX desktop assistant or any unrelated production app  
- Rewriting core delivery pipelines or replacing captain ownership  
- Auto-activating v3 globals or applying unfinished packs to product apps  
- Global toolchain installs without separate approval  
- Embedding Apple Design Resources or proprietary UI kits  
- Presenting FTS5 as semantic/vector search  
- Unrelated stacks (React Native, .NET, Go, Kotlin Multiplatform, etc.) in this epic  
- Claiming mechanical Guard guarantees semantic correctness or unbypassable security  
- LLM routers or per-stack duplicate SDLC pipelines  

## Key features

| ID | Feature | Priority |
|----|---------|----------|
| F1 | Universal engineering foundations (shared principles; anti-speculation) | Must |
| F2 | Stack pack contract, registry validation, composition engine | Must |
| F3 | Detection ≠ authorisation for adding runtimes/frameworks/backends | Must |
| F4 | TypeScript pack (strict, boundaries, async, errors, tests) | Must |
| F5 | Svelte 5 pack (+ Vite preference; Kit when justified) | Must |
| F6 | Design-system expansion (web/desktop tokens & patterns; preserve M3) | Must |
| F7 | Rust, Tokio, Tauri 2 packs | Must |
| F8 | SQLite + FTS5 packs | Must |
| F9 | Swift, native macOS, Swift/Rust interop packs | Must |
| F10 | Agent/routing enhancements (minimum relevant set) | Must |
| F11 | Guard expansion + evidence fingerprints | Must |
| F12 | Tests/fixtures for packs, detection, composition, install/apply, regression | Must |
| F13 | Disposable Tauri+Svelte+TS+Rust+Tokio+SQLite+FTS5 pilot + macOS slice | Must |
| F14 | Migration, rollback, RC packaging, captain activation gate | Must |

## Success metrics

Primary: **correct multi-stack guidance and enforcement without regressing v2 verified behaviours**, measured by Guard/smoke/REL fixtures + pack fixture suites.

Secondary: always-on core bytes remain within budget (default: **no growth beyond v2 CTX-001 ceiling 13804** without DECISIONS exception); pack knowledge loaded on demand; pilot demonstrates claimed surfaces with honest platform limitations.

## Assumptions

- v2.0.0 source and globals remain the stable baseline until T20.  
- Captain Windows host cannot fully execute macOS-native verification — those AC use `blocked` / platform-skip with evidence, never false pass.  
- Cursor continues to support project rules globs, agents, skills, and documented hooks.  
- Existing `_pilot/` patterns remain the automated eval surface.

## Open questions (for captain)

**Elephant defaults locked in DESIGN/REQUIREMENTS after EGM (confirm or override at approve):**

1. Agent set: **six** new implementers; `m4trix-performance` parked (BL-007).  
2. Node/TS detect: **CMP-004 locked** — frontend package.json ≠ Node backend architecture.  
3. macOS slice: accept T18 with `platform:blocked` evidence on Windows unless captain supplies a runner.  
4. Always-on bytes: prefer **zero core growth**; exception only via DECISIONS if measured necessity.

## Risks

- Detection false positives (`package.json`, `Cargo.toml`) pulling wrong packs  
- Agent proliferation / token cost  
- Incomplete mechanical enforcement mistaken for security  
- Platform test gaps on Windows  
- Scope creep into production MATRIX app  

## Approval

- [x] EGM Blocking resolved  
- [x] Captain locks product spec (`approve product spec for backlog`) — 2026-12-08  
- [ ] Captain authorises build start per milestone (`Start Task T0x`) — **not granted by this lock**
