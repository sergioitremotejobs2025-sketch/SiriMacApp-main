import XCTest
@testable import SiriMacApp

@MainActor
final class AnimationSystemCleanupTests: XCTestCase {
    @MainActor func testCleanupResetsStateAndIsIdempotent() async throws {
        let vo = VoiceOverManager(forTesting: true)
        let system = AnimationSystem(voiceOverManager: vo)

        await system.start()
        // Kick off a short animation
        let task = Task { await system.startMenuAppearanceAnimation() }
        _ = await task.result

        // Sanity: some state may have changed
        // Now cleanup
        await MainActor.run { }
        await system.cleanup()

        // Validate reset state
        XCTAssertFalse(system.isRunning)
        XCTAssertNil(system.currentAnimation)
        XCTAssertTrue(system.animationQueue.isEmpty)

        // Idempotent call should not crash or change invariants
        await system.cleanup()
        XCTAssertFalse(system.isRunning)
        XCTAssertNil(system.currentAnimation)
        XCTAssertTrue(system.animationQueue.isEmpty)
    }
}


