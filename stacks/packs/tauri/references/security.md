# Tauri — security

On-demand pack reference (PKG-TA). Not always-on. Escalate auth/PII/payments/native privilege to **m4trix-security**.

## Trust model (vendor + kit)

- Capabilities grant least privilege per window/webview
- CSP injects nonces/hashes; keep it restricted and documented
- IPC is message-passing — still validate; do not trust the webview
- Vendor non-protections: insecure Rust, lax scopes, intentional bypasses, WebView 0-days (RESEARCH_V3)

## Kit gates (instruction hooks until T17)

| Topic | Class | Hook |
|-------|-------|------|
| High-risk capability (unrestricted FS/shell/open-external/broad HTTP/equivalent) | **BLOCK** | `capabilityApprovals` fingerprint — see `capabilityExpansion.md` |
| Narrow scoped capability expansion | **REVIEW** | ACTIVE_TASK ack + before/after hash |
| CSP disabled / empty / dangerous-permissive / `dangerousDisableAssetCspModification` without justification | **BLOCK/REVIEW** | see `cspPolicy.md` |
| Command surface change without contract + boundary tests | **BLOCK** | see `ipcContract.md` |

## Fail

- Shipping presentation as authoritative business/security logic
- Broadening native scopes “temporarily” without fingerprint
- Claiming Guard/mechanical proof of Rust or WebView safety (GRD-101 honesty)
