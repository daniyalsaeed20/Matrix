# swift pack fixtures

Pack-local notes. Live detect/approval cases live under `stacks/fixtures/compose/`:

| Workspace | Expect |
|-----------|--------|
| `workspaces/swift-spm` | `swift` in `pendingCaptainApproval` without ApprovedPacks; **not** autoApplicable |
| `workspaces/swift-spm` + `-ApprovedPacks swift` | `swift` autoApplicable; `stack-swift.mdc` present |
| `workspaces/swift-xcode-native` | root `App.xcodeproj` → swift candidate pending |
| `workspaces/flutter-ios-swift` | Flutter host + `ios/Runner` Swift/Xcode → **no** swift candidate |
| `workspaces/tauri-app` | Tauri without Swift markers → **no** swift candidate |

Compose suite: `stacks/fixtures/compose/Invoke-ComposeFixtureTests.ps1`.
