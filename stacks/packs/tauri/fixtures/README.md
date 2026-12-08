# tauri pack fixtures

Pack-local notes. Live detect/approval cases live under `stacks/fixtures/compose/`:

| Workspace | Expect |
|-----------|--------|
| `workspaces/tauri-app` | `tauri` + `rust` candidates; both `pendingCaptainApproval` without ApprovedPacks; **not** autoApplicable |
| `workspaces/tauri-app` + `-ApprovedPacks tauri,rust` | both autoApplicable; `stack-tauri.mdc` present |
| `workspaces/tauri-conf-only` | `tauri` detected then **blocked** (`requiresAll` rust missing) |
| `workspaces/rust-crate` | rust only — **no** tauri candidate |

Compose suite: `stacks/fixtures/compose/Invoke-ComposeFixtureTests.ps1`.
