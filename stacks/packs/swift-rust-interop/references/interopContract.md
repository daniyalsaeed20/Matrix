# swift-rust-interop — interop contract hook (PKG-FFI)

On-demand pack reference. Mechanical Guard adapter `ipc-interop-contract` shipped in **T17**; keep instruction + evidence hooks for semantic REVIEW.

## Rule

When a task **enables** `swift-rust-interop` **or changes** the Swift↔Rust FFI surface (add/rename/remove exports, change layouts, ownership, or helper IPC schemas):

1. Keep a **contract artifact** in the app (header + ownership notes, shared types doc, or explicit export list with request/response / handle lifetimes) under the project’s agreed path.
2. Ship **boundary-test evidence** covering at least: happy path, invalid/malformed input, and an error/deny path proportionate to risk (see `boundaryTests.md`).
3. Validate inbound data at the boundary before side effects — types on one language alone are insufficient.
4. Record an `interopContracts` entry in ACTIVE_TASK / project evidence (DESIGN §8), e.g.:

```json
{
  "id": "swift-rust-abi-v1",
  "path": "docs/sdlc/evidence/ffi-contract.md",
  "boundaryTestsEvidence": "…"
}
```

5. Missing contract artifact **or** missing boundary-test evidence → **BLOCK** done/accepted.
6. Semantic correctness / memory safety across the FFI remains human **REVIEW** (Guard honesty).

## Severity (DESIGN §7.2 / EGM S-B3)

| Check | Class | Signal |
|-------|-------|--------|
| ipc-interop-contract | **BLOCK** | Missing contract artifact or boundary-test evidence when interop pack enabled or FFI surface changes |

Never treat missing FFI contract as advisory-only when the surface is in play (GRD-101).

## Out of scope for T15

- Automated contract-path scanner / Guard validator (T17)
- Tauri invoke-surface rules (see `stacks/packs/tauri/references/ipcContract.md`)
- Shipping `agents/m4trix-swift.md` (T16)
