// Step 3 (BUILD_ERRORS_12_JULY_2025.md): Canonical PersistenceLoadResult definition for async safety
import Foundation

public struct PersistenceLoadResult: @unchecked Sendable {
    public let success: Bool
    public let configurations: [HotkeyConfiguration]
    public let error: HotkeyError?
    public let details: String
    public init(success: Bool, configurations: [HotkeyConfiguration], error: HotkeyError?, details: String) {
        self.success = success
        self.configurations = configurations
        self.error = error
        self.details = details
    }
} 