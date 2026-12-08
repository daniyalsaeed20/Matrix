# Rust — anti-patterns

On-demand pack reference (PKG-RS + UNI-002). Not always-on.

## Hard stops (unless captain written exception)

1. **Needless workspace/trait abstraction** — multi-crate or heavy trait stacks with no current consumer
2. **Unsafe without REVIEW** — new `unsafe` lacking safety comment + ACTIVE_TASK REVIEW evidence
3. **Unwrap sprawl** — `unwrap`/`expect` on recoverable or untrusted paths in shipped code
4. **Skip toolchain gates** — claiming done while fmt/clippy/tests are red for touched scope
5. **Silent heavy enable** — treating Cargo detect as authorisation without captain approval (CMP-002)

Also honour universal anti-patterns in `docs/sdlc/ecc-reference/universal-engineering.md`.
