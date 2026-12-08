# Post-DEP-01 / post-ERP Windows verification

Overall result: **PASS**

Scope: disposable m4tr!x v3 desktop pilot, verified natively on Windows. This report does not claim macOS verification.

## Results

| Check | Result | Evidence |
|---|---|---|
| `npm install` | PASS | `npm-install.out.txt` |
| `npx svelte-check --tsconfig ./tsconfig.json` | PASS | `svelte-check.out.txt` |
| `npx tsc --noEmit` | PASS | `tsc-noemit.out.txt` |
| `npm run build` | PASS | `vite-build.out.txt` |
| `cargo test` | PASS — 8 passed, 0 failed | `cargo-test.out.txt` |
| `cargo clippy -- -D warnings` | PASS | `cargo-clippy.out.txt` |
| `cargo audit` | PASS — 0 known vulnerabilities | `cargo-audit.out.txt` |
| DEP-01 lock versions | PASS — `libsqlite3-sys 0.39.1`, `rusqlite 0.41.1` | `cargo-lock-versions.out.txt` |
| Existing pilot helper | PASS | `pilot-helper.out.txt` |
| `npm run tauri -- build --no-bundle` | PASS | `tauri-build.out.txt` |
| Release binary / WebView2 launch | PASS — titled main window and 6 WebView2 children on every sample | `native-launch.out.txt`, `native-webview-release.png` |
| Release performance sample | PASS — 5 startup samples and resource sample recorded | `perf-baseline-release.json` |

`cargo audit` reported the permitted unmaintained warning for transitive `chrono 0.4.45` (`RUSTSEC-2026-0543`). Its exit code was zero and no known vulnerability was reported.

The eight Rust tests exercised SQLite persistence and FTS5 search/cascade behavior, secret-like input refusal, Tokio cancellation and idempotent shutdown, plus happy and invalid IPC-boundary behavior. The existing structural/capability helper also passed.

## Release sample

- Startup to non-zero native main-window handle: median **63.45 ms**, min **62.44 ms**, max **127.14 ms** across 5 fresh-process launches.
- Main process working set: **30,138,368 bytes** (about 28.74 MiB).
- Main process private bytes: **6,598,656 bytes** (about 6.29 MiB).
- Process-tree working set, including WebView2 children: **412,643,328 bytes** (about 393.53 MiB).
- Process-tree private bytes: **179,515,392 bytes** (about 171.20 MiB).
- Idle CPU: **0.1628%**, normalized across 24 logical processors over a 2-second sample.
- Release executable: **6,124,544 bytes** (5.841 MiB).

These are local release samples, not universal budgets. “Cold” here means a fresh process for each sample; the filesystem cache was not flushed.

Machine-readable results are in `RESULTS.json`.
