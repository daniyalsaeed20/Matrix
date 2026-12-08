import XCTest
@testable import InteropKit

final class BoundaryTests: XCTestCase {
    func testPingReferenceMatchesContract() {
        XCTAssertEqual(InteropKit.pingReference(41), 42)
    }

    func testContractIdStable() {
        XCTAssertEqual(InteropKit.contractId, "swift-rust-abi-v1-pilot")
    }
}
