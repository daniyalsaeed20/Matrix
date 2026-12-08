# SQLite — coding

On-demand pack reference (PKG-SQL). Not always-on.

## Must

- Use bound parameters for all external/user values; never build SQL via string concatenation of untrusted input
- Keep schema changes in ordered migration files under a `migrations` directory (or equivalent tool-owned migration trail)
- Enable foreign keys at connection open when the schema depends on them
- Wrap multi-statement writes in transactions with clear commit/rollback ownership
- Centralise connection open/config (path, journal mode, busy timeout, FK pragma) rather than scattering ad-hoc opens
- Prefer typed row mapping / prepared statements over one-off raw strings for hot paths

## Prefer

- Explicit repository/DAO modules over SQL sprinkled through UI/IPC handlers
- Document single-writer vs multi-writer assumptions next to the connection pool or open site
- Fail closed on migration apply errors; do not partially apply without a recorded recovery plan

## Avoid

- Opening the same DB from unbounded threads/processes without a writer policy
- Catching and swallowing SQLITE_BUSY / corruption without retry/backoff or user-visible recovery
