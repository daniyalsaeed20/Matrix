# Tokio — architecture

On-demand pack reference (STK-001 / PKG-TK). Load when the `tokio` pack is active. Not always-on.

## Role

Tokio is a **library** pack: async runtime policy — bounded concurrency, cancellation, timeouts, retries, supervised tasks, graceful shutdown, and bounded blocking. It does **not** own Rust language/toolchain rules, Tauri capabilities/IPC, or SQLite migrations — those belong to `rust`, `tauri`, and `sqlite` when enabled.

## Boundaries

| Layer | Expectation |
|-------|-------------|
| Runtime entry | One clear runtime ownership (usually `#[tokio::main]` / shared runtime); avoid nested competing runtimes |
| Task graph | Supervised spawns; join/abort ownership explicit |
| I/O edges | Timeouts + cancel; backpressure at boundaries |
| Blocking | Offload via bounded `spawn_blocking`; never starve the async pool |

Align with `docs/sdlc/ecc-reference/universal-engineering.md`.

## Composition

- Detect: app `Cargo.toml` declares crate dep **`tokio`** (prefer `src-tauri/Cargo.toml` when present; exclude `target/`, `vendor/`, `.cargo/`)
- **Enable:** `requiresCaptainApprovalToEnable=true` — Compose places candidates in `pendingCaptainApproval` until `ApprovedPacks` / `ExplicitEnable`
- Soft `composesWith` from `rust` / `tauri` never silent-enables this pack
- Requires `rust` candidate (`requiresAll`)
