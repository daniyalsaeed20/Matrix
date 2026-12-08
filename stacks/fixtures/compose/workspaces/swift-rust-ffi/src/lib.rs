//! Minimal fixture crate for PKG-FFI compose detect/approval tests.
#[no_mangle]
pub extern "C" fn m4trix_ffi_ping() -> i32 {
    1
}
