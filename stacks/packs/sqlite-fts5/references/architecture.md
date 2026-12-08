# SQLite FTS5 — architecture

On-demand pack reference (STK-001 / PKG-FTS). Load when the `sqlite-fts5` pack is active. Not always-on.

## Role

`sqlite-fts5` is a **persistence** search extension: lexical full-text indexing on SQLite (FTS5 virtual tables, tokenisation, BM25 ranking, source-row sync). It does **not** own general SQLite migrations/SQL policy (`sqlite`), Rust/Tokio/Tauri concerns, or semantic/vector retrieval.

## Boundaries

| Layer | Expectation |
|-------|-------------|
| Schema | FTS5 virtual tables in versioned migrations (`USING fts5`) |
| Query | Safe MATCH construction; ranked results with source refs |
| Sync | Insert/update/delete consistency with source rows |
| Privacy | Explicit corpus scope; no secrets; retention with sources |
| Semantics | Lexical only — never embeddings/RAG |

Align with `docs/sdlc/ecc-reference/universal-engineering.md` and the parent `sqlite` pack.

## Composition

- Detect: at least one `*.sql` under a directory named `migrations` whose content matches case-insensitive `USING fts5`
- **Enable:** `requiresCaptainApprovalToEnable=true` — Compose places candidates in `pendingCaptainApproval` until `ApprovedPacks` / `ExplicitEnable`
- `requiresAll: ["sqlite"]` — FTS migrations also trigger sqlite migration detect so both candidates appear together
- Soft `composesWith` from `sqlite` / `rust` / `tauri` never silent-enables this pack
