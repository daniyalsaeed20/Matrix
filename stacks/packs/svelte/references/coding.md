# Svelte — coding

On-demand pack reference (PKG-SV). Not always-on.

## Svelte 5 (greenfield)

- Prefer runes: `$state`, `$derived`, `$effect`, `$props` (and related) over legacy Svelte 4 defaults
- Keep components small and purpose-clear; extract shared controls into a reuse catalog
- Typed props/events when TypeScript is enabled; avoid untyped `any` props on public components
- Prefer semantic HTML; components wrap behaviour, not meaningless div soup

## Everyday

- One job per component/section where practical
- Explicit event contracts; do not rely on undocumented bubbling for critical flows
- Clean up `$effect` / listeners / intervals on destroy
- Match existing project patterns when patching legacy Svelte 4 — do not rewrite the world in a patch

## Tokens & motion

- Use design-system tokens for colour/type/space
- Motion is purposeful (presence/hierarchy), not decorative noise
