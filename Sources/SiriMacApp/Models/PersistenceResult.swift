import Foundation

/// Result of persistence operation
public struct PersistenceResult: Codable, Equatable, Sendable {
    public let success: Bool
    public let error: HotkeyError?
    public let configurations: [HotkeyConfiguration]
    public let details: String
    
    public init(success: Bool, error: HotkeyError? = nil, configurations: [HotkeyConfiguration] = [], details: String = "") {
        self.success = success
        self.error = error
        self.configurations = configurations
        self.details = details
    }
} 