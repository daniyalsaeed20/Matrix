# swift-rust-interop — coding

On-demand pack reference (PKG-FFI). Not always-on.

## Everyday

- Expose a thin C ABI from Rust (`extern "C"`, `#[no_mangle]` where required); import via a stable header or module map on the Swift side
- Document every opaque handle: create / use / destroy; never free on the wrong side
- Validate pointers, lengths, and enum discriminants at the boundary before use
- Prefer owned buffers with explicit lengths over unbounded C strings when feasible
- Catch Rust panics at the FFI edge and convert to error codes — never unwind into Swift
- Keep Swift `unsafe` / raw pointer use minimal and localized at the import boundary

## Toolchain

- Prefer the repo’s existing SPM + Cargo layout; do not invent a kit-wide bindgen pipeline without captain approval
- Pin ABI-sensitive crates/features intentionally; record licence notes via deps policy
- When helper-process IPC is chosen, use typed messages and the same contract + boundary-test bar

## Existing codebases

Tighten ownership comments and boundary validation in files you touch. Broad new FFI surfaces need contract + tests before done.
