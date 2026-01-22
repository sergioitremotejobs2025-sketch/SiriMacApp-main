import Foundation
import SwiftUI
import XCTest
@testable import SiriMacApp

// MARK: - Test-Specific Types

// MARK: - Delegate Protocols

/// Protocol for contrast management delegates
protocol ContrastDelegate: AnyObject {
    func contrastModeChanged(_ isEnabled: Bool)
    func colorSchemeAdapted(_ colorScheme: ColorScheme)
    func visualIndicatorsEnhanced(for element: Any)
}

/// Protocol for motion management delegates
protocol MotionDelegate: AnyObject {
    func motionPreferenceChanged(_ isReduced: Bool)
    func alternativeAnimationRequested(_ animation: Animation)
    func animationApplied(_ animation: Animation, to element: Any)
}

/// Protocol for navigation management delegates
protocol NavigationDelegate: AnyObject {
    func activateElement(_ element: NavigationElement)
    func dismissElement(_ element: NavigationElement)
    func focusChanged(to element: NavigationElement)
    func shortcutTriggered(_ shortcut: SwiftUI.KeyboardShortcut, for element: NavigationElement)
    func triggerShortcut(_ shortcut: SwiftUI.KeyboardShortcut)
}

// MARK: - Supporting Types

/// Configuration for accessibility testing
struct AccessibilityTestConfiguration {
    let enableVoiceOver: Bool
    let enableHighContrast: Bool
    let enableReducedMotion: Bool
    let enableKeyboardNavigation: Bool
    
    static let `default` = AccessibilityTestConfiguration(
        enableVoiceOver: false,
        enableHighContrast: false,
        enableReducedMotion: false,
        enableKeyboardNavigation: true
    )
    
    static let allEnabled = AccessibilityTestConfiguration(
        enableVoiceOver: true,
        enableHighContrast: true,
        enableReducedMotion: true,
        enableKeyboardNavigation: true
    )
}

// MARK: - Test Utilities

/// Utility class for creating test data
class TestDataFactory {
    
    /// Create a list of navigation elements for testing
    static func createNavigationElements(count: Int, type: NavigationElementType = .button) -> [NavigationElement] {
        return (0..<count).map { index in
            NavigationElement(
                id: "element-\(index)",
                type: type,
                isEnabled: true
            )
        }
    }
    
    /// Create a mixed list of navigation elements
    static func createMixedNavigationElements() -> [NavigationElement] {
        return [
            NavigationElement(id: "button-1", type: .button, isEnabled: true),
            NavigationElement(id: "textfield-1", type: .textField, isEnabled: true),
            NavigationElement(id: "menuitem-1", type: .menuItem, isEnabled: true),
            NavigationElement(id: "dialog-1", type: .dialog, isEnabled: true),
            NavigationElement(id: "button-2", type: .button, isEnabled: false)
        ]
    }
    
    /// Create test accessibility configuration
    static func createAccessibilityConfiguration(
        voiceOver: Bool = false,
        highContrast: Bool = false,
        reducedMotion: Bool = false,
        keyboardNavigation: Bool = true
    ) -> AccessibilityTestConfiguration {
        return AccessibilityTestConfiguration(
            enableVoiceOver: voiceOver,
            enableHighContrast: highContrast,
            enableReducedMotion: reducedMotion,
            enableKeyboardNavigation: keyboardNavigation
        )
    }
}

// MARK: - Test Assertions

/// Custom assertions for accessibility testing
extension XCTestCase {
    
    /// Assert that a navigation element has the expected properties
    func XCTAssertNavigationElement(
        _ element: NavigationElement,
        hasId id: String,
        hasType type: NavigationElementType,
        isEnabled: Bool,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(element.id, id, "Navigation element should have correct ID", file: file, line: line)
        XCTAssertEqual(element.type, type, "Navigation element should have correct type", file: file, line: line)
        XCTAssertEqual(element.isEnabled, isEnabled, "Navigation element should have correct enabled state", file: file, line: line)
    }
    
    /// Assert that accessibility compliance result indicates compliance
    func XCTAssertAccessibilityCompliant(
        _ result: AccessibilityComplianceResult,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertTrue(result.overallCompliance, "Accessibility should be compliant", file: file, line: line)
        XCTAssertTrue(result.voiceOverCompliance.isCompliant, "VoiceOver should be compliant", file: file, line: line)
        XCTAssertTrue(result.keyboardNavigationCompliance.isCompliant, "Keyboard navigation should be compliant", file: file, line: line)
        XCTAssertTrue(result.visualAccessibilityCompliance.isCompliant, "Visual accessibility should be compliant", file: file, line: line)
        XCTAssertTrue(result.reducedMotionCompliance.isCompliant, "Reduced motion should be compliant", file: file, line: line)
        XCTAssertTrue(result.recommendations.isEmpty, "No accessibility issues should be present", file: file, line: line)
    }
    
    /// Assert that accessibility state matches expected values
    func XCTAssertAccessibilityState(
        _ state: GlobalAccessibilityManager.AccessibilityState,
        isEnabled: Bool,
        isHighContrastEnabled: Bool,
        isReducedMotionEnabled: Bool,
        areAnimationsEnabled: Bool,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        XCTAssertEqual(state.isEnabled, isEnabled, "Accessibility enabled state should match", file: file, line: line)
        XCTAssertEqual(state.isHighContrastEnabled, isHighContrastEnabled, "High contrast state should match", file: file, line: line)
        XCTAssertEqual(state.isReducedMotionEnabled, isReducedMotionEnabled, "Reduced motion state should match", file: file, line: line)
        XCTAssertEqual(state.areAnimationsEnabled, areAnimationsEnabled, "Animations state should match", file: file, line: line)
    }
}
