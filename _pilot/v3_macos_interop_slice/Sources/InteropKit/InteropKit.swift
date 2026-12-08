import Foundation

/// Thin Swift façade over the C ABI declared in `include/m4trix_pilot_ffi.h`.
/// On macOS, link `m4trix_pilot_ffi` and call through a bridging header / module map.
public enum InteropKit {
    public static let contractId = "swift-rust-abi-v1-pilot"

    /// Documented ping semantics without requiring the dylib at compile time on Windows.
    public static func pingReference(_ x: Int32) -> Int32 {
        x &+ 1
    }
}
