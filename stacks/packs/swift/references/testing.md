# Swift — testing

On-demand pack reference (PKG-SW). Not always-on.

## Must

- Unit-test critical pure logic and fallible boundaries (happy / fail / edge) proportionate to risk
- Use **Swift Testing** (toolchain) **or** **XCTest** — pick one primary style per package; do not mix styles without reason
- `swift test` / Xcode test (or CI equivalent) must cover changed critical paths before done
- Prefer tests that fail on invalid external payloads / error paths, not only happy fixtures

## Edge

- Integration tests when package boundaries, actors, or async cancellation matter
- Platform-specific tests: mark `#if os` honestly; never mark unsupported-host tests as passed
- Permission deny-path / signing verify belongs to `macos-native` when that pack is enabled
