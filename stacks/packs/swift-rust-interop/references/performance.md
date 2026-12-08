# swift-rust-interop — performance

On-demand pack reference (PKG-FFI). Not always-on. Kit performance specialist is parked (BL-007); use verifier + this note + research when `perfRisk` is true.

## Guidance

- Measure before optimizing copies across the boundary; prefer clear ownership first
- Avoid chatty per-byte FFI calls when a single bulk transfer with length is enough
- Document whether callbacks may run on foreign threads; avoid unbounded work on the caller’s thread
- Helper IPC: bound queues and backpressure; shut down cleanly
- Do not claim perf done from unrun benchmarks
