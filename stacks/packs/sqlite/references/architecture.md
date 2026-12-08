# SQLite — architecture

On-demand pack reference (STK-001 / PKG-SQL). Load when the `sqlite` pack is active. Not always-on.

## Role

SQLite is a **persistence** pack: embedded database policy — parameterised SQL, migrations, FK, transactions, controlled writers, WAL evaluation, integrity, backup/restore, retention, and proportionate performance evidence. It does **not** own Rust language/toolchain rules, Tokio concurrency, Tauri capabilities/IPC, or FTS5 search — those belong to `rust`, `tokio`, `tauri`, and `sqlite-fts5` when enabled.

## Boundaries

| Layer | Expectation |
|-------|-------------|
| Schema | Versioned migrations; no silent production ALTER without a trail |
| Access | Parameterised queries; clear repository/DAO ownership |
| Writers | Explicit single-writer or bounded multi-writer policy |
| Durability | Documented journal mode (WAL eval) + backup/restore posture |
| Integrity | Corruption detection / recovery path owned |

Align with `docs/sdlc/ecc-reference/universal-engineering.md`.

## Composition

- Detect: exact **`rusqlite`** crate dep in app `Cargo.toml` (prefer `src-tauri/Cargo.toml`; exclude `target/`, `vendor/`, `.cargo/`) **or** at least one `*.sql` under a directory named `migrations`
- **Enable:** `requiresCaptainApprovalToEnable=true` — Compose places candidates in `pendingCaptainApproval` until `ApprovedPacks` / `ExplicitEnable`
- Soft `composesWith` from `rust` / `tauri` / `tokio` / `sqlite-fts5` never silent-enables this pack
- `requiresAll` empty — host-agnostic persistence pack
- FTS5 search is a separate captain-enabled pack (`sqlite-fts5`)
