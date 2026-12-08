# Tauri — testing

On-demand pack reference (PKG-TA). Not always-on.

## Must

- Cover critical IPC commands at the boundary: happy / invalid payload / authz-or-capability deny paths (proportionate)
- When the command surface changes: keep an IPC **contract artifact** and **boundary-test evidence** (see `ipcContract.md`)
- Capability-minimal defaults: fixtures/pilot must fail if unrestricted scopes ship as “done” (PIL-002 spirit)
- Rust unit/integration tests for handlers you touch when `rust` is enabled

## Edge

- UI interaction tests for invoke UX are optional unless significant UI AC requires them
- Signing/notarization / platform-verify honesty: never false-pass on unsupported hosts
- Semantic memory-safety / exploit absence remains human REVIEW — not a green checkbox
