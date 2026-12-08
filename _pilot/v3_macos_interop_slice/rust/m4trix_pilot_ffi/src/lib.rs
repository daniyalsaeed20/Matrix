use std::ffi::CStr;
use std::os::raw::{c_char, c_int};

static VERSION_BYTES: &[u8] = b"0.1.0-pilot\0";

/// ABI: returns x + 1.
#[no_mangle]
pub extern "C" fn m4trix_pilot_ping(x: c_int) -> c_int {
    x.saturating_add(1)
}

/// ABI: static NUL-terminated version; do not free.
#[no_mangle]
pub extern "C" fn m4trix_pilot_version() -> *const c_char {
    VERSION_BYTES.as_ptr() as *const c_char
}

#[cfg(test)]
mod tests {
    use super::*;
    use std::ffi::CStr;

    #[test]
    fn ping_increments() {
        assert_eq!(m4trix_pilot_ping(41), 42);
    }

    #[test]
    fn version_is_static_c_str() {
        let ptr = m4trix_pilot_version();
        let s = unsafe { CStr::from_ptr(ptr) };
        assert_eq!(s.to_str().unwrap(), "0.1.0-pilot");
    }
}
