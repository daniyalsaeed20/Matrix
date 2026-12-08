# macos-native pack fixtures

Pack-local notes. Live detect/approval cases live under `stacks/fixtures/compose/`:

| Workspace / case | Expect |
|------------------|--------|
| `workspaces/macos-spm` | `swift` + `macos-native` candidates; both `pendingCaptainApproval` without ApprovedPacks |
| `workspaces/macos-spm` + ApprovedPacks both | both autoApplicable; `stack-macos-native.mdc` present |
| `workspaces/flutter-macos-native` | Flutter host + `macos/` entitlements/plist → **no** macos-native (and no swift) candidate |
| `workspaces/swift-spm` | swift candidate only; **no** macos-native (no macOS markers) |
| Approve swift alone on `macos-spm` | macos-native stays pending (no silent enable) |
| `pkg-mac-platform-verify-honesty` | pack `platformVerify.md` documents D-03 blocked status |

Compose suite: `stacks/fixtures/compose/Invoke-ComposeFixtureTests.ps1`.
