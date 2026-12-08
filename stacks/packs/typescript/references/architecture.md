# TypeScript — architecture

On-demand pack reference (STK-001 / PKG-TS). Load when the `typescript` pack is active. Not always-on.

## Role

TypeScript is a **language** pack: type discipline, contracts, and boundary honesty. It does **not** own Node service layout, Express routing, or deployment — those belong to `nodejs` (and Firebase client stays on `firebase`).

## Boundaries

| Layer | Expectation |
|-------|-------------|
| Domain / pure logic | Strong types; minimal I/O |
| Adapters (HTTP, IPC, storage, env) | Runtime validate inbound; map to domain types |
| UI / framework packs | Compose with svelte/tauri/flutter tooling as present; keep presentation separate from trust decisions |

Align with `docs/sdlc/ecc-reference/universal-engineering.md` (type safety, separation of concerns).

## Composition (CMP-004)

- Detect: `tsconfig.json` / `*.ts` / `*.tsx`
- Vite/Svelte/Tauri frontend `package.json` without server markers → **typescript** (± framework packs), **not** nodejs backend rules
- Node APIs still get `nodejs` when CMP-004 server markers / `-IncludeNode` / explicit enable apply
