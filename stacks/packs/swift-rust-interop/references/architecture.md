# swift-rust-interop — architecture

On-demand pack reference (STK-001 / PKG-FFI). Load when the `swift-rust-interop` pack is active. Not always-on.

## Role

`swift-rust-interop` is an **interoperability** pack: explicit C ABI between Swift and Rust, ownership/lifecycle rules, pointer validation, thread-safety notes, controlled errors, and boundary-test requirements. It **requires** both `swift` and `rust` (`requiresAll`). It does **not** own Swift language idioms (→ `swift`), Rust crate idioms (→ `rust`), macOS TCC/signing (→ `macos-native`), or Tauri webview shells (→ `tauri`).

## Boundaries

| Layer | Expectation |
|-------|-------------|
| Language (Swift) | Swift pack owns SPM/concurrency/ARC/tests |
| Language (Rust) | Rust pack owns ownership/fmt/clippy/unsafe REVIEW |
| ABI / FFI | This pack: headers, `extern "C"`, ownership, no cross-boundary unwind |
| Helper process | Prefer when crash/privilege isolation beats in-process FFI |
| Platform APIs | Defer sensitive macOS APIs to `macos-native` when enabled |
| Tauri IPC | Separate contract under `tauri` pack |

Align with `docs/sdlc/ecc-reference/universal-engineering.md`.

## Composition

- Detect: `*ffi*.h`, `*bridging-header*.h`, or `module.modulemap` — with noise exclusions (and Flutter-host hygiene for platform paths)
- **Enable:** `requiresCaptainApprovalToEnable=true` — Compose places candidates in `pendingCaptainApproval` until `ApprovedPacks` / `ExplicitEnable`
- `requiresAll: ["swift", "rust"]` — interop cannot autoApply without both language packs active
- Soft `composesWith` names (`macos-native`) never silent-enable this pack; soft names from swift/rust/macos-native never silent-enable interop either

## Guidance ownership

Contract + boundary-test evidence hooks live in `references/interopContract.md` and `references/boundaryTests.md`. Mechanical Guard adapter `ipc-interop-contract` shipped in **T17**.
