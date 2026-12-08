# typescript pack fixtures

Pack-local notes. Live CMP-004 / TS≠Node cases live under `stacks/fixtures/compose/`:

| Workspace | Expect |
|-----------|--------|
| `workspaces/vite-frontend` | `typescript` autoApplicable; **not** `nodejs` |
| `workspaces/express-root` | `nodejs` (and `typescript` if TS markers present) |
| `workspaces/root-package-only` | neither forced as Node backend; no TS markers → no typescript |

Compose suite: `stacks/fixtures/compose/Invoke-ComposeFixtureTests.ps1`.
