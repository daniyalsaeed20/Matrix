# Rust — unsafe REVIEW hook (PKG-RS)

On-demand pack reference. Mechanical Guard adapter `unsafe-rust` shipped in **T17**; keep instruction + evidence hooks.

## Rule

When a task **adds or expands** `unsafe` in Rust sources:

1. Prefer a safe API first. Document why `unsafe` is required if not.
2. Every `unsafe` block (or unsafe fn) must include a local **safety invariant** comment stating what the caller/environment guarantees.
3. Record REVIEW evidence in `ACTIVE_TASK` (notes / evidence / verificationEvidence), e.g.:
   - path + brief reason for `unsafe`
   - invariant summary
   - who reviewed (captain or security) when risk is non-trivial
4. Do **not** claim `done|accepted` with new `unsafe` and empty ACTIVE_TASK note.

## Severity (DESIGN)

| Check | Class | Signal |
|-------|-------|--------|
| unsafe-rust | REVIEW | `unsafe` added without ACTIVE_TASK note |

Semantic memory-safety proof remains human REVIEW — Guard must not claim omniscience (GRD-101).

## Out of scope for T08

- Automated repo scan / Guard validator implementation (T17)
- Approving Tauri capability expansion (see `stacks/packs/tauri/references/capabilityExpansion.md`; Guard in T17)
