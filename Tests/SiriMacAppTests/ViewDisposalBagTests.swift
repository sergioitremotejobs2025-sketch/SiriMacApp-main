import XCTest
@testable import SiriMacApp

@MainActor
final class ViewDisposalBagTests: XCTestCase {
    func testDisposeAllRunsAllClosuresOnce() async throws {
        let bag = ViewDisposalBag()
        var a = 0, b = 0, c = 0

        bag.add { a += 1 }
        bag.add { b += 1 }
        bag.add { c += 1 }

        await bag.disposeAll()
        XCTAssertEqual(a, 1)
        XCTAssertEqual(b, 1)
        XCTAssertEqual(c, 1)

        // Idempotent
        await bag.disposeAll()
        XCTAssertEqual(a, 1)
        XCTAssertEqual(b, 1)
        XCTAssertEqual(c, 1)
    }
}


