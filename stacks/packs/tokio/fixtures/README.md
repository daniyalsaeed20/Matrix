# tokio pack fixtures

Pack-local notes. Live detect/approval cases live under `stacks/fixtures/compose/`:

| Workspace / case | Expect |
|------------------|--------|
| `workspaces/rust-tokio-crate` | `tokio` + `rust` candidates; `tokio` in `pendingCaptainApproval` without ApprovedPacks; **not** autoApplicable |
| `workspaces/rust-tokio-crate` + ApprovedPacks/ExplicitEnable `tokio`+`rust` | `tokio` autoApplicable; `stack-tokio.mdc` present |
| `workspaces/rust-crate` | plain Cargo **without** `tokio` dep → **no** `tokio` candidate |
| `workspaces/tauri-app` + ApprovedPacks rust/tauri (no tokio) | soft `composesWith` must **not** silent-enable `tokio` |

Compose suite: `stacks/fixtures/compose/Invoke-ComposeFixtureTests.ps1`.
