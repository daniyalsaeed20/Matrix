# V3 Verify — Technology pack coverage matrix (Phase B)

**Method:** Disk inspection of `stacks/packs/*/manifest.json`, rules, and references (not filename inference alone).  
**Registry:** 16 packs in `stacks/registry.json` (all enabled).

## Summary verdict

| Band | Verdict |
|------|---------|
| T05–T15 + design-web-desktop | **Actionable** technology-specific Must/Fail guidance; PKG themes present |
| flutter / firebase / nodejs / python | Rules usable; **reference docs are ~stub depth** (MAJOR) |
| example | Intentional contract stub |
| Universal engineering | Substance of KISS/DRY/YAGNI/SoC present; acronym labels missing (MINOR/ADVISORY) |
| Manifest env/toolchain fields | **MISSING** — blocks machine-readable ERP (MAJOR for ERP scope) |

## Coverage matrix (abbrev)

Legend: P=present · Pa=partial · M=missing/weak · N/A

| Pack | Arch | Coding | Sec | Deps | Perf | Test | Anti | Ver cmds | Official | Depth |
|------|------|--------|-----|------|------|------|------|----------|----------|-------|
| typescript | P | P | P | P | P | P | P | P | P | Actionable |
| svelte | P | P | P | P | P | P | P | Pa | P | Actionable |
| design-web-desktop | P | Pa | P | P | P | P | P | Pa | P | Actionable |
| rust | P | P | P | P | P | P | P | P | P | Actionable |
| tauri | P | P | P | P | P | P | P | Pa | P | Actionable |
| tokio | P | P | P | P | P | P | P | Pa | P | Actionable |
| sqlite | P | P | P | P | P | P | P | Pa | P | Actionable |
| sqlite-fts5 | P | P | P | P | P | P | P | Pa | P | Actionable |
| swift | P | P | P | P | P | P | P | P | P | Actionable |
| macos-native | P | P | P | P | P | P | P | Pa | P | Actionable |
| swift-rust-interop | P | P | P | P | P | P | P | P | P | Actionable |
| flutter | Pa | Pa | Pa | M | Pa | Pa | Pa | M | M | Rules OK / refs stub |
| firebase | Pa | M | P | M | Pa | M | Pa | M | M | Rules OK / refs stub |
| nodejs | Pa | M | P | M | Pa | Pa | Pa | M | M | Rules OK / refs stub |
| python | Pa | M | P | Pa | Pa | Pa | Pa | M | M | Rules OK / refs stub |
| example | stub | — | stub | stub | stub | stub | stub | — | M | Stub only |

## Directive §5 theme notes

- **TS ≠ Node:** Pack + routing policy encode CMP-004; TS detect must not auto-authorise Node backend. **Present.**
- **Svelte 5 / Kit justification:** Rule + `kitJustification.md`. **Present.** Flutter BLoC not imposed.
- **Design:** M3/HIG/Fluent/WCAG citations in design-web-desktop; Flutter M3 preserved separately. Pattern catalogs (tables/dialogs) brief — MINOR.
- **Rust/Tauri/Tokio/SQLite/FTS5/Swift/macOS/FFI:** Core PKG Must themes present; verify-command recipes uneven (MINOR).
- **Lexical ≠ semantic (FTS5):** Explicit in pack. **Present.**

## Findings

| Sev | Finding |
|-----|---------|
| MAJOR | V2 pack `references/*.md` are schema stubs (~140–150B) |
| MAJOR | No `environment`/`toolchain` keys in pack-manifest schema (ERP gap) |
| MINOR | Naming/readability sections thin outside TS |
| MINOR | Verify CLI recipes inconsistent across packs |
| MINOR | Kit `.cursor/rules` missing T08+ stack rules (pack sources exist; workspace apply lag) |
| ADVISORY | Universal engineering omits KISS/DRY/YAGNI/SOLID *labels* while covering substance |
| ADVISORY | Registry notes still say agents deferred to T16 though agents exist |

## Scoped corrections this exercise

None required to reopen T01–T19 unless acceptance claims depended on stub refs. Prefer ERP plan + optional follow-on task for v2 ref depth rather than silent scope expansion.
