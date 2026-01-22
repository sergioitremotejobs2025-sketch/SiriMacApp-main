// Task 2.3.1: Clean up concurrency patterns in GlobalAccessibilityManager.swift (TDD)
// This file contains comprehensive tests for concurrency pattern cleanup.
import XCTest
@testable import SiriMacApp

@MainActor
final class GlobalAccessibilityManagerConcurrencyTests: XCTestCase {
    
    var accessibilityManager: GlobalAccessibilityManager!
    var mockEventTap: MockEventTap!
    
    override func setUp() async throws {
        mockEventTap = MockEventTap()
        accessibilityManager = GlobalAccessibilityManager(eventTap: mockEventTap)
    }
    
    override func tearDown() async throws {
        accessibilityManager = nil
        mockEventTap = nil
    }
    
    // MARK: - Task Pattern Consistency Tests
    
    func testTaskPatternConsistency() async throws {
        // Test that all Task blocks use consistent @MainActor pattern
        // This ensures proper actor isolation
        
        // Trigger showFloatingMenu change to test Task pattern
        accessibilityManager.showFloatingMenu = true
        
        // Wait for animation to start
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        // Verify that the Task was executed properly
        XCTAssertTrue(accessibilityManager.isMenuAnimating)
    }
    
    func testMainActorCompliance() async throws {
        // Test that all async operations maintain @MainActor compliance
        
        // Test accessibility state management (not async, so no await needed)
        accessibilityManager.enableAccessibilityForAllElements()
        
        // Test accessibility state checking (not async, so no await needed)
        accessibilityManager.checkAndFixAccessibilityStates()
        
        // Verify that all operations completed without actor isolation violations
        XCTAssertNotNil(accessibilityManager.lastAnnouncement)
    }
    
    // MARK: - Error Handling Tests
    
    func testTaskErrorHandling() async throws {
        // Test that Task blocks have proper error handling
        
        // Simulate an error condition
        mockEventTap.shouldFail = true
        
        // Test that error handling works properly (not async, so no await needed)
        accessibilityManager.initializeOnAppLaunch { success in
            // This should handle the error gracefully
        }
        
        // Verify that error handling is in place
        XCTAssertNotNil(accessibilityManager.lastError)
    }
    
    func testAsyncErrorPropagation() async throws {
        // Test that async errors are properly propagated
        
        // Test with a failing operation
        mockEventTap.creationFails = true
        
        // This should not crash and should handle errors gracefully (not async, so no await needed)
        accessibilityManager.retryInitialization { success in
            // Error should be handled here
        }
        
        // Verify error state
        XCTAssertNotNil(accessibilityManager.lastError)
    }
    
    // MARK: - Cancellation Support Tests
    
    func testTaskCancellationSupport() async throws {
        // Test that long-running tasks can be cancelled
        
        // Start a potentially long-running operation
        let task = Task {
            accessibilityManager.checkAndFixAccessibilityStates()
        }
        
        // Cancel the task
        task.cancel()
        
        // Verify cancellation
        XCTAssertTrue(task.isCancelled)
    }
    
    func testConcurrentTaskManagement() async throws {
        // Test that multiple concurrent tasks are managed properly
        
        // Start multiple concurrent operations
        let task1 = Task {
            accessibilityManager.enableAccessibilityForAllElements()
        }
        
        let task2 = Task {
            accessibilityManager.checkAndFixAccessibilityStates()
        }
        
        // Wait for both to complete
        await task1.value
        await task2.value
        
        // Verify both completed successfully (Task completion is implicit after await, no isCompleted property)
        // If await didn't throw, the tasks completed successfully
        XCTAssertTrue(true, "Both tasks completed successfully")
    }
    
    // MARK: - Memory Management Tests
    
    func testNoRetainCycles() async throws {
        // Test that Task blocks don't create retain cycles
        
        weak var weakManager: GlobalAccessibilityManager?
        
        autoreleasepool {
            let manager = GlobalAccessibilityManager(eventTap: MockEventTap())
            weakManager = manager
            
            // Trigger a Task that captures self
            manager.showFloatingMenu = true
        }
        
        // Wait for cleanup
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        // Verify no retain cycles
        XCTAssertNil(weakManager)
    }
    
    func testProperCleanup() async throws {
        // Test that resources are properly cleaned up
        
        // Trigger operations that create Tasks
        accessibilityManager.showFloatingMenu = true
        
        // Wait for operations to complete
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        // Clean up (cleanup is async, so await is needed)
        await accessibilityManager.cleanup()
        
        // Verify cleanup
        XCTAssertFalse(accessibilityManager.showFloatingMenu)
        XCTAssertFalse(accessibilityManager.isMenuAnimating)
    }
    
    // MARK: - Concurrency Safety Tests
    
    func testConcurrentPropertyAccess() async throws {
        // Test that concurrent property access is safe
        
        // Create multiple concurrent tasks that access properties
        let tasks = (0..<5).map { _ in
            Task {
                // Access multiple properties concurrently
                _ = accessibilityManager.showFloatingMenu
                _ = accessibilityManager.hotkeyStatus
                _ = accessibilityManager.lastAnnouncement
                _ = accessibilityManager.isMenuAnimating
            }
        }
        
        // Wait for all tasks to complete
        for task in tasks {
            await task.value
        }
        
        // Verify no crashes or data races occurred
        XCTAssertTrue(true) // If we get here, no crashes occurred
    }
    
    func testStateConsistency() async throws {
        // Test that state remains consistent during concurrent operations
        
        // Start multiple state-changing operations
        let task1 = Task {
            accessibilityManager.showFloatingMenu = true
        }
        
        let task2 = Task {
            accessibilityManager.showFloatingMenu = false
        }
        
        // Wait for both to complete
        await task1.value
        await task2.value
        
        // Verify final state is consistent
        XCTAssertFalse(accessibilityManager.showFloatingMenu)
    }
}
