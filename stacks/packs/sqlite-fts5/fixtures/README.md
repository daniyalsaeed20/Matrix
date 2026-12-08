# sqlite-fts5 pack fixtures

Compose cases live under `stacks/fixtures/compose/` (shared runner).

| Case | Expectation |
|------|-------------|
| `workspaces/sqlite-fts5-migrations` | `USING fts5` under `migrations/` → `sqlite` + `sqlite-fts5` candidates; both `pendingCaptainApproval` without ApprovedPacks; note `sqlite-fts5-migrations` |
| `workspaces/sqlite-fts5-migrations` + ApprovedPacks `sqlite`,`sqlite-fts5` | both autoApplicable; `stack-sqlite-fts5.mdc` present |
| `workspaces/sqlite-migrations-only` | plain migrations **without** `USING fts5` → `sqlite` pending; **no** `sqlite-fts5` candidate |
| `workspaces/tauri-app` + ApprovedPacks rust/tauri (no FTS migrations) | soft `composesWith` must **not** silent-enable `sqlite-fts5` |
| FTS migrations workspace | `requiresAll sqlite` satisfied via co-detect (both candidates; `sqlite-fts5` not blocked) |
