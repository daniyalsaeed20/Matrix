# SQLite FTS5 — coding

On-demand pack reference (PKG-FTS). Not always-on.

## Must

- Create FTS5 indexes via migrations: `CREATE VIRTUAL TABLE … USING fts5(...)`
- Bind or safely escape all user-supplied MATCH query text; never concatenate untrusted fragments into SQL
- Keep a stable source-entity key (content table id or external content=`table` linkage) so results resolve to real rows
- Apply source inserts/updates/deletes and FTS mutations in the same transaction when writers own both
- Document tokenizer and column weights when ranking UX depends on them
- Prefer FTS5 auxiliary functions (`bm25`, `highlight`, `snippet`) over ad-hoc client ranking when they fit

## Prefer

- External-content FTS tables when the source row is the system of record
- Explicit rebuild/reindex jobs after bulk imports or tokenizer changes
- Repository helpers that encapsulate MATCH query building rather than scattering FTS SQL in UI/IPC

## Avoid

- Treating MATCH query language as free-form SQL passthrough from the client
- Dual-writing FTS without a failure path when the source write succeeds and the index write fails
