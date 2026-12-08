# Tauri — architecture

On-demand pack reference (STK-001 / PKG-TA). Load when the `tauri` pack is active. Not always-on.

## Role

Tauri is a **runtime** pack: desktop shell, capabilities, CSP, typed IPC, plugins, window lifecycle, and packaging. It does **not** own Rust language/toolchain policy, Svelte component craft, or Tokio concurrency — those belong to `rust`, `svelte`, and `tokio` when enabled.

## Boundaries

| Layer | Expectation |
|-------|-------------|
| Webview / UI | Presentation and interaction only — not authoritative for security decisions |
| IPC boundary | Typed commands; validate every inbound payload in Rust before side effects |
| Capabilities | Least privilege per window/webview; high-risk class needs captain fingerprint |
| CSP | Restricted, documented allowlist; never “disable for convenience” |
| Rust core | Business rules, persistence, native ops — compose with `rust` pack |

Align with `docs/sdlc/ecc-reference/universal-engineering.md`.

## Composition

- Detect: high-confidence `src-tauri/tauri.conf.json` (DESIGN §4)
- Compat: `requiresAll: ["rust"]` — Tauri without rust markers is blocked from enable
- **Enable:** `requiresCaptainApprovalToEnable=true` — Compose places candidates in `pendingCaptainApproval` until `ApprovedPacks` / `ExplicitEnable`
- Recommends `typescript` + `svelte` for typical frontends; does not force them
- Soft `composesWith` tokio/sqlite/fts5 never silent-enables those packs
