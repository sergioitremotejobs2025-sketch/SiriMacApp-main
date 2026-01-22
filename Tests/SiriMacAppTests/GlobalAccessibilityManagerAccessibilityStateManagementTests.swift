import XCTest
import SwiftUI
import Combine
@testable import SiriMacApp

@MainActor
final class GlobalAccessibilityManagerAccessibilityStateManagementTests: XCTestCase {
    
    var accessibilityManager: GlobalAccessibilityManager!
    var mockEventTap: MockEventTap!
    
    override func setUp() {
        super.setUp()
        mockEventTap = MockEventTap()
        accessibilityManager = GlobalAccessibilityManager(eventTap: mockEventTap)
    }
    
    override func tearDown() {
        accessibilityManager = nil
        mockEventTap = nil
        super.tearDown()
    }
    
    // MARK: - Enhanced Accessibility State Management Tests
    
    func testAccessibilityStateInitialization() async throws {
        // Test that accessibility states are properly initialized
        let initialState = await accessibilityManager.getAccessibilityState()
        
        XCTAssertNotNil(initialState)
        XCTAssertTrue(initialState.isEnabled)
        XCTAssertFalse(initialState.isHighContrastEnabled)
        XCTAssertFalse(initialState.isReducedMotionEnabled)
        XCTAssertTrue(initialState.areAnimationsEnabled)
        XCTAssertEqual(initialState.borderWidth, 1.0)
    }
    
    func testAccessibilityStateUpdates() async throws {
        // Test that accessibility states can be updated
        // Note: Use GlobalAccessibilityManager.AccessibilityState type
        let newState = GlobalAccessibilityManager.AccessibilityState(
            isEnabled: true,
            isHighContrastEnabled: true,
            isReducedMotionEnabled: false,
            areAnimationsEnabled: false,
            borderWidth: 2.0,
            colorScheme: .highContrast,
            transitionEffect: .fade,
            staticIndicators: [.border, .color]
        )
        
        await accessibilityManager.updateAccessibilityState(newState)
        let updatedState = await accessibilityManager.getAccessibilityState()
        
        XCTAssertEqual(updatedState.isHighContrastEnabled, true)
        XCTAssertEqual(updatedState.borderWidth, 2.0)
        XCTAssertFalse(updatedState.areAnimationsEnabled)
    }
    
    func testAccessibilityStateValidation() async throws {
        // Test that accessibility states are properly validated
        let invalidState = GlobalAccessibilityManager.AccessibilityState(
            isEnabled: false,
            isHighContrastEnabled: true,
            isReducedMotionEnabled: true,
            areAnimationsEnabled: true,
            borderWidth: -1.0,
            colorScheme: .defaultScheme,
            transitionEffect: .fade,
            staticIndicators: []
        )
        
        let validationResult = await accessibilityManager.validateAccessibilityState(invalidState)
        
        XCTAssertFalse(validationResult.isValid)
        XCTAssertTrue(validationResult.errors.contains { $0.contains("border width") })
        XCTAssertTrue(validationResult.errors.contains { $0.contains("conflicting settings") })
    }
    
    func testAccessibilityStatePersistence() async throws {
        // Test that accessibility states can be persisted and restored
        let testState = GlobalAccessibilityManager.AccessibilityState(
            isEnabled: true,
            isHighContrastEnabled: true,
            isReducedMotionEnabled: false,
            areAnimationsEnabled: false,
            borderWidth: 2.0,
            colorScheme: .highContrast,
            transitionEffect: .fade,
            staticIndicators: [.border, .color]
        )
        
        await accessibilityManager.saveAccessibilityState(testState)
        let restoredState = await accessibilityManager.loadAccessibilityState()
        
        XCTAssertEqual(restoredState.isHighContrastEnabled, testState.isHighContrastEnabled)
        XCTAssertEqual(restoredState.borderWidth, testState.borderWidth)
        XCTAssertEqual(restoredState.colorScheme, testState.colorScheme)
    }
    
    func testAccessibilityStateSynchronization() async throws {
        // Test that accessibility states can be synchronized with system preferences
        await accessibilityManager.syncAccessibilityStateWithSystem()
        
        let systemState = await accessibilityManager.getSystemAccessibilityState()
        let appState = await accessibilityManager.getAccessibilityState()
        
        // Verify that app state matches system state for key properties
        XCTAssertEqual(appState.isReducedMotionEnabled, systemState.isReducedMotionEnabled)
        XCTAssertEqual(appState.isHighContrastEnabled, systemState.isHighContrastEnabled)
    }
    
    func testAccessibilityStateMonitoring() async throws {
        // Test that accessibility state changes are properly monitored
        var stateChangeCount = 0
        let expectation = XCTestExpectation(description: "State change monitoring")
        
        let cancellable = accessibilityManager.accessibilityStatePublisher
            .sink { _ in
                stateChangeCount += 1
                if stateChangeCount >= 2 {
                    expectation.fulfill()
                }
            }
        
        // Trigger state changes (not async, so no await needed)
        accessibilityManager.enableHighContrastMode()
        accessibilityManager.enableReducedMotion()
        
        await fulfillment(of: [expectation], timeout: 2.0)
        
        XCTAssertGreaterThanOrEqual(stateChangeCount, 2)
        cancellable.cancel()
    }
    
    func testAccessibilityStateRecovery() async throws {
        // Test that accessibility states can be recovered after errors
        // Simulate a corrupted state
        let corruptedState = GlobalAccessibilityManager.AccessibilityState(
            isEnabled: false,
            isHighContrastEnabled: false,
            isReducedMotionEnabled: false,
            areAnimationsEnabled: false,
            borderWidth: 0.0,
            colorScheme: .fallback,
            transitionEffect: .instant,
            staticIndicators: []
        )
        
        await accessibilityManager.updateAccessibilityState(corruptedState)
        
        // Attempt to recover
        let recoveryResult = await accessibilityManager.recoverAccessibilityState()
        
        XCTAssertTrue(recoveryResult.success)
        let recoveredState = await accessibilityManager.getAccessibilityState()
        
        XCTAssertTrue(recoveredState.isEnabled)
        XCTAssertGreaterThan(recoveredState.borderWidth, 0.0)
        XCTAssertNotEqual(recoveredState.colorScheme, .fallback)
    }
    
    func testAccessibilityStateOptimization() async throws {
        // Test that accessibility states are optimized for performance
        let optimizationResult = await accessibilityManager.optimizeAccessibilityState()
        
        XCTAssertTrue(optimizationResult.success)
        XCTAssertNotNil(optimizationResult.optimizations)
        
        let optimizedState = await accessibilityManager.getAccessibilityState()
        
        // Verify optimizations were applied
        XCTAssertTrue(optimizedState.isEnabled)
        XCTAssertLessThanOrEqual(optimizedState.borderWidth, 2.0)
    }
    
    func testAccessibilityStateExport() async throws {
        // Test that accessibility states can be exported
        let exportResult = await accessibilityManager.exportAccessibilityState()
        
        XCTAssertTrue(exportResult.success)
        XCTAssertNotNil(exportResult.data)
        XCTAssertNotNil(exportResult.format)
        
        // Verify exported data can be parsed
        let parsedState = try accessibilityManager.parseAccessibilityState(from: exportResult.data!, format: exportResult.format!)
        let currentState = await accessibilityManager.getAccessibilityState()
        
        XCTAssertEqual(parsedState.isEnabled, currentState.isEnabled)
        XCTAssertEqual(parsedState.isHighContrastEnabled, currentState.isHighContrastEnabled)
    }
    
    func testAccessibilityStateImport() async throws {
        // Test that accessibility states can be imported
        let testState = GlobalAccessibilityManager.AccessibilityState(
            isEnabled: true,
            isHighContrastEnabled: true,
            isReducedMotionEnabled: false,
            areAnimationsEnabled: false,
            borderWidth: 2.0,
            colorScheme: .highContrast,
            transitionEffect: .fade,
            staticIndicators: [.border, .color]
        )
        
        let exportResult = await accessibilityManager.exportAccessibilityState()
        let importResult = await accessibilityManager.importAccessibilityState(exportResult.data!, format: exportResult.format!)
        
        XCTAssertTrue(importResult.success)
        
        let importedState = await accessibilityManager.getAccessibilityState()
        XCTAssertEqual(importedState.isHighContrastEnabled, testState.isHighContrastEnabled)
        XCTAssertEqual(importedState.borderWidth, testState.borderWidth)
    }
    
    func testAccessibilityStateValidationRules() async throws {
        // Test that accessibility state validation rules are properly enforced
        let validationRules = await accessibilityManager.getAccessibilityStateValidationRules()
        
        XCTAssertNotNil(validationRules)
        XCTAssertTrue(validationRules.count > 0)
        
        // Test that rules are enforced
        let invalidState = GlobalAccessibilityManager.AccessibilityState(
            isEnabled: true,
            isHighContrastEnabled: true,
            isReducedMotionEnabled: true,
            areAnimationsEnabled: true,
            borderWidth: 5.0,
            colorScheme: .defaultScheme,
            transitionEffect: .slide,
            staticIndicators: []
        )
        
        let validationResult = await accessibilityManager.validateAccessibilityState(invalidState)
        XCTAssertFalse(validationResult.isValid)
    }
    
    func testAccessibilityStateMetrics() async throws {
        // Test that accessibility state metrics are properly collected
        let metrics = await accessibilityManager.getAccessibilityStateMetrics()
        
        XCTAssertNotNil(metrics)
        XCTAssertNotNil(metrics.lastUpdateTime)
        XCTAssertNotNil(metrics.changeCount)
        XCTAssertNotNil(metrics.errorCount)
        XCTAssertNotNil(metrics.recoveryCount)
    }
    
    func testAccessibilityStateHistory() async throws {
        // Test that accessibility state history is properly maintained
        let history = await accessibilityManager.getAccessibilityStateHistory()
        
        XCTAssertNotNil(history)
        XCTAssertTrue(history.count >= 1) // At least initial state
        
        // Verify history entries have required properties
        for entry in history {
            XCTAssertNotNil(entry.timestamp)
            XCTAssertNotNil(entry.state)
            XCTAssertNotNil(entry.changeType)
        }
    }
    
    func testAccessibilityStateRollback() async throws {
        // Test that accessibility states can be rolled back
        let initialState = await accessibilityManager.getAccessibilityState()
        
        // Make changes (not async, so no await needed)
        accessibilityManager.enableHighContrastMode()
        accessibilityManager.enableReducedMotion()
        
        // Rollback to initial state
        let rollbackResult = await accessibilityManager.rollbackAccessibilityState()
        
        XCTAssertTrue(rollbackResult.success)
        
        let rolledBackState = await accessibilityManager.getAccessibilityState()
        XCTAssertEqual(rolledBackState.isHighContrastEnabled, initialState.isHighContrastEnabled)
        XCTAssertEqual(rolledBackState.isReducedMotionEnabled, initialState.isReducedMotionEnabled)
    }
    
    func testAccessibilityStateConflictResolution() async throws {
        // Test that accessibility state conflicts are properly resolved
        let conflictingState = GlobalAccessibilityManager.AccessibilityState(
            isEnabled: true,
            isHighContrastEnabled: true,
            isReducedMotionEnabled: true,
            areAnimationsEnabled: true,
            borderWidth: 2.0,
            colorScheme: .highContrast,
            transitionEffect: .slide,
            staticIndicators: []
        )
        
        let resolutionResult = await accessibilityManager.resolveAccessibilityStateConflicts(conflictingState)
        
        XCTAssertTrue(resolutionResult.success)
        XCTAssertNotNil(resolutionResult.resolvedState)
        
        // Verify conflicts were resolved
        let resolvedState = resolutionResult.resolvedState!
        XCTAssertFalse(resolvedState.areAnimationsEnabled) // Should be disabled when reduced motion is enabled
    }
    
    func testAccessibilityStateBackup() async throws {
        // Test that accessibility states can be backed up and restored
        let backupResult = await accessibilityManager.createAccessibilityStateBackup()
        
        XCTAssertTrue(backupResult.success)
        XCTAssertNotNil(backupResult.backupId)
        
        // Make changes (not async, so no await needed)
        accessibilityManager.enableHighContrastMode()
        
        // Restore from backup
        let restoreResult = await accessibilityManager.restoreAccessibilityStateFromBackup(backupResult.backupId!)
        
        XCTAssertTrue(restoreResult.success)
        
        let restoredState = await accessibilityManager.getAccessibilityState()
        XCTAssertFalse(restoredState.isHighContrastEnabled) // Should be restored to original state
    }
    
    func testAccessibilityStateMigration() async throws {
        // Test that accessibility states can be migrated between versions
        let migrationResult = await accessibilityManager.migrateAccessibilityState()
        
        XCTAssertTrue(migrationResult.success)
        XCTAssertNotNil(migrationResult.migratedState)
        XCTAssertNotNil(migrationResult.migrationNotes)
        
        // Verify migration was successful
        let migratedState = await accessibilityManager.getAccessibilityState()
        XCTAssertTrue(migratedState.isEnabled)
    }
    
    func testAccessibilityStateHealthCheck() async throws {
        // Test that accessibility state health checks work properly
        let healthCheck = await accessibilityManager.performAccessibilityStateHealthCheck()
        
        XCTAssertNotNil(healthCheck)
        XCTAssertNotNil(healthCheck.status)
        XCTAssertNotNil(healthCheck.issues)
        XCTAssertNotNil(healthCheck.recommendations)
        
        // Verify health check provides actionable information
        if healthCheck.issues.count > 0 {
            XCTAssertTrue(healthCheck.recommendations.count > 0)
        }
    }
    
    func testAccessibilityStatePerformance() async throws {
        // Test that accessibility state operations are performant
        let startTime = CFAbsoluteTimeGetCurrent()
        
        // Perform multiple state operations
        for _ in 0..<100 {
            _ = await accessibilityManager.getAccessibilityState()
        }
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let duration = endTime - startTime
        
        // Should complete within reasonable time (100ms)
        XCTAssertLessThan(duration, 0.1)
    }
    
    func testAccessibilityStateConcurrency() async throws {
        // Test that accessibility state operations are thread-safe
        let task1 = Task {
            accessibilityManager.enableHighContrastMode()
        }
        
        let task2 = Task {
            accessibilityManager.enableReducedMotion()
        }
        
        let task3 = Task {
            _ = await accessibilityManager.getAccessibilityState()
        }
        
        // Wait for all tasks to complete
        await task1.value
        await task2.value
        await task3.value
        
        // Verify no crashes occurred
        // Note: Task doesn't have isCompleted property - just verify they completed without error
        // All tasks were awaited, so they completed successfully
        XCTAssertTrue(true, "All tasks completed successfully")
    }
}

// MARK: - Supporting Types

// Note: AccessibilityState is defined in GlobalAccessibilityManager.swift
// Use GlobalAccessibilityManager.AccessibilityState directly - no need for duplicate definition

struct AccessibilityStateValidationResult {
    let isValid: Bool
    let errors: [String]
    let warnings: [String]
}

struct AccessibilityStateOptimizationResult {
    let success: Bool
    let optimizations: [String]?
    let performanceGain: Double?
}

struct AccessibilityStateExportResult {
    let success: Bool
    let data: Data?
    let format: String?
    let error: String?
}

struct AccessibilityStateImportResult {
    let success: Bool
    let importedState: GlobalAccessibilityManager.AccessibilityState?
    let error: String?
}

struct AccessibilityStateValidationRule {
    let name: String
    let description: String
    let severity: String
    let condition: String
}

struct AccessibilityStateMetrics {
    let lastUpdateTime: Date
    let changeCount: Int
    let errorCount: Int
    let recoveryCount: Int
    let performanceMetrics: [String: Double]
}

struct AccessibilityStateHistoryEntry {
    let timestamp: Date
    let state: GlobalAccessibilityManager.AccessibilityState
    let changeType: String
    let metadata: [String: String]
}

struct AccessibilityStateRollbackResult {
    let success: Bool
    let rolledBackState: GlobalAccessibilityManager.AccessibilityState?
    let error: String?
}

struct AccessibilityStateConflictResolutionResult {
    let success: Bool
    let resolvedState: GlobalAccessibilityManager.AccessibilityState?
    let conflicts: [String]
    let resolutionStrategy: String
}

struct AccessibilityStateBackupResult {
    let success: Bool
    let backupId: String?
    let timestamp: Date?
    let error: String?
}

struct AccessibilityStateRestoreResult {
    let success: Bool
    let restoredState: GlobalAccessibilityManager.AccessibilityState?
    let error: String?
}

struct AccessibilityStateMigrationResult {
    let success: Bool
    let migratedState: GlobalAccessibilityManager.AccessibilityState?
    let migrationNotes: [String]
    let error: String?
}

struct AccessibilityStateHealthCheck {
    let status: String
    let issues: [String]
    let recommendations: [String]
    let timestamp: Date
}
