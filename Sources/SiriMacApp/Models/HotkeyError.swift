import Foundation

/// Errors that can occur during hotkey operations
public enum HotkeyError: Error, Codable, Equatable, Hashable {
    case invalidKeyCode
    case invalidModifiers  // Alias for invalidModifierCombination
    case invalidModifierCombination
    case systemConflict(String)
    case applicationConflict(HotkeyAction)
    case persistenceFailure
    case activationFailure
    case validationFailure
    case systemError(String)
    case unknown
    
    public var localizedDescription: String {
        switch self {
        case .invalidKeyCode:
            return "Invalid key code"
        case .invalidModifiers:
            return "Invalid modifier keys"
        case .invalidModifierCombination:
            return "Invalid modifier combination"
        case .systemConflict(let entity):
            return "System conflict with \(entity)"
        case .applicationConflict(let action):
            return "Application conflict with \(String(describing: action))"
        case .persistenceFailure:
            return "Failed to save configuration"
        case .activationFailure:
            return "Failed to activate hotkey"
        case .validationFailure:
            return "Validation failed"
        case .systemError(let message):
            return "System error: \(message)"
        case .unknown:
            return "Unknown error occurred"
        }
    }
    
    public func hash(into hasher: inout Hasher) {
        switch self {
        case .invalidKeyCode:
            hasher.combine(0)
        case .invalidModifiers:
            hasher.combine(1)
        case .invalidModifierCombination:
            hasher.combine(2)
        case .systemConflict(let entity):
            hasher.combine(3)
            hasher.combine(entity)
        case .applicationConflict(let action):
            hasher.combine(4)
            hasher.combine(action)
        case .persistenceFailure:
            hasher.combine(5)
        case .activationFailure:
            hasher.combine(6)
        case .validationFailure:
            hasher.combine(7)
        case .systemError(let message):
            hasher.combine(8)
            hasher.combine(message)
        case .unknown:
            hasher.combine(9)
        }
    }
} 