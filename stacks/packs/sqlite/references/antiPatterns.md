# SQLite — anti-patterns

On-demand pack reference (PKG-SQL). Not always-on.

## Fail patterns

| Pattern | Why it fails |
|---------|----------------|
| String-concat SQL with user input | Injection / integrity risk |
| Schema change without migrations | Unreproducible environments; broken upgrades |
| Claiming migration done without evidence | False production bar |
| Unbounded multi-writer defaults | Lock storms / corruption risk under load |
| Preferring server Postgres by default when embedded fits | Violates PKG-SQL preference |
| Silent pack enable via soft `composesWith` | Violates CMP-002 / DESIGN approval gate |
| Treating this pack as FTS/semantic search | Wrong pack; use `sqlite-fts5` / never market FTS as embeddings |

## Prefer instead

- Parameterised SQL + ordered migrations
- Explicit writer policy + WAL eval documented
- Captain enable fingerprint before applying this pack's rules
- Migration evidence in ACTIVE_TASK when schema changes are claimed
