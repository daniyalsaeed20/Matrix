# macos-native — coding

On-demand pack reference (PKG-MAC). Not always-on.

## Everyday

- Prefer documented AppKit/SwiftUI/Foundation/Security APIs; feature-gate with `#if os(macOS)` / `canImport` when multi-platform
- Request the **smallest** entitlement / TCC permission that satisfies the AC
- Check authorization state before use; handle `.denied` / `.restricted` / `.notDetermined` honestly
- Keep entitlement files and Info.plist usage strings accurate and user-readable
- Isolate privileged helpers; do not fold admin rights into the main app process without captain justification
- Validate all native IPC payloads at the boundary

## Toolchain

- Build/sign on a macOS host for shipping surfaces; on other hosts record blocked platform verify (see `platformVerify.md`)
- Prefer SPM + Xcode schemes already used by the repo; do not invent a kit-wide signing pipeline without captain approval

## Existing codebases

Tighten permission and deny paths in files you touch. Broad entitlement expansion stays a captain-approved slice.
