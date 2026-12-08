# macOS / Swift verification handoff

**Status:** OUTSTANDING — requires an actual Mac. Windows host cannot execute these checks.  
**Rule:** Do not mark Apple-specific tests PASSED from Windows evidence. An experimental RC may ship with this limitation documented; “fully verified macOS support” remains conditional.

## What requires a Mac

| Area | Requires Mac | Notes |
|------|--------------|-------|
| Swift compiler / tests | Yes | `swiftc`, SwiftPM |
| Native macOS Tauri build | Yes | Apple SDK, codesign tooling |
| Accessibility permissions | Yes | TCC prompts; denial/revocation |
| Native Apple APIs | Yes | AppKit/Accessibility helpers |
| Swift↔Rust FFI live | Yes | Headers + link on Darwin |
| Signing / notarization / `.app` / `.dmg` | Yes | Platform packaging |
| Host-independent Rust/Svelte unit tests | No | Already exercised on Windows where applicable |

## Prerequisites (discover first)

```bash
# ERP assess (on Mac kit clone)
pwsh -NoProfile -File bootstrap/erp/Invoke-EnvDiscover.ps1 -OutputPath /tmp/env-inventory.json
pwsh -NoProfile -File bootstrap/erp/Invoke-EnvAssess.ps1 \
  -KitRoot "$PWD" -Workspace "$PWD" \
  -PackIds swift,macos-native,swift-rust-interop,rust,tauri \
  -Scale module -InventoryPath /tmp/env-inventory.json
```

Expect READY for: Xcode CLT / Swift, rustup toolchain targeting Darwin, Node (for Tauri frontend), Tauri CLI deps per pack manifests. If MISSING, generate plan via `New-EnvInstallPlan.ps1` and obtain captain approval before machine installs.

## Exact verification commands (pilot slices)

```bash
# Swift slice (if present)
cd _pilot/v3_macos_interop_slice
# follow slice README for swift test / package resolve

# Rust FFI crate on Darwin
cd rust/m4trix_pilot_ffi   # path as present in slice
cargo test
cargo clippy -- -D warnings

# Desktop reference native macOS build (when targeting Darwin)
cd _pilot/v3_desktop_reference
npm ci
npm run tauri -- build
# Exercise: launch .app, add task, FTS search, settings persist, quit/restart, permission denial paths
```

## Permission scenarios (must record)

1. Accessibility granted → helper communication OK  
2. Accessibility denied → honest error; no false “passed”  
3. Permission revoked mid-session → recovery / user messaging  

## Evidence to capture

- ENV discover/assess JSON (no secrets)
- `swift test` / `cargo test` logs
- Native launch screenshot on macOS
- Permission grant/deny notes
- Signing/notarization status or explicit “unsigned local only”
- Update `docs/sdlc/v3_verify/04_VERIFICATION_MATRIX.md` rows from BLOCKED → PASSED/FAILED with paths

## Captain instruction

Open a **new chat on a Mac** with kit clone at the RC tag/commit, paste:

`Execute macOS verification per docs/sdlc/v3_verify/07_MACOS_VERIFICATION_HANDOFF.md; do not claim Windows evidence substitutes.`
