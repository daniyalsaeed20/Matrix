# PIL verification checklist (TEST_PLAN L6)

Updated 2026-12-08 after authorised verification exercise (Windows host).

| Surface | Status | Evidence |
|---------|--------|----------|
| Task dashboard renders | **PASSED** (native WebView) | `evidence/verify_rerun/visual-pilot-window-prod.png` after `tauri build --no-bundle` |
| Settings round-trip | **PASSED** (unit) | `cargo test` `db::tests::settings_round_trip` — `evidence/verify_rerun/cargo-test.out.txt` |
| Reusable UI components | **PASSED** (structural + visual) | `src/lib/components/*` + prod screenshot |
| Background job bounded + cancellable | **PASSED** (unit) | `jobs::tests::cancel_stops_job`, `shutdown_is_idempotent` |
| SQLite persistence | **PASSED** (unit) | `db::tests::*` + migrations |
| FTS5 searchable history (lexical) | **PASSED** (unit via rusqlite bundled) | `task_persist_and_fts_lexical`; system sqlite3 CLI FTS5 still missing |
| Native capability detection stub | **PASSED** (unit/struct) | `detect_capabilities` + capability hash |
| Resource measurement recorded | **PASSED** (sample) | `evidence/verify_rerun/perf-baseline-prod.json` |
| macOS/interop slice | **BLOCKED** | `_pilot/v3_macos_interop_slice/` — Windows host |
| Capability-minimal | covered | `capabilities/default.json` + hash evidence |
| No kit auto-upgrade | covered | README + Compose excludes `_pilot/` |
| Frontend build | **PASSED** | Vite via tauri beforeBuild |
| Rust/cargo tests | **PASSED** | 8 passed — `cargo-test.out.txt` |
| Clippy | **PASSED** | `cargo-clippy.out.txt` |
| `tauri build --no-bundle` | **PASSED** | `tauri-build.out.txt` |
| cargo audit | **FAILED** | RUSTSEC-2026-0459 libsqlite3-sys — `cargo-audit.out.txt` |
| Raw `cargo build --release` without tauri CLI | **NOT** sufficient for UI | earlier localhost WebView failure; use `tauri build` |
