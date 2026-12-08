# Rust — dependency policy

On-demand pack reference (PKG-RS / `dependencyPolicy`). Not always-on.

## Policy

- Add crates only with a justified need; prefer std / already-approved deps
- Review transitive crates for licence and maintenance risk before adopting
- Official language/toolchain: dual **MIT OR Apache-2.0** — see `docs/sdlc/RESEARCH_V3.md`
- Record SPDX/licence notes when introducing new pack-recommended tools (kit does not vendor Rust)
- Before adopting security-sensitive native deps (e.g. `libsqlite3-sys` via rusqlite bundled), research current RustSec advisories and select the smallest compatible patched release — do not hardcode a forever-pin or ignore open vulns for a green audit

## Non-goals

- This pack does not pin ecosystem minors in always-on rules
- Tokio / rusqlite / Tauri crates are owned by their packs when those packs are enabled
