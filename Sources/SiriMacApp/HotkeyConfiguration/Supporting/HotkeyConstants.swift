import Foundation
import Carbon

/// Hotkey Configuration Constants - REFACTOR PHASE Enhancement
/// Centralized configuration constants for improved maintainability and consistency
/// Extracted from implementation classes to follow DRY principles and enable easy modification
public struct HotkeyConstants {
    
    // MARK: - Performance Constants
    
    /// Maximum allowed time for hotkey validation operations
    public static let maxValidationTime: TimeInterval = 0.05 // 50ms requirement
    
    /// Maximum allowed time for conflict detection operations
    public static let maxConflictCheckTime: TimeInterval = 0.05 // 50ms requirement
    
    /// Default retry delay for failed operations (base delay for exponential backoff)
    public static let baseRetryDelay: TimeInterval = 0.1
    
    /// Maximum retry delay cap (prevents infinite exponential growth)
    public static let maxRetryDelay: TimeInterval = 1.0
    
    // MARK: - Storage Constants
    
    /// Maximum number of hotkey configurations that can be stored
    public static let maxStorageCapacity: Int = 1000
    
    /// Default number of retry attempts for failed operations
    public static let defaultMaxRetries: Int = 3
    
    // MARK: - Key Code Validation
    
    /// Valid macOS key code range for hotkey configuration
    public static let validKeyCodeRange: ClosedRange<UInt16> = 1...126
    
    /// System reserved key codes that require special handling
    public static let systemReservedKeyCodes: Set<UInt16> = [48, 49, 53, 36] // Tab, Space, Escape, Return
    
    // MARK: - UserDefaults Keys
    
    /// Primary storage key for hotkey configurations
    public static let hotkeyConfigurationsKey = "SiriMacApp.HotkeyConfigurations"
    
    /// Backup storage key for configuration recovery
    public static let backupConfigurationsKey = "SiriMacApp.HotkeyConfigurations.Backup"
    
    /// Statistics storage key for usage analytics
    public static let statisticsKey = "SiriMacApp.HotkeyPersistence.Statistics"
    
    // MARK: - System Hotkey Database
    
    /// Known macOS system hotkeys that should be avoided
    public static let systemHotkeys: Set<String> = [
        "cmd+space",          // Spotlight
        "cmd+tab",            // App Switcher
        "cmd+shift+3",        // Screenshot
        "cmd+shift+4",        // Screenshot Selection
        "cmd+shift+5",        // Screenshot Options
        "ctrl+up",            // Mission Control
        "ctrl+down",          // Application Windows
        "ctrl+left",          // Space Left
        "ctrl+right",         // Space Right
        "cmd+ctrl+q",         // Lock Screen
        "cmd+option+esc",     // Force Quit
        "cmd+shift+option+esc" // Force Quit Front App
    ]
    
    /// System hotkeys that can potentially be modified in System Preferences
    public static let modifiableSystemHotkeys: Set<String> = [
        "cmd+space", "ctrl+up", "ctrl+down", "ctrl+left", "ctrl+right"
    ]
    
    // MARK: - Error Messages
    
    /// User-friendly error messages for common validation failures
    public static let errorMessages: [HotkeyError: String] = [
        .invalidKeyCode: "The selected key is not valid for hotkey configuration. Please choose a different key.",
        .persistenceFailure: "Failed to save hotkey configuration. Please try again.",
        .activationFailure: "Failed to activate hotkey. Please check system permissions."
    ]
    
    // MARK: - Carbon Event Constants
    
    /// Carbon event signature for hotkey registration
    public static let carbonEventSignature: OSType = fourCharCode("SRMP")
    
    /// Carbon event class for keyboard events
    public static let keyboardEventClass: OSType = OSType(kEventClassKeyboard)
    
    /// Carbon event kind for hotkey pressed events
    public static let hotkeyPressedEventKind: UInt32 = UInt32(kEventHotKeyPressed)
    
    // MARK: - Analytics Constants
    
    /// Event names for analytics tracking
    public static let analyticsEvents = [
        "hotkey_configured": "Hotkey successfully configured",
        "hotkey_conflict_detected": "System or application conflict detected",
        "hotkey_validation_failed": "Hotkey validation failed",
        "hotkey_persistence_failed": "Hotkey persistence operation failed",
        "hotkey_performance_warning": "Hotkey operation exceeded performance threshold"
    ]
    
    // MARK: - Validation Rules
    
    /// Required modifier combinations for accessibility compliance
    public static let accessibilityModifierCombinations: [Set<HotkeyModifier>] = [
        [.command],
        [.command, .shift],
        [.command, .option],
        [.command, .control],
        [.command, .shift, .option],
        [.command, .shift, .control],
        [.command, .option, .control],
        [.command, .shift, .option, .control]
    ]
    
    /// Alternative modifier combinations for conflict resolution
    public static let alternativeModifierCombinations: [Set<HotkeyModifier>] = [
        [.command, .option],
        [.command, .shift],
        [.command, .control],
        [.command, .option, .shift],
        [.command, .option, .control],
        [.command, .shift, .control],
        [.command, .option, .shift, .control]
    ]
    
    /// Static wrapper for fourCharCode utility
    public static func fourCharCode(_ string: String) -> OSType {
        return fourCharCodeHelper(string)
    }
    
    /// Helper function to avoid infinite recursion
    private static func fourCharCodeHelper(_ string: String) -> OSType {
        var result: OSType = 0
        for char in string.utf8.prefix(4) {
            result = (result << 8) + OSType(char)
        }
        return result
    }
}

// MARK: - Performance Monitoring

/// Performance threshold monitoring for hotkey operations
public struct HotkeyPerformanceThresholds {
    
    /// Warning threshold for operation duration (80% of maximum)
    public static let warningThreshold: TimeInterval = HotkeyConstants.maxValidationTime * 0.8
    
    /// Critical threshold for operation duration (95% of maximum)
    public static let criticalThreshold: TimeInterval = HotkeyConstants.maxValidationTime * 0.95
    
    /// Minimum acceptable success rate for operations
    public static let minimumSuccessRate: Double = 0.95
    
    /// Maximum acceptable memory usage for hotkey storage (in MB)
    public static let maxMemoryUsage: Int = 10
}

// MARK: - Integration Constants

/// Constants for Task 4.2 Menu Customization integration preparation
public struct MenuIntegrationConstants {
    
    /// Menu action identifiers that can be customized with hotkeys
    public static let customizableMenuActions: Set<String> = [
        "show_floating_menu",
        "open_settings",
        "toggle_accessibility",
        "quick_action_1",
        "quick_action_2",
        "menu_item_1",
        "menu_item_2",
        "menu_item_3"
    ]
    
    /// Default hotkey assignments for menu items
    public static let defaultMenuHotkeys: [String: HotkeyConfiguration] = [
        "show_floating_menu": HotkeyConfiguration(
            id: "show_floating_menu",
            hotkey: HotkeyInput(keyCode: 49, modifiers: [.command, .shift]),
            action: .showFloatingMenu,
            isEnabled: true
        ),
        "open_settings": HotkeyConfiguration(
            id: "open_settings",
            hotkey: HotkeyInput(keyCode: 44, modifiers: [.command, .option]),
            action: .openSettings,
            isEnabled: true
        )
    ]
}

/// Helper to convert a 4-character string to OSType
public func fourCharCode(_ string: String) -> OSType {
    var result: OSType = 0
    for char in string.utf8.prefix(4) {
        result = (result << 8) + OSType(char)
    }
    return result
}