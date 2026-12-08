# V3 Verify — Actual baseline (Phase A)

**Recorded:** 2026-12-08 (verification directive)  
**Host:** Windows 11 Home 10.0.26300 · AMD64 · 24 logical CPUs · ~31 GB RAM  
**Authority:** Captain consolidated verification directive (engineering verification + authorised toolchain install + ERP audit/plan). T20 packaging/activation remains **not** approved.

## Version layers (verified live)

| Layer | Value | Evidence |
|-------|-------|----------|
| Source `VERSION` | `2.0.0` | `VERSION` |
| Git describe / tags | `v2.0.0` (also `v1.5.1`…`v1.6.0`) | `git describe --tags --always` |
| Branch | `main` | git |
| Machine globals `~/.cursor/m4trix/kit.json` | **2.0.0**, kitRoot → this clone, autoApply false | live read |
| Workspace `docs/sdlc/.m4trix-kit.json` | **2.0.0**; stacks: nodejs, typescript, svelte, flutter, firebase, python | live read |
| Source agents | **20** | `agents/m4trix-*.md` |
| Installed global agents | **14** (missing 6 v3 specialists) | `~/.cursor/agents` |
| Guard validators | **23** | `bootstrap/guard/validators/*.ps1` |
| Stack packs | **16** (incl. example) | `stacks/registry.json` + `stacks/packs/*` |

## Working tree

- Large **uncommitted** v3 implementation (packs, agents, Guard adapters, pilots, SDLC docs).
- T01–T19 marked **accepted** in `docs/sdlc/V3_TASKS.md`.
- T20 **in_progress**, plan **not** approved; this directive explicitly authorises verification **without** treating T20 as a blocker for that work.
- `AUDIT_V3.md` (T01) is **historically accepted** but **stale** vs current tree (claims no `stacks/` — packs now exist). Do not treat T01 narrative as live inventory.

## What is genuinely implemented (disk evidence)

| Area | Status |
|------|--------|
| Stack registry + pack manifests + Compose-Stacks | Present (`stacks/`, `bootstrap/Compose-Stacks.ps1`, `Validate-StackRegistry.ps1`) |
| Packs T05–T15 + design-web-desktop + example | Present with rules/refs |
| V2 packs (flutter/firebase/nodejs/python) | Present; references largely stubs |
| Six new agents | Present in kit/`agents` and `.cursor/agents`; **not** in machine globals |
| Guard T17 adapters + ± fixtures | Present; fixture suite **PASSED** this run |
| T18 disposable pilot | Present; Vite build proven; native Rust/Tauri previously **BLOCKED** |
| Permanent ERP (toolchain provision) | **MISSING** (stack-file detect ≠ toolchain install) |

## Environment before authorised installs

See `ENV_INVENTORY_BEFORE.json`.

| Tool | Before |
|------|--------|
| Node / npm | v24.20.0 / 11.19.0 |
| Flutter / Dart | 3.47.6 / 3.13.5 |
| Python | 3.12.10 |
| Firebase CLI | 15.33.0 |
| sqlite3 CLI | 3.50.6 **without FTS5** |
| WebView2 | 158.0.4370.61 present |
| rustc / cargo / rustup | **MISSING** |
| MSVC Build Tools / Windows SDK | **MISSING** |
| Swift | **MISSING** (Apple APIs N/A on Windows) |

## Classification legend (used in this pack)

- **BLOCKER** / **MAJOR** / **MINOR** / **ADVISORY** for findings  
- Test results: **PASSED** / **FAILED** / **BLOCKED** / **NOT APPLICABLE** / **NOT EXECUTED**
