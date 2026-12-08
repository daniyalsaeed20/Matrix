# v3 macOS / interop slice (disposable)

Minimal Swift + Rust FFI skeleton proving T14/T15 packs are consumable alongside the desktop pilot.

**Buildable on macOS only.** On Windows hosts, status is `platform:blocked` — see `PLATFORM.md`.

## Layout

- `Package.swift` — SPM package with macOS platform
- `Sources/InteropKit/` — Swift surface
- `rust/m4trix_pilot_ffi/` — `cdylib` + C header
- `include/m4trix_pilot_ffi.h` — ABI contract header
- `docs/ffi-contract.md` — contract + boundary notes
- `tests/BoundaryTests.swift` — boundary stubs

## macOS verify

```bash
cd rust/m4trix_pilot_ffi && cargo test && cargo build --release
cd ../.. && swift test
```
