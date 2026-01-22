import Foundation

/// MCP Client implementation for connecting to remote MCP servers
public final class MCPClient {
    
    private let configuration: MCPConfiguration
    private let endpoint: String
    private let transport: MCPTransportType
    private var mcpTransport: (any MCPTransport)?
    private var isConnected = false
    private var requestIdCounter: Int = 1
    private let requestIdQueue = DispatchQueue(label: "com.sirimacapp.mcpclient.requestid")
    
    public init(configuration: MCPConfiguration, endpoint: String, transport: MCPTransportType) {
        self.configuration = configuration
        self.endpoint = endpoint
        self.transport = transport
    }
    
    // MARK: - Connection Management
    
    public func connect() async throws {
        guard !isConnected else {
            return
        }
        
        // Create appropriate transport based on type
        switch transport {
        case .stdio:
            throw MCPError.unsupportedTransport("Stdio transport not supported for client connections")
        case .http:
            guard let url = URL(string: endpoint), url.scheme != nil else {
                throw MCPError.connectionFailed("Invalid HTTP endpoint URL: \(endpoint). Must include scheme (http:// or https://)")
            }
            
            // Append /mcp if not present in path
            let baseURL: URL
            if url.path.hasSuffix("/mcp") {
                baseURL = url
            } else {
                baseURL = url.appendingPathComponent("mcp")
            }
            
            print("[MCPClient] Connecting to HTTP endpoint: \(baseURL.absoluteString)")
            mcpTransport = MCPHTTPTransport(
                baseURL: baseURL,
                timeout: configuration.timeout,
                maxRetries: configuration.maxRetries,
                apiKey: configuration.apiKey
            )
        case .websocket:
            guard let url = URL(string: endpoint) else {
                throw MCPError.connectionFailed("Invalid WebSocket endpoint: \(endpoint)")
            }
            mcpTransport = MCPWebSocketTransport(url: url)
        }
        
        do {
            print("[MCPClient] Attempting to connect transport...")
            try await mcpTransport?.connect()
            print("[MCPClient] Transport connected, sending initialize request...")
            
            // Send initialize request
            try await initialize()
            
            isConnected = true
            print("[MCPClient] MCP Client connected to \(endpoint)")
        } catch {
            // Clean up on failure
            await mcpTransport?.disconnect()
            mcpTransport = nil
            isConnected = false
            print("[MCPClient] Connection failed, cleaned up transport: \(error.localizedDescription)")
            throw error
        }
    }
    
    public func disconnect() async {
        guard isConnected else {
            print("[MCPClient] Already disconnected")
            return
        }
        
        await mcpTransport?.disconnect()
        mcpTransport = nil
        isConnected = false
        print("[MCPClient] MCP Client disconnected")
    }
    
    // MARK: - Message Sending
    
    public func sendRequest(_ request: MCPRequest) async throws -> MCPResponse {
        guard isConnected else {
            throw MCPTransportError.notConnected
        }
        
        guard let mcpTransport = mcpTransport else {
            throw MCPTransportError.notConnected
        }
        
        do {
            return try await mcpTransport.sendRequest(request)
        } catch let error as MCPTransportError {
            // If we get a notConnected error, update our state
            if case .notConnected = error {
                isConnected = false
            }
            throw error
        } catch {
            // For other errors, check if connection was lost
            if !mcpTransport.isConnected {
                isConnected = false
            }
            throw error
        }
    }
    
    public func sendNotification(_ notification: MCPNotification) async throws {
        guard isConnected else {
            throw MCPTransportError.notConnected
        }
        
        guard let mcpTransport = mcpTransport else {
            throw MCPTransportError.notConnected
        }
        
        do {
            try await mcpTransport.sendNotification(notification)
        } catch let error as MCPTransportError {
            // If we get a notConnected error, update our state
            if case .notConnected = error {
                isConnected = false
            }
            throw error
        } catch {
            // For other errors, check if connection was lost
            if !mcpTransport.isConnected {
                isConnected = false
            }
            throw error
        }
    }
    
    // MARK: - Initialization
    
    private func initialize() async throws {
        let id = generateRequestId()
        
        let clientInfo = MCPClientInfo(name: "SiriMacApp", version: "1.0")
        let capabilities = MCPClientCapabilities()
        
        let initParams = MCPInitializeParams(
            protocolVersion: "2024-11-05", // Explicitly set protocol version
            capabilities: capabilities,
            clientInfo: clientInfo
        )
        
        print("[MCPClient] Initializing with protocol version: 2024-11-05")
        
        // Encode initialize params to JSON
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        
        let paramsData: Data
        do {
            paramsData = try encoder.encode(initParams)
            print("[MCPClient] Encoded initParams, size: \(paramsData.count) bytes")
        } catch let encodingError as EncodingError {
            print("[MCPClient] ERROR: Failed to encode initParams: \(encodingError)")
            print("[MCPClient] Encoding error details: \(encodingError.localizedDescription)")
            throw MCPError.connectionFailed("Failed to encode initialize parameters: \(encodingError.localizedDescription)")
        } catch {
            print("[MCPClient] ERROR: Unexpected error encoding initParams: \(error)")
            throw MCPError.connectionFailed("Unexpected error encoding initialize parameters: \(error.localizedDescription)")
        }
        
        // Convert to dictionary for MCPAnyCodable
        let paramsDict: [String: Any]
        do {
            guard let dict = try JSONSerialization.jsonObject(with: paramsData) as? [String: Any] else {
                print("[MCPClient] ERROR: Encoded params is not a dictionary")
                throw MCPError.connectionFailed("Encoded initialize parameters are not in the expected format")
            }
            paramsDict = dict
            print("[MCPClient] Converted params to dictionary, keys: \(dict.keys.joined(separator: ", "))")
        } catch {
            print("[MCPClient] ERROR: Failed to convert params to dictionary: \(error)")
            throw MCPError.connectionFailed("Failed to convert initialize parameters: \(error.localizedDescription)")
        }
        
        // Convert [String: Any] to [String: MCPAnyCodable] recursively
        let paramsCodable = convertToMCPAnyCodableDict(paramsDict)
        print("[MCPClient] Created paramsCodable dictionary with \(paramsCodable.count) keys")
        
        let request = MCPRequest(id: id, method: "initialize", params: paramsCodable)
        print("[MCPClient] Sending initialize request (id: \(id))")
        let response = try await sendRequest(request)
        print("[MCPClient] Received initialize response (id: \(response.id))")
        
        // Send initialized notification
        let initializedNotification = MCPNotification(method: "initialized")
        print("[MCPClient] Sending initialized notification")
        try await sendNotification(initializedNotification)
        
        print("[MCPClient] MCP Client initialized with server")
    }
    
    // MARK: - Helper Methods
    
    private func generateRequestId() -> Int {
        return requestIdQueue.sync {
            requestIdCounter += 1
            return requestIdCounter
        }
    }
    
    /// Convert [String: Any] dictionary to [String: MCPAnyCodable] recursively
    private func convertToMCPAnyCodableDict(_ dict: [String: Any]) -> [String: MCPAnyCodable] {
        var result: [String: MCPAnyCodable] = [:]
        for (key, value) in dict {
            result[key] = convertToMCPAnyCodable(value)
        }
        return result
    }
    
    /// Convert Any value to MCPAnyCodable recursively
    private func convertToMCPAnyCodable(_ value: Any) -> MCPAnyCodable {
        switch value {
        case let bool as Bool:
            return MCPAnyCodable(bool)
        case let int as Int:
            return MCPAnyCodable(int)
        case let double as Double:
            return MCPAnyCodable(double)
        case let string as String:
            return MCPAnyCodable(string)
        case let array as [Any]:
            let mcpArray = array.map { convertToMCPAnyCodable($0) }
            return MCPAnyCodable(mcpArray)
        case let dict as [String: Any]:
            let mcpDict = convertToMCPAnyCodableDict(dict)
            return MCPAnyCodable(mcpDict)
        default:
            // For any other type, try to convert to string
            return MCPAnyCodable(String(describing: value))
        }
    }
}

/// Update MCPManager to replace placeholder client
extension MCPManager {
    fileprivate func updatePlaceholderClient() {
        // The real MCPClient implementation now exists in Client/MCPClient.swift
    }
}

