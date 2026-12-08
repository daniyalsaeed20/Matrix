# macos-native — anti-patterns

On-demand pack reference (PKG-MAC + UNI-002). Not always-on.

## Hard stops (unless captain written exception)

1. **Bypass OS protections** — spoofing TCC, disabling SIP/Gatekeeper guidance, or shipping “just grant Full Disk Access” as the only path
2. **False-pass platform verify** — claiming signing/TCC/notarization pass on Windows/Linux or without evidence
3. **Sensitive API without fingerprint** — Accessibility, ScreenCapture, elevated Keychain, privileged XPC, broad Apple Events without `nativeApiApprovals` + permission + denied evidence
4. **Happy-path-only permissions** — no denied / restricted UX or test evidence
5. **Silent heavy enable** — treating entitlements/plist noise (including Flutter `macos/`) as authorisation without captain approval (CMP-002)
6. **Force Tauri** — requiring a webview shell for a pure native macOS + Swift surface

Also honour universal anti-patterns in `docs/sdlc/ecc-reference/universal-engineering.md`.
