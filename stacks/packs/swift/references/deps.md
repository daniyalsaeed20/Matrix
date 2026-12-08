# Swift — dependency policy

On-demand pack reference (PKG-SW / `dependencyPolicy`). Not always-on.

## Policy

- Add packages only with a justified need; prefer stdlib / already-approved deps
- Prefer SPM (`Package.swift`) over ad-hoc binary drops
- Review transitive packages for licence and maintenance risk before adopting
- Official language/toolchain: **Apache-2.0 with Runtime Library Exception** — see `docs/sdlc/RESEARCH_V3.md`
- Record SPDX/licence notes when introducing new pack-recommended tools (kit does not vendor Swift)

## Non-goals

- This pack does not pin ecosystem minors in always-on rules
- macOS-native frameworks and FFI bindings are owned by `macos-native` / `swift-rust-interop` when those packs are enabled
