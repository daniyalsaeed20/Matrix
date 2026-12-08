# macos-native — platform verify honesty (PKG-MAC / D-03)

On-demand pack reference. Not always-on.

## Rule

macOS signing, notarization, hardened-runtime, and TCC integration tests **must not** be marked passed on unsupported hosts.

On Windows / Linux (or any host without a macOS runner for the required check):

```json
"platformVerification": {
  "macos": { "status": "blocked", "reason": "no macOS runner" }
}
```

(or an equally honest reason string).

## Accept bar (locked D-03)

For T14 / later T18 macOS slices: **blocked evidence is OK** on Windows. Do **not**:

- Skip and claim green
- Invent fake signing/TCC results
- Treat instruction-only notes as platform pass

When a macOS runner is available, replace `blocked` with real pass/fail evidence for the checks you claim.

## Out of scope for T14

- Provisioning kit CI macOS runners
- Mechanical Guard `platform-verify` adapter shipped in T17
