# Platform status — v3 macOS / interop slice

| Host | Build | Verify |
|------|-------|--------|
| macOS | Expected: `swift test` + `cargo test` in this folder | Record pass evidence under `evidence/` |
| Windows (this kit audit host) | **blocked** | Reason: no macOS runner (DESIGN D-03 / PIL-001 edge) |
| Linux | **blocked** | Not a macOS target |

Do **not** mark macOS verification `passed` on Windows.
