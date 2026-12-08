# rust pack fixtures

Pack-local notes. Live detect/approval cases live under `stacks/fixtures/compose/`:

| Workspace | Expect |
|-----------|--------|
| `workspaces/rust-crate` | `rust` in `pendingCaptainApproval` without ApprovedPacks; **not** autoApplicable |
| `workspaces/rust-crate` + `-ApprovedPacks rust` | `rust` autoApplicable; `stack-rust.mdc` present |
| `workspaces/rust-noise-only` | only `target/` / `vendor/` Cargo.toml → **no** rust candidate |

Compose suite: `stacks/fixtures/compose/Invoke-ComposeFixtureTests.ps1`.
