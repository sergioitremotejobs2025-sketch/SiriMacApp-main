import Foundation

/// Represents different strategies for resolving hotkey conflicts
public enum ConflictResolution: String, CaseIterable, Codable, Sendable {
    case suggestAlternative = "suggestAlternative"
    case allowOverride = "allowOverride"
    case requireUserChoice = "requireUserChoice"
} 