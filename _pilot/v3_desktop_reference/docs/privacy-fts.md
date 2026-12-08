# FTS privacy AC — pilot history search

Per `stacks/packs/sqlite-fts5/references/privacy.md`:

1. **Index scope:** `history.title` only (mirrors task title at insert). No credentials, tokens, or free-text PII dumps.
2. **No secrets:** `add_task` rejects secret-like titles (`password`, `api_key`, `sk-`, PEM headers, etc.) before insert/FTS.
3. **Retention/deletion:** `history.task_id` FK `ON DELETE CASCADE`; FTS triggers keep `history_fts` aligned. Deleting a task removes history + FTS rows.
4. **Lexical ≠ semantic:** Search uses FTS5 `MATCH` only; UI labels search as lexical.

Evidence: migration `001_init.sql`, `db.rs` tests `refuse_secret_like_title` + `delete_task_removes_history_via_cascade`.
