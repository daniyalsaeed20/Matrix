# macos-native — testing

On-demand pack reference (PKG-MAC). Not always-on.

## Must

- Cover permission **granted** and **denied** paths for capabilities you ship (happy / fail / edge)
- Unit-test pure logic and IPC validation with Swift Testing or XCTest (via swift pack)
- Signing / notarization / TCC integration: run on macOS when claiming pass; otherwise record `platformVerification.macos.status=blocked`
- Sensitive API classes: attach permission-check evidence + denied-path evidence + `nativeApiApprovals` before done

## Edge

- Simulator vs device / host differences: document honestly
- Flutter-hosted `macos/` Runner fixtures must not be treated as macos-native pack enable proof
- Never mark unsupported-host platform tests as passed (D-03 / PKG-MAC)
