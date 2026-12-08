# DEP-01 remediation — RUSTSEC-2026-0459

**Date:** 2026-12-08  
**Authority:** Captain APPROVED FOR REMEDIATION (do not risk-accept when patched release available)  
**Advisory:** https://rustsec.org/advisories/RUSTSEC-2026-0459.html

## Investigation

| Fact | Value |
|------|-------|
| Vulnerability | Bundled SQLite &lt; 3.54.0 via `libsqlite3-sys` (CVE-2026-119375 class) |
| Pre-fix resolved | `libsqlite3-sys` **0.30.1** (transitive via `rusqlite` **0.32.1**, `bundled`) |
| Dependency type | **Transitive** from direct `rusqlite` with `bundled` feature |
| Official patch | `libsqlite3-sys` **≥ 0.39.0** (0.39.1 bundles SQLite **3.54.1**) via **`rusqlite` 0.41** |
| Host rustc | 1.100.1 (satisfies rusqlite 0.41 MSRV ~1.89) |

## Change (smallest compatible set)

- Pilot `src-tauri/Cargo.toml`: `rusqlite` **0.32 → 0.41** (`bundled` retained)
- Compose fixture `rust-rusqlite-crate`: aligned to 0.41
- Lockfile: `libsqlite3-sys` **0.39.1**, `rusqlite` **0.41.1**
- No unrelated dependency upgrades beyond what Cargo required for that bump

## Runtime evidence

| Check | Result | Evidence |
|-------|--------|----------|
| Resolved crates | rusqlite 0.41.1 / libsqlite3-sys 0.39.1 | `cargo-tree-libsqlite3.out.txt`, lock |
| SQLite runtime | **3.54.1** | `sqlite-runtime.out.txt` |
| FTS5 | enabled; MATCH hit | same |
| Schema / CRUD / cascade / FTS | PASS (8 tests) | `cargo-test.out.txt` |
| Clippy `-D warnings` | PASS | `cargo-clippy.out.txt` |
| `cargo audit` | **0 vulnerabilities** (exit 0) | `cargo-audit.out.txt` |
| Residual | `chrono` unmaintained **warning** only (RUSTSEC-2026-0543); not whitelisted as vuln ignore | same |

## Guidance updates (not forever-pins)

- `stacks/packs/sqlite/references/deps.md` — research RustSec + select smallest compatible patched set; verify bundled `sqlite_version()`
- `stacks/packs/rust/references/deps.md` — security-sensitive native deps must not ignore open advisories

## Disposition

**REMEDIATED.** Vulnerability not risk-accepted; audit not suppressed.
