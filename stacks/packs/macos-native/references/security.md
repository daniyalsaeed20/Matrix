# macos-native — security

On-demand pack reference (PKG-MAC). Not always-on. Escalate auth/PII/payments/broad privilege to **m4trix-security**.

## Trust boundaries

- TCC / privacy permissions are OS-enforced — never bypass or spoof grant state
- Keychain: use the least scope; elevated Keychain access is a **sensitive** class (see `nativeApiApprovals.md`)
- Hardened runtime + notarization expectations for distributed Mac apps — document gaps; do not claim pass without evidence
- XPC / Apple Events / Accessibility / ScreenCapture: treat as high privilege; require fingerprints + deny-path proof
- Log privacy: redact tokens, credentials, screen content, and sensitive PII

## Composition reminder

Language-level Swift safety (ARC, optionals) ≠ permission evidence. Claiming macOS permission done requires this pack enabled and PKG-MAC AC met.
