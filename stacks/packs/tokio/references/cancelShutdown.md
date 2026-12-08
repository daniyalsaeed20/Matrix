# Tokio — cancel / shutdown REVIEW hook (PKG-TK)

On-demand pack reference. Mechanical Guard `concurrency-risk` adapter shipped in **T17**; keep instruction + evidence hooks.

## Rule

When a task **claims** cooperative cancellation or graceful shutdown for Tokio-driven work:

1. Implement cancel (token/abort) and/or shutdown drain paths in code — not comments alone.
2. Ship tests that exercise cancel and/or shutdown (happy path + at least one fail/timeout or orphan-prevention edge proportionate to risk).
3. Record REVIEW evidence in `ACTIVE_TASK` (notes / evidence / verificationEvidence), e.g.:
   - paths that own cancel/shutdown
   - test names or artifact proving cancel/shutdown coverage
   - known limitations (e.g. best-effort abort on third-party futures)
4. Do **not** claim `done|accepted` with claimed cancel/shutdown and empty ACTIVE_TASK note / no tests.

## Severity (DESIGN / PKG-TK)

| Check | Class | Signal |
|-------|-------|--------|
| cancel-shutdown-tests | REVIEW | Cancel/shutdown claimed without test + ACTIVE_TASK evidence |

Semantic completeness of every async edge remains human REVIEW — Guard must not claim omniscience (GRD-101).

## Out of scope for T10

- Automated repo scan / Guard validator implementation (T17)
- Approving Tauri capability expansion (see tauri pack refs)
