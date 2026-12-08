//! Swift+Rust without FFI headers — must NOT detect swift-rust-interop.
pub fn ping() -> &'static str {
    "ok"
}
