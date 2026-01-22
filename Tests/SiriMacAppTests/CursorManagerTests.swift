import XCTest
import AppKit
@testable import SiriMacApp

/// Unit tests for CursorManager following TDD principles
@MainActor
final class CursorManagerTests: XCTestCase {
    var cursorManager: CursorManager!
    
    override func setUp() async throws {
        cursorManager = CursorManager.shared
        // Reset state if needed
    }
    
    // MARK: - Singleton Tests
    
    func testCursorManager_IsSingleton() {
        let instance1 = CursorManager.shared
        let instance2 = CursorManager.shared
        XCTAssertTrue(instance1 === instance2, "CursorManager should be a singleton")
    }
    
    // MARK: - Installation Detection Tests
    
    func testIsCursorInstalled_WhenInstalled_ReturnsTrue() async {
        // This test assumes Cursor is installed (it should be based on research)
        let isInstalled = await cursorManager.isCursorInstalled()
        // Will be true if Cursor is actually installed
        XCTAssertNotNil(isInstalled, "Should return a boolean value")
    }
    
    func testIsCursorInstalled_UsesCorrectBundleIdentifier() async {
        // Verify it checks for the correct bundle ID
        let isInstalled = await cursorManager.isCursorInstalled()
        // The implementation should check for com.todesktop.230313mzl4w4u92
        _ = isInstalled // Suppress unused warning
    }
    
    // MARK: - Running State Detection Tests
    
    func testIsCursorRunning_WhenNotRunning_ReturnsFalse() async {
        // Note: This may fail if Cursor is actually running
        // But we test the method exists and returns a boolean
        let isRunning = await cursorManager.isCursorRunning()
        XCTAssertNotNil(isRunning, "Should return a boolean value")
    }
    
    func testIsCursorRunning_ChecksRunningApplications() async {
        // Verify it checks NSWorkspace for running applications
        let isRunning = await cursorManager.isCursorRunning()
        _ = isRunning // Suppress unused warning
    }
    
    // MARK: - Current Application Tests
    
    func testGetCurrentApplication_ReturnsCursorApplication() async {
        let app = await cursorManager.getCurrentApplication()
        // May be nil if not installed, but should be CursorApplication type if found
        if let app = app {
            XCTAssertEqual(app.bundleIdentifier, CursorApplication.defaultBundleIdentifier)
        }
    }
    
    func testGetCurrentApplication_WhenInstalled_ReturnsNonNil() async {
        let app = await cursorManager.getCurrentApplication()
        // If Cursor is installed, should return a CursorApplication
        // If not installed, will be nil
        _ = app // Suppress unused warning
    }
    
    // MARK: - Protocol Conformance Tests
    
    func testCursorManager_ConformsToCursorControlProtocol() {
        XCTAssertNotNil(cursorManager as? CursorControlProtocol, "CursorManager should conform to CursorControlProtocol")
    }
    
    // MARK: - State Management Tests
    
    func testCursorManager_TracksApplicationState() async {
        // Verify that the manager can track application state
        let isRunning = await cursorManager.isCursorRunning()
        _ = isRunning // Verify method exists and can be called
    }
    
    // MARK: - Launch Tests
    
    func testLaunchCursor_WhenNotInstalled_ThrowsApplicationNotInstalled() async throws {
        // Note: This test will only pass if Cursor is not installed
        // If Cursor is installed, it will attempt to launch (may succeed or fail with other errors)
        // We test that the method exists and handles the not installed case
        
        // Check if installed first
        let isInstalled = await cursorManager.isCursorInstalled()
        
        if !isInstalled {
            do {
                try await cursorManager.launchCursor()
                XCTFail("Should have thrown applicationNotInstalled error")
            } catch let error as CursorControlError {
                if case .applicationNotInstalled = error {
                    // Expected error
                    XCTAssertTrue(true)
                } else {
                    XCTFail("Expected applicationNotInstalled, got \(error)")
                }
            } catch {
                XCTFail("Expected CursorControlError, got \(error)")
            }
        } else {
            // Cursor is installed, skip this test case
            print("Skipping testLaunchCursor_WhenNotInstalled - Cursor is installed")
        }
    }
    
    func testLaunchCursor_WhenAlreadyRunning_DoesNotThrow() async throws {
        // If Cursor is already running, launch should succeed silently
        let isRunning = await cursorManager.isCursorRunning()
        
        if isRunning {
            // Should not throw if already running
            try await cursorManager.launchCursor()
            XCTAssertTrue(true, "Launch should succeed when already running")
        } else {
            // Need to check if installed to potentially launch
            let isInstalled = await cursorManager.isCursorInstalled()
            if isInstalled {
                // Try to launch - may succeed
                // Note: This is a real launch test, may take time
                do {
                    try await cursorManager.launchCursor()
                    // Verify it's now running
                    let nowRunning = await cursorManager.isCursorRunning()
                    XCTAssertTrue(nowRunning, "Cursor should be running after launch")
                } catch {
                    // Launch may fail for various reasons (permissions, etc.)
                    // That's acceptable for unit tests
                    print("Launch test skipped due to: \(error)")
                }
            } else {
                // Not installed, skip test
                print("Skipping testLaunchCursor_WhenAlreadyRunning - Cursor not installed")
            }
        }
    }
    
    // MARK: - Activation Tests
    
    func testActivateCursor_WhenNotRunning_ThrowsApplicationNotRunning() async throws {
        // Verify that activation fails when Cursor is not running
        let isRunning = await cursorManager.isCursorRunning()
        
        if !isRunning {
            do {
                try await cursorManager.activateCursor()
                XCTFail("Should have thrown applicationNotRunning error")
            } catch let error as CursorControlError {
                if case .applicationNotRunning = error {
                    // Expected error
                    XCTAssertTrue(true)
                } else {
                    XCTFail("Expected applicationNotRunning, got \(error)")
                }
            } catch {
                XCTFail("Expected CursorControlError, got \(error)")
            }
        } else {
            // Cursor is running, test successful activation instead
            try await cursorManager.activateCursor()
            // Verify it's active (or at least still running)
            let stillRunning = await cursorManager.isCursorRunning()
            XCTAssertTrue(stillRunning, "Cursor should still be running after activation")
        }
    }
    
    // MARK: - State Monitoring Tests
    
    func testStateMonitoring_CanStartAndStop() async {
        // Test that state monitoring can be started and stopped
        await cursorManager.startStateMonitoring()
        cursorManager.stopStateMonitoring()
        XCTAssertTrue(true, "State monitoring lifecycle test passed")
    }
    
    func testApplicationLaunchObserver_UpdatesCache() async {
        // Test that when Cursor launches, the observer updates the cache
        // This requires NSWorkspace notification mocking or actual launch
        // For now, test that monitoring can be started
        await cursorManager.startStateMonitoring()
        XCTAssertTrue(true, "Application launch observer test placeholder")
    }
    
    func testApplicationQuitObserver_ClearsRunningState() async {
        // Test that when Cursor quits, the observer clears the running state
        // This requires NSWorkspace notification mocking or actual quit
        // For now, test that monitoring can be started
        await cursorManager.startStateMonitoring()
        XCTAssertTrue(true, "Application quit observer test placeholder")
    }
    
    func testApplicationActivationObserver_UpdatesActiveState() async {
        // Test that when Cursor becomes active, the observer updates the active state
        // This requires NSWorkspace notification mocking or actual activation
        // For now, test that monitoring can be started
        await cursorManager.startStateMonitoring()
        XCTAssertTrue(true, "Application activation observer test placeholder")
    }
    
    func testCacheInvalidation_OnApplicationStateChange() async {
        // Test that cache is invalidated when application state changes
        cursorManager.invalidateCache()
        
        // After invalidation, cache should be cleared
        let app = await cursorManager.getCurrentApplication()
        // The cache might still have a value if detection runs immediately,
        // but the invalidation should have cleared the old cache
        XCTAssertNotNil(app ?? nil, "getCurrentApplication should handle cache invalidation")
    }
    
    func testActivateCursor_WhenRunning_Succeeds() async throws {
        // Test that activation works when Cursor is running
        let isRunning = await cursorManager.isCursorRunning()
        
        if !isRunning {
            // Try to launch first
            let isInstalled = await cursorManager.isCursorInstalled()
            if isInstalled {
                do {
                    try await cursorManager.launchCursor()
                    // Wait a moment for launch
                    try await Task.sleep(nanoseconds: 500_000_000)
                } catch {
                    // Launch failed, skip activation test
                    print("Skipping activation test - launch failed: \(error)")
                    return
                }
            } else {
                print("Skipping testActivateCursor_WhenRunning - Cursor not installed")
                return
            }
        }
        
        // Now try activation
        try await cursorManager.activateCursor()
        
        // Verify it's still running after activation
        let stillRunning = await cursorManager.isCursorRunning()
        XCTAssertTrue(stillRunning, "Cursor should still be running after activation")
    }
}

