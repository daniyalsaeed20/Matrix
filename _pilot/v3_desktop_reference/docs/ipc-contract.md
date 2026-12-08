# IPC contract — v3 desktop reference (PIL)

Commands exposed to the webview (capability-minimal allowlist):

| Command | Args | Result | Fail |
|---------|------|--------|------|
| `list_tasks` | — | `TaskItem[]` | db error |
| `add_task` | `title: string` | `TaskItem` | empty / secret-like title |
| `get_settings` | — | `Settings` | db error |
| `save_settings` | `display_name`, `theme` | `Settings` | db error |
| `search_history` | `query: string` | `HistoryHit[]` | db error; empty query → `[]` |
| `detect_capabilities` | — | `CapabilityReport` | — |
| `measure_resources` | — | `ResourceSample` | — |
| `start_job` | — | `JobStatus` | — |
| `cancel_job` | — | `JobStatus` | — |
| `job_status` | — | `JobStatus` | — |

Boundary tests: `src-tauri/src/lib.rs` `ipc_boundary_tests` + `db.rs` / `jobs.rs` unit tests (require `cargo test`).

No fs / shell / http / open-external permissions granted.
