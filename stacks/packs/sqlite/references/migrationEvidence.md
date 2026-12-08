# SQLite — migration evidence REVIEW hook (PKG-SQL)

On-demand pack reference. Mechanical Guard `db-migration` adapter shipped in **T17**; keep instruction + evidence hooks.

## Rule

When a task **claims** a schema change or migration for SQLite-backed persistence:

1. Ship ordered migration artifacts (e.g. `migrations/*.sql` or tool-owned migration trail) — not comments alone.
2. Prove apply works (test, scripted check, or documented dry-run artifact) including at least one fail/edge proportionate to risk (bad SQL, partial apply, rollback).
3. Record REVIEW evidence in `ACTIVE_TASK` (notes / evidence / verificationEvidence), e.g.:
   - migration paths / version ids applied
   - test names or artifact proving apply (+ fail/edge)
   - known limitations (manual ops, host-specific paths)
4. Do **not** claim `done|accepted` with claimed schema/migration change and empty ACTIVE_TASK note / no migration trail.

## Severity (DESIGN / PKG-SQL)

| Check | Class | Signal |
|-------|-------|--------|
| db-migration / migration-evidence | BLOCK (when pack active) | Schema change without migration evidence |
| Semantic correctness of every migration | REVIEW | Human review of data safety / backfill |

Semantic completeness of every migration remains human REVIEW — Guard must not claim omniscience (GRD-101).

## Out of scope for T11

- Automated repo scan / Guard validator implementation (T17)
- FTS5 index migrations (see `sqlite-fts5` / T12)
