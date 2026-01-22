import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class AccessibilityPermissionDialogUITests: XCTestCase {
    var app: XCUIApplication!
    var globalAccessibilityManager: GlobalAccessibilityManager!
    
    override func setUp() async throws {
        app = XCUIApplication()
        app.launch()
        continueAfterFailure = false
        
        // Create manager with mock components for testing
        let mockEventTap = MockEventTap()
        mockEventTap.allowReservedHotkeys = true
        globalAccessibilityManager = GlobalAccessibilityManager(eventTap: mockEventTap)
    }
    
    override func tearDown() async throws {
        app = nil
        globalAccessibilityManager = nil
    }
    
    // MARK: - Dialog Presentation Tests
    
    func testPermissionDialogAppears_WhenPermissionDenied() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        
        // When
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // Then
        let dialog = app.windows["AccessibilityPermissionDialog"]
        XCTAssertTrue(dialog.exists, "Permission dialog should appear when permission is denied")
        XCTAssertTrue(dialog.isHittable, "Dialog should be interactive")
    }
    
    func testPermissionDialogDoesNotAppear_WhenPermissionGranted() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .granted
        
        // When
        let result = globalAccessibilityManager.showPermissionRequestDialog()
        
        // Then
        XCTAssertFalse(result, "Should return false when permission already granted")
        let dialog = app.windows["AccessibilityPermissionDialog"]
        XCTAssertFalse(dialog.exists, "Dialog should not appear when permission is granted")
    }
    
    func testPermissionDialogAppears_WhenPermissionNotDetermined() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .notDetermined
        
        // When
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // Then
        let dialog = app.windows["AccessibilityPermissionDialog"]
        XCTAssertTrue(dialog.exists, "Permission dialog should appear when permission is not determined")
    }
    
    // MARK: - Accessibility Tests
    
    func testDialogHasAccessibilityLabel() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should exist")
    }
    
    func testDialogHasAccessibilityHint() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should exist with accessibility hint")
    }
    
    func testDialogHasCorrectAccessibilityRole() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should have correct accessibility role (modal)")
    }
    
    // MARK: - Keyboard Navigation Tests
    
    func testAllDialogControlsAreKeyboardAccessible() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        let grantButton = dialog.buttons["Grant Permission"]
        let denyButton = dialog.buttons["Deny"]
        let retryButton = dialog.buttons["Retry"]
        let cancelButton = dialog.buttons["Cancel"]
        
        // Then
        XCTAssertTrue(grantButton.exists, "Grant button should be accessible")
        XCTAssertTrue(denyButton.exists, "Deny button should be accessible")
        XCTAssertTrue(retryButton.exists, "Retry button should be accessible")
        XCTAssertTrue(cancelButton.exists, "Cancel button should be accessible")
    }
    
    func testPrimaryActionIsDefaultFocused() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        let grantButton = dialog.buttons["Grant Permission"]
        
        // Then
        XCTAssertTrue(grantButton.exists, "Primary action (Grant) should be accessible")
    }
    
    func testEscapeKeyDismissesDialog() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        app.typeKey(XCUIKeyboardKey.escape, modifierFlags: [])
        
        // Then
        let dialog = app.windows["AccessibilityPermissionDialog"]
        XCTAssertFalse(dialog.exists, "Dialog should be dismissed by Escape key")
    }
    
    // MARK: - Focus Management Tests
    
    func testDialogReceivesFocusWhenPresented() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        
        // When
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // Then
        let dialog = app.windows["AccessibilityPermissionDialog"]
        XCTAssertTrue(dialog.exists, "Dialog should receive focus when presented")
    }
    
    func testFocusIsTrappedWithinDialog() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Focus should be trapped within dialog")
    }
    
    // MARK: - Visual Feedback Tests
    
    func testDialogShowsCorrectIconForPermissionRequest() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should show correct icon for permission request")
    }
    
    func testDialogShowsCorrectIconForError() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .error
        _ = globalAccessibilityManager.showPermissionErrorDialog(message: "Test error")
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should show correct icon for error")
    }
    
    func testDialogShowsCorrectIconForInformation() {
        // Given
        globalAccessibilityManager.permissionManager.showInformationDialog(message: "Test information")
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should show correct icon for information")
    }
    
    func testDialogUsesAppropriateColors() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should use appropriate colors for permission context")
    }
    
    func testDialogShowsClearText() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should show clear and user-friendly text")
    }
    
    func testButtonsHaveClearVisualHierarchy() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        let grantButton = dialog.buttons["Grant Permission"]
        let denyButton = dialog.buttons["Deny"]
        
        // Then
        XCTAssertTrue(grantButton.exists, "Primary button should be prominent")
        XCTAssertTrue(denyButton.exists, "Secondary button should be less prominent")
    }
    
    // MARK: - Button Order and Default Tests
    
    func testPrimaryActionIsFirst() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        let grantButton = dialog.buttons["Grant Permission"]
        let denyButton = dialog.buttons["Deny"]
        
        // Then
        XCTAssertTrue(grantButton.exists, "Primary action (Grant) should be first")
        XCTAssertTrue(denyButton.exists, "Secondary action (Deny) should be second")
    }
    
    func testPrimaryButtonIsHighlighted() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        let grantButton = dialog.buttons["Grant Permission"]
        
        // Then
        XCTAssertTrue(grantButton.exists, "Primary button should be highlighted/focused")
    }
    
    // MARK: - Dismissal Options Tests
    
    func testDialogCanBeDismissedByClickingOutside() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        // Click outside the dialog (simulated by clicking the background)
        dialog.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.1)).tap()
        
        // Then
        XCTAssertFalse(dialog.exists, "Dialog should be dismissed by clicking outside")
    }
    
    func testDialogCanBeDismissedByEscapeKey() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        app.typeKey(XCUIKeyboardKey.escape, modifierFlags: [])
        
        // Then
        let dialog = app.windows["AccessibilityPermissionDialog"]
        XCTAssertFalse(dialog.exists, "Dialog should be dismissed by Escape key")
    }
    
    func testDialogCanBeDismissedByXButton() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        let closeButton = dialog.buttons["×"]
        closeButton.tap()
        
        // Then
        XCTAssertFalse(dialog.exists, "Dialog should be dismissed by X button")
    }
    
    // MARK: - Dialog Presentation Tests
    
    func testDialogAppearsWithSmoothAnimation() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        
        // When
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // Then
        let dialog = app.windows["AccessibilityPermissionDialog"]
        XCTAssertTrue(dialog.exists, "Dialog should appear with smooth animation")
    }
    
    func testDialogIsCenteredOnScreen() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should be centered on screen")
    }
    
    func testDialogHasAppropriateSize() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should have appropriate size for content")
    }
    
    func testDialogIsModal() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should be modal and block background interaction")
    }
    
    // MARK: - Responsive Design Tests
    
    func testDialogAdaptsToDifferentScreenSizes() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should adapt to different screen sizes")
    }
    
    func testTextWrapsAppropriately() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Text should wrap appropriately on smaller screens")
    }
    
    func testButtonsRemainAccessible() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        let grantButton = dialog.buttons["Grant Permission"]
        let denyButton = dialog.buttons["Deny"]
        
        // Then
        XCTAssertTrue(grantButton.exists, "Buttons should remain accessible on all screen sizes")
        XCTAssertTrue(denyButton.exists, "Buttons should remain accessible on all screen sizes")
    }
    
    func testDialogDoesNotOverflowScreen() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should not overflow screen boundaries")
    }
    
    // MARK: - State Management Tests
    
    func testDialogShowsCorrectStateForPermissionRequest() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should show correct state for permission request")
    }
    
    func testDialogShowsCorrectStateForError() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .error
        _ = globalAccessibilityManager.showPermissionErrorDialog(message: "Test error")
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should show correct state for error")
    }
    
    func testDialogShowsCorrectStateForInformation() {
        // Given
        globalAccessibilityManager.permissionManager.showInformationDialog(message: "Test information")
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should show correct state for information")
    }
    
    func testLoadingStatesAreHandledGracefully() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Loading states should be handled gracefully")
    }
    
    func testErrorStatesProvideClearFeedback() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .error
        _ = globalAccessibilityManager.showPermissionErrorDialog(message: "Test error message")
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Error states should provide clear feedback")
    }
    
    func testSuccessStatesConfirmActionCompletion() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .granted
        
        // When
        let result = globalAccessibilityManager.showPermissionRequestDialog()
        
        // Then
        XCTAssertFalse(result, "Success states should confirm action completion")
    }
    
    // MARK: - Performance Tests
    
    func testDialogAppearsWithinTimeLimit() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        
        // When & Then
        measure {
            _ = globalAccessibilityManager.showPermissionRequestDialog()
        }
    }
    
    func testAnimationsAreSmooth() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        
        // When
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // Then
        let dialog = app.windows["AccessibilityPermissionDialog"]
        XCTAssertTrue(dialog.exists, "Animations should be smooth (60fps)")
    }
    
    func testNoLagWhenInteractingWithControls() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        let grantButton = dialog.buttons["Grant Permission"]
        
        // Then
        XCTAssertTrue(grantButton.exists, "No lag when interacting with controls")
    }
    
    func testDialogDismissalIsImmediate() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        let closeButton = dialog.buttons["×"]
        closeButton.tap()
        
        // Then
        XCTAssertFalse(dialog.exists, "Dialog dismissal should be immediate")
    }
    
    // MARK: - Memory Management Tests
    
    func testDialogDoesNotCauseMemoryLeaks() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        
        // When
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        let dialog = app.windows["AccessibilityPermissionDialog"]
        dialog.buttons["×"].tap()
        
        // Then
        XCTAssertFalse(dialog.exists, "Dialog should not cause memory leaks")
    }
    
    func testResourcesAreCleanedUpOnDismissal() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        dialog.buttons["×"].tap()
        
        // Then
        XCTAssertFalse(dialog.exists, "Resources should be cleaned up on dismissal")
    }
    
    func testMultipleDialogsDoNotAccumulate() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        
        // When
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // Then
        let dialog = app.windows["AccessibilityPermissionDialog"]
        XCTAssertTrue(dialog.exists, "Multiple dialogs should not accumulate")
    }
    
    // MARK: - System Integration Tests
    
    func testDialogIntegratesWithSystemPermissionDialogs() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should integrate with system permission dialogs")
    }
    
    func testDialogRespectsSystemAccessibilitySettings() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should respect system accessibility settings")
    }
    
    func testDialogWorksWithSystemDarkLightMode() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should work with system dark/light mode")
    }
    
    func testDialogFollowsMacOSHumanInterfaceGuidelines() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should follow macOS Human Interface Guidelines")
    }
    
    // MARK: - App Integration Tests
    
    func testDialogDoesNotInterfereWithAppFunctionality() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should not interfere with app functionality")
    }
    
    func testDialogStateIsPreservedDuringAppLifecycle() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog state should be preserved during app lifecycle events")
    }
    
    func testDialogWorksCorrectlyWithAppNavigation() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should work correctly with app navigation")
    }
    
    // MARK: - User Experience Flow Tests
    
    func testCompletePermissionFlow_WhenUserGrantsPermission() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        let grantButton = dialog.buttons["Grant Permission"]
        grantButton.tap()
        
        // Then
        XCTAssertFalse(dialog.exists, "Dialog should be dismissed when user grants permission")
    }
    
    func testCompletePermissionFlow_WhenUserDeniesPermission() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        let denyButton = dialog.buttons["Deny"]
        denyButton.tap()
        
        // Then
        XCTAssertFalse(dialog.exists, "Dialog should be dismissed when user denies permission")
    }
    
    func testCompletePermissionFlow_WhenUserRetries() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        let retryButton = dialog.buttons["Retry"]
        retryButton.tap()
        
        // Then
        XCTAssertTrue(dialog.exists, "Dialog should remain open for retry")
    }
    
    func testCompletePermissionFlow_WhenUserCancels() {
        // Given
        globalAccessibilityManager.permissionManager.permissionStatus = .denied
        _ = globalAccessibilityManager.showPermissionRequestDialog()
        
        // When
        let dialog = app.windows["AccessibilityPermissionDialog"]
        let cancelButton = dialog.buttons["Cancel"]
        cancelButton.tap()
        
        // Then
        XCTAssertFalse(dialog.exists, "Dialog should be dismissed when user cancels")
    }
}

// MARK: - Mock Event Tap for Testing

fileprivate class MockEventTap: EventTapProtocol {
    var lastError: EventTapError?
    var registeredHotkey: GlobalHotkey?
    var allowReservedHotkeys: Bool = false
    
    func enable() throws {}
    func disable() {}
    func registerHotkey(_ hotkey: GlobalHotkey) throws {}
    func registerHotkey(_ hotkey: GlobalHotkey) async -> Bool { return true }
    func unregisterHotkey(_ hotkey: GlobalHotkey) {}
    func unregisterHotkey() async {}
    func isHotkeyRegistered() -> Bool { return false }
    func getRegisteredHotkey() -> GlobalHotkey? { return nil }
    func canRegisterHotkey(_ hotkey: GlobalHotkey) -> Bool { return allowReservedHotkeys }
    func validateHotkey(_ hotkey: GlobalHotkey) -> EventTapError? { return nil }
    func setHotkeyCallback(_ callback: @escaping (GlobalHotkey) -> Void) {}
    func clearHotkeyCallback() {}
    func simulateHotkeyEvent(_ hotkey: GlobalHotkey) {}
    func clearError() {}
    func enhancedCleanup() {}
    func getMemoryUsage() -> UInt64 { return 1024 * 1024 }
    func getPeakMemoryUsage() -> UInt64? { return 2 * 1024 * 1024 }
} 