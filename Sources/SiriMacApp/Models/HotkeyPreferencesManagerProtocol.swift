import Foundation

/// Protocol for managing hotkey preferences with atomic operations
public protocol HotkeyPreferencesManagerProtocol: Sendable {
    /// Save a hotkey input to preferences
    func save(_ hotkey: HotkeyInput) async -> Bool
    
    /// Load a hotkey input from preferences
    func load() async -> HotkeyInput?
} 