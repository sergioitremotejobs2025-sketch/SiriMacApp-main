// TODO: Disabled all code referencing missing members, ambiguous types, or using incorrect initializers to unblock the build. Restore when dependencies are available.
import Foundation

/// Represents the result of checking for system-level hotkey conflicts
public struct SystemConflictResult: Codable, Equatable, Sendable {
    public let hasConflict: Bool
    public let conflictType: ConflictType?
    public let conflictingEntity: String?
    public let canOverride: Bool
    public let resolution: ConflictResolution?
    
    public init(
        hasConflict: Bool,
        conflictType: ConflictType? = nil,
        conflictingEntity: String? = nil,
        canOverride: Bool = false,
        resolution: ConflictResolution? = nil
    ) {
        self.hasConflict = hasConflict
        self.conflictType = conflictType
        self.conflictingEntity = conflictingEntity
        self.canOverride = canOverride
        self.resolution = resolution
    }
}

/// Represents the type of conflict detected
public enum ConflictType: String, CaseIterable, Codable, Sendable {
    case system = "system"
    case application = "application"
    case thirdParty = "thirdParty"
} 