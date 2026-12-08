# Tauri — IPC contract hook (PKG-TA)

On-demand pack reference. Mechanical Guard adapter `ipc-interop-contract` shipped in **T17**; keep instruction + evidence hooks for semantic REVIEW.

## Rule

When a task **changes the Tauri command / invoke surface** (add/rename/remove commands, change payload shapes, or enable interop pack touching the boundary):

1. Keep a **contract artifact** in the app (e.g. typed schema, shared types doc, or explicit command list with request/response shapes) under the project’s agreed path.
2. Ship **boundary-test evidence** covering at least: happy path, invalid/malformed payload, and a deny/error path proportionate to risk.
3. Validate inbound data in Rust before side effects — types on the frontend alone are insufficient.
4. Missing contract artifact **or** missing boundary-test evidence → **BLOCK** done/accepted.
5. Semantic correctness / memory safety of Rust handlers remains human **REVIEW** (Guard honesty).

## Severity (DESIGN §7.2)

| Check | Class | Signal |
|-------|-------|--------|
| ipc-interop-contract | **BLOCK** | Missing contract artifact or boundary-test evidence when surface changes |

## Out of scope for T09

- Automated contract-path scanner (T17)
- Full FFI ABI rules (pack `swift-rust-interop` / T15)
