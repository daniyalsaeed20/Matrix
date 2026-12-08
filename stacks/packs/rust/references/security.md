# Rust — security

On-demand pack reference (PKG-RS). Not always-on. Escalate auth/PII/payments/native privilege to **m4trix-security**.

## Trust boundaries

- Memory safety ≠ application security: still validate untrusted input (IPC, network, file, env)
- Never embed secrets in source; use env / OS secret stores
- Prefer safe wrappers over raw pointer/`transmute` paths
- Every `unsafe` block requires a documented safety invariant and ACTIVE_TASK REVIEW evidence (see `unsafeReview.md`)

## Composition reminder

Desktop capabilities, CSP, and IPC contracts are **tauri** pack concerns. Do not widen FS/shell/network from Rust helpers without the matching capability approval path.
