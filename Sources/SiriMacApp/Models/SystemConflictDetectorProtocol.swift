import Foundation

/// Protocol for detecting and managing hotkey conflicts with the system and other applications
public protocol SystemConflictDetectorProtocol {
    /// Check for system-level conflicts with the given hotkey configuration
    func checkSystemConflict(for configuration: HotkeyConfiguration) async -> SystemConflictResult
    
    /// Check for application-level conflicts with the given hotkey configuration
    func checkApplicationConflict(for configuration: HotkeyConfiguration) async -> ApplicationConflictResult
    
    /// Get all system hotkeys that are currently registered
    func getAllSystemHotkeys() async -> [String]
    
    /// Get all application hotkeys that are currently registered
    func getAllApplicationHotkeys() async -> [HotkeyAction: HotkeyConfiguration]
    
    /// Suggest an alternative hotkey configuration to avoid conflicts
    func suggestAlternativeHotkey(for configuration: HotkeyConfiguration) async -> HotkeyConfiguration?
} 