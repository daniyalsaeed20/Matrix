# RC limitations — m4tr!x 3.0.0-rc.1

Experimental release candidate. **Not** a stable v3.0.0 designation.

## Platforms

- **Windows native** pilot verification: performed (build, tests, WebView render, process-tree memory samples).
- **macOS / Swift / native Apple APIs / FFI live:** **BLOCKED / OUTSTANDING** — see `docs/sdlc/v3_verify/07_MACOS_VERIFICATION_HANDOFF.md`. Do not claim full macOS support from Windows evidence.

## Security / dependencies

- **DEP-01 (RUSTSEC-2026-0459):** remediated in disposable pilot (`rusqlite` 0.41.1 / `libsqlite3-sys` 0.39.1 / SQLite 3.54.1). `cargo audit`: **0 vulnerabilities**; residual **unmaintained warning** for transitive `chrono` (RUSTSEC-2026-0543).
- Guidance updated so future projects research RustSec rather than forever-pinning.

## Environment readiness (ERP)

- Permanent ERP scripts + pack `environment` contracts + Guard `env-readiness` ship in this RC.
- Machine installs require captain `-CaptainApproved` **and** a separate `-ApprovalRecordPath` bound to `planFingerprint` (process gate, not OS sandbox).
- Live machine install cycle beyond dry-run / fixture project-local is **not** claimed as fully field-proven in this RC evidence set.

## Activation

- Machine globals remain captain-controlled. **Do not** treat packaging as Fresh.
- Agent must **not** run `install-globals.ps1 -Fresh`.
- No automatic apply to existing product workspaces.

## Performance

- Release samples only (host-specific). Startup samples measure process→main-window-handle; process-tree memory differs substantially from main-process RSS/WS. Not universal budgets.

## Other

- v2 pack reference stubs (flutter/firebase/nodejs/python depth) remain known debt.
- Guard is task-aware process enforcement — not a complete prevention of out-of-band system changes.
