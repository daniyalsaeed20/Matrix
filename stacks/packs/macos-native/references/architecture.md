# macos-native — architecture

On-demand pack reference (STK-001 / PKG-MAC). Load when the `macos-native` pack is active. Not always-on.

## Role

`macos-native` is a **platform** pack: Apple-platform APIs, TCC/permissions, signing/hardened runtime, helper lifecycle, and native IPC for macOS targets. It **requires** the `swift` language pack (`requiresAll`). It does **not** own Swift language idioms (→ `swift`), Tauri webview shells (→ `tauri`, not required for pure native apps), or Swift↔Rust ABI (→ `swift-rust-interop` when enabled).

## Boundaries

| Layer | Expectation |
|-------|-------------|
| Language | Swift pack owns SPM/concurrency/ARC/tests |
| Permissions / TCC | Check + denied path before sensitive use; fingerprint sensitive classes |
| Signing | Hardened runtime / notarization notes; honest host verify |
| Helpers / XPC | Least privilege; explicit lifecycle |
| UI | SwiftUI/AppKit; HIG **citation only** — no Apple Design Resource embeds |
| FFI | Defer to `swift-rust-interop` when that pack is enabled |

Align with `docs/sdlc/ecc-reference/universal-engineering.md`.

## Composition

- Detect: SPM `.macOS(`, `*.entitlements`, or plists with `NS*UsageDescription` — with noise exclusions and Flutter-host hygiene (ignore Flutter `macos/`/`ios`/… when `pubspec.yaml` present)
- **Enable:** `requiresCaptainApprovalToEnable=true` — Compose places candidates in `pendingCaptainApproval` until `ApprovedPacks` / `ExplicitEnable`
- `requiresAll: ["swift"]` — macos-native cannot autoApply without swift active
- Soft `composesWith` names (`swift-rust-interop`) never silent-enable those packs

## Guidance ownership

Sensitive API approvals and platform-verify honesty live in `references/nativeApiApprovals.md` and `references/platformVerify.md`. Mechanical Guard adapters shipped in **T17** (`bootstrap/guard/validators/`).
