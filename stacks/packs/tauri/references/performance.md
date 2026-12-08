# Tauri — performance

On-demand pack reference (PKG-TA). Not always-on. Kit performance specialist is parked (BL-007).

## Guidance

- Measure before optimising webview or Rust paths; prefer clear boundaries first
- Avoid chatty IPC round-trips on hot UI paths; batch or move work to Rust when justified
- Large asset loads and window creation should be intentional — no speculative multi-window storms
- Blocking work on async Rust runtimes belongs under the `tokio` pack when that pack is enabled
- Do not claim perf done from unrun benches or synthetic screenshots alone
