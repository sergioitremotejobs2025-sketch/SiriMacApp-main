import Foundation

/// Result of hotkey configuration operation
public struct HotkeyConfigurationResult: Codable, Equatable, Sendable {
    public let isSuccess: Bool
    public let error: HotkeyError?
    
    public init(isSuccess: Bool, error: HotkeyError? = nil) {
        self.isSuccess = isSuccess
        self.error = error
    }
} 