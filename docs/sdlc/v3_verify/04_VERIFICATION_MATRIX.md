# Verification matrix (Phases G–I, K)

## Technology / integration

| Area | Purpose | Command / method | Status | Evidence |
|------|---------|------------------|--------|----------|
| TS check | Pilot types | `npx tsc --noEmit` | PASSED | `verify_rerun/tsc-2.out.txt` |
| Svelte check | Diagnostics | `svelte-check` | PASSED | `npm-check-2.out.txt` |
| Vite build | Frontend prod | `npm run build` / tauri beforeBuild | PASSED | `tauri-build.out.txt` |
| Rust fmt | Style | `cargo fmt --check` | PASSED | after apply |
| Rust test | DB/FTS/Tokio/IPC | `cargo test` | PASSED (8) | `cargo-test.out.txt` |
| Clippy | Lints | `cargo clippy -D warnings` | PASSED | `cargo-clippy.out.txt` |
| Release/Tauri | Native binary | `tauri build --no-bundle` | PASSED | `tauri-build.out.txt` |
| Launch | WebView | run exe | PASSED | `visual-pilot-window-prod.png` |
| cargo audit | Vulns | `cargo audit` | FAILED | `cargo-audit.out.txt` |
| SQLite CRUD/migrate/FTS | Unit | cargo tests | PASSED | same |
| Tokio cancel/shutdown | Unit | cargo tests | PASSED | same |
| System sqlite3 FTS5 | CLI probe | sqlite3 | FAILED | ENV before |
| Swift/macOS/FFI | Native Apple | n/a on Windows | BLOCKED | macos slice |
| Guard ± | Validators | Invoke-GuardTests | PASSED | `guard-tests.out.txt` |
| Compose ± | Detection | Invoke-ComposeFixtureTests | PASSED | `compose-fixtures.out.txt` |
| Registry | Schema | Validate-StackRegistry | PASSED | `registry-validate.out.txt` |
| Always-on | CTX-001 | Measure-AlwaysOnBytes | PASSED | `always-on-bytes.out.txt` |
| Perf baseline | Release sample | process metrics | PASSED (sample) | `perf-baseline-prod.json` |

## Performance sample (not a budget)

| Metric | Value | Conditions |
|--------|-------|------------|
| Cold start → main window | ~185 ms | Windows 11, AMD64, 24 CPU, release `tauri build` |
| Idle working set | ~28.6 MB | ~2s after launch |
| Binary size | ~5.78 MB | `v3_desktop_reference.exe` |
| Installer size | N/A | `--no-bundle` |

## Regression / effectiveness vs original problems

| Problem | Preventive | Detection | Recovery | Evidence | Residual |
|---------|------------|-----------|----------|----------|----------|
| Correction loops | craft + pipelines + EGM | verifier + Guard | recovery skill | fixtures | live Cursor unproven |
| Regressions | regression lock | Guard regression | recovery | v2/v3 eval suites | field residual |
| Weak research | research skill | Guard research | — | research_eval | — |
| Overengineering | UNI + craft ladder | verifier craft | — | instruction-heavy | — |
| Bad specialist pick | routing-policy | Evaluate-Routing | — | routing fixtures | stale globals until Fresh |
| Context bloat | CTX-001 + progressive load | Measure-AlwaysOnBytes | — | 12480 | — |
| False completion | CompletionGate | Guard completion | — | gates | skippable if not run |
| Missing toolchains | (gap) | pilot probe only | (gap) | ERP MISSING | **ERP plan** |

## T18 / T19 reassessment

| Item | Prior | Now |
|------|-------|-----|
| T18 native | BLOCKED | **PASSED** on Windows host (this exercise) |
| T18 macOS | BLOCKED | still BLOCKED |
| T18 visual | functionally_verified_visually_unverified | **visually_verified** via prod screenshot artifact |
| T19 kit suites | PASSED | not re-run full L0–L5 this exercise; Guard/compose/registry/bytes re-verified |
