import XCTest
@testable import SiriMacApp

@MainActor
final class AnimationSystemDisposalTests: XCTestCase {
    @MainActor func testDisposeReleasesResourcesAndIsIdempotent() async throws {
        let vo = VoiceOverManager(forTesting: true)
        let system = AnimationSystem(voiceOverManager: vo)

        await system.initialize()
        await system.start()
        try? await system.runAnimation(.fade)

        // Dispose should cancel tasks, stop monitoring, and clear refs
        await system.dispose()

        // Validate post-disposal invariants
        XCTAssertFalse(system.isRunning)
        XCTAssertNil(system.currentAnimation)
        XCTAssertTrue(system.animationQueue.isEmpty)

        // Idempotency
        await system.dispose()
        XCTAssertFalse(system.isRunning)
        XCTAssertNil(system.currentAnimation)
        XCTAssertTrue(system.animationQueue.isEmpty)
    }
}


