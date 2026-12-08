# FFI contract — swift-rust-abi-v1-pilot

| Symbol | Signature | Notes |
|--------|-----------|-------|
| `m4trix_pilot_ping` | `int32_t m4trix_pilot_ping(int32_t x)` | Pure; returns `x + 1` |
| `m4trix_pilot_version` | `const char* m4trix_pilot_version(void)` | Static C string; do not free |

**ABI:** C calling convention, `extern "C"`, no Swift-only types across boundary.

**Boundary tests:** `tests/BoundaryTests.swift` (macOS) + `rust/m4trix_pilot_ffi/src/lib.rs` unit tests.

**Semantic memory-safety:** not claimed by green tests — human REVIEW (pack honesty).
