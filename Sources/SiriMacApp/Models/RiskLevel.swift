import Foundation

/// Risk levels for hotkey validation
/// Used to categorize the potential impact of using specific hotkey combinations
public enum RiskLevel: Int, CaseIterable, Sendable {
    case invalid = 0
    case low = 1
    case medium = 2
    case high = 3
    case critical = 4
    
    /// Human-readable description of the risk level
    public var description: String {
        switch self {
        case .invalid:
            return "Invalid hotkey combination"
        case .low:
            return "Safe to use - unlikely to cause conflicts"
        case .medium:
            return "May conflict with some applications"
        case .high:
            return "Likely to interfere with system or app functions"
        case .critical:
            return "Reserved by system - will not work as intended"
        }
    }
    
    /// Color code for UI representation
    public var color: String {
        switch self {
        case .invalid:
            return "gray"
        case .low:
            return "green"
        case .medium:
            return "yellow"
        case .high:
            return "orange"
        case .critical:
            return "red"
        }
    }
    
    /// Icon for UI representation
    public var icon: String {
        switch self {
        case .invalid:
            return "xmark.circle"
        case .low:
            return "checkmark.circle"
        case .medium:
            return "exclamationmark.triangle"
        case .high:
            return "exclamationmark.triangle.fill"
        case .critical:
            return "stop.circle.fill"
        }
    }
    
    /// Whether this risk level should block hotkey assignment
    public var shouldBlockAssignment: Bool {
        switch self {
        case .invalid, .critical:
            return true
        case .low, .medium, .high:
            return false
        }
    }
}