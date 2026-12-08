# swift-rust-interop pack fixtures

Pack-local notes. Live detect/approval cases live under `stacks/fixtures/compose/`:

| Workspace / case | Expect |
|------------------|--------|
| `workspaces/swift-rust-ffi` | `swift` + `rust` + `swift-rust-interop` candidates; all `pendingCaptainApproval` without ApprovedPacks |
| `workspaces/swift-rust-ffi` + ApprovedPacks/ExplicitEnable | all three autoApplicable; `stack-swift-rust-interop.mdc` present |
| `workspaces/swift-rust-no-ffi` | swift + rust candidates; **no** interop (no FFI headers) |
| Approve swift+rust alone on `swift-rust-ffi` | interop stays pending (no silent enable) |
| `pkg-ffi-contract-hook` | pack `interopContract.md` + `boundaryTests.md` document BLOCK + REVIEW honesty |

Compose suite: `stacks/fixtures/compose/Invoke-ComposeFixtureTests.ps1`.
