# Svelte — anti-patterns

On-demand pack reference (PKG-SV + UNI-002). Not always-on.

## Hard stops (unless captain written exception)

1. **Legacy-by-default on greenfield** — forcing Svelte 4 patterns when Svelte 5 is available for new work  
2. **Silent SvelteKit** — adding Kit without justification (routing/SSR/adapters need)  
3. **Token bypass** — one-off colours/typography competing with the design system  
4. **A11y skip** — unlabeled controls, keyboard traps, or inaccessible custom widgets claimed done  
5. **Effect leaks** — uncleared listeners/timers/`$effect` side effects across navigation  
6. **Speculative UI frameworks** — unused component libraries with no current consumer (UNI-002)

Also honour universal anti-patterns in `docs/sdlc/ecc-reference/universal-engineering.md`.
