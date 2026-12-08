//! Fixture crate — proves Compose detects `tokio` crate dep (PKG-TK).

pub fn marker() -> &'static str {
    "rust-tokio-crate"
}
