import Foundation

/// Represents a change to a hotkey configuration
public struct HotkeyConfigurationChange: Codable, Equatable {
    public let configurationId: String
    public let changeType: HotkeyConfigurationChangeType
    public let oldValue: AnyCodable?
    public let newValue: AnyCodable?
    public let timestamp: Date
    
    public init(configurationId: String, changeType: HotkeyConfigurationChangeType, oldValue: AnyCodable?, newValue: AnyCodable?, timestamp: Date) {
        self.configurationId = configurationId
        self.changeType = changeType
        self.oldValue = oldValue
        self.newValue = newValue
        self.timestamp = timestamp
    }
}

/// Enum representing the type of change in a hotkey configuration
public enum HotkeyConfigurationChangeType: String, Codable {
    case hotkey
    case action
    case enabled
}

/// Type-erased Codable wrapper for oldValue/newValue
public struct AnyCodable: Codable, Equatable {
    public let value: Any
    
    public init<T: Codable & Equatable>(_ value: T) {
        self.value = value
    }
    
    public static func == (lhs: AnyCodable, rhs: AnyCodable) -> Bool {
        // Fallback: compare string representations for test purposes
        return String(describing: lhs.value) == String(describing: rhs.value)
    }
    
    public func encode(to encoder: Encoder) throws {
        // Not implemented: for test/mocking only
        throw EncodingError.invalidValue(value, EncodingError.Context(codingPath: encoder.codingPath, debugDescription: "AnyCodable encoding not implemented"))
    }
    public init(from decoder: Decoder) throws {
        // Not implemented: for test/mocking only
        self.value = "(decoding not implemented)"
    }
} 