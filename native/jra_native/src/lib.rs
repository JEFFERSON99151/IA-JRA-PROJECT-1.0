//! Native JRA ABI. Kept dependency-free so Android cross-compilation is reproducible.

/// Returns the native ABI version expected by the Dart FFI layer.
#[no_mangle]
pub extern "C" fn jra_native_abi_version() -> u32 {
    1
}

/// Small deterministic native operation used to verify the FFI boundary.
#[no_mangle]
pub extern "C" fn jra_native_add(left: i32, right: i32) -> i32 {
    left.saturating_add(right)
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn abi_version_is_supported() {
        assert_eq!(jra_native_abi_version(), 1);
    }

    #[test]
    fn addition_saturates_without_overflow() {
        assert_eq!(jra_native_add(20, 22), 42);
        assert_eq!(jra_native_add(i32::MAX, 1), i32::MAX);
    }
}
