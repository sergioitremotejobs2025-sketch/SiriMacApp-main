import XCTest
@testable import SiriMacApp

@MainActor
final class AnimationSystemWeakReferenceTests: XCTestCase {
    func testAnimationTaskDoesNotCreateRetainCycle() async throws {
        weak var weakRef: AnimationSystem?
        do {
            let vo = VoiceOverManager(forTesting: true)
            var system: AnimationSystem? = AnimationSystem(voiceOverManager: vo)
            await system?.initialize()
            await system?.start()
            weakRef = system
            // Start a long animation to keep the task alive
            // Note: runAnimation(.stateTransition) doesn't exist - use startMenuAppearanceAnimation instead
            await system?.startMenuAppearanceAnimation()
            // Drop strong reference
            system = nil
        }
        // Allow runloop to drain
        try? await Task.sleep(nanoseconds: 50_000_000)
        let weakRefValue = weakRef // Capture value before assertion (autoclosure is nonisolated)
        XCTAssertNil(weakRefValue, "AnimationSystem should be deallocated (no retain cycle from task closure)")
    }
}


