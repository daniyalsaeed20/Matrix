# Rust — performance

On-demand pack reference (PKG-RS). Not always-on. Kit performance specialist is parked (BL-007); use verifier + this note + research when `perfRisk` is true.

## Guidance

- Measure before micro-optimizing; prefer clear code first
- Avoid unbounded allocations / clones on hot paths without evidence
- Benches (`cargo bench`) are **optional** — use when a perf claim is part of acceptance
- Blocking work on async runtimes belongs under Tokio pack guidance when that pack is enabled
- Do not add speculative zero-cost abstraction layers that obscure the problem (UNI-002)
