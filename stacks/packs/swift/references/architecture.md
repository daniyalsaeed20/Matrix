# Swift — architecture

On-demand pack reference (STK-001 / PKG-SW). Load when the `swift` pack is active. Not always-on.

## Role

Swift is a **language** pack: idiomatic Swift, SPM, structured concurrency, actors, ARC, optionals/errors, platform compatibility, logging, and testing standards. It does **not** own Tauri webview shells, macOS sensitive permission APIs, or Swift↔Rust ABI contracts — those belong to `tauri` (explicitly **not** required for pure Swift), `macos-native` (T14), and `swift-rust-interop` (T15) when enabled.

## Boundaries

| Layer | Expectation |
|-------|-------------|
| Domain / pure logic | Clear types; fallible work uses `throws` / `Result` / `Optional` |
| Concurrency | Structured tasks + actors for shared mutable state |
| UI (Apple) | SwiftUI/AppKit patterns; design tokens stay with design-system / platform packs |
| Desktop webview | **Do not** force Tauri for pure Swift apps |
| Native permissions / FFI | Defer to `macos-native` / `swift-rust-interop` when those packs are enabled |

Align with `docs/sdlc/ecc-reference/universal-engineering.md`.

## Composition

- Detect: `Package.swift`, native `*.xcodeproj` / `*.xcworkspace`, or `*.swift` sources — with noise exclusions (`.build/`, `.swiftpm/`, `DerivedData/`) and Flutter-host hygiene (ignore Flutter `ios/`/`macos/`/… when `pubspec.yaml` present)
- **Enable:** `requiresCaptainApprovalToEnable=true` — Compose places candidates in `pendingCaptainApproval` until `ApprovedPacks` / `ExplicitEnable`
- Soft `composesWith` names (`macos-native`, `swift-rust-interop`) never silent-enable those packs

## Linux Swift subset

Swift on Linux supports language + SPM + a subset of libraries. Apple frameworks (UIKit/AppKit/SwiftUI on Apple platforms, many Darwin-only APIs) are unavailable. Document platform `#if` gates; never claim full Apple-platform verify on Linux-only hosts.
