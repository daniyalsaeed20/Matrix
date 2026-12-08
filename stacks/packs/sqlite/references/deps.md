# SQLite — dependency policy

On-demand pack reference (PKG-SQL / `dependencyPolicy`). Not always-on.

## Policy

- Prefer embedded SQLite over server databases when requirements fit (PKG-SQL)
- For Rust hosts: prefer the official **`rusqlite`** crate; pin features intentionally (e.g. bundled vs system SQLite)
- SQLite amalgamation: **public domain** — see `docs/sdlc/RESEARCH_V3.md` and https://sqlite.org/copyright.html
- rusqlite: **MIT**; bundled SQLite remains public domain
- Record SPDX/licence notes when introducing new pack-recommended tools (kit does not vendor SQLite)

## Security selection (do not freeze forever)

- Before adopting or upgrading `rusqlite` / `libsqlite3-sys`, research current [RustSec](https://rustsec.org/) advisories and crates.io releases.
- When the `bundled` feature is used, the **bundled** SQLite amalgamation inside `libsqlite3-sys` is the runtime that matters — verify resolved `libsqlite3-sys` and `sqlite_version()` after upgrades.
- Historical remediation example (DEP-01 / RUSTSEC-2026-0459): patched bundles ship in `libsqlite3-sys` **≥ 0.39.0** via **`rusqlite` ≥ 0.41** (MSRV noted on those crates). Treat that floor as research guidance, not a permanent forever-pin.
- Prefer the **smallest compatible** patched set that satisfies audit + MSRV + FTS5 needs; avoid unrelated major upgrades solely for novelty.
- Do **not** whitelist or ignore open SQLite/`libsqlite3-sys` advisories merely to green `cargo audit`.
- System-linked SQLite (non-bundled) follows the host library’s exposure — still record version evidence.

## Non-goals

- This pack does not pin ecosystem minors in always-on rules
- Detecting non-`rusqlite` crates alone does **not** enable the pack — exact `rusqlite` key or `migrations/**/*.sql` markers are required
- Node/Python binding detect is out of scope for T11 (captain ExplicitEnable when needed)
- FTS5 extension policy belongs to `sqlite-fts5`
