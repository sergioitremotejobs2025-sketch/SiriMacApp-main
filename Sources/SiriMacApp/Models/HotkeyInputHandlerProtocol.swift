import Foundation

/// Legacy/simple protocol for hotkey input handling used by older components.
/// Renamed to avoid collision with the primary `HotkeyInputHandlerProtocol`
/// declared in `HotkeyModuleInterface.swift`.
public protocol SimpleHotkeyInputHandlerProtocol: Sendable {
    /// Start capturing hotkey input
    func startCapture(completion: @escaping (HotkeyInput) -> Void)
    
    /// Stop capturing hotkey input
    func stopCapture()
    
    /// Save a hotkey input to persistent storage
    func save(_ hotkey: HotkeyInput) -> Bool
    
    /// Load a hotkey input from persistent storage
    func load() -> HotkeyInput?
    
    /// Request accessibility permissions
    func requestAccessibilityPermission() -> Bool
}