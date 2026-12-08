# Rust — architecture

On-demand pack reference (STK-001 / PKG-RS). Load when the `rust` pack is active. Not always-on.

## Role

Rust is a **language** pack: ownership, error honesty, modularity, safe concurrency, and toolchain standards (`fmt` / `clippy` / tests). It does **not** own Tauri capabilities/IPC, Tokio runtime policy, or SQLite migrations — those belong to `tauri`, `tokio`, and `sqlite` when enabled.

## Boundaries

| Layer | Expectation |
|-------|-------------|
| Domain / pure logic | Ownership-clear types; fallible work returns `Result` |
| FFI / IPC / OS edges | Validate inbound; minimise `unsafe`; document invariants |
| Async runtime | Prefer `tokio` pack rules when Tokio is enabled — do not duplicate here |
| Desktop shell | Prefer `tauri` pack for capabilities/CSP/IPC |

Align with `docs/sdlc/ecc-reference/universal-engineering.md`.

## Composition

- Detect: prefer `src-tauri/Cargo.toml` when present; else nearest app `Cargo.toml` (exclude `target/`, `vendor/`, `.cargo/`)
- **Enable:** `requiresCaptainApprovalToEnable=true` — Compose places candidates in `pendingCaptainApproval` until `ApprovedPacks` / `ExplicitEnable`
- Tauri enable implies rust **candidate**; still needs approval unless already approved
- Avoid mandating multi-crate workspaces; prefer the simplest crate layout that fits
