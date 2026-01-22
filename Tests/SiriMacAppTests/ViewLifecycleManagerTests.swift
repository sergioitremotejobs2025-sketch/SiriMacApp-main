import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class ViewLifecycleManagerTests: XCTestCase {
    func testViewLifecycleInitializeAppearDisappearDispose() async throws {
        let manager = ViewLifecycleManager()

        XCTAssertFalse(manager.isInitialized)
        XCTAssertFalse(manager.isVisible)

        await manager.initialize()
        XCTAssertTrue(manager.isInitialized)
        XCTAssertFalse(manager.isVisible)

        await manager.onAppear()
        XCTAssertTrue(manager.isVisible)

        await manager.onDisappear()
        XCTAssertFalse(manager.isVisible)

        await manager.dispose()
        XCTAssertFalse(manager.isInitialized)
        XCTAssertFalse(manager.isVisible)
    }
}


