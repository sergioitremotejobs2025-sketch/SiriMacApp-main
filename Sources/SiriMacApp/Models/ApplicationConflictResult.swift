import Foundation

/// Represents the result of checking for application-level hotkey conflicts
public struct ApplicationConflictResult: Codable, Equatable, Sendable {
    public let hasConflict: Bool
    public let conflictingAction: HotkeyAction?
    public let canReplace: Bool
    public let existingConfiguration: HotkeyConfiguration?
    
    public init(
        hasConflict: Bool,
        conflictingAction: HotkeyAction? = nil,
        canReplace: Bool = false,
        existingConfiguration: HotkeyConfiguration? = nil
    ) {
        self.hasConflict = hasConflict
        self.conflictingAction = conflictingAction
        self.canReplace = canReplace
        self.existingConfiguration = existingConfiguration
    }
} 