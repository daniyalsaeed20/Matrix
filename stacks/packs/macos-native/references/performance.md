# macos-native — performance

On-demand pack reference (PKG-MAC). Not always-on. Kit performance specialist is parked (BL-007); use verifier + this note + research when `perfRisk` is true.

## Guidance

- Measure before micro-optimizing; prefer clear permission and IPC paths first
- Avoid polling TCC / screen / accessibility state on hot loops without need
- Helper processes: bound queues and backpressure; shut down cleanly
- Do not claim perf done from unrun Instruments / Energy traces
- On non-macOS hosts, do not invent fake perf numbers for macOS-only APIs
