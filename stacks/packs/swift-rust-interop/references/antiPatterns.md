# swift-rust-interop — anti-patterns

On-demand pack reference (PKG-FFI + UNI-002). Not always-on.

## Hard stops (unless captain written exception)

1. **Unchecked pointers** — dereference across the boundary without null/length/ownership checks
2. **Hidden UB** — mismatched layouts, wrong calling convention, or free-on-wrong-side without documented ABI
3. **Cross-boundary unwind** — Rust panic / C++ exception / Swift fatalError propagating through the FFI edge
4. **Done without contract** — pack enabled or FFI surface changed without `interopContracts` artifact + boundary-test evidence (**BLOCK**)
5. **Silent heavy enable** — treating “Swift + Rust both present” or soft `composesWith` as authorisation without captain approval (CMP-002)
6. **Claimed memory-safety omniscience** — treating instruction hooks or green unit tests as proof of no UB

Also honour universal anti-patterns in `docs/sdlc/ecc-reference/universal-engineering.md`.
