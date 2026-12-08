# Svelte — Kit justification note (PKG-SV edge)

On-demand pack reference. Not always-on.  
**T06 deliverable:** when to choose SvelteKit vs default Svelte + Vite.

## Default

For m4tr!x greenfield **lightweight desktop webviews** and simple SPAs: use **Svelte 5 + Vite** (often with `typescript`).  
Do **not** add SvelteKit by habit.

## Use SvelteKit only when justified

Record a short justification in `ACTIVE_TASK` notes / `DECISIONS.md` (or module DESIGN) when adopting Kit. Valid reasons include one or more of:

1. **File-based routing** at multi-route product scale where Kit routing reduces custom router debt  
2. **SSR / SSG / adapters** required by the product (SEO, first paint, deploy target adapters)  
3. **Server load / form actions** that are part of the approved architecture (not a silent Node backend via Kit)  
4. **Official adapter** needs that Vite SPA scaffolding cannot meet without a larger custom host

## Not sufficient alone

- “Everyone uses Kit”
- Desire for folders that look like a framework without SSR/routing needs
- Assuming Kit implies or replaces the `nodejs` pack — CMP-004 still applies; server architecture remains explicit

## Evidence when Kit is chosen

- Justification sentence in task/DECISIONS  
- Scope of server vs client boundaries named  
- If Node service rules are needed, enable `nodejs` via CMP-004 markers / captain `-IncludeNode` / explicit enable — do not smuggle backend architecture through Kit alone
