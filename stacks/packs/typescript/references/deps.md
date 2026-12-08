# TypeScript — dependency policy

On-demand pack reference (PKG-TS / `dependencyPolicy`). Not always-on.

## Policy

- Add TypeScript-related deps only with a justified need (validator, test runner, types for a used library)
- Prefer built-in `tsc` + existing project tooling before new frameworks
- Record SPDX/licence notes when introducing new pack-level recommended tools (kit does not vendor TypeScript)
- Official language: Apache-2.0 (`microsoft/TypeScript`) — see `docs/sdlc/RESEARCH_V3.md`

## Non-goals

- This pack does not pin ecosystem minors in always-on rules
- Node runtime frameworks (Express, etc.) are `nodejs` pack concerns
