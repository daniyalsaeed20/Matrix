# Swift — security

On-demand pack reference (PKG-SW). Not always-on. Escalate auth/PII/payments/native privilege to **m4trix-security**.

## Trust boundaries

- Memory management (ARC) ≠ application security: still validate untrusted input (IPC, network, file, env, deep links)
- Never embed secrets in source; use Keychain / env / OS secret stores as appropriate
- Log privacy: redact tokens, credentials, and sensitive PII
- Prefer safe APIs over unchecked pointer / C-interop paths; FFI ownership belongs to `swift-rust-interop` when that pack is enabled

## Composition reminder

Sensitive macOS APIs (Accessibility, ScreenCapture, privileged helpers, etc.) are **macos-native** pack concerns (T14). Do not claim permission/deny-path done from this language pack alone.
