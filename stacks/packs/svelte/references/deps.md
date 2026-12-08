# Svelte — dependency policy

On-demand pack reference (PKG-SV / `dependencyPolicy`). Not always-on.

## Policy

- Prefer **svelte** + **Vite** toolchain for greenfield webviews
- Add SvelteKit (`@sveltejs/kit`) only with kit-justification evidence (see `kitJustification.md`)
- Prefer project design tokens / existing catalog before new UI kits
- Record SPDX/licence notes when introducing recommended tools (kit does not vendor Svelte)
- Official framework: MIT (`sveltejs/svelte`) — see `docs/sdlc/RESEARCH_V3.md`

## Non-goals

- This pack does not pin ecosystem minors in always-on rules
- Node server frameworks remain `nodejs` pack concerns (CMP-004)
