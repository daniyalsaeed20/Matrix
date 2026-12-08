# macos-native — dependency policy

On-demand pack reference (PKG-MAC / `dependencyPolicy`). Not always-on.

## Policy

- Prefer system frameworks (AppKit, SwiftUI, Security, ScreenCaptureKit, etc.) over third-party privilege wrappers
- Add packages only with justified need; review licence and maintenance risk
- Cite Apple Developer Documentation / HIG — **do not** embed or redistribute Apple Design Resources
- Record SPDX/licence notes when introducing new pack-recommended tools

## Non-goals

- This pack does not vendor Apple SDKs or design assets
- Swift↔Rust bindings are owned by `swift-rust-interop` when that pack is enabled
