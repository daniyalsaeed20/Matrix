# Rust — testing

On-demand pack reference (PKG-RS). Not always-on.

## Must

- Unit-test critical pure logic and fallible boundaries (happy / fail / edge) proportionate to risk
- `cargo test` (or CI equivalent) must cover changed critical paths before done
- Prefer tests that fail on invalid external payloads / error paths, not only happy fixtures

## Edge

- Integration tests under `tests/` when crate boundaries or IPC glue matter
- Benches optional; never claim perf done from unrun benches
- Async cancel/shutdown coverage belongs primarily to the `tokio` pack when enabled
