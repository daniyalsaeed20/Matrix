# Swift — performance

On-demand pack reference (PKG-SW). Not always-on. Kit performance specialist is parked (BL-007); use verifier + this note + research when `perfRisk` is true.

## Guidance

- Measure before micro-optimizing; prefer clear code first
- Avoid unbounded allocations / copies on hot paths without evidence
- Actor hopping and unstructured task storms can hide latency — keep concurrency structured
- Prefer value types and copy-on-write collections where they fit; do not add speculative abstraction layers that obscure the problem (UNI-002)
- Do not claim perf done from unrun Instruments / benchmark runs
