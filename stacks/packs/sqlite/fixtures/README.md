# sqlite pack fixtures

Compose cases live under `stacks/fixtures/compose/` (shared runner).

| Case | Expectation |
|------|-------------|
| `workspaces/rust-rusqlite-crate` | `sqlite` + `rust` candidates; `sqlite` in `pendingCaptainApproval` without ApprovedPacks; **not** autoApplicable |
| `workspaces/rust-rusqlite-crate` + ApprovedPacks/ExplicitEnable `sqlite` | `sqlite` autoApplicable; `stack-sqlite.mdc` present |
| `workspaces/sqlite-migrations-only` | `*.sql` under `migrations/` → `sqlite` candidate + pending; note `sqlite-migrations` |
| `workspaces/rust-crate` | plain Cargo **without** `rusqlite` / migrations → **no** `sqlite` candidate |
| `workspaces/tauri-app` + ApprovedPacks rust/tauri (no rusqlite/migrations) | soft `composesWith` must **not** silent-enable `sqlite` |
