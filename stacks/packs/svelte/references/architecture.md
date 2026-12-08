# Svelte — architecture

On-demand pack reference (STK-001 / PKG-SV). Load when the `svelte` pack is active. Not always-on.

## Role

Svelte is a **framework** pack: UI composition, component boundaries, runes/reactivity, a11y, and feature layout.  
It does **not** own design tokens (→ design-system / future `design-web-desktop`) or Tauri Rust/capabilities (→ `tauri` / `rust`).

## Boundaries

| Layer | Expectation |
|-------|-------------|
| Presentation (`.svelte`) | Components, local UI state, accessibility |
| App state | Prefer local/runes first; lift only when multiple features need it |
| Domain / trust | Keep business rules and validation out of pure presentational shells when possible |
| Host runtime | Compose with `typescript`, `tauri` as enabled — do not invent Node service layout from a frontend |

Align with `docs/sdlc/ecc-reference/universal-engineering.md` and (when significant UI) `ui-craft.md` / proportional `ui-stress.md`.

## Default composition

- Detect: `svelte.config.js|ts|mjs|cjs` / `*.svelte`
- Prefer **Svelte + Vite** for lightweight webviews and SPAs
- **SvelteKit** only with justification — see `kitJustification.md`
- Vite/Svelte `package.json` without CMP-004 server markers → **not** nodejs backend rules
