# swift-rust-interop — testing

On-demand pack reference (PKG-FFI). Not always-on.

## Must

- Cover **happy**, **invalid/malformed input**, and **error/deny** paths at the FFI boundary (proportionate to risk)
- Prove alloc/free pairing (no leak on success path; no double-free on error path) for exported handles
- When the pack is enabled or the FFI surface changes: attach boundary-test evidence + contract artifact before done (**BLOCK** if missing)
- Keep Swift Testing/XCTest and Rust `cargo test` suites that exercise the shared ABI

## Edge

- Panic/abort at the Rust edge must become a controlled error observable from Swift (or helper IPC)
- Concurrent callers: add a thread-safety test or document single-thread restriction
- Semantic memory-safety proof remains human REVIEW — tests reduce risk; they do not claim UB absence
