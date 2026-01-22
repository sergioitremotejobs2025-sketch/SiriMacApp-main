import Foundation

/// Protocol for MCP transport implementations
public protocol MCPTransport: AnyObject {
    /// Transport type
    var transportType: MCPTransportType { get }
    
    /// Connect the transport
    func connect() async throws
    
    /// Disconnect the transport
    func disconnect() async
    
    /// Send a request and wait for response
    func sendRequest(_ request: MCPRequest) async throws -> MCPResponse
    
    /// Send a notification (no response)
    func sendNotification(_ notification: MCPNotification) async throws
    
    /// Check if transport is connected
    var isConnected: Bool { get }
}

/// Protocol for transport that can handle incoming messages
public protocol MCPBidirectionalTransport: MCPTransport {
    /// Handle incoming requests (with optional client identifier for rate limiting)
    var requestHandler: ((MCPRequest, String) async throws -> MCPResponse)? { get set }
    
    /// Handle incoming notifications
    var notificationHandler: ((MCPNotification) async throws -> Void)? { get set }
    
    /// Start listening for messages
    func startListening() async throws
}

/// Message framing for stdio-based transports
public struct MCPMessageFrame {
    public let contentLength: Int
    public let content: String
    
    public init(contentLength: Int, content: String) {
        self.contentLength = contentLength
        self.content = content
    }
    
    /// Frame a message with Content-Length header
    public static func frameMessage(_ jsonString: String) -> String {
        let contentLength = jsonString.utf8.count
        let header = "Content-Length: \(contentLength)\r\n\r\n"
        return header + jsonString
    }
    
    /// Parse a framed message
    public static func parseFramedMessage(_ data: Data) -> MCPMessageFrame? {
        guard let string = String(data: data, encoding: .utf8) else {
            return nil
        }
        
        // Look for Content-Length header
        let components = string.components(separatedBy: "\r\n\r\n")
        guard components.count >= 2 else {
            return nil
        }
        
        let headers = components[0]
        let content = components[1]
        
        // Parse Content-Length
        for line in headers.components(separatedBy: "\r\n") {
            if line.hasPrefix("Content-Length:") {
                let lengthString = line.replacingOccurrences(of: "Content-Length:", with: "")
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                
                if let length = Int(lengthString) {
                    return MCPMessageFrame(contentLength: length, content: content)
                }
            }
        }
        
        return nil
    }
}

/// Transport error types
public enum MCPTransportError: Error, LocalizedError {
    case notConnected
    case parseError(String)
    case sendError(String)
    case receiveError(String)
    case timeoutError(String)
    
    public var errorDescription: String? {
        switch self {
        case .notConnected:
            return "Transport is not connected"
        case .parseError(let reason):
            return "Parse error: \(reason)"
        case .sendError(let reason):
            return "Send error: \(reason)"
        case .receiveError(let reason):
            return "Receive error: \(reason)"
        case .timeoutError(let operation):
            return "Timeout error: \(operation)"
        }
    }
}

/// Helper for message serialization
public struct MCPMessageSerializer {
    /// Serialize message to JSON string
    public static func serialize(_ message: any Codable) throws -> String {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        let data = try encoder.encode(message)
        
        guard let string = String(data: data, encoding: .utf8) else {
            throw MCPTransportError.parseError("Failed to convert data to string")
        }
        
        return string
    }
    
    /// Deserialize JSON string to message
    public static func deserialize<T: Codable>(_ jsonString: String, as type: T.Type) throws -> T {
        guard let data = jsonString.data(using: .utf8) else {
            throw MCPTransportError.parseError("Failed to convert string to data")
        }
        
        let decoder = JSONDecoder()
        return try decoder.decode(type, from: data)
    }
}

