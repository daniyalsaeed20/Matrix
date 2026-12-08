# SQLite FTS5 — testing

On-demand pack reference (PKG-FTS). Not always-on.

## Must

- When a feature **claims** FTS indexing or search, tests must prove: index create/migrate, match hit, ranking/order where UX depends on it
- Cover safe query construction (malicious/special FTS syntax does not break isolation or inject SQL)
- Cover update/delete consistency: source change removes or updates FTS row (or documented rebuild)
- Cover **empty index** and **rebuild** edges
- Prefer isolated temp DB files for mutating FTS tests

## Edge

- Privacy: assert secrets/credentials are not present in indexed columns for the product schema under test
- Lexical≠semantic: product copy/docs under test must not claim semantic/embedding search when only FTS5 is shipped
