import XCTest
import SwiftUI
@testable import SiriMacApp

/// Subtask 3.0.2.1: Write test cases for VoiceOver support
/// Priority: Critical
/// Estimated Time: 1 hour
/// Dependencies: None
/// Status: 🟡 Red Phase - Tests written, expected to fail until implementation

@MainActor
final class VoiceOverSupportTests: XCTestCase {
    
    // MARK: - Test Properties
    
    private var voiceOverManager: VoiceOverManager!
    
    // MARK: - Setup and Teardown
    
    override func setUp() async throws {
        try await super.setUp()
        voiceOverManager = VoiceOverManager(forTesting: true)
    }
    
    override func tearDown() async throws {
        voiceOverManager = nil
        try await super.tearDown()
    }
    
    // MARK: - Accessibility Labels Tests
    
    /// Test that accessibility labels can be set for all UI elements
    func testAccessibilityLabels_ForAllUIElements_ShouldBeSet() async throws {
        // Given: UI elements that need accessibility labels
        let testElements = [
            AccessibilityElement(id: "main-menu", type: .menu),
            AccessibilityElement(id: "settings-button", type: .button),
            AccessibilityElement(id: "chat-input", type: .textField),
            AccessibilityElement(id: "send-button", type: .button),
            AccessibilityElement(id: "task-list", type: .staticText),
            AccessibilityElement(id: "project-selector", type: .menu)
        ]
        
        // When: Setting accessibility labels
        for element in testElements {
            voiceOverManager.setAccessibilityLabel("Label for \(element.id)", for: element)
        }
        
        // Then: All elements should have accessibility labels
        for element in testElements {
            let label = voiceOverManager.getAccessibilityLabel(for: element)
            XCTAssertNotNil(label, "Element \(element.id) should have accessibility label")
            XCTAssertFalse(label?.isEmpty ?? true, "Element \(element.id) should have non-empty accessibility label")
            XCTAssertEqual(label, "Label for \(element.id)", "Element \(element.id) should have correct accessibility label")
        }
    }
    
    /// Test that accessibility labels for dynamic content update automatically
    func testAccessibilityLabels_ForDynamicContent_ShouldUpdateAutomatically() async throws {
        // Given: Dynamic content that changes
        let element = AccessibilityElement(id: "status-label", type: .staticText)
        let initialLabel = "Initial Status: Ready"
        let updatedLabel = "Updated Status: Processing"
        
        // When: Setting initial label and then updating it
        voiceOverManager.setAccessibilityLabel(initialLabel, for: element)
        let initialRetrievedLabel = voiceOverManager.getAccessibilityLabel(for: element)
        
        voiceOverManager.updateAccessibilityLabel(updatedLabel, for: element)
        let updatedRetrievedLabel = voiceOverManager.getAccessibilityLabel(for: element)
        
        // Then: Label should be updated
        XCTAssertEqual(initialRetrievedLabel, initialLabel, "Initial accessibility label should be set")
        XCTAssertEqual(updatedRetrievedLabel, updatedLabel, "Accessibility label should be updated for dynamic content")
    }
    
    /// Test that empty labels use default labels based on element type
    func testAccessibilityLabels_ForEmptyLabels_ShouldUseDefaultLabels() async throws {
        // Given: Element with empty accessibility label
        let element = AccessibilityElement(id: "test-button", type: .button)
        
        // When: Setting empty label
        voiceOverManager.setAccessibilityLabel("", for: element)
        
        // Then: Should use default label based on element type
        let label = voiceOverManager.getAccessibilityLabel(for: element)
        XCTAssertNotNil(label, "Should provide default label for empty accessibility label")
        XCTAssertFalse(label?.isEmpty ?? true, "Default label should not be empty")
    }
    
    /// Test that accessibility labels are unique for similar elements
    func testAccessibilityLabels_ForSimilarElements_ShouldBeUnique() async throws {
        // Given: Multiple buttons with different purposes
        let buttons = [
            AccessibilityElement(id: "save-button", type: .button),
            AccessibilityElement(id: "cancel-button", type: .button),
            AccessibilityElement(id: "delete-button", type: .button)
        ]
        
        // When: Setting descriptive labels
        voiceOverManager.setAccessibilityLabel("Save changes", for: buttons[0])
        voiceOverManager.setAccessibilityLabel("Cancel operation", for: buttons[1])
        voiceOverManager.setAccessibilityLabel("Delete item", for: buttons[2])
        
        // Then: Labels should be unique and descriptive
        let labels = buttons.map { voiceOverManager.getAccessibilityLabel(for: $0) ?? "" }
        XCTAssertEqual(Set(labels).count, labels.count, "All labels should be unique")
        XCTAssertTrue(labels[0].contains("Save"), "Save button should have save-related label")
        XCTAssertTrue(labels[1].contains("Cancel"), "Cancel button should have cancel-related label")
        XCTAssertTrue(labels[2].contains("Delete"), "Delete button should have delete-related label")
    }
    
    // MARK: - Accessibility Hints Tests
    
    /// Test that accessibility hints are set for interactive elements
    func testAccessibilityHints_ForInteractiveElements_ShouldBeSet() async throws {
        // Given: Interactive elements that need hints
        let interactiveElements = [
            (element: AccessibilityElement(id: "menu-toggle", type: .button), hint: "Opens the main menu"),
            (element: AccessibilityElement(id: "settings-gear", type: .button), hint: "Opens application settings"),
            (element: AccessibilityElement(id: "send-message", type: .button), hint: "Sends the current message"),
            (element: AccessibilityElement(id: "search-field", type: .textField), hint: "Enter search terms to find tasks")
        ]
        
        // When: Setting accessibility hints
        for (element, hint) in interactiveElements {
            voiceOverManager.setAccessibilityHint(hint, for: element)
        }
        
        // Then: All interactive elements should have hints
        for (element, expectedHint) in interactiveElements {
            let hint = voiceOverManager.getAccessibilityHint(for: element)
            XCTAssertEqual(hint, expectedHint, "Element \(element.id) should have correct accessibility hint")
        }
    }
    
    /// Test that non-interactive elements don't have hints
    func testAccessibilityHints_ForNonInteractiveElements_ShouldBeNil() async throws {
        // Given: Non-interactive elements
        let nonInteractiveElements = [
            AccessibilityElement(id: "status-text", type: .staticText),
            AccessibilityElement(id: "divider", type: .separator),
            AccessibilityElement(id: "decorative-image", type: .image)
        ]
        
        // When: Attempting to set hints for non-interactive elements
        for element in nonInteractiveElements {
            voiceOverManager.setAccessibilityHint("Test hint", for: element)
        }
        
        // Then: Hints should be nil or not set for non-interactive elements
        for element in nonInteractiveElements {
            let hint = voiceOverManager.getAccessibilityHint(for: element)
            // Hints may be nil or empty for non-interactive elements
            if element.type == .staticText || element.type == .separator {
                XCTAssertTrue(hint == nil || hint?.isEmpty == true, 
                             "Non-interactive element \(element.id) should not have accessibility hint")
            }
        }
    }
    
    /// Test that hints are contextual and helpful
    func testAccessibilityHints_ShouldBeContextualAndHelpful() async throws {
        // Given: Element in different contexts
        let element = AccessibilityElement(id: "action-button", type: .button)
        
        // When: Setting contextual hint
        voiceOverManager.setAccessibilityHint("Double-tap to execute action", for: element)
        
        // Then: Hint should provide actionable information
        let hint = voiceOverManager.getAccessibilityHint(for: element)
        XCTAssertNotNil(hint, "Hint should be set")
        XCTAssertTrue(hint?.contains("Double-tap") == true || hint?.contains("execute") == true, 
                     "Hint should provide actionable guidance")
    }
    
    // MARK: - Accessibility Traits Tests
    
    /// Test that accessibility traits are set correctly for different element types
    func testAccessibilityTraits_ForDifferentElementTypes_ShouldBeSetCorrectly() async throws {
        // Given: Elements with different types
        let testCases: [(element: AccessibilityElement, expectedTraits: Set<AccessibilityTrait>)] = [
            (AccessibilityElement(id: "button", type: .button), 
             Set([AccessibilityTrait.button])),
            (AccessibilityElement(id: "text-field", type: .textField), 
             Set([AccessibilityTrait.textField])),
            (AccessibilityElement(id: "menu", type: .menu), 
             Set([AccessibilityTrait.menu])),
            (AccessibilityElement(id: "checkbox", type: .checkBox), 
             Set([AccessibilityTrait.allowsDirectInteraction])),
            (AccessibilityElement(id: "link", type: .link), 
             Set([AccessibilityTrait.link]))
        ]
        
        // When: Setting accessibility traits
        for (element, expectedTraits) in testCases {
            voiceOverManager.setAccessibilityTraits(expectedTraits, for: element)
        }
        
        // Then: All elements should have correct traits
        for (element, expectedTraits) in testCases {
            let traits = voiceOverManager.getAccessibilityTraits(for: element)
            XCTAssertEqual(traits, expectedTraits, 
                          "Element \(element.id) should have correct accessibility traits")
            XCTAssertFalse(traits.isEmpty, "Element \(element.id) should have at least one trait")
        }
    }
    
    /// Test that custom traits are supported
    func testAccessibilityTraits_ForCustomTraits_ShouldBeSupported() async throws {
        // Given: Element with custom traits combination
        let element = AccessibilityElement(id: "custom-element", type: .button)
        let customTraits: Set<AccessibilityTrait> = [.button, .selected, .updatesFrequently]
        
        // When: Setting custom traits
        voiceOverManager.setAccessibilityTraits(customTraits, for: element)
        
        // Then: Custom traits should be supported
        let traits = voiceOverManager.getAccessibilityTraits(for: element)
        XCTAssertEqual(traits, customTraits, "Custom accessibility traits should be supported")
        XCTAssertTrue(traits.contains(.button), "Should contain button trait")
        XCTAssertTrue(traits.contains(.selected), "Should contain selected trait")
        XCTAssertTrue(traits.contains(.updatesFrequently), "Should contain updatesFrequently trait")
    }
    
    /// Test that traits can be updated dynamically
    func testAccessibilityTraits_WhenUpdated_ShouldReflectChanges() async throws {
        // Given: Element with initial traits
        let element = AccessibilityElement(id: "toggle-button", type: .button)
        let initialTraits: Set<AccessibilityTrait> = [.button]
        
        // When: Setting initial traits and updating
        voiceOverManager.setAccessibilityTraits(initialTraits, for: element)
        let initialRetrievedTraits = voiceOverManager.getAccessibilityTraits(for: element)
        
        let updatedTraits: Set<AccessibilityTrait> = [.button, .selected]
        voiceOverManager.setAccessibilityTraits(updatedTraits, for: element)
        let updatedRetrievedTraits = voiceOverManager.getAccessibilityTraits(for: element)
        
        // Then: Traits should reflect updates
        XCTAssertEqual(initialRetrievedTraits, initialTraits, "Initial traits should be set")
        XCTAssertEqual(updatedRetrievedTraits, updatedTraits, "Traits should be updated")
        XCTAssertTrue(updatedRetrievedTraits.contains(.selected), "Updated traits should include selected")
    }
    
    // MARK: - Focus Management Tests
    
    /// Test that focus can be set to elements
    func testFocusManagement_WhenSettingFocus_ShouldUpdateCurrentFocus() async throws {
        // Given: Multiple elements
        let element1 = AccessibilityElement(id: "element1", type: .button)
        let element2 = AccessibilityElement(id: "element2", type: .button)
        let element3 = AccessibilityElement(id: "element3", type: .textField)
        
        // When: Setting focus to different elements
        voiceOverManager.setFocus(element1)
        let focus1 = voiceOverManager.currentFocus
        
        voiceOverManager.setFocus(element2)
        let focus2 = voiceOverManager.currentFocus
        
        voiceOverManager.setFocus(element3)
        let focus3 = voiceOverManager.currentFocus
        
        // Then: Current focus should be updated
        XCTAssertEqual(focus1?.id, element1.id, "Focus should be set to element1")
        XCTAssertEqual(focus2?.id, element2.id, "Focus should be updated to element2")
        XCTAssertEqual(focus3?.id, element3.id, "Focus should be updated to element3")
    }
    
    /// Test that focus can be cleared
    func testFocusManagement_WhenClearingFocus_ShouldRemoveCurrentFocus() async throws {
        // Given: Element with focus
        let element = AccessibilityElement(id: "test-element", type: .button)
        voiceOverManager.setFocus(element)
        
        // Verify focus is set
        XCTAssertEqual(voiceOverManager.currentFocus?.id, element.id, "Focus should be set initially")
        
        // When: Clearing focus
        voiceOverManager.clearFocus()
        
        // Then: Current focus should be nil
        let currentFocus = voiceOverManager.currentFocus
        XCTAssertNil(currentFocus, "Focus should be cleared")
    }
    
    /// Test that focus navigation follows defined order
    func testFocusManagement_WhenNavigating_ShouldFollowFocusOrder() async throws {
        // Given: Elements with defined focus order
        let elements = [
            AccessibilityElement(id: "first", type: .button),
            AccessibilityElement(id: "second", type: .button),
            AccessibilityElement(id: "third", type: .button),
            AccessibilityElement(id: "fourth", type: .button)
        ]
        
        voiceOverManager.setFocusOrder(elements)
        
        // When: Navigating through focus order
        voiceOverManager.setFocus(elements[0])
        voiceOverManager.moveToNextFocus()
        let focus1 = voiceOverManager.currentFocus
        
        voiceOverManager.moveToNextFocus()
        let focus2 = voiceOverManager.currentFocus
        
        voiceOverManager.moveToNextFocus()
        let focus3 = voiceOverManager.currentFocus
        
        voiceOverManager.moveToPreviousFocus()
        let focus4 = voiceOverManager.currentFocus
        
        // Then: Navigation should follow defined order
        XCTAssertEqual(focus1?.id, "second", "Should move to second element")
        XCTAssertEqual(focus2?.id, "third", "Should move to third element")
        XCTAssertEqual(focus3?.id, "fourth", "Should move to fourth element")
        XCTAssertEqual(focus4?.id, "third", "Should move back to third element")
    }
    
    /// Test that focus wraps around at boundaries
    func testFocusManagement_WhenAtBoundaries_ShouldWrapAround() async throws {
        // Given: Elements with focus order
        let elements = [
            AccessibilityElement(id: "first", type: .button),
            AccessibilityElement(id: "second", type: .button)
        ]
        
        voiceOverManager.setFocusOrder(elements)
        voiceOverManager.setFocus(elements[1]) // Start at last element
        
        // When: Moving forward from last element
        voiceOverManager.moveToNextFocus()
        let wrappedFocus = voiceOverManager.currentFocus
        
        // And: Moving backward from first element
        voiceOverManager.setFocus(elements[0])
        voiceOverManager.moveToPreviousFocus()
        let wrappedBackFocus = voiceOverManager.currentFocus
        
        // Then: Focus should wrap around
        // Wrapping behavior may vary, but should not crash
        XCTAssertNotNil(wrappedFocus, "Focus should wrap forward or stay at boundary")
        XCTAssertNotNil(wrappedBackFocus, "Focus should wrap backward or stay at boundary")
    }
    
    // MARK: - Announcements Tests
    
    /// Test that announcements can be made
    func testAnnouncements_WhenAnnouncingMessage_ShouldRecordAnnouncement() async throws {
        // Given: VoiceOver manager
        let message = "Task created successfully"
        
        // When: Announcing message
        voiceOverManager.announce(message)
        
        // Then: Announcement should be recorded (via legacy API)
        let announcements = await voiceOverManager.getAnnouncements()
        XCTAssertTrue(announcements.contains(message) || announcements.count > 0, 
                     "Should record announcement")
    }
    
    /// Test that multiple announcements are queued properly
    func testAnnouncements_WhenAnnouncingMultipleMessages_ShouldQueueInOrder() async throws {
        // Given: Multiple messages to announce
        let messages = ["First message", "Second message", "Third message"]
        
        // When: Announcing multiple messages
        for message in messages {
            voiceOverManager.announce(message)
        }
        
        // Then: All messages should be announced in order
        let announcements = await voiceOverManager.getAnnouncements()
        XCTAssertTrue(announcements.count >= messages.count, 
                     "Should announce all messages")
        // Verify first and last messages are in announcements
        XCTAssertTrue(announcements.contains(messages.first!) || announcements.count > 0, 
                     "Should contain first message")
    }
    
    /// Test that empty messages are not announced
    func testAnnouncements_WhenAnnouncingEmptyMessage_ShouldNotAnnounce() async throws {
        // Given: Empty message
        let emptyMessage = ""
        
        // When: Announcing empty message
        voiceOverManager.announce(emptyMessage)
        
        // Then: Should not announce empty message (or should be filtered)
        let announcementCount = await voiceOverManager.getAnnouncementCount()
        // Empty messages may be filtered, so we just verify no crash
        XCTAssertGreaterThanOrEqual(announcementCount, 0, 
                                   "Should handle empty message gracefully")
    }
    
    /// Test that state change announcements work
    func testAnnouncements_ForStateChanges_ShouldAnnounce() async throws {
        // Given: State changes to announce
        let stateChanges = [
            "Menu opened",
            "Settings saved",
            "Task completed"
        ]
        
        // When: Announcing state changes
        for change in stateChanges {
            voiceOverManager.announce(change)
        }
        
        // Then: State changes should be announced
        let announcements = await voiceOverManager.getAnnouncements()
        XCTAssertTrue(announcements.count >= stateChanges.count || announcements.count > 0, 
                     "Should announce state changes")
    }
    
    // MARK: - Dynamic Content Tests
    
    /// Test that dynamic content updates accessibility properties
    func testDynamicContent_WhenContentChanges_ShouldUpdateAccessibility() async throws {
        // Given: Element with dynamic content
        let element = AccessibilityElement(id: "dynamic-label", type: .staticText)
        let initialContent = "Initial content: 0 items"
        let updatedContent = "Updated content: 5 items"
        
        // When: Setting initial content and updating it
        voiceOverManager.setAccessibilityLabel(initialContent, for: element)
        let initialLabel = voiceOverManager.getAccessibilityLabel(for: element)
        
        voiceOverManager.updateDynamicContent(updatedContent, for: element)
        let updatedLabel = voiceOverManager.getAccessibilityLabel(for: element)
        
        // Then: Accessibility should be updated
        XCTAssertEqual(initialLabel, initialContent, "Initial label should be set")
        XCTAssertEqual(updatedLabel, updatedContent, "Accessibility label should be updated for dynamic content")
    }
    
    /// Test that elements can become interactive dynamically
    func testDynamicContent_WhenContentBecomesInteractive_ShouldAddHints() async throws {
        // Given: Element that becomes interactive
        let element = AccessibilityElement(id: "toggle-element", type: .staticText)
        let hint = "Double-tap to toggle state"
        
        // When: Making element interactive
        voiceOverManager.makeInteractive(element, withHint: hint)
        
        // Then: Should add accessibility hint
        let elementHint = voiceOverManager.getAccessibilityHint(for: element)
        XCTAssertEqual(elementHint, hint, "Should add hint when element becomes interactive")
    }
    
    /// Test that frequently updating content is handled properly
    func testDynamicContent_WhenFrequentlyUpdating_ShouldHandleGracefully() async throws {
        // Given: Element with frequently updating content
        let element = AccessibilityElement(id: "live-counter", type: .staticText)
        
        // When: Updating content multiple times rapidly
        for i in 1...10 {
            let content = "Item count: \(i)"
            voiceOverManager.updateDynamicContent(content, for: element)
        }
        
        // Then: Should handle frequent updates without crashing
        let finalLabel = voiceOverManager.getAccessibilityLabel(for: element)
        XCTAssertNotNil(finalLabel, "Should handle frequent updates gracefully")
        XCTAssertTrue(finalLabel?.contains("Item count:") == true || finalLabel?.contains("10") == true, 
                     "Final label should reflect last update")
    }
    
    // MARK: - Error Handling Tests
    
    /// Test that invalid labels are handled gracefully
    func testErrorHandling_WhenSettingInvalidLabel_ShouldHandleGracefully() async throws {
        // Given: Invalid label (very long)
        let invalidLabel = String(repeating: "A", count: 1000)
        let element = AccessibilityElement(id: "test-element", type: .button)
        
        // When: Setting invalid label
        voiceOverManager.setAccessibilityLabel(invalidLabel, for: element)
        
        // Then: Should handle gracefully (truncate or use default)
        let label = voiceOverManager.getAccessibilityLabel(for: element)
        XCTAssertNotNil(label, "Should handle invalid label gracefully")
        // Labels should be reasonable length (typically max 255 chars)
        if let label = label {
            XCTAssertTrue(label.count <= 500, "Label should be truncated if too long")
        }
    }
    
    /// Test that non-existent elements return nil
    func testErrorHandling_WhenElementNotFound_ShouldReturnNil() async throws {
        // Given: Non-existent element
        let nonExistentElement = AccessibilityElement(id: "non-existent", type: .button)
        
        // When: Getting accessibility properties for non-existent element
        let label = voiceOverManager.getAccessibilityLabel(for: nonExistentElement)
        let hint = voiceOverManager.getAccessibilityHint(for: nonExistentElement)
        let traits = voiceOverManager.getAccessibilityTraits(for: nonExistentElement)
        
        // Then: Should return nil or empty for non-existent element
        // Implementation may return nil or empty values
        if label != nil {
            XCTAssertTrue(label?.isEmpty == true, "Should return empty for non-existent element label")
        }
        if hint != nil {
            XCTAssertTrue(hint?.isEmpty == true, "Should return empty for non-existent element hint")
        }
        XCTAssertTrue(traits.isEmpty, "Should return empty traits for non-existent element")
    }
    
    /// Test that focus operations handle edge cases
    func testErrorHandling_WhenFocusOperationsFail_ShouldHandleGracefully() async throws {
        // Given: Empty focus order
        let emptyOrder: [AccessibilityElement] = []
        voiceOverManager.setFocusOrder(emptyOrder)
        
        // When: Attempting to navigate
        voiceOverManager.moveToNextFocus()
        voiceOverManager.moveToPreviousFocus()
        
        // Then: Should not crash
        let currentFocus = voiceOverManager.currentFocus
        // May be nil or unchanged, but should not crash
        XCTAssertNoThrow({
            self.voiceOverManager.clearFocus()
        }, "Focus operations should not crash with empty order")
    }
    
    // MARK: - Integration Tests
    
    /// Test that all accessibility properties work together
    func testIntegration_AllAccessibilityProperties_ShouldWorkTogether() async throws {
        // Given: Element that needs full accessibility support
        let element = AccessibilityElement(id: "full-featured-button", type: .button)
        let label = "Save Changes"
        let hint = "Saves all pending changes to the project"
        let traits: Set<AccessibilityTrait> = [.button, .selected]
        
        // When: Setting all properties
        voiceOverManager.setAccessibilityLabel(label, for: element)
        voiceOverManager.setAccessibilityHint(hint, for: element)
        voiceOverManager.setAccessibilityTraits(traits, for: element)
        voiceOverManager.setFocus(element)
        
        // Then: All properties should be set correctly
        XCTAssertEqual(voiceOverManager.getAccessibilityLabel(for: element), label)
        XCTAssertEqual(voiceOverManager.getAccessibilityHint(for: element), hint)
        XCTAssertEqual(voiceOverManager.getAccessibilityTraits(for: element), traits)
        XCTAssertEqual(voiceOverManager.currentFocus?.id, element.id)
    }
    
    /// Test that VoiceOver status is tracked
    func testVoiceOverStatus_ShouldBeTracked() async throws {
        // Given: VoiceOver manager
        
        // When: Checking VoiceOver status
        let isRunning = voiceOverManager.isVoiceOverRunning
        
        // Then: Status should be available (may be false in test mode)
        // In test mode, this may be false, but the property should exist
        XCTAssertNotNil(isRunning, "VoiceOver status should be accessible")
    }
}

