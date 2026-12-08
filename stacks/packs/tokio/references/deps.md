# Tokio — dependency policy

On-demand pack reference (PKG-TK / `dependencyPolicy`). Not always-on.

## Policy

- Prefer the official `tokio` crate; add companion crates (`tokio-util`, `tokio-stream`, etc.) only with justified need
- Pin features intentionally — avoid `full` by default unless the app truly needs it and the cost is accepted
- Official Tokio: **MIT** — see `docs/sdlc/RESEARCH_V3.md`
- Record SPDX/licence notes when introducing new pack-recommended tools (kit does not vendor Tokio)

## Non-goals

- This pack does not pin ecosystem minors in always-on rules
- Detecting `tokio-util` / `tokio-stream` alone does **not** enable the `tokio` pack — the `tokio` crate must be present
