# Svelte — performance

On-demand pack reference (PKG-SV). Not always-on. Kit performance specialist is parked (BL-007).

## Guidance

- Prefer fine-grained runes/reactivity over broad global store churn
- Avoid unnecessary `$effect` work that writes state in loops; derive when possible
- Keep bundle intentional: do not add UI libraries unused by the product surface
- For lists and heavy views, measure before virtualising; proportional to real data sizes
- Significant UI: stress empty/long/narrow content (see `ui-stress.md`) without decorative motion cost
