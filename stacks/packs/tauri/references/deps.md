# Tauri — dependency policy

On-demand pack reference (PKG-TA / `dependencyPolicy`). Not always-on.

## Policy

- Prefer official Tauri 2 crates/plugins; add plugins only with justified need + capability impact note
- Review transitive crates for licence and maintenance risk before adopting
- Official Tauri: dual **MIT OR Apache-2.0** — see `docs/sdlc/RESEARCH_V3.md`
- Frontend `@tauri-apps/api` / CLI deps stay aligned with the Rust tauri version the app pins
- Record SPDX/licence notes when introducing new pack-recommended tools (kit does not vendor Tauri)

## Non-goals

- This pack does not pin ecosystem minors in always-on rules
- Tokio / rusqlite / Svelte deps are owned by their packs when those packs are enabled
