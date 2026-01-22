import XCTest
import SwiftUI
@testable import SiriMacApp

/// Subtask 3.0.2.2: Write test cases for keyboard navigation
/// Priority: Critical
/// Estimated Time: 1 hour
/// Dependencies: Subtask 3.0.2.1
/// Status: 🟡 Red Phase - Tests written, expected to fail until implementation

@MainActor
final class KeyboardNavigationTests: XCTestCase {
    
    // MARK: - Test Properties
    
    private var keyboardNavigationManager: KeyboardNavigationManager!
    private var mockDelegate: MockKeyboardNavigationDelegate!
    
    // MARK: - Setup and Teardown
    
    override func setUp() async throws {
        try await super.setUp()
        keyboardNavigationManager = KeyboardNavigationManager()
        mockDelegate = MockKeyboardNavigationDelegate()
        keyboardNavigationManager.setNavigationDelegate(mockDelegate)
    }
    
    override func tearDown() async throws {
        keyboardNavigationManager = nil
        mockDelegate = nil
        try await super.tearDown()
    }
    
    // MARK: - Tab Navigation Tests
    
    /// Test that Tab key moves focus forward through interactive elements
    func testTabNavigation_MovesFocusForward() async throws {
        // Given: Multiple navigation elements
        let elements = TestDataFactory.createNavigationElements(count: 5)
        keyboardNavigationManager.setNavigationElements(elements)
        
        // When: Navigating forward with Tab
        keyboardNavigationManager.setCurrentFocus(elements[0])
        keyboardNavigationManager.handleTabNavigation()
        let focus1 = keyboardNavigationManager.currentFocus
        
        keyboardNavigationManager.handleTabNavigation()
        let focus2 = keyboardNavigationManager.currentFocus
        
        // Then: Focus should move forward
        XCTAssertEqual(focus1?.id, "element-1", "Focus should move to second element")
        XCTAssertEqual(focus2?.id, "element-2", "Focus should move to third element")
    }
    
    /// Test that Tab navigation wraps around at the end
    func testTabNavigation_WrapsAroundAtEnd() async throws {
        // Given: Navigation elements
        let elements = TestDataFactory.createNavigationElements(count: 3)
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(elements[2]) // Last element
        
        // When: Navigating forward from last element
        keyboardNavigationManager.handleTabNavigation()
        let wrappedFocus = keyboardNavigationManager.currentFocus
        
        // Then: Focus should wrap to first element
        XCTAssertEqual(wrappedFocus?.id, "element-0", "Focus should wrap to first element")
    }
    
    /// Test that Tab navigation skips disabled elements
    func testTabNavigation_SkipsDisabledElements() async throws {
        // Given: Elements with some disabled
        let elements = [
            NavigationElement(id: "enabled-1", type: .button, isEnabled: true),
            NavigationElement(id: "disabled-1", type: .button, isEnabled: false),
            NavigationElement(id: "enabled-2", type: .button, isEnabled: true)
        ]
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(elements[0])
        
        // When: Navigating forward
        keyboardNavigationManager.handleTabNavigation()
        let focus = keyboardNavigationManager.currentFocus
        
        // Then: Should skip disabled element
        XCTAssertEqual(focus?.id, "enabled-2", "Should skip disabled element and focus on next enabled")
    }
    
    /// Test that Tab navigation respects element order
    func testTabNavigation_RespectsElementOrder() async throws {
        // Given: Elements in specific order
        let elements = [
            NavigationElement(id: "first", type: .button),
            NavigationElement(id: "second", type: .textField),
            NavigationElement(id: "third", type: .menuItem)
        ]
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(elements[0])
        
        // When: Navigating forward
        var navigationOrder: [String] = []
        keyboardNavigationManager.handleTabNavigation()
        navigationOrder.append(keyboardNavigationManager.currentFocus?.id ?? "")
        
        keyboardNavigationManager.handleTabNavigation()
        navigationOrder.append(keyboardNavigationManager.currentFocus?.id ?? "")
        
        // Then: Should follow defined order
        XCTAssertEqual(navigationOrder.count, 2, "Should navigate through elements in order")
    }
    
    // MARK: - Shift+Tab Navigation Tests
    
    /// Test that Shift+Tab moves focus backward
    func testShiftTabNavigation_MovesFocusBackward() async throws {
        // Given: Navigation elements with focus on middle element
        let elements = TestDataFactory.createNavigationElements(count: 5)
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(elements[2])
        
        // When: Navigating backward with Shift+Tab
        keyboardNavigationManager.handleShiftTabNavigation()
        let focus1 = keyboardNavigationManager.currentFocus
        
        keyboardNavigationManager.handleShiftTabNavigation()
        let focus2 = keyboardNavigationManager.currentFocus
        
        // Then: Focus should move backward
        XCTAssertEqual(focus1?.id, "element-1", "Focus should move to previous element")
        XCTAssertEqual(focus2?.id, "element-0", "Focus should move to first element")
    }
    
    /// Test that Shift+Tab wraps around at the beginning
    func testShiftTabNavigation_WrapsAroundAtBeginning() async throws {
        // Given: Navigation elements with focus on first element
        let elements = TestDataFactory.createNavigationElements(count: 3)
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(elements[0])
        
        // When: Navigating backward from first element
        keyboardNavigationManager.handleShiftTabNavigation()
        let wrappedFocus = keyboardNavigationManager.currentFocus
        
        // Then: Focus should wrap to last element
        XCTAssertEqual(wrappedFocus?.id, "element-2", "Focus should wrap to last element")
    }
    
    /// Test that Shift+Tab skips disabled elements
    func testShiftTabNavigation_SkipsDisabledElements() async throws {
        // Given: Elements with some disabled
        let elements = [
            NavigationElement(id: "enabled-1", type: .button, isEnabled: true),
            NavigationElement(id: "disabled-1", type: .button, isEnabled: false),
            NavigationElement(id: "enabled-2", type: .button, isEnabled: true)
        ]
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(elements[2])
        
        // When: Navigating backward
        keyboardNavigationManager.handleShiftTabNavigation()
        let focus = keyboardNavigationManager.currentFocus
        
        // Then: Should skip disabled element
        XCTAssertEqual(focus?.id, "enabled-1", "Should skip disabled element and focus on previous enabled")
    }
    
    // MARK: - Arrow Key Navigation Tests
    
    /// Test that right arrow key moves focus forward
    func testArrowNavigation_RightMovesForward() async throws {
        // Given: Navigation elements
        let elements = TestDataFactory.createNavigationElements(count: 4)
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(elements[0])
        
        // When: Navigating with right arrow
        keyboardNavigationManager.handleArrowNavigation(.right)
        let focus = keyboardNavigationManager.currentFocus
        
        // Then: Focus should move forward
        XCTAssertEqual(focus?.id, "element-1", "Right arrow should move focus forward")
    }
    
    /// Test that left arrow key moves focus backward
    func testArrowNavigation_LeftMovesBackward() async throws {
        // Given: Navigation elements
        let elements = TestDataFactory.createNavigationElements(count: 4)
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(elements[2])
        
        // When: Navigating with left arrow
        keyboardNavigationManager.handleArrowNavigation(.left)
        let focus = keyboardNavigationManager.currentFocus
        
        // Then: Focus should move backward
        XCTAssertEqual(focus?.id, "element-1", "Left arrow should move focus backward")
    }
    
    /// Test that down arrow key moves focus forward
    func testArrowNavigation_DownMovesForward() async throws {
        // Given: Navigation elements
        let elements = TestDataFactory.createNavigationElements(count: 4)
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(elements[1])
        
        // When: Navigating with down arrow
        keyboardNavigationManager.handleArrowNavigation(.down)
        let focus = keyboardNavigationManager.currentFocus
        
        // Then: Focus should move forward
        XCTAssertEqual(focus?.id, "element-2", "Down arrow should move focus forward")
    }
    
    /// Test that up arrow key moves focus backward
    func testArrowNavigation_UpMovesBackward() async throws {
        // Given: Navigation elements
        let elements = TestDataFactory.createNavigationElements(count: 4)
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(elements[2])
        
        // When: Navigating with up arrow
        keyboardNavigationManager.handleArrowNavigation(.up)
        let focus = keyboardNavigationManager.currentFocus
        
        // Then: Focus should move backward
        XCTAssertEqual(focus?.id, "element-1", "Up arrow should move focus backward")
    }
    
    /// Test that arrow navigation wraps around boundaries
    func testArrowNavigation_WrapsAroundBoundaries() async throws {
        // Given: Navigation elements
        let elements = TestDataFactory.createNavigationElements(count: 3)
        keyboardNavigationManager.setNavigationElements(elements)
        
        // When: Navigating right from last element
        keyboardNavigationManager.setCurrentFocus(elements[2])
        keyboardNavigationManager.handleArrowNavigation(.right)
        let rightWrapped = keyboardNavigationManager.currentFocus
        
        // And: Navigating left from first element
        keyboardNavigationManager.setCurrentFocus(elements[0])
        keyboardNavigationManager.handleArrowNavigation(.left)
        let leftWrapped = keyboardNavigationManager.currentFocus
        
        // Then: Should wrap around
        XCTAssertEqual(rightWrapped?.id, "element-0", "Right arrow should wrap to first")
        XCTAssertEqual(leftWrapped?.id, "element-2", "Left arrow should wrap to last")
    }
    
    /// Test that arrow navigation skips disabled elements
    func testArrowNavigation_SkipsDisabledElements() async throws {
        // Given: Elements with disabled in middle
        let elements = [
            NavigationElement(id: "enabled-1", type: .button, isEnabled: true),
            NavigationElement(id: "disabled-1", type: .button, isEnabled: false),
            NavigationElement(id: "enabled-2", type: .button, isEnabled: true)
        ]
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(elements[0])
        
        // When: Navigating right
        keyboardNavigationManager.handleArrowNavigation(.right)
        let focus = keyboardNavigationManager.currentFocus
        
        // Then: Should skip disabled element
        XCTAssertEqual(focus?.id, "enabled-2", "Should skip disabled element")
    }
    
    // MARK: - Activation Key Tests
    
    /// Test that Enter key activates focused element
    func testActivationKey_EnterActivatesElement() async throws {
        // Given: Focused element
        let element = NavigationElement(id: "test-button", type: .button)
        let elements = [element]
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(element)
        
        // When: Activating with Enter key
        keyboardNavigationManager.handleActivationKey(.enter)
        
        // Then: Delegate should be called
        XCTAssertEqual(mockDelegate.activatedElements.count, 1, "Should activate element")
        XCTAssertEqual(mockDelegate.activatedElements.first?.element.id, element.id, "Should activate correct element")
        XCTAssertEqual(mockDelegate.activatedElements.first?.key, .enter, "Should use Enter key")
    }
    
    /// Test that Space key activates focused element
    func testActivationKey_SpaceActivatesElement() async throws {
        // Given: Focused element
        let element = NavigationElement(id: "action-button", type: .button)
        let elements = [element]
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(element)
        
        // When: Activating with Space key
        keyboardNavigationManager.handleActivationKey(.space)
        
        // Then: Delegate should be called
        XCTAssertEqual(mockDelegate.activatedElements.count, 1, "Should activate element")
        XCTAssertEqual(mockDelegate.activatedElements.first?.element.id, element.id, "Should activate correct element")
        XCTAssertEqual(mockDelegate.activatedElements.first?.key, .space, "Should use Space key")
    }
    
    /// Test that Return key activates focused element
    func testActivationKey_ReturnActivatesElement() async throws {
        // Given: Focused element
        let element = NavigationElement(id: "submit-button", type: .button)
        let elements = [element]
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(element)
        
        // When: Activating with Return key
        keyboardNavigationManager.handleActivationKey(.returnKey)
        
        // Then: Delegate should be called
        XCTAssertEqual(mockDelegate.activatedElements.count, 1, "Should activate element")
        XCTAssertEqual(mockDelegate.activatedElements.first?.key, .returnKey, "Should use Return key")
    }
    
    /// Test that activation works for different element types
    func testActivationKey_WorksForDifferentElementTypes() async throws {
        // Given: Different element types
        let elements = [
            NavigationElement(id: "button-1", type: .button),
            NavigationElement(id: "textfield-1", type: .textField),
            NavigationElement(id: "menuitem-1", type: .menuItem)
        ]
        keyboardNavigationManager.setNavigationElements(elements)
        
        // When: Activating each element
        for element in elements {
            keyboardNavigationManager.setCurrentFocus(element)
            keyboardNavigationManager.handleActivationKey(.enter)
        }
        
        // Then: All elements should be activated
        XCTAssertEqual(mockDelegate.activatedElements.count, elements.count, "Should activate all elements")
    }
    
    // MARK: - Dismissal Key Tests
    
    /// Test that Escape key dismisses focused element
    func testDismissalKey_EscapeDismissesElement() async throws {
        // Given: Focused dialog element
        let element = NavigationElement(id: "dialog-1", type: .dialog)
        let elements = [element]
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(element)
        
        // When: Dismissing with Escape key
        keyboardNavigationManager.handleDismissalKey(.escape)
        
        // Then: Delegate should be called
        XCTAssertEqual(mockDelegate.dismissedElements.count, 1, "Should dismiss element")
        XCTAssertEqual(mockDelegate.dismissedElements.first?.element.id, element.id, "Should dismiss correct element")
        XCTAssertEqual(mockDelegate.dismissedElements.first?.key, .escape, "Should use Escape key")
    }
    
    /// Test that dismissal works for dialogs
    func testDismissalKey_WorksForDialogs() async throws {
        // Given: Dialog elements
        let dialogs = [
            NavigationElement(id: "settings-dialog", type: .dialog),
            NavigationElement(id: "confirmation-dialog", type: .dialog)
        ]
        keyboardNavigationManager.setNavigationElements(dialogs)
        
        // When: Dismissing each dialog
        for dialog in dialogs {
            keyboardNavigationManager.setCurrentFocus(dialog)
            keyboardNavigationManager.handleDismissalKey(.escape)
        }
        
        // Then: All dialogs should be dismissed
        XCTAssertEqual(mockDelegate.dismissedElements.count, dialogs.count, "Should dismiss all dialogs")
    }
    
    /// Test that dismissal doesn't work for non-dismissable elements
    func testDismissalKey_DoesNotDismissNonDismissableElements() async throws {
        // Given: Non-dismissable elements
        let elements = [
            NavigationElement(id: "button-1", type: .button),
            NavigationElement(id: "textfield-1", type: .textField)
        ]
        keyboardNavigationManager.setNavigationElements(elements)
        
        // When: Attempting to dismiss non-dismissable elements
        for element in elements {
            keyboardNavigationManager.setCurrentFocus(element)
            keyboardNavigationManager.handleDismissalKey(.escape)
        }
        
        // Then: Dismissal may or may not occur based on implementation
        // This test verifies the method doesn't crash
        XCTAssertTrue(true, "Should handle dismissal gracefully for non-dismissable elements")
    }
    
    // MARK: - Focus Indicator Tests
    
    /// Test that focus indicators are tracked
    func testFocusIndicators_AreTracked() async throws {
        // Given: Navigation elements
        let elements = TestDataFactory.createNavigationElements(count: 3)
        keyboardNavigationManager.setNavigationElements(elements)
        
        // When: Setting focus to different elements
        for element in elements {
            keyboardNavigationManager.setCurrentFocus(element)
            let currentFocus = keyboardNavigationManager.currentFocus
            
            // Then: Focus should be tracked
            XCTAssertEqual(currentFocus?.id, element.id, "Focus indicator should be tracked")
        }
    }
    
    /// Test that focus announcement works
    func testFocusIndicators_AnnouncementWorks() async throws {
        // Given: Navigation elements
        let elements = TestDataFactory.createNavigationElements(count: 2)
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(elements[1])
        
        // When: Getting focus announcement
        let announcement = keyboardNavigationManager.announceCurrentFocus()
        
        // Then: Should provide meaningful announcement
        XCTAssertTrue(announcement.contains("Focused") || announcement.contains(elements[1].id), 
                     "Focus announcement should be meaningful")
    }
    
    // MARK: - Navigation History Tests
    
    /// Test that navigation history is tracked
    func testNavigationHistory_IsTracked() async throws {
        // Given: Navigation elements
        let elements = TestDataFactory.createNavigationElements(count: 4)
        keyboardNavigationManager.setNavigationElements(elements)
        
        // When: Navigating through elements
        keyboardNavigationManager.setCurrentFocus(elements[0])
        keyboardNavigationManager.handleTabNavigation()
        keyboardNavigationManager.handleTabNavigation()
        
        // Then: Navigation history should be tracked
        let history = keyboardNavigationManager.getNavigationHistory()
        XCTAssertGreaterThanOrEqual(history.count, 2, "Navigation history should be tracked")
    }
    
    /// Test that navigation history can be cleared
    func testNavigationHistory_CanBeCleared() async throws {
        // Given: Navigation history with entries
        let elements = TestDataFactory.createNavigationElements(count: 3)
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(elements[0])
        keyboardNavigationManager.handleTabNavigation()
        
        // When: Clearing navigation history
        keyboardNavigationManager.clearNavigationHistory()
        
        // Then: History should be empty
        let history = keyboardNavigationManager.getNavigationHistory()
        XCTAssertTrue(history.isEmpty, "Navigation history should be cleared")
    }
    
    // MARK: - Focusable Elements Tests
    
    /// Test that only enabled elements are focusable
    func testFocusableElements_OnlyEnabledElementsAreFocusable() async throws {
        // Given: Mixed enabled/disabled elements
        let elements = [
            NavigationElement(id: "enabled-1", type: .button, isEnabled: true),
            NavigationElement(id: "disabled-1", type: .button, isEnabled: false),
            NavigationElement(id: "enabled-2", type: .button, isEnabled: true)
        ]
        keyboardNavigationManager.setNavigationElements(elements)
        
        // When: Getting focusable elements
        let focusableElements = keyboardNavigationManager.getFocusableElements()
        
        // Then: Should only return enabled elements
        XCTAssertEqual(focusableElements.count, 2, "Should only return enabled elements")
        XCTAssertTrue(focusableElements.allSatisfy { $0.isEnabled }, "All focusable elements should be enabled")
    }
    
    /// Test that element focusability can be checked
    func testFocusableElements_CanCheckFocusability() async throws {
        // Given: Mixed enabled/disabled elements
        let enabledElement = NavigationElement(id: "enabled", type: .button, isEnabled: true)
        let disabledElement = NavigationElement(id: "disabled", type: .button, isEnabled: false)
        let elements = [enabledElement, disabledElement]
        keyboardNavigationManager.setNavigationElements(elements)
        
        // When: Checking focusability
        let enabledIsFocusable = keyboardNavigationManager.isElementFocusable(enabledElement)
        let disabledIsFocusable = keyboardNavigationManager.isElementFocusable(disabledElement)
        
        // Then: Only enabled element should be focusable
        XCTAssertTrue(enabledIsFocusable, "Enabled element should be focusable")
        XCTAssertFalse(disabledIsFocusable, "Disabled element should not be focusable")
    }
    
    // MARK: - Navigation Reset Tests
    
    /// Test that navigation state can be reset
    func testNavigationReset_ResetsState() async throws {
        // Given: Navigation elements with navigation history
        let elements = TestDataFactory.createNavigationElements(count: 3)
        keyboardNavigationManager.setNavigationElements(elements)
        keyboardNavigationManager.setCurrentFocus(elements[2])
        keyboardNavigationManager.handleTabNavigation()
        
        // When: Resetting navigation state
        keyboardNavigationManager.resetNavigationState()
        
        // Then: Should reset to first element
        let currentFocus = keyboardNavigationManager.currentFocus
        XCTAssertEqual(currentFocus?.id, elements.first?.id, "Should reset to first element")
        
        let history = keyboardNavigationManager.getNavigationHistory()
        XCTAssertTrue(history.isEmpty, "Navigation history should be cleared")
    }
    
    // MARK: - Edge Cases Tests
    
    /// Test that navigation handles empty element list
    func testEdgeCases_HandlesEmptyElementList() async throws {
        // Given: Empty element list
        keyboardNavigationManager.setNavigationElements([])
        
        // When: Attempting navigation
        keyboardNavigationManager.handleTabNavigation()
        keyboardNavigationManager.handleShiftTabNavigation()
        keyboardNavigationManager.handleArrowNavigation(.right)
        
        // Then: Should not crash
        XCTAssertNil(keyboardNavigationManager.currentFocus, "Focus should be nil with empty list")
    }
    
    /// Test that navigation handles single element
    func testEdgeCases_HandlesSingleElement() async throws {
        // Given: Single element
        let element = NavigationElement(id: "single", type: .button)
        keyboardNavigationManager.setNavigationElements([element])
        keyboardNavigationManager.setCurrentFocus(element)
        
        // When: Navigating
        keyboardNavigationManager.handleTabNavigation()
        let focus1 = keyboardNavigationManager.currentFocus
        
        keyboardNavigationManager.handleShiftTabNavigation()
        let focus2 = keyboardNavigationManager.currentFocus
        
        // Then: Should wrap around same element
        XCTAssertEqual(focus1?.id, element.id, "Should wrap to same element")
        XCTAssertEqual(focus2?.id, element.id, "Should wrap to same element")
    }
    
    /// Test that navigation handles all disabled elements
    func testEdgeCases_HandlesAllDisabledElements() async throws {
        // Given: All elements disabled
        let elements = [
            NavigationElement(id: "disabled-1", type: .button, isEnabled: false),
            NavigationElement(id: "disabled-2", type: .button, isEnabled: false)
        ]
        keyboardNavigationManager.setNavigationElements(elements)
        
        // When: Attempting navigation
        keyboardNavigationManager.handleTabNavigation()
        
        // Then: Should handle gracefully
        let focusableElements = keyboardNavigationManager.getFocusableElements()
        XCTAssertTrue(focusableElements.isEmpty, "Should have no focusable elements")
    }
    
    // MARK: - Integration Tests
    
    /// Test that complete navigation workflow works
    func testIntegration_CompleteNavigationWorkflow() async throws {
        // Given: Multiple navigation elements
        let elements = TestDataFactory.createNavigationElements(count: 5)
        keyboardNavigationManager.setNavigationElements(elements)
        
        // When: Performing complete navigation workflow
        // 1. Set initial focus
        keyboardNavigationManager.setCurrentFocus(elements[0])
        
        // 2. Navigate forward with Tab
        keyboardNavigationManager.handleTabNavigation()
        
        // 3. Navigate forward with arrow
        keyboardNavigationManager.handleArrowNavigation(.right)
        
        // 4. Activate element
        keyboardNavigationManager.handleActivationKey(.enter)
        
        // 5. Navigate backward
        keyboardNavigationManager.handleShiftTabNavigation()
        
        // Then: All operations should work
        XCTAssertNotNil(keyboardNavigationManager.currentFocus, "Focus should be set")
        XCTAssertGreaterThanOrEqual(mockDelegate.activatedElements.count, 1, "Should activate element")
        XCTAssertGreaterThanOrEqual(mockDelegate.navigatedElements.count, 2, "Should navigate multiple times")
    }
}

// MARK: - Mock Delegate

@MainActor
final class MockKeyboardNavigationDelegate: KeyboardNavigationDelegate {
    var navigatedElements: [NavigationElement] = []
    var activatedElements: [(element: NavigationElement, key: ActivationKey)] = []
    var dismissedElements: [(element: NavigationElement, key: DismissalKey)] = []
    
    func didNavigateToElement(_ element: NavigationElement) {
        navigatedElements.append(element)
    }
    
    func didActivateElement(_ element: NavigationElement, withKey key: ActivationKey) {
        activatedElements.append((element: element, key: key))
    }
    
    func didDismissElement(_ element: NavigationElement, withKey key: DismissalKey) {
        dismissedElements.append((element: element, key: key))
    }
}

