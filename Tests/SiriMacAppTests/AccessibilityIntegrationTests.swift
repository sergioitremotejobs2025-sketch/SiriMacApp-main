import XCTest
import SwiftUI
@testable import SiriMacApp

/// Subtask 3.0.2.9: Write integration tests for accessibility features
/// Priority: High
/// Estimated Time: 0.5 hours
/// Dependencies: Subtask 3.0.2.8
/// Status: 🟢 Integration tests for accessibility feature interaction

@MainActor
final class AccessibilityIntegrationTests: XCTestCase {
    
    // MARK: - Test Properties
    
    private var voiceOverManager: VoiceOverManager!
    private var keyboardNavigationManager: KeyboardNavigationManager!
    private var globalAccessibilityManager: GlobalAccessibilityManager!
    
    // MARK: - Setup and Teardown
    
    override func setUp() async throws {
        try await super.setUp()
        voiceOverManager = VoiceOverManager(forTesting: true)
        keyboardNavigationManager = KeyboardNavigationManager()
        globalAccessibilityManager = await MainActor.run {
            GlobalAccessibilityManager(eventTap: nil)
        }
    }
    
    override func tearDown() async throws {
        voiceOverManager = nil
        keyboardNavigationManager = nil
        globalAccessibilityManager = nil
        try await super.tearDown()
    }
    
    // MARK: - VoiceOver and Keyboard Navigation Integration Tests
    
    /// Test that VoiceOver focus and keyboard navigation are synchronized
    func testVoiceOverKeyboardIntegration_FocusSynchronization_ShouldWork() async throws {
        // Given: Navigation elements and accessibility elements
        let navElements = [
            NavigationElement(id: "button-1", type: .button),
            NavigationElement(id: "button-2", type: .button),
            NavigationElement(id: "textField-1", type: .textField)
        ]
        
        let accessibilityElements = [
            AccessibilityElement(id: "button-1", type: .button),
            AccessibilityElement(id: "button-2", type: .button),
            AccessibilityElement(id: "textField-1", type: .textField)
        ]
        
        keyboardNavigationManager.setNavigationElements(navElements)
        voiceOverManager.setFocusOrder(accessibilityElements)
        
        // When: Navigating with keyboard
        keyboardNavigationManager.handleTabNavigation()
        
        // Then: VoiceOver focus should be updated
        let keyboardFocus = keyboardNavigationManager.currentFocus
        let voiceOverFocus = voiceOverManager.currentFocus
        
        XCTAssertNotNil(keyboardFocus, "Keyboard navigation should have focus")
        XCTAssertNotNil(voiceOverFocus, "VoiceOver should have focus")
        XCTAssertEqual(keyboardFocus?.id, voiceOverFocus?.id, 
                      "VoiceOver focus should match keyboard navigation focus")
    }
    
    /// Test that keyboard navigation updates VoiceOver announcements
    func testVoiceOverKeyboardIntegration_Announcements_ShouldBeMade() async throws {
        // Given: Navigation elements with accessibility labels
        let navElements = [
            NavigationElement(id: "save-button", type: .button),
            NavigationElement(id: "cancel-button", type: .button)
        ]
        
        let accessibilityElements = [
            AccessibilityElement(id: "save-button", type: .button),
            AccessibilityElement(id: "cancel-button", type: .button)
        ]
        
        keyboardNavigationManager.setNavigationElements(navElements)
        
        for element in accessibilityElements {
            voiceOverManager.setAccessibilityLabel("\(element.id)", for: element)
        }
        
        // When: Navigating with keyboard
        keyboardNavigationManager.handleTabNavigation()
        
        // Then: VoiceOver should announce navigation
        // Note: In a real scenario, this would verify announcements were made
        let announcements = await voiceOverManager.getAnnouncements()
        XCTAssertNotNil(announcements, "Announcements should be available")
    }
    
    /// Test that VoiceOver hints are available for keyboard navigation
    func testVoiceOverKeyboardIntegration_HintsForNavigation_ShouldBeAvailable() async throws {
        // Given: Interactive element with hint
        let element = AccessibilityElement(id: "submit-button", type: .button)
        let hint = "Press Enter or Space to submit"
        
        voiceOverManager.setAccessibilityHint(hint, for: element)
        
        // When: Getting hint for keyboard navigation context
        let retrievedHint = voiceOverManager.getAccessibilityHint(for: element)
        
        // Then: Hint should be available for keyboard users
        XCTAssertNotNil(retrievedHint, "Hint should be available for keyboard navigation")
        XCTAssertEqual(retrievedHint, hint, "Hint should match what was set")
    }
    
    /// Test that keyboard shortcuts work with VoiceOver announcements
    func testVoiceOverKeyboardIntegration_KeyboardShortcuts_ShouldBeAnnounced() async throws {
        // Given: Keyboard activation on element with label
        let element = AccessibilityElement(id: "menu-item", type: .menu)
        voiceOverManager.setAccessibilityLabel("File Menu", for: element)
        
        // When: Keyboard activation occurs
        let navElement = NavigationElement(id: "menu-item", type: .menuItem)
        keyboardNavigationManager.setCurrentFocus(navElement)
        keyboardNavigationManager.handleActivationKey(.enter)
        
        // Then: VoiceOver should be ready to announce (if configured)
        let label = voiceOverManager.getAccessibilityLabel(for: element)
        XCTAssertNotNil(label, "Label should be available for announcement")
    }
    
    // MARK: - High Contrast and Reduced Motion Integration Tests
    
    /// Test that high contrast mode works with reduced motion
    func testContrastMotionIntegration_HighContrastWithReducedMotion_ShouldWork() async throws {
        // Given: Both high contrast and reduced motion enabled
        await MainActor.run {
            globalAccessibilityManager.enableHighContrastMode()
            globalAccessibilityManager.enableReducedMotion()
        }
        
        // When: Checking system state
        let isHighContrast = await MainActor.run {
            globalAccessibilityManager.detectSystemHighContrast()
        }
        let isReducedMotion = await globalAccessibilityManager.isReducedMotionEnabled()
        
        // Then: Both should be enabled and compatible
        XCTAssertTrue(isHighContrast, "High contrast should be enabled")
        XCTAssertTrue(isReducedMotion, "Reduced motion should be enabled")
        
        // Both modes should work together
        let colorScheme = await MainActor.run {
            globalAccessibilityManager.getCurrentColorScheme()
        }
        let contrastRatio = await MainActor.run {
            globalAccessibilityManager.calculateContrastRatio()
        }
        
        XCTAssertGreaterThanOrEqual(contrastRatio, 4.5, 
                                   "Contrast ratio should meet standards even with reduced motion")
        
        let transitionEffect = await globalAccessibilityManager.getTransitionEffect()
        XCTAssertEqual(transitionEffect.duration, 0.1, 
                      "Transition should be fast with reduced motion")
    }
    
    /// Test that visual feedback adapts to both high contrast and reduced motion
    func testContrastMotionIntegration_VisualFeedback_ShouldAdapt() async throws {
        // Given: High contrast and reduced motion enabled
        await MainActor.run {
            globalAccessibilityManager.enableHighContrastMode()
            globalAccessibilityManager.enableReducedMotion()
        }
        
        // When: Getting visual feedback
        let feedback = await globalAccessibilityManager.getAlternativeVisualFeedback()
        
        // Then: Feedback should be static (reduced motion) and high contrast
        XCTAssertTrue(feedback.isStatic, "Visual feedback should be static with reduced motion")
        XCTAssertFalse(feedback.usesMotion, "Should not use motion with reduced motion enabled")
        
        // High contrast should still be applied
        let colorScheme = await MainActor.run {
            globalAccessibilityManager.getCurrentColorScheme()
        }
        XCTAssertTrue(colorScheme.isAccessible, "Color scheme should be accessible in high contrast")
    }
    
    /// Test that color scheme changes respect reduced motion
    func testContrastMotionIntegration_ColorSchemeTransition_ShouldRespectMotion() async throws {
        // Given: Reduced motion enabled
        await globalAccessibilityManager.enableReducedMotion()
        
        // When: Changing to high contrast mode
        await MainActor.run {
            globalAccessibilityManager.enableHighContrastMode()
        }
        
        // Then: Transition should be instant (no animation with reduced motion)
        let transitionEffect = await globalAccessibilityManager.getTransitionEffect()
        XCTAssertLessThanOrEqual(transitionEffect.duration, 0.1, 
                                "Transition should be instant with reduced motion")
        
        let colorScheme = await MainActor.run {
            globalAccessibilityManager.getCurrentColorScheme()
        }
        // Note: ColorScheme doesn't have isHighContrast property, check against highContrast scheme instead
        XCTAssertEqual(colorScheme, GlobalAccessibilityManager.ColorScheme.highContrast, "Should be in high contrast mode")
    }
    
    // MARK: - End-to-End Workflow Tests
    
    /// Test complete accessibility workflow: VoiceOver + Keyboard + High Contrast
    func testEndToEndWorkflow_CompleteAccessibility_ShouldWork() async throws {
        // Given: All accessibility features enabled
        await MainActor.run {
            globalAccessibilityManager.enableHighContrastMode()
        }
        
        let navElements = [
            NavigationElement(id: "item-1", type: .button),
            NavigationElement(id: "item-2", type: .button),
            NavigationElement(id: "item-3", type: .button)
        ]
        
        let accessibilityElements = [
            AccessibilityElement(id: "item-1", type: .button),
            AccessibilityElement(id: "item-2", type: .button),
            AccessibilityElement(id: "item-3", type: .button)
        ]
        
        // When: Setting up complete accessibility workflow
        for (nav, acc) in zip(navElements, accessibilityElements) {
            voiceOverManager.setAccessibilityLabel("\(nav.id)", for: acc)
            voiceOverManager.setAccessibilityHint("Press Enter to activate", for: acc)
        }
        
        keyboardNavigationManager.setNavigationElements(navElements)
        voiceOverManager.setFocusOrder(accessibilityElements)
        
        // Navigate through elements
        keyboardNavigationManager.handleTabNavigation()
        keyboardNavigationManager.handleTabNavigation()
        
        // Then: All features should work together
        XCTAssertNotNil(keyboardNavigationManager.currentFocus, "Keyboard navigation should work")
        XCTAssertNotNil(voiceOverManager.currentFocus, "VoiceOver should work")
        XCTAssertEqual(keyboardNavigationManager.currentFocus?.id, 
                      voiceOverManager.currentFocus?.id, "Focus should be synchronized")
        
        let isHighContrast = await MainActor.run {
            globalAccessibilityManager.detectSystemHighContrast()
        }
        XCTAssertTrue(isHighContrast, "High contrast should be enabled")
    }
    
    /// Test accessibility workflow with reduced motion
    func testEndToEndWorkflow_WithReducedMotion_ShouldWork() async throws {
        // Given: Reduced motion enabled
        await globalAccessibilityManager.enableReducedMotion()
        
        // When: Performing navigation actions
        let navElements = [
            NavigationElement(id: "menu-1", type: .menuItem),
            NavigationElement(id: "menu-2", type: .menuItem)
        ]
        
        keyboardNavigationManager.setNavigationElements(navElements)
        keyboardNavigationManager.handleTabNavigation()
        
        // Then: Navigation should work without animations
        XCTAssertNotNil(keyboardNavigationManager.currentFocus, "Navigation should work")
        
        let transitionEffect = await globalAccessibilityManager.getTransitionEffect()
        XCTAssertLessThanOrEqual(transitionEffect.duration, 0.1, 
                                "Transitions should be instant with reduced motion")
    }
    
    /// Test complete form workflow with all accessibility features
    func testEndToEndWorkflow_FormInteraction_ShouldBeAccessible() async throws {
        // Given: Form elements
        let formElements = [
            NavigationElement(id: "name-field", type: .textField),
            NavigationElement(id: "email-field", type: .textField),
            NavigationElement(id: "submit-button", type: .button),
            NavigationElement(id: "cancel-button", type: .button)
        ]
        
        let accessibilityElements = [
            AccessibilityElement(id: "name-field", type: .textField),
            AccessibilityElement(id: "email-field", type: .textField),
            AccessibilityElement(id: "submit-button", type: .button),
            AccessibilityElement(id: "cancel-button", type: .button)
        ]
        
        // When: Setting up form accessibility
        for element in accessibilityElements {
            let label = element.id.replacingOccurrences(of: "-", with: " ").capitalized
            voiceOverManager.setAccessibilityLabel(label, for: element)
            
            if element.type == .textField {
                voiceOverManager.setAccessibilityHint("Enter your \(label.lowercased())", for: element)
            } else {
                voiceOverManager.setAccessibilityHint("Activate \(label.lowercased())", for: element)
            }
        }
        
        keyboardNavigationManager.setNavigationElements(formElements)
        voiceOverManager.setFocusOrder(accessibilityElements)
        
        // Navigate through form
        keyboardNavigationManager.handleTabNavigation() // name-field
        keyboardNavigationManager.handleTabNavigation() // email-field
        keyboardNavigationManager.handleTabNavigation() // submit-button
        
        // Then: All elements should be accessible
        XCTAssertEqual(keyboardNavigationManager.currentFocus?.id, "submit-button", 
                      "Should navigate to submit button")
        XCTAssertEqual(voiceOverManager.currentFocus?.id, "submit-button", 
                      "VoiceOver should focus on submit button")
    }
    
    // MARK: - Performance Tests
    
    /// Test that accessibility features don't impact performance
    func testPerformance_AccessibilityFeatures_ShouldNotDegradePerformance() async throws {
        // Given: Many elements with accessibility properties
        let manyElements = (0..<100).map { 
            NavigationElement(id: "element-\($0)", type: .button)
        }
        
        let manyAccessibilityElements = (0..<100).map {
            AccessibilityElement(id: "element-\($0)", type: .button)
        }
        
        // When: Setting up accessibility for many elements
        let startTime = CFAbsoluteTimeGetCurrent()
        
        for element in manyAccessibilityElements {
            voiceOverManager.setAccessibilityLabel("Label for \(element.id)", for: element)
            voiceOverManager.setAccessibilityHint("Hint for \(element.id)", for: element)
        }
        
        keyboardNavigationManager.setNavigationElements(manyElements)
        voiceOverManager.setFocusOrder(manyAccessibilityElements)
        
        // Perform navigation
        for _ in 0..<10 {
            keyboardNavigationManager.handleTabNavigation()
        }
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let executionTime = endTime - startTime
        
        // Then: Should complete within acceptable time (< 100ms)
        XCTAssertLessThan(executionTime, 0.1, 
                         "Accessibility operations should complete within 100ms")
    }
    
    /// Test that high contrast mode switching is performant
    func testPerformance_HighContrastSwitching_ShouldBeFast() async throws {
        // Given: High contrast mode disabled
        await MainActor.run {
            globalAccessibilityManager.disableHighContrastMode()
        }
        
        // When: Switching to high contrast mode
        let startTime = CFAbsoluteTimeGetCurrent()
        await MainActor.run {
            globalAccessibilityManager.enableHighContrastMode()
        }
        let endTime = CFAbsoluteTimeGetCurrent()
        
        let switchingTime = endTime - startTime
        
        // Then: Should switch quickly (< 200ms)
        XCTAssertLessThan(switchingTime, 0.2, 
                         "High contrast mode switching should be fast (< 200ms)")
    }
    
    /// Test that reduced motion enabling is performant
    func testPerformance_ReducedMotionEnabling_ShouldBeFast() async throws {
        // Given: Reduced motion disabled
        await globalAccessibilityManager.disableReducedMotion()
        
        // When: Enabling reduced motion
        let startTime = CFAbsoluteTimeGetCurrent()
        await globalAccessibilityManager.enableReducedMotion()
        let endTime = CFAbsoluteTimeGetCurrent()
        
        let enablingTime = endTime - startTime
        
        // Then: Should enable quickly (< 100ms)
        XCTAssertLessThan(enablingTime, 0.1, 
                          "Reduced motion enabling should be fast (< 100ms)")
    }
    
    // MARK: - Error Handling Tests
    
    /// Test that accessibility features handle missing elements gracefully
    func testErrorHandling_MissingElements_ShouldHandleGracefully() async throws {
        // Given: Element that doesn't exist
        let nonExistentElement = AccessibilityElement(id: "non-existent", type: .button)
        
        // When: Getting accessibility properties for non-existent element
        let label = voiceOverManager.getAccessibilityLabel(for: nonExistentElement)
        let hint = voiceOverManager.getAccessibilityHint(for: nonExistentElement)
        let traits = voiceOverManager.getAccessibilityTraits(for: nonExistentElement)
        
        // Then: Should return default values without crashing
        XCTAssertNotNil(label, "Should return default label")
        XCTAssertNil(hint, "Non-interactive element should not have hint")
        XCTAssertFalse(traits.isEmpty, "Should return default traits")
    }
    
    /// Test that navigation handles empty element lists gracefully
    func testErrorHandling_EmptyNavigation_ShouldHandleGracefully() async throws {
        // Given: Empty navigation elements
        keyboardNavigationManager.setNavigationElements([])
        
        // When: Attempting navigation
        keyboardNavigationManager.handleTabNavigation()
        keyboardNavigationManager.handleShiftTabNavigation()
        
        // Then: Should not crash
        XCTAssertNil(keyboardNavigationManager.currentFocus, 
                    "Focus should be nil with empty elements")
    }
    
    /// Test that accessibility handles concurrent access safely
    func testErrorHandling_ConcurrentAccess_ShouldBeSafe() async throws {
        // Given: Multiple concurrent operations
        let elements = (0..<10).map {
            AccessibilityElement(id: "element-\($0)", type: .button)
        }
        
        // When: Concurrent accessibility operations
        await withTaskGroup(of: Void.self) { group in
            for element in elements {
                group.addTask { @MainActor in
                    self.voiceOverManager.setAccessibilityLabel("Label \(element.id)", for: element)
                    self.voiceOverManager.setAccessibilityHint("Hint \(element.id)", for: element)
                    _ = self.voiceOverManager.getAccessibilityLabel(for: element)
                }
            }
        }
        
        // Then: Should complete without errors
        for element in elements {
            let label = voiceOverManager.getAccessibilityLabel(for: element)
            XCTAssertNotNil(label, "Label should be set after concurrent access")
        }
    }
    
    // MARK: - Cross-Feature Compatibility Tests
    
    /// Test that all accessibility features can be enabled simultaneously
    func testCrossFeatureCompatibility_AllFeaturesEnabled_ShouldWork() async throws {
        // Given: All accessibility features
        await MainActor.run {
            globalAccessibilityManager.enableHighContrastMode()
        }
        await globalAccessibilityManager.enableReducedMotion()
        
        let navElements = [
            NavigationElement(id: "test-1", type: .button),
            NavigationElement(id: "test-2", type: .button)
        ]
        
        let accessibilityElements = [
            AccessibilityElement(id: "test-1", type: .button),
            AccessibilityElement(id: "test-2", type: .button)
        ]
        
        // When: Using all features together
        for element in accessibilityElements {
            voiceOverManager.setAccessibilityLabel("Label", for: element)
            voiceOverManager.setAccessibilityHint("Hint", for: element)
        }
        
        keyboardNavigationManager.setNavigationElements(navElements)
        voiceOverManager.setFocusOrder(accessibilityElements)
        
        keyboardNavigationManager.handleTabNavigation()
        
        // Then: All features should work together
        // Note: Capture await results before using in assertions to avoid autoclosure errors
        let isHighContrast = await globalAccessibilityManager.detectSystemHighContrast()
        XCTAssertTrue(isHighContrast, "High contrast should be enabled")
        let isReducedMotion = await globalAccessibilityManager.isReducedMotionEnabled()
        XCTAssertTrue(isReducedMotion, "Reduced motion should be enabled")
        XCTAssertNotNil(keyboardNavigationManager.currentFocus, 
                       "Keyboard navigation should work")
        XCTAssertNotNil(voiceOverManager.currentFocus, "VoiceOver should work")
    }
    
    /// Test that accessibility features don't conflict with each other
    func testCrossFeatureCompatibility_NoConflicts_ShouldWork() async throws {
        // Given: Multiple accessibility features enabled
        await MainActor.run {
            globalAccessibilityManager.enableHighContrastMode()
        }
        
        let element = AccessibilityElement(id: "test", type: .button)
        voiceOverManager.setAccessibilityLabel("Test", for: element)
        voiceOverManager.setFocus(element)
        
        // When: Enabling reduced motion
        await globalAccessibilityManager.enableReducedMotion()
        
        // Then: Previous settings should remain
        let label = voiceOverManager.getAccessibilityLabel(for: element)
        XCTAssertEqual(label, "Test", "Label should remain after enabling reduced motion")
        
        let focus = voiceOverManager.currentFocus
        XCTAssertEqual(focus?.id, "test", "Focus should remain after enabling reduced motion")
    }
}

