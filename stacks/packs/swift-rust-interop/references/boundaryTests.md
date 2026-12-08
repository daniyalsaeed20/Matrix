# swift-rust-interop — boundary tests (PKG-FFI)

On-demand pack reference. Complements `interopContract.md`. Not always-on.

## Minimum evidence when pack enabled / surface changes

| Path | Expect |
|------|--------|
| Happy | Round-trip call with valid args; ownership transfer behaves as documented |
| Invalid | Null / wrong length / bad discriminant rejected without UB or crash into the peer |
| Error | Failure mapped to typed error / Result; no cross-boundary unwind |

## Recommended extras (risk-proportionate)

- Double-free / use-after-free attempts on exported handles fail safely
- Concurrent call policy tested or documented as single-threaded
- Helper-process IPC: disconnect / timeout / malformed frame handling

## Honesty

Passing boundary tests is required evidence for done; it does **not** claim full memory-safety proof. Semantic REVIEW remains required for non-trivial FFI.
