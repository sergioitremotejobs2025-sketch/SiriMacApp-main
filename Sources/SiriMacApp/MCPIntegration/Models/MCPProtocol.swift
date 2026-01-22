import Foundation

/// MCP Protocol message types following JSON-RPC 2.0 specification
public enum MCPMessageType {
    case request(MCPRequest)
    case response(MCPResponse)
    case notification(MCPNotification)
}

/// MCP Request message (JSON-RPC 2.0 request)
public struct MCPRequest: Codable {
    let jsonrpc: String = "2.0"
    let id: Int
    let method: String
    let params: [String: MCPAnyCodable]?
    
    enum CodingKeys: String, CodingKey {
        case jsonrpc, id, method, params
    }
    
    public init(id: Int, method: String, params: [String: MCPAnyCodable]? = nil) {
        self.id = id
        self.method = method
        self.params = params
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        // jsonrpc already has default value, don't decode it
        id = try container.decode(Int.self, forKey: .id)
        method = try container.decode(String.self, forKey: .method)
        params = try container.decodeIfPresent([String: MCPAnyCodable].self, forKey: .params)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(jsonrpc, forKey: .jsonrpc)
        try container.encode(id, forKey: .id)
        try container.encode(method, forKey: .method)
        try container.encodeIfPresent(params, forKey: .params)
    }
}

/// MCP Response message (JSON-RPC 2.0 response)
public struct MCPResponse: Codable {
    let jsonrpc: String = "2.0"
    let id: Int
    let result: MCPAnyCodable?
    let error: MCPErrorResponse?
    
    enum CodingKeys: String, CodingKey {
        case jsonrpc, id, result, error
    }
    
    public init(id: Int, result: MCPAnyCodable? = nil, error: MCPErrorResponse? = nil) {
        self.id = id
        self.result = result
        self.error = error
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        // jsonrpc already has default value, don't decode it
        id = try container.decode(Int.self, forKey: .id)
        result = try container.decodeIfPresent(MCPAnyCodable.self, forKey: .result)
        error = try container.decodeIfPresent(MCPErrorResponse.self, forKey: .error)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(jsonrpc, forKey: .jsonrpc)
        try container.encode(id, forKey: .id)
        try container.encodeIfPresent(result, forKey: .result)
        try container.encodeIfPresent(error, forKey: .error)
    }
}

/// MCP Notification message (JSON-RPC 2.0 notification - no id field)
public struct MCPNotification: Codable {
    let jsonrpc: String = "2.0"
    let method: String
    let params: [String: MCPAnyCodable]?
    
    enum CodingKeys: String, CodingKey {
        case jsonrpc, method, params
    }
    
    public init(method: String, params: [String: MCPAnyCodable]? = nil) {
        self.method = method
        self.params = params
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        // jsonrpc already has default value, don't decode it
        method = try container.decode(String.self, forKey: .method)
        params = try container.decodeIfPresent([String: MCPAnyCodable].self, forKey: .params)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(jsonrpc, forKey: .jsonrpc)
        try container.encode(method, forKey: .method)
        try container.encodeIfPresent(params, forKey: .params)
    }
}

/// MCP Error Response structure
public struct MCPErrorResponse: Codable {
    let code: Int
    let message: String
    let data: MCPAnyCodable?
    
    public init(code: Int, message: String, data: MCPAnyCodable? = nil) {
        self.code = code
        self.message = message
        self.data = data
    }
}

/// Initialize request parameters
public struct MCPInitializeParams: Codable {
    let protocolVersion: String
    let capabilities: MCPClientCapabilities
    let clientInfo: MCPClientInfo
    
    public init(protocolVersion: String = "2024-11-05",
                capabilities: MCPClientCapabilities,
                clientInfo: MCPClientInfo) {
        self.protocolVersion = protocolVersion
        self.capabilities = capabilities
        self.clientInfo = clientInfo
    }
}

/// Initialize response result
public struct MCPInitializeResult: Codable {
    let protocolVersion: String
    let capabilities: MCPServerCapabilities
    let serverInfo: MCPServerInfo
    
    public init(protocolVersion: String = "2024-11-05",
                capabilities: MCPServerCapabilities,
                serverInfo: MCPServerInfo) {
        self.protocolVersion = protocolVersion
        self.capabilities = capabilities
        self.serverInfo = serverInfo
    }
}

/// Client capabilities
public struct MCPClientCapabilities: Codable {
    let experimental: [String: MCPAnyCodable]?
    
    public init(experimental: [String: MCPAnyCodable]? = nil) {
        self.experimental = experimental
    }
}

/// Server capabilities
public struct MCPServerCapabilities: Codable {
    let experimental: [String: MCPAnyCodable]?
    let sampling: [String: MCPAnyCodable]?
    
    public init(experimental: [String: MCPAnyCodable]? = nil,
                sampling: [String: MCPAnyCodable]? = nil) {
        self.experimental = experimental
        self.sampling = sampling
    }
}

/// Client information
public struct MCPClientInfo: Codable {
    let name: String
    let version: String
    
    public init(name: String, version: String) {
        self.name = name
        self.version = version
    }
}

/// Server information
public struct MCPServerInfo: Codable {
    let name: String
    let version: String
    
    public init(name: String, version: String) {
        self.name = name
        self.version = version
    }
}

/// Tool result from tools/call
public struct MCPToolResult: Codable {
    let content: [MCPContent]
    let isError: Bool?
    
    public init(content: [MCPContent], isError: Bool? = nil) {
        self.content = content
        self.isError = isError
    }
}

/// Content in tool results
public struct MCPContent: Codable {
    let type: String
    let text: String?
    
    public init(type: String, text: String? = nil) {
        self.type = type
        self.text = text
    }
}

/// MCPAnyCodable for dynamic JSON values in MCP protocol
public struct MCPAnyCodable: Codable, Equatable {
    let value: Any
    
    public init(_ value: Any) {
        self.value = value
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        if let bool = try? container.decode(Bool.self) {
            value = bool
        } else if let int = try? container.decode(Int.self) {
            value = int
        } else if let double = try? container.decode(Double.self) {
            value = double
        } else if let string = try? container.decode(String.self) {
            value = string
        } else if let array = try? container.decode([MCPAnyCodable].self) {
            value = array
        } else if let dictionary = try? container.decode([String: MCPAnyCodable].self) {
            value = dictionary
        } else {
            throw DecodingError.dataCorruptedError(
                in: container,
                debugDescription: "MCPAnyCodable: Unsupported type"
            )
        }
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        
        switch value {
        case let bool as Bool:
            try container.encode(bool)
        case let int as Int:
            try container.encode(int)
        case let double as Double:
            try container.encode(double)
        case let string as String:
            try container.encode(string)
        case let array as [MCPAnyCodable]:
            try container.encode(array)
        case let dictionary as [String: MCPAnyCodable]:
            try container.encode(dictionary)
        default:
            throw EncodingError.invalidValue(
                value,
                EncodingError.Context(
                    codingPath: encoder.codingPath,
                    debugDescription: "MCPAnyCodable: Unsupported type"
                )
            )
        }
    }
    
    public static func == (lhs: MCPAnyCodable, rhs: MCPAnyCodable) -> Bool {
        if let lhsDict = lhs.value as? [String: MCPAnyCodable],
           let rhsDict = rhs.value as? [String: MCPAnyCodable] {
            return lhsDict == rhsDict
        }
        if let lhsArray = lhs.value as? [MCPAnyCodable],
           let rhsArray = rhs.value as? [MCPAnyCodable] {
            return lhsArray == rhsArray
        }
        return String(describing: lhs.value) == String(describing: rhs.value)
    }
}

