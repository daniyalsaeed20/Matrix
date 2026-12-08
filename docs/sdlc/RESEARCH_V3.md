# Technology research & licence evidence — M4TR!X v3.0

**Status:** Locked (baseline research with product spec)  
**Date:** 2026-12-08  
**Locked by:** captain `approve product spec for backlog` (2026-12-08)  
**Method:** engineering-research order — project → official docs → package licences  
**Scope:** Proposed v3 packs only (no unrelated stacks)

## Summary recommendation

All proposed technologies have **compatible open-source or public-domain licences** for kit *guidance* and for a disposable pilot that vendors dependencies normally. The Matrix kit itself must **not** vendor proprietary Apple design assets, and must **not** auto-install toolchains globally.

Prefer **official documentation** as pack reference sources. Record version pins in each pack’s `manifest.json` at implementation time (do not freeze unrelated ecosystem minors in always-on rules).

## Findings by technology

### TypeScript (language pack)

| Item | Evidence |
|------|----------|
| Role | Independent language engineering (strict checking, contracts, boundary validation) — **not** synonymous with Node runtime |
| Official docs | https://www.typescriptlang.org/tsconfig/ · Handbook · strict family |
| Licence | **Apache-2.0** (microsoft/TypeScript) |
| Notes | TS 6.0 docs (updated Dec 2026): `strict` default true for new projects — aligns with pack Must |
| Alternatives considered | Stay conflated under nodejs pack (rejected — fails captain separation); JSDoc-only JS (rejected for greenfield) |
| Recommendation | First-class `typescript` pack; nodejs pack depends on / composes with typescript when `.ts` present |

### Svelte 5

| Item | Evidence |
|------|----------|
| Official docs | https://svelte.dev/docs/svelte · runes (`$state`, etc.) · getting started |
| Licence | **MIT** (sveltejs/svelte) |
| Stacking | Prefer **Svelte + Vite** for lightweight desktop webviews; **SvelteKit only when justified** (routing/SSR/adapters) |
| Alternatives | React/Vue (out of epic scope); Svelte 4 legacy (do not target for new packs) |
| Recommendation | `svelte` framework pack; compose with `typescript` |

### Tauri 2

| Item | Evidence |
|------|----------|
| Official docs | https://v2.tauri.app — capabilities, IPC, CSP, config reference |
| Licence | **MIT OR Apache-2.0** (dual; SPDX on tauri-apps/tauri) |
| Security model | Capabilities grant least privilege per window/webview; CSP injects nonces/hashes; IPC is message-passing (not shared memory) |
| Explicit non-protections (vendor) | Malicious/insecure Rust; overly lax scopes; intentional Rust bypasses; WebView 0-days |
| Recommendation | `tauri` runtime/framework pack with Guard adapters for capability expansion REVIEW/BLOCK patterns |

### Rust

| Item | Evidence |
|------|----------|
| Official docs | https://doc.rust-lang.org/book/ · rustc/clippy/cargo test |
| Licence | Rust language/toolchain dual **MIT OR Apache-2.0** (standard) |
| Standards | Ownership/borrowing, `Result`, limited `unsafe`, fmt + clippy + tests |
| Recommendation | `rust` language pack; avoid mandating workspace multi-crate layouts |

### Tokio

| Item | Evidence |
|------|----------|
| Official docs | https://tokio.rs · https://docs.rs/tokio |
| Licence | **MIT** (tokio-rs/tokio) |
| Standards | Bounded concurrency, cancellation, timeouts, graceful shutdown, avoid unbounded tasks/blocking on runtime |
| Recommendation | `tokio` runtime library pack; usually composed under rust/tauri apps; tests must cover cancel/shutdown where claimed |

### SQLite

| Item | Evidence |
|------|----------|
| Official docs | https://sqlite.org/docs.html |
| Licence | **Public domain** (https://sqlite.org/copyright.html) — Warranty of Title optional commercial product from Hwaci |
| Rust binding note | rusqlite **MIT**; bundled SQLite remains public domain |
| Recommendation | `sqlite` persistence pack; prefer embedded over external DB servers when requirements fit |

### SQLite FTS5

| Item | Evidence |
|------|----------|
| Official docs | https://sqlite.org/fts5.html |
| Licence | Same as SQLite (public domain amalgamation component) |
| Semantics | Lexical full-text (tokenisation, BM25); **not** semantic/vector retrieval |
| Recommendation | `sqlite-fts5` pack extending sqlite; forbid presenting FTS as embeddings/RAG |

### Swift

| Item | Evidence |
|------|----------|
| Official docs | https://www.swift.org · SPM · Swift Testing |
| Licence | Swift / SPM / Swift Testing: **Apache-2.0 with Runtime Library Exception** |
| Testing | Swift Testing (toolchain) or XCTest |
| Recommendation | `swift` language pack for native Apple apps **independent of Tauri** |

### Native macOS / Apple platform APIs

| Item | Evidence |
|------|----------|
| Official docs | Apple Developer Documentation (AppKit/SwiftUI, Accessibility, ScreenCaptureKit, UserNotifications, Keychain, XPC) |
| HIG | https://developer.apple.com/design/human-interface-guidelines/ — **guidance citation only** |
| Apple Design Resources | Licence restricts use to Apple-platform UI **mock-ups**; **must not embed** resources in kit or redistribute |
| Recommendation | `macos-native` platform pack; require permission checks, denied paths, signing notes; never bypass OS protections |

### Swift ↔ Rust interoperability

| Item | Evidence |
|------|----------|
| Patterns | C ABI / `extern "C"`; Swift helper processes + structured IPC; avoid unwinding across FFI |
| Alternatives | Pure Swift; Pure Rust+Tauri only; C++ bridge (heavier — escalate only if needed) |
| Recommendation | `swift-rust-interop` pack; prefer simplest safe approach; ABI + ownership + boundary tests required |

### Web / desktop design references (non-code)

| Source | Use in kit | Licence caution |
|--------|------------|-----------------|
| Material Design 3 | Preserve existing Flutter path | Google open guidance |
| Apple HIG | Inform tokens/patterns for native/desktop | Do not copy proprietary assets |
| Fluent 2 | Inform Windows/desktop patterns | Cite Microsoft docs; no asset dump |
| WCAG 2.2 | Accessibility Must | W3C documentation |

## Compatibility matrix (planning)

| Pack | Kind | Typical composes with | Conflicts / notes |
|------|------|----------------------|-------------------|
| typescript | language | svelte, nodejs, tauri (frontend) | Detect `.ts`/tsconfig without forcing Node service architecture |
| svelte | framework | typescript, tauri | SvelteKit optional |
| tauri | desktop runtime | rust, typescript, svelte, tokio?, sqlite? | Capabilities least privilege |
| rust | language | tauri, tokio, sqlite, interop | |
| tokio | async runtime | rust, tauri | |
| sqlite | persistence | rust/tauri/node/python hosts | Prefer over server DB when embedded fits |
| sqlite-fts5 | search extension | sqlite | Lexical only |
| swift | language | macos-native, interop | Independent of Tauri |
| macos-native | platform | swift | macOS runner required for full verify |
| swift-rust-interop | interoperability | swift, rust | Explicit ABI |
| flutter / firebase / nodejs / python | existing | unchanged defaults | Preserve |

## Kit dependency policy (NFR)

- Kit source remains PowerShell + Markdown + JSON — **no** new always-on npm/cargo/spm dependencies in the kit core.
- Pilot app may use normal package managers under `_pilot/` only.
- Global toolchain installs require **separate captain approval**.
- Licence governance Guard: refuse recommending known copyleft contamination into Apache/MIT kit guidance without REVIEW + captain note (policy detail in DESIGN).

## Research limitations

- Exact toolchain minor versions for pilot pins deferred to T18 implementation research refresh.
- macOS API behaviour not executed on this Windows audit host.
- Licence texts summarised from official pages/repos on 2026-12-08; re-verify at pack implementation if upstream changes.
