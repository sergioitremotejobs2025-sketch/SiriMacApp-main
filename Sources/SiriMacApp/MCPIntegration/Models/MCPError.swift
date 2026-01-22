import Foundation

/// Errors that can occur during MCP operations
public enum MCPError: Error, LocalizedError, Equatable {
    case connectionFailed(String)
    case messageSerializationFailed(String)
    case unsupportedTransport(String)
    case requestTimeout(String)
    case invalidRequest(String)
    case serverError(String)
    case authenticationFailed(String)
    case permissionDenied(String)
    case resourceNotFound(String)
    case toolNotFound(String)
    case invalidParameters(String)
    
    public var errorDescription: String? {
        switch self {
        case .connectionFailed(let reason):
            return "MCP connection failed: \(reason)"
        case .messageSerializationFailed(let reason):
            return "Message serialization failed: \(reason)"
        case .unsupportedTransport(let transport):
            return "Unsupported transport type: \(transport)"
        case .requestTimeout(let operation):
            return "Request timed out: \(operation)"
        case .invalidRequest(let reason):
            return "Invalid request: \(reason)"
        case .serverError(let message):
            return "Server error: \(message)"
        case .authenticationFailed(let reason):
            return "Authentication failed: \(reason)"
        case .permissionDenied(let reason):
            return "Permission denied: \(reason)"
        case .resourceNotFound(let resource):
            return "Resource not found: \(resource)"
        case .toolNotFound(let tool):
            return "Tool not found: \(tool)"
        case .invalidParameters(let reason):
            return "Invalid parameters: \(reason)"
        }
    }
    
    public var recoverySuggestion: String? {
        switch self {
        case .connectionFailed:
            return "Check network connectivity and server availability"
        case .messageSerializationFailed:
            return "Verify message format and encoding"
        case .unsupportedTransport:
            return "Use a supported transport type (stdio, http, websocket)"
        case .requestTimeout:
            return "Retry the operation or increase timeout value"
        case .invalidRequest:
            return "Verify request format and required parameters"
        case .serverError:
            return "Check server logs and retry operation"
        case .authenticationFailed:
            return "Verify credentials and authentication configuration"
        case .permissionDenied:
            return "Check permissions and access rights"
        case .resourceNotFound:
            return "Verify resource identifier exists"
        case .toolNotFound:
            return "Verify tool name and availability"
        case .invalidParameters:
            return "Check parameter types and required fields"
        }
    }
    
    /// Error code for programmatic handling
    public var code: Int {
        switch self {
        case .connectionFailed: return 100
        case .messageSerializationFailed: return 101
        case .unsupportedTransport: return 102
        case .requestTimeout: return 103
        case .invalidRequest: return 400
        case .serverError: return 500
        case .authenticationFailed: return 401
        case .permissionDenied: return 403
        case .resourceNotFound: return 404
        case .toolNotFound: return 405
        case .invalidParameters: return 406
        }
    }
}

