# SQLite — testing

On-demand pack reference (PKG-SQL). Not always-on.

## Must

- When a feature **claims** a schema or migration change, tests or scripted checks must prove migration apply (and a fail/edge path proportionate to risk)
- Cover parameter binding / injection-safe construction for queries that accept external input
- Cover transaction rollback on failure for multi-statement writes that are load-bearing
- Prefer isolated temp DB files over shared mutable fixture DBs when tests mutate schema/data

## Edge

- Integrity/backup/restore drills when data criticality warrants them
- Writer contention / SQLITE_BUSY edges when multi-writer is claimed
- See `migrationEvidence.md` for the REVIEW evidence hook when schema/migration work is claimed
