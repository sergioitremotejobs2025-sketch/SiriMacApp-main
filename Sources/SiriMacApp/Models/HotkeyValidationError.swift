import Foundation

/// Types of validation errors for hotkey inputs
public enum ValidationErrorType: String, CaseIterable, Sendable {
    case noModifiers = "no_modifiers"
    case invalidKeyCode = "invalid_key_code"
    case systemReserved = "system_reserved"
    case applicationConflict = "application_conflict"
    case unsafeCombination = "unsafe_combination"
    case tooManyModifiers = "too_many_modifiers"
    
    /// Human-readable error message
    public var message: String {
        switch self {
        case .noModifiers:
            return "Hotkey must include at least one modifier key (⌘, ⌥, ⌃, or ⇧)"
        case .invalidKeyCode:
            return "Invalid key code - please select a valid key"
        case .systemReserved:
            return "This combination is reserved by the system and cannot be overridden"
        case .applicationConflict:
            return "This combination conflicts with common application shortcuts"
        case .unsafeCombination:
            return "This combination may interfere with important system functions"
        case .tooManyModifiers:
            return "Too many modifier keys - maximum of 4 modifiers allowed"
        }
    }
    
    /// Detailed explanation for user guidance
    public var explanation: String {
        switch self {
        case .noModifiers:
            return "Raw key presses without modifiers can interfere with normal typing. Please add at least one modifier key (Command, Option, Control, or Shift)."
        case .invalidKeyCode:
            return "The selected key is not valid for hotkey assignment. Please choose a different key."
        case .systemReserved:
            return "This shortcut is reserved by macOS for system functions and cannot be reassigned. The system will ignore your custom hotkey."
        case .applicationConflict:
            return "This shortcut is commonly used by applications and may cause conflicts. Consider using additional modifiers or a different key."
        case .unsafeCombination:
            return "This combination controls important application or system functions. Using it may cause unexpected behavior."
        case .tooManyModifiers:
            return "Using too many modifiers makes the hotkey difficult to press. Consider using fewer modifier keys."
        }
    }
    
    /// Suggested action for resolving the error
    public var suggestedAction: String {
        switch self {
        case .noModifiers:
            return "Add a modifier key like ⌘ (Command) or ⌥ (Option)"
        case .invalidKeyCode:
            return "Select a different key from the available options"
        case .systemReserved:
            return "Choose a different key combination"
        case .applicationConflict:
            return "Add more modifiers or choose a different key"
        case .unsafeCombination:
            return "Use a safer key combination for your custom hotkey"
        case .tooManyModifiers:
            return "Remove some modifier keys to simplify the combination"
        }
    }
}

/// Validation error for hotkey inputs
public struct HotkeyValidationError: Error, Sendable {
    public let type: ValidationErrorType
    public let input: HotkeyInput
    public let message: String
    public let explanation: String
    public let suggestedAction: String
    public let conflictingApplications: [String]
    public let alternativeSuggestions: [HotkeyInput]
    
    public init(
        type: ValidationErrorType,
        input: HotkeyInput,
        conflictingApplications: [String] = [],
        alternativeSuggestions: [HotkeyInput] = []
    ) {
        self.type = type
        self.input = input
        self.message = type.message
        self.explanation = type.explanation
        self.suggestedAction = type.suggestedAction
        self.conflictingApplications = conflictingApplications
        self.alternativeSuggestions = alternativeSuggestions
    }
    
    /// Whether this error should prevent hotkey assignment
    public var isPreventing: Bool {
        switch type {
        case .noModifiers, .invalidKeyCode, .systemReserved:
            return true
        case .applicationConflict, .unsafeCombination, .tooManyModifiers:
            return false
        }
    }
    
    /// Risk level associated with this error
    public var riskLevel: RiskLevel {
        switch type {
        case .invalidKeyCode:
            return .invalid
        case .noModifiers:
            return .medium
        case .tooManyModifiers:
            return .low
        case .applicationConflict:
            return .medium
        case .unsafeCombination:
            return .high
        case .systemReserved:
            return .critical
        }
    }
}