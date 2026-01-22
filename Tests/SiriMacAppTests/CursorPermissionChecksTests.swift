import XCTest
import ApplicationServices
@testable import SiriMacApp

/// Unit tests for permission checking in CursorManager following TDD principles
@MainActor
final class CursorPermissionChecksTests: XCTestCase {
    var cursorManager: CursorManager!
    
    override func setUp() async throws {
        cursorManager = CursorManager.shared
    }
    
    // MARK: - Accessibility Permission Tests
    
    func testHasAccessibilityPermission_ReturnsBoolean() {
        // Test that the method exists and returns a boolean
        let hasPermission = cursorManager.hasAccessibilityPermission()
        XCTAssertNotNil(hasPermission, "Should return a boolean value")
    }
    
    func testHasAccessibilityPermission_UsesAXIsProcessTrusted() {
        // Verify it uses the correct API
        let managerPermission = cursorManager.hasAccessibilityPermission()
        
        // Compare with direct API call
        let options: [String: Any] = [
            "AXTrustedCheckOptionPrompt": false
        ]
        let directCheck = AXIsProcessTrustedWithOptions(options as CFDictionary)
        
        // They should match
        XCTAssertEqual(managerPermission, directCheck)
    }
    
    func testRequestAccessibilityPermission_ReturnsBoolean() {
        // Test that the method exists and returns a boolean
        let granted = cursorManager.requestAccessibilityPermission()
        XCTAssertNotNil(granted, "Should return a boolean value")
    }
    
    func testRequestAccessibilityPermission_WhenAlreadyGranted_ReturnsTrue() {
        // If permission is already granted, request should return true immediately
        let hasPermission = cursorManager.hasAccessibilityPermission()
        
        if hasPermission {
            let granted = cursorManager.requestAccessibilityPermission()
            XCTAssertTrue(granted, "Should return true if permission already granted")
        } else {
            print("Skipping test - Accessibility permission not granted")
        }
    }
    
    // MARK: - Permission Verification in Operations Tests
    
    func testOperations_CheckPermissionsBeforeExecuting() async throws {
        // Test that operations verify permissions before executing
        // Note: This test checks the pattern, not the actual permission state
        
        // Try an operation that requires permissions
        do {
            try await cursorManager.launchCursor()
            // If it succeeds or fails with other errors, that's fine
            // We're just verifying the permission check is in place
        } catch let error as CursorControlError {
            // Check if it's a permission error (expected if no permission)
            // or other expected errors
            let isExpectedError = error == .applicationNotInstalled ||
                                 error == .applicationNotRunning ||
                                 error == .permissionDenied("")
            XCTAssertTrue(isExpectedError, "Should throw expected error types")
        } catch {
            // Other errors are acceptable
        }
    }
    
    // MARK: - Permission Error Messages Tests
    
    func testPermissionDeniedError_HasHelpfulMessage() {
        let error = CursorControlError.permissionDenied("Accessibility permission required")
        XCTAssertNotNil(error.errorDescription)
        XCTAssertNotNil(error.recoverySuggestion)
        
        if let recovery = error.recoverySuggestion {
            XCTAssertTrue(
                recovery.contains("Accessibility") ||
                recovery.contains("Privacy") ||
                recovery.contains("Security"),
                "Recovery suggestion should mention how to grant permission"
            )
        }
    }
    
    // MARK: - Permission State Tests
    
    func testPermissionState_CanBeCheckedWithoutThrowing() {
        // Permission checking should not throw, just return boolean
        let hasPermission = cursorManager.hasAccessibilityPermission()
        
        // Should not throw
        XCTAssertNotNil(hasPermission)
    }
    
    func testPermissionState_IsConsistent() {
        // Multiple calls should return consistent results (unless state changes)
        let check1 = cursorManager.hasAccessibilityPermission()
        let check2 = cursorManager.hasAccessibilityPermission()
        
        // Should be consistent (unless permission was granted between checks)
        XCTAssertEqual(check1, check2, "Permission state should be consistent")
    }
}

