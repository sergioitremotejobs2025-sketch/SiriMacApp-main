import Foundation

/// Result of hotkey validation
public struct HotkeyValidationResult: @unchecked Sendable {
    public let isValid: Bool
    public let error: HotkeyError?
    public let details: String
    
    public init(isValid: Bool, error: HotkeyError?, details: String) {
        self.isValid = isValid
        self.error = error
        self.details = details
    }
} 