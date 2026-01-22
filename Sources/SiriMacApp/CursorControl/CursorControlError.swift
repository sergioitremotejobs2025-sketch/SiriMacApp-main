import Foundation

/// Errors that can occur during Cursor control operations
public enum CursorControlError: Error, LocalizedError, Equatable, Codable {
    case applicationNotInstalled
    case applicationNotRunning
    case fileNotFound(String)
    case permissionDenied(String)
    case operationTimeout(String)
    case invalidParameter(String)
    case accessibilityError(String)
    case automationError(String)
    
    public var errorDescription: String? {
        switch self {
        case .applicationNotInstalled:
            return "Cursor application is not installed on this system"
        case .applicationNotRunning:
            return "Cursor application is not currently running"
        case .fileNotFound(let path):
            return "File not found at path: \(path)"
        case .permissionDenied(let reason):
            return "Permission denied: \(reason)"
        case .operationTimeout(let operation):
            return "Operation timed out: \(operation)"
        case .invalidParameter(let parameter):
            return "Invalid parameter: \(parameter)"
        case .accessibilityError(let message):
            return "Accessibility error: \(message)"
        case .automationError(let message):
            return "Automation error: \(message)"
        }
    }
    
    public var recoverySuggestion: String? {
        switch self {
        case .applicationNotInstalled:
            return "Please install Cursor from https://cursor.sh"
        case .applicationNotRunning:
            return "Please launch Cursor application first"
        case .fileNotFound:
            return "Please check the file path and ensure the file exists"
        case .permissionDenied:
            return "Grant Accessibility permission in System Settings > Privacy & Security > Accessibility"
        case .operationTimeout:
            return "Try the operation again or check if Cursor is responding"
        case .invalidParameter:
            return "Check the parameter value and try again"
        case .accessibilityError:
            return "Check Accessibility permissions and try again"
        case .automationError:
            return "Try the operation again or restart Cursor"
        }
    }
    
    // MARK: - Codable Support
    
    enum CodingKeys: String, CodingKey {
        case type
        case message
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let type = try container.decode(String.self, forKey: .type)
        let message = try container.decodeIfPresent(String.self, forKey: .message) ?? ""
        
        switch type {
        case "applicationNotInstalled":
            self = .applicationNotInstalled
        case "applicationNotRunning":
            self = .applicationNotRunning
        case "fileNotFound":
            self = .fileNotFound(message)
        case "permissionDenied":
            self = .permissionDenied(message)
        case "operationTimeout":
            self = .operationTimeout(message)
        case "invalidParameter":
            self = .invalidParameter(message)
        case "accessibilityError":
            self = .accessibilityError(message)
        case "automationError":
            self = .automationError(message)
        default:
            throw DecodingError.dataCorrupted(
                DecodingError.Context(
                    codingPath: decoder.codingPath,
                    debugDescription: "Unknown CursorControlError type: \(type)"
                )
            )
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        switch self {
        case .applicationNotInstalled:
            try container.encode("applicationNotInstalled", forKey: .type)
        case .applicationNotRunning:
            try container.encode("applicationNotRunning", forKey: .type)
        case .fileNotFound(let path):
            try container.encode("fileNotFound", forKey: .type)
            try container.encode(path, forKey: .message)
        case .permissionDenied(let reason):
            try container.encode("permissionDenied", forKey: .type)
            try container.encode(reason, forKey: .message)
        case .operationTimeout(let operation):
            try container.encode("operationTimeout", forKey: .type)
            try container.encode(operation, forKey: .message)
        case .invalidParameter(let parameter):
            try container.encode("invalidParameter", forKey: .type)
            try container.encode(parameter, forKey: .message)
        case .accessibilityError(let message):
            try container.encode("accessibilityError", forKey: .type)
            try container.encode(message, forKey: .message)
        case .automationError(let message):
            try container.encode("automationError", forKey: .type)
            try container.encode(message, forKey: .message)
        }
    }
}

