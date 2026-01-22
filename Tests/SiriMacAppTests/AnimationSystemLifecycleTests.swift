import XCTest
@testable import SiriMacApp

@MainActor
final class AnimationSystemLifecycleTests: XCTestCase {
    func testLifecycleInitializeStartPauseResumeStopShutdown() async throws {
        let vo = VoiceOverManager(forTesting: true)
        let system = AnimationSystem(voiceOverManager: vo)

        // Initial state - capture values before assertion (autoclosures are nonisolated)
        let initialInitialized = system.isInitialized
        let initialRunning = system.isRunning
        XCTAssertFalse(initialInitialized)
        XCTAssertFalse(initialRunning)

        // Initialize (should not start running)
        await system.initialize()
        let afterInitInitialized = system.isInitialized
        let afterInitRunning = system.isRunning
        XCTAssertTrue(afterInitInitialized)
        XCTAssertFalse(afterInitRunning)

        // Start (idempotent)
        await system.start()
        let afterStart1Running = system.isRunning
        XCTAssertTrue(afterStart1Running)
        await system.start()
        let afterStart2Running = system.isRunning
        XCTAssertTrue(afterStart2Running)

        // Pause (idempotent)
        await system.pause()
        let afterPause1 = system.isPaused
        XCTAssertTrue(afterPause1)
        await system.pause()
        let afterPause2 = system.isPaused
        XCTAssertTrue(afterPause2)

        // Resume (idempotent)
        await system.resume()
        let afterResume1 = system.isPaused
        XCTAssertFalse(afterResume1)
        await system.resume()
        let afterResume2 = system.isPaused
        XCTAssertFalse(afterResume2)

        // Stop (idempotent)
        await system.stop()
        let afterStop1Running = system.isRunning
        XCTAssertFalse(afterStop1Running)
        await system.stop()
        let afterStop2Running = system.isRunning
        XCTAssertFalse(afterStop2Running)

        // Shutdown (idempotent, clears initialized flag)
        await system.shutdown()
        let afterShutdown1Initialized = system.isInitialized
        XCTAssertFalse(afterShutdown1Initialized)
        await system.shutdown()
        let afterShutdown2Initialized = system.isInitialized
        XCTAssertFalse(afterShutdown2Initialized)
    }
}


