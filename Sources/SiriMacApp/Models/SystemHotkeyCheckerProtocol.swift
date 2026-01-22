import Foundation

/// Protocol for checking system hotkey conflicts
public protocol SystemHotkeyCheckerProtocol: Sendable {
    /// Check if a hotkey conflicts with system hotkeys
    func checkSystemConflict(for hotkey: HotkeyInput) async -> Bool
    
    /// Get all system hotkeys
    func getAllSystemHotkeys() async -> [String]
} 