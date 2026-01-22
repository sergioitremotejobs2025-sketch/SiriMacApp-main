import XCTest
@testable import SiriMacApp

@MainActor
final class AnimationSystemStateCleanupTests: XCTestCase {
    func testCleanupResetsMenuStateAndFlags() async throws {
        let vo = VoiceOverManager(forTesting: true)
        let system = AnimationSystem(voiceOverManager: vo)

        await system.initialize()
        await system.start()
        await system.transitionToState(.visible)

        // Precondition sanity - capture values before assertion (autoclosures are nonisolated)
        let preInitInitialized = system.isInitialized
        let preInitRunning = system.isRunning
        let preInitMenuState = system.currentMenuState
        XCTAssertTrue(preInitInitialized)
        XCTAssertTrue(preInitRunning)
        XCTAssertEqual(preInitMenuState, .visible)

        // Perform cleanup
        await system.cleanup()

        // Validate cleanup results - capture values before assertion
        let afterCleanupRunning = system.isRunning
        let afterCleanupPaused = system.isPaused
        let afterCleanupAnimation = system.currentAnimation
        let afterCleanupQueue = system.animationQueue
        let afterCleanupMenuState = system.currentMenuState
        XCTAssertFalse(afterCleanupRunning)
        XCTAssertFalse(afterCleanupPaused)
        XCTAssertNil(afterCleanupAnimation)
        XCTAssertTrue(afterCleanupQueue.isEmpty)
        XCTAssertEqual(afterCleanupMenuState, .hidden)

        // Idempotent
        await system.cleanup()
        let afterSecondCleanupMenuState = system.currentMenuState
        XCTAssertEqual(afterSecondCleanupMenuState, .hidden)
    }
}


