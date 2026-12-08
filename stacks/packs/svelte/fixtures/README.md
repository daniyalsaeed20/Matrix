# svelte pack fixtures

Pack-local notes. Live compose cases live under `stacks/fixtures/compose/`:

| Workspace | Expect |
|-----------|--------|
| `workspaces/svelte-vite-frontend` | `svelte` + `typescript` autoApplicable; **not** `nodejs` |
| `workspaces/vite-frontend` | `typescript` only (no svelte markers) |

Compose suite: `stacks/fixtures/compose/Invoke-ComposeFixtureTests.ps1`.

Kit justification policy: `../references/kitJustification.md`.
