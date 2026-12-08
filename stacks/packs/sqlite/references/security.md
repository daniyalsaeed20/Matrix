# SQLite — security

On-demand pack reference (PKG-SQL). Not always-on.

## Must

- Treat SQL injection as a hard fail: parameterise all untrusted inputs
- Do not store secrets/credentials in plaintext DB columns without an explicit encryption/secret-store design
- Scope retention/deletion for PII; index only what the product needs
- Lock down filesystem permissions on the DB and journal/WAL files for the deployment OS
- When composed with Tauri/IPC: validate payloads before constructing queries; never pass raw client SQL through

## Edge

- Semantic completeness of every query path remains human REVIEW — Guard must not claim omniscience (GRD-101)
- Mechanical db-migration Guard adapters land in **T17**; until then ACTIVE_TASK evidence + this pack are the gate
- FTS corpus privacy belongs to `sqlite-fts5` when that pack is active
