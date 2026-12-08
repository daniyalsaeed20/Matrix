# swift-rust-interop — dependency policy

On-demand pack reference (PKG-FFI / `dependencyPolicy`). Not always-on.

## Policy

- Prefer std / existing crate APIs before new FFI glue crates
- Add bindgen / cxx / UniFFI / similar only with justified need + licence note; prefer the simplest safe approach
- Keep headers and crate features pinned intentionally; record SPDX when introducing tools
- Official language toolchains: Rust dual MIT OR Apache-2.0; Swift Apache-2.0 with Runtime Library Exception — see `docs/sdlc/RESEARCH_V3.md`

## Non-goals

- This pack does not vendor Apple SDKs or a kit-wide bindgen binary
- macOS TCC/signing remains `macos-native`; Tauri plugins remain `tauri`
