# TypeScript — performance

On-demand pack reference (PKG-TS). Not always-on. Kit performance specialist is parked (BL-007); use verifier + this note + research when `perfRisk` is true.

## Guidance

- Prefer incremental `tsc` / project references for large monorepos over full rebuilds in the inner loop
- Avoid oversized ambient `any` modules that defeat checking and hide hot-path costs
- Do not add heavy runtime type libraries without a boundary need; prefer small validators at edges
- Measure before micro-optimizing; TypeScript emit cost ≠ runtime algorithm cost
