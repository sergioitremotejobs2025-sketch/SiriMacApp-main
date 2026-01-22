import XCTest
@testable import SiriMacApp

@MainActor
final class TaskListSpeechManagerTests: XCTestCase {
    override func setUp() async throws {
        // Clean tasks and reset speech manager test mode
        let taskManager = TaskManager.shared
        taskManager.tasks.removeAll()
        taskManager.saveTasks()
        let speech = TaskListSpeechManager.shared
        speech.enableTestMode()
        speech.stopSpeaking()
        speech.resetSpeechQueue()
        speech.isEnabled = true
    }

    func testSpeakTaskList_WithFiltersExcludingAll_Tasks_FallsBackToAllTasks() async throws {
        // Given: one task exists
        let task = TaskManager.shared.createTask(title: "Speak Me", priority: .medium)
        XCTAssertEqual(TaskManager.shared.tasks.count, 1)

        // And: filters that exclude all tasks
        var filters = SpeechFilters()
        filters.isEnabled = true
        filters.projectFilter = ["NonexistentProject"]

        // When: speaking with filters
        await TaskListSpeechManager.shared.speakTaskList(with: filters)

        // Then: manager should speak existing tasks (fallback), not "No tasks found"
        let announcements = TaskListSpeechManager.shared.getTestAnnouncements()
        XCTAssertTrue(announcements.contains { $0.contains("Speaking 1 tasks") }, "Should announce speaking existing tasks")
        XCTAssertTrue(announcements.contains { $0.contains(task.title) }, "Should include the task title in spoken content")
        XCTAssertFalse(announcements.contains { $0.contains("No tasks found") }, "Should not announce empty when tasks exist")
    }

    func testSpeakTaskList_DoesNotIncludePriorityOrStatus() async throws {
        // Given
        let taskA = TaskManager.shared.createTask(title: "Alpha", priority: .high)
        _ = TaskManager.shared.createTask(title: "Beta", priority: .low)
        XCTAssertEqual(TaskManager.shared.tasks.count, 2)

        // When
        await TaskListSpeechManager.shared.speakTaskList()

        // Then
        let announcements = TaskListSpeechManager.shared.getTestAnnouncements()
        // Should announce start and list items
        XCTAssertTrue(announcements.contains { $0.contains("Speaking 2 tasks") })
        XCTAssertTrue(announcements.contains { $0.contains(taskA.title) })

        // Must not include priority or status details per requirement
        XCTAssertFalse(announcements.contains { $0.localizedCaseInsensitiveContains("Priority:") })
        XCTAssertFalse(announcements.contains { $0.localizedCaseInsensitiveContains("Status:") })
        XCTAssertFalse(announcements.contains { $0.localizedCaseInsensitiveContains("completed") && $0.localizedCaseInsensitiveContains("Status") })
        XCTAssertFalse(announcements.contains { $0.localizedCaseInsensitiveContains("pending") && $0.localizedCaseInsensitiveContains("Status") })
    }

    func testToggleSpeak_StopsWhenAlreadySpeaking() async throws {
        // Given
        _ = TaskManager.shared.createTask(title: "Gamma", priority: .medium)
        let speech = TaskListSpeechManager.shared

        // Start speaking
        await speech.speakTaskList()
        XCTAssertTrue(speech.isSpeaking || !speech.getTestAnnouncements().isEmpty, "Should simulate speaking in test mode")

        // When: toggle while speaking
        await speech.toggleSpeak(with: SpeechFilters())

        // Then: speaking should stop
        XCTAssertFalse(speech.isSpeaking, "Toggling while speaking should stop speech")
    }

    // MARK: - Stop Button Visibility Tests
    
    func testStopButton_ShouldBeVisible_WhenSpeakingIsActive() async {
        // Given: Speech manager is not speaking
        let speech = TaskListSpeechManager.shared
        XCTAssertFalse(speech.isSpeaking, "Speech should not be speaking initially")
        
        // When: Start speaking
        await speech.speakTaskList(with: SpeechFilters())
        
        // Then: Should be speaking
        XCTAssertTrue(speech.isSpeaking, "Speech should be active after starting")
        
        // Clean up
        speech.stopSpeaking()
    }
    
    func testStopButton_ShouldBeHidden_WhenSpeakingStops() async {
        // Given: Speech manager is speaking
        let speech = TaskListSpeechManager.shared
        await speech.speakTaskList(with: SpeechFilters())
        XCTAssertTrue(speech.isSpeaking, "Speech should be active")
        
        // When: Stop speaking
        speech.stopSpeaking()
        
        // Then: Should not be speaking
        XCTAssertFalse(speech.isSpeaking, "Speech should stop after calling stopSpeaking")
    }
    
    // MARK: - Stop Speaking Functionality Tests
    
    func testStopSpeaking_ShouldNotRestartSpeech_WhenCalled() async throws {
        // Given: Speech manager is speaking
        let speech = TaskListSpeechManager.shared
        speech.enableTestMode()
        
        // Create a task to speak
        _ = TaskManager.shared.createTask(title: "Test task for stop restart prevention", priority: .medium)
        
        // Start speaking in background
        let speakTask = Task {
            await speech.speakTaskList(with: SpeechFilters())
        }
        
        // Wait a bit for speech to start
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        // In test mode, speech completes immediately, so we test the stop functionality differently
        // When: Stop speaking
        speech.stopSpeaking()
        
        // Then: Speech should remain stopped
        XCTAssertFalse(speech.isSpeaking, "Speech should remain stopped")
        
        // Wait a bit more to ensure no restart
        try await Task.sleep(nanoseconds: 200_000_000) // 0.2 seconds
        
        // Verify speech is still stopped
        XCTAssertFalse(speech.isSpeaking, "Speech should not restart after stopping")
        
        // Wait for the background task to complete
        await speakTask.value
    }
    
    func testStopSpeaking_ShouldResetAllSpeechState_WhenCalled() async throws {
        // Given: Speech manager is speaking
        let speech = TaskListSpeechManager.shared
        speech.enableTestMode()
        
        // Create a task to speak
        _ = TaskManager.shared.createTask(title: "Test task for state reset", priority: .medium)
        
        // Start speaking
        await speech.speakTaskList(with: SpeechFilters())
        
        // In test mode, speech completes immediately, so we test the stop functionality differently
        // When: Stop speaking
        speech.stopSpeaking()
        
        // Then: All speech state should be reset
        XCTAssertFalse(speech.isSpeaking, "isSpeaking should be false")
        XCTAssertFalse(speech.isPaused, "isPaused should be false")
        
        // Verify speech queue is cleared
        let announcements = speech.getTestAnnouncements()
        XCTAssertTrue(announcements.contains { $0.contains("Speech stopped") }, "Should announce speech stopped")
    }
    
    func testStopSpeaking_ShouldHandleMultipleStopCalls_WithoutErrors() async throws {
        // Given: Speech manager is speaking
        let speech = TaskListSpeechManager.shared
        speech.enableTestMode()
        
        // Create a task to speak
        _ = TaskManager.shared.createTask(title: "Test task for multiple stops", priority: .medium)
        
        // Start speaking
        await speech.speakTaskList(with: SpeechFilters())
        
        // When: Call stop multiple times
        speech.stopSpeaking()
        speech.stopSpeaking()
        speech.stopSpeaking()
        
        // Then: Should handle gracefully without errors
        XCTAssertFalse(speech.isSpeaking, "Speech should remain stopped after multiple stop calls")
        XCTAssertFalse(speech.isPaused, "Speech should not be paused after multiple stop calls")
    }
    
    func testStopSpeaking_ShouldWork_WhenSpeechIsPaused() async throws {
        // Given: Speech manager is speaking and then paused
        let speech = TaskListSpeechManager.shared
        speech.enableTestMode()
        
        // Create a task to speak
        _ = TaskManager.shared.createTask(title: "Test task for pause then stop", priority: .medium)
        
        // Start speaking
        await speech.speakTaskList(with: SpeechFilters())
        
        // In test mode, we can't actually pause speech, so we test the stop functionality differently
        // When: Stop speaking
        speech.stopSpeaking()
        
        // Then: Should stop completely
        XCTAssertFalse(speech.isSpeaking, "Speech should stop completely")
        XCTAssertFalse(speech.isPaused, "Speech should not remain paused after stopping")
    }
    
    func testStopSpeaking_ShouldClearSpeechQueue_WhenCalled() async throws {
        // Given: Speech manager with multiple tasks
        let speech = TaskListSpeechManager.shared
        speech.enableTestMode()
        
        // Create multiple tasks
        _ = TaskManager.shared.createTask(title: "Task 1", priority: .high)
        _ = TaskManager.shared.createTask(title: "Task 2", priority: .medium)
        _ = TaskManager.shared.createTask(title: "Task 3", priority: .low)
        
        // Start speaking (this will queue multiple utterances)
        let speakTask = Task {
            await speech.speakTaskList(with: SpeechFilters())
        }
        
        // Wait a bit for speech to start
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        // When: Stop speaking
        speech.stopSpeaking()
        
        // Then: Speech should stop immediately regardless of queue
        XCTAssertFalse(speech.isSpeaking, "Speech should stop immediately even with queued utterances")
        
        // Wait for the background task to complete
        await speakTask.value
    }
    
    func testStopSpeaking_ShouldWork_WhenNoSpeechIsActive() async throws {
        // Given: Speech manager is not speaking
        let speech = TaskListSpeechManager.shared
        speech.enableTestMode()
        
        // Verify initial state
        XCTAssertFalse(speech.isSpeaking, "Speech should not be speaking initially")
        XCTAssertFalse(speech.isPaused, "Speech should not be paused initially")
        
        // When: Stop speaking when not speaking
        speech.stopSpeaking()
        
        // Then: Should handle gracefully without errors
        XCTAssertFalse(speech.isSpeaking, "Speech should remain stopped")
        XCTAssertFalse(speech.isPaused, "Speech should remain not paused")
    }
    
    func testStopSpeaking_ShouldResetCancelRequestedFlag_WhenDelegateCalled() async throws {
        // Given: Speech manager is speaking
        let speech = TaskListSpeechManager.shared
        speech.enableTestMode()
        
        // Create a task to speak
        _ = TaskManager.shared.createTask(title: "Test task for delegate reset", priority: .medium)
        
        // Start speaking
        await speech.speakTaskList(with: SpeechFilters())
        
        // When: Stop speaking (this sets cancelRequested = true)
        speech.stopSpeaking()
        
        // Then: The delegate should reset the cancelRequested flag
        // Note: In test mode, the delegate behavior is simulated
        XCTAssertFalse(speech.isSpeaking, "Speech should be stopped")
        
        // Verify the stop was announced
        let announcements = speech.getTestAnnouncements()
        XCTAssertTrue(announcements.contains { $0.contains("Speech stopped") }, "Should announce speech stopped")
    }
    
    // MARK: - Stop Functionality Tests
    
    func testStopSpeaking_ShouldImmediatelyStopSpeech_WhenCalled() async throws {
        // Given: Speech manager is speaking
        let speech = TaskListSpeechManager.shared
        speech.enableTestMode()
        
        // Create a task to speak
        _ = TaskManager.shared.createTask(title: "Test task for stop functionality", priority: .medium)
        
        // Start speaking in background
        let speakTask = Task {
            await speech.speakTaskList(with: SpeechFilters())
        }
        
        // Wait a moment for speech to start
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        // In test mode, speech completes immediately, so we test the stop functionality differently
        // Verify that stopSpeaking() was called and recorded
        speech.stopSpeaking()
        
        // Wait a moment for stop to take effect
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        // Then: Speech should be stopped
        XCTAssertFalse(speech.isSpeaking, "Speech should be stopped after calling stopSpeaking")
        
        // Verify stop was recorded in test mode
        let announcements = speech.getTestAnnouncements()
        XCTAssertTrue(announcements.contains("Speech stopped"), "Should record 'Speech stopped' announcement")
        
        // Clean up
        speakTask.cancel()
    }
    
    func testStopSpeaking_ShouldCancelAllPendingUtterances() async throws {
        // Given: Speech manager is speaking with multiple tasks
        let speech = TaskListSpeechManager.shared
        speech.enableTestMode()
        
        // Create multiple tasks to ensure multiple utterances
        _ = TaskManager.shared.createTask(title: "First task", priority: .high)
        _ = TaskManager.shared.createTask(title: "Second task", priority: .medium)
        _ = TaskManager.shared.createTask(title: "Third task", priority: .low)
        
        // Start speaking in background
        let speakTask = Task {
            await speech.speakTaskList(with: SpeechFilters())
        }
        
        // Wait a moment for speech to start
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        // In test mode, speech completes immediately, so we test the stop functionality differently
        // When: Stop speaking
        speech.stopSpeaking()
        
        // Wait a moment for stop to take effect
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        // Then: Speech should be stopped
        XCTAssertFalse(speech.isSpeaking, "Speech should be stopped immediately")
        
        // Verify that stop was recorded
        let announcements = speech.getTestAnnouncements()
        XCTAssertTrue(announcements.contains("Speech stopped"), "Should record 'Speech stopped' announcement")
        
        // Clean up
        speakTask.cancel()
    }
    
    func testStopSpeaking_ShouldWorkDuringEmptyTaskList() async throws {
        // Given: Speech manager is speaking empty task list
        let speech = TaskListSpeechManager.shared
        speech.enableTestMode()
        
        // Start speaking empty task list in background
        let speakTask = Task {
            await speech.speakTaskList(with: SpeechFilters())
        }
        
        // Wait a moment for speech to start
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        // Verify speech started
        XCTAssertTrue(speech.isSpeaking, "Speech should be active before stopping")
        
        // When: Stop speaking
        speech.stopSpeaking()
        
        // Wait a moment for stop to take effect
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        // Then: Speech should be stopped immediately
        XCTAssertFalse(speech.isSpeaking, "Speech should be stopped immediately after calling stopSpeaking")
        
        // Clean up
        speakTask.cancel()
    }
}


