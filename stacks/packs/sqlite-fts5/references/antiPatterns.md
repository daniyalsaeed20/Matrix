# SQLite FTS5 — anti-patterns

On-demand pack reference (PKG-FTS). Not always-on.

## Fail patterns

| Pattern | Why it fails |
|---------|----------------|
| Marketing FTS5 as semantic/vector/RAG search | Violates PKG-FTS lexical≠semantic (AUDIT B-04) |
| Indexing secrets/credentials into FTS | Privacy AC fail; credential exposure |
| String-concat untrusted MATCH input | Injection / integrity risk |
| Source delete leaving stale FTS rows | Incorrect search results; retention fail |
| Silent pack enable via soft `composesWith` | Violates CMP-002 / DESIGN approval gate |
| Shipping FTS without parent `sqlite` pack | Breaks requiresAll / persistence ownership |

## Prefer instead

- Honest lexical/keyword search labelling
- Explicit corpus scope + retention with source rows
- Captain enable fingerprint before applying this pack's rules
- Co-enable `sqlite` + `sqlite-fts5` when FTS migrations are present
