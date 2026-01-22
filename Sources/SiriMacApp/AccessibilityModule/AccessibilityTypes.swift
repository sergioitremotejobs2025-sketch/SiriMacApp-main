import SwiftUI
import Foundation

// MARK: - Navigation Element

public struct NavigationElement: Identifiable, Equatable {
    public let id: String
    public let type: NavigationElementType
    public let isEnabled: Bool
    
    public init(id: String, type: NavigationElementType, isEnabled: Bool = true) {
        self.id = id
        self.type = type
        self.isEnabled = isEnabled
    }
}

public enum NavigationElementType: String, CaseIterable {
    case menuItem = "menuItem"
    case button = "button"
    case dialog = "dialog"
    case textField = "textField"
    case menu = "menu"
}

// MARK: - Accessibility Element

public struct AccessibilityElement: Identifiable, Equatable {
    public let id: String
    public let type: AccessibilityElementType
    
    public init(id: String, type: AccessibilityElementType) {
        self.id = id
        self.type = type
    }
}

public enum AccessibilityElementType: String, CaseIterable {
    case menu = "menu"
    case button = "button"
    case textField = "textField"
    case label = "label"
    case image = "image"
    case link = "link"
    case checkBox = "checkBox"
    case staticText = "staticText"
    case separator = "separator"
}

// MARK: - Accessibility Trait

public enum AccessibilityTrait: String, CaseIterable, Hashable {
    case button = "button"
    case textField = "textField"
    case menu = "menu"
    case selected = "selected"
    case updatesFrequently = "updatesFrequently"
    case allowsDirectInteraction = "allowsDirectInteraction"
    case causesPageTurn = "causesPageTurn"
    case header = "header"
    case image = "image"
    case keyboardKey = "keyboardKey"
    case link = "link"
    case none = "none"
    case notEnabled = "notEnabled"
    case playsSound = "playsSound"
    case searchField = "searchField"
    case startsMediaSession = "startsMediaSession"
    case staticText = "staticText"
    case summaryElement = "summaryElement"
    case tabBar = "tabBar"
}

// MARK: - Test Color Scheme

public struct TestColorScheme: Equatable {
    public let background: Color
    public let foreground: Color
    public let accent: Color
    
    public init(background: Color, foreground: Color, accent: Color) {
        self.background = background
        self.foreground = foreground
        self.accent = accent
    }
}

// MARK: - Test View

public class TestView: NSView {
    public var accessibilityLabel: String?
    public var accessibilityHint: String?
    public var accessibilityTraits: Set<AccessibilityTrait> = []
    
    public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
    }
    
    required init?(coder: NSCoder) {
        super.init(coder: coder)
    }
    
    public func setAccessibilityLabel(_ label: String) {
        self.accessibilityLabel = label
    }
    
    public func setAccessibilityHint(_ hint: String) {
        self.accessibilityHint = hint
    }
    
    public func setAccessibilityTraits(_ traits: Set<AccessibilityTrait>) {
        self.accessibilityTraits = traits
    }
}

// MARK: - Navigation Direction

public enum NavigationDirection: String, CaseIterable {
    case up = "up"
    case down = "down"
    case left = "left"
    case right = "right"
}

// MARK: - Activation Key

public enum ActivationKey: String, CaseIterable {
    case enter = "enter"
    case space = "space"
    case returnKey = "return"
}

// MARK: - Dismissal Key

public enum DismissalKey: String, CaseIterable {
    case escape = "escape"
    case tab = "tab"
}

// MARK: - Menu State

public enum MenuState: String, CaseIterable {
    case visible = "visible"
    case hidden = "hidden"
} 