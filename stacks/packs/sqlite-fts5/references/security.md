# SQLite FTS5 — security

On-demand pack reference (PKG-FTS). Not always-on.

## Must

- Treat FTS query injection like SQL injection: bind/escape untrusted MATCH input
- Never index secrets, API keys, passwords, session tokens, or credentials into the FTS corpus
- Validate IPC/UI search payloads before constructing MATCH queries when composed with Tauri
- Scope the searchable corpus to product-necessary fields only (see `privacy.md`)

## Edge

- Semantic completeness of every search path remains human REVIEW — Guard must not claim omniscience (GRD-101)
- Mechanical FTS Guard adapters land in **T17**; until then ACTIVE_TASK evidence + this pack are the gate
- Parent `sqlite` pack still owns general SQL parameterisation and DB file hardening
