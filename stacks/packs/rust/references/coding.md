# Rust — coding

On-demand pack reference (PKG-RS). Not always-on.

## Everyday

- Prefer clear module boundaries over premature traits/generics
- Use `Result`/`Option`; map errors at boundaries with enough context for operators
- Avoid `unwrap`/`expect` on paths that can fail in production; reserve for proven invariants with a short comment
- Prefer standard library and existing crate APIs before inventing wrappers
- Keep public surfaces small; hide internals behind modules

## Toolchain (must for touched scope)

- `cargo fmt`
- `cargo clippy` (deny new warnings in changed code)
- `cargo test` for critical units/boundaries you touch

## Existing codebases

Improve ownership and error handling in files you touch. Broad rewrites stay backlog unless the captain expands scope.
