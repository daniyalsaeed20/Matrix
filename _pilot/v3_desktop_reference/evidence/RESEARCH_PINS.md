# T18 pilot toolchain pins (research refresh)

**Date:** 2026-12-08  
**Order:** project → deps (pack manifests / RESEARCH_V3) → officialDocs  
**Host:** Windows; Node v24.20.0 present; **rustc/cargo absent** (no global install without captain written go)

## Findings

### Question: Which minors to pin for disposable Tauri+Svelte pilot?

| Alternative | Kind | Notes |
|-------------|------|-------|
| Hand-scaffold Tauri 2 + Svelte 5 + Vite (no SvelteKit) | custom | Matches pack prefer Svelte+Vite; kit-justification for Kit not needed |
| `npm create tauri-app` interactive | package | Needs cargo for full verify; rejected as sole path when cargo absent |
| SvelteKit SSG | package | Heavier; pack says Kit only when justified — rejected for disposable pilot |

**Recommendation:** Hand-scaffold with these pins (compatible with RESEARCH_V3 / official docs consulted 2026-12-08):

| Dep | Pin | Licence |
|-----|-----|---------|
| tauri (crate) | 2.2 | MIT OR Apache-2.0 |
| tauri-build | 2.2 | MIT OR Apache-2.0 |
| tauri-plugin (none extra) | — | capability-minimal: no fs/shell/http plugins |
| serde / serde_json | 1 | MIT OR Apache-2.0 |
| tokio | 1 (features: macros,rt-multi-thread,sync,time) | MIT |
| rusqlite | 0.32 (features: bundled) | MIT; SQLite public domain |
| svelte | ^5.19 | MIT |
| vite | ^6.0 | MIT |
| @tauri-apps/api | ^2.2 | MIT OR Apache-2.0 |
| @tauri-apps/cli | ^2.2 | MIT OR Apache-2.0 |
| typescript | ^5.7 | Apache-2.0 |

**Rationale:** Aligns with locked RESEARCH_V3 stack; avoids SvelteKit; keeps capability surface core-only; bundled rusqlite avoids system SQLite install.

**versionCompat:** Tauri 2.x + Svelte 5 + Vite 6 is the current create-tauri-app svelte-ts shape per https://v2.tauri.app/start/project-structure/

## Sources

| Title | urlOrPath | kind | verified |
|-------|-----------|------|----------|
| RESEARCH_V3.md | docs/sdlc/RESEARCH_V3.md | project | true |
| Tauri project structure | https://v2.tauri.app/start/project-structure/ | official | true |
| Tauri capabilities | https://v2.tauri.app/security/capabilities/ | official | true |
| design-web-desktop tokens | stacks/packs/design-web-desktop/references/semanticTokens.md | project | true |
| FTS privacy | stacks/packs/sqlite-fts5/references/privacy.md | project | true |

## Limitations

- Exact crate resolution (Cargo.lock) not generated on this host (cargo absent).
- Live `tauri build` / `cargo test` blocked until captain authorizes Rust toolchain install.
