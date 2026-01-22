import XCTest
@testable import SiriMacApp

@MainActor
final class AnimationSystemMemoryLeakTests: XCTestCase {
    @MainActor func testAnimationSystemDeallocatesAfterShutdownAndCleanup() async throws {
        weak var weakRef: AnimationSystem?
        do {
            let vo = VoiceOverManager(forTesting: true)
            var system: AnimationSystem? = AnimationSystem(voiceOverManager: vo)
            weakRef = system

            await system?.initialize()
            await system?.start()
            try? await system?.runAnimation(.fade)
            await system?.shutdown()
            await system?.cleanup()

            // Drop strong reference
            system = nil
        }

        // Allow runloop to settle and async tasks to complete
        for _ in 0..<20 {
            if weakRef == nil { break }
            try? await Task.sleep(nanoseconds: 50_000_000) // 50ms
        }

        XCTAssertNil(weakRef, "AnimationSystem should deallocate after shutdown and cleanup")
    }
}


