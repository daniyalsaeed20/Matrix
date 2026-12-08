# Design web/desktop — dependencies

On-demand pack reference (`dependencyPolicy`). Not always-on.

## Policy

- Prefer zero new UI framework dependencies; reuse what the app already ships
- Do **not** add Material + Fluent + random CSS kits unused on the same surface
- Token helpers (CSS variables, small TS token modules) are fine; large unused component libraries are not
- Do not vendor Apple Design Resources or third-party design asset packs into the kit
- Optional a11y/lint tooling is allowed when the task needs it — keep proportional
