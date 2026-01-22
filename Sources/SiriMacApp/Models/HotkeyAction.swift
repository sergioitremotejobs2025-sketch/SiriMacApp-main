import Foundation

/// Represents different actions that can be triggered by hotkeys
public enum HotkeyAction: String, CaseIterable, Codable, Sendable {
    case showFloatingMenu
    case toggleMenu
    case openPreferences
    case openSettings
    case toggleAccessibility
    case quickAction1
    case quickAction2
} 