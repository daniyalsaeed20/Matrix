# v3 desktop reference (disposable pilot)

Cross-stack composition proof for m4tr!x v3 (PIL-001/002/003).

**Stack:** Tauri 2 + Svelte 5 + TypeScript + Rust + Tokio + SQLite + FTS5.

**Not** a MATRIX product app. **Not** wired into `install-globals` / `apply-to-workspace`. Manual scripts only.

## Capability-minimal

Defaults live in `src-tauri/capabilities/default.json` (`core:default` + narrow command allowlist).  
Negative fixture: `fixtures/unrestricted-capabilities.FAIL.json` (must never be shipped as default).

## Run (when toolchains present)

```powershell
npm install
npm run build
# requires rustc/cargo + WebView2:
npm run tauri -- dev
cargo test --manifest-path src-tauri/Cargo.toml
```

## Verify without Rust

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\scripts\Invoke-PilotVerify.ps1
```

## Evidence

See `EVIDENCE_CHECKLIST.md` and `evidence/`.
