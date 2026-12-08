# design-web-desktop fixtures

Compose behaviour for this pack is covered in `stacks/fixtures/compose/Invoke-ComposeFixtureTests.ps1`:

- `pkg-ds-never-auto-from-detect` — Svelte+Vite workspace must **not** auto-apply `design-web-desktop`
- `pkg-ds-explicit-enable` — `-ExplicitEnable design-web-desktop` (or ApprovedPacks) activates the pack with `stack-design-web-desktop.mdc`

No Apple Design Resource assets belong in this folder.
