# swift-rust-interop — security

On-demand pack reference (PKG-FFI). Not always-on. Escalate auth/PII/payments/broad privilege to **m4trix-security**.

## Trust boundaries

- Treat every FFI argument as untrusted until validated (null, length, alignment, UTF-8 where claimed)
- Do not pass secrets through shared mutable globals without a documented lock + wipe policy
- Prefer helper-process isolation when the Rust side holds elevated privilege or crash risk
- Log redaction: never dump raw FFI buffers that may contain credentials or PII
- `unsafe` on either side of the boundary still needs Rust pack REVIEW notes when Rust `unsafe` expands

## Composition reminder

Language-level Swift ARC / Rust ownership ≠ proven FFI memory safety. Claiming interop done requires this pack enabled and PKG-FFI AC met (contract + boundary tests).
