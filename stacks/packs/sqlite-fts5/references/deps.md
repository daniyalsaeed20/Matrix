# SQLite FTS5 — dependency policy

On-demand pack reference (PKG-FTS / `dependencyPolicy`). Not always-on.

## Policy

- FTS5 ships with the SQLite amalgamation — **public domain** (https://sqlite.org/fts5.html · https://sqlite.org/copyright.html)
- Prefer enabling FTS via standard SQLite / rusqlite bundled builds; do not invent a parallel search engine for the same lexical use case without captain scope
- Parent `sqlite` pack owns rusqlite / migration toolchain policy
- Record SPDX/licence notes when introducing new pack-recommended tools (kit does not vendor SQLite)

## Non-goals

- This pack does not pin ecosystem minors in always-on rules
- Detecting rusqlite alone does **not** enable this pack — FTS5 migration SQL (`USING fts5`) is required
- Semantic/vector/embedding libraries are out of scope; do not fold them into this pack
