# Swift — coding

On-demand pack reference (PKG-SW). Not always-on.

## Everyday

- Prefer clear module boundaries over premature protocol hierarchies
- Use `Optional` and `throws`; map errors at boundaries with enough context for operators
- Avoid force-unwrap (`!`) and `try!` on paths that can fail in production; reserve for proven invariants with a short comment
- Prefer structured concurrency (`async`/`await`, task groups) over detached unstructured tasks without ownership
- Isolate shared mutable state with actors; avoid ad-hoc locks unless measured need
- Keep public surfaces small; hide internals behind modules / access control

## Toolchain (must for touched scope)

- Build via SPM (`swift build`) or Xcode for the active scheme
- Format/lint with project-adopted tools when present (e.g. SwiftFormat / SwiftLint) — do not invent a kit-wide formatter mandate beyond what the repo already uses
- Tests: Swift Testing or XCTest for critical units/boundaries you touch

## Existing codebases

Improve concurrency and error handling in files you touch. Broad rewrites stay backlog unless the captain expands scope.

## Linux subset

When targeting Linux Swift, avoid Apple-only imports; gate with `#if canImport` / `#if os(...)` and document gaps in ACCEPTANCE / ACTIVE_TASK notes.
