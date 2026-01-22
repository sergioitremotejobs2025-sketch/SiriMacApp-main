import Foundation

/// MCP Server implementation
@MainActor
public final class MCPServer {
    
    private let configuration: MCPConfiguration
    private let resourceProvider: MCPResourceProvider
    private let toolHandler: MCPToolHandlerProtocol
    private var transport: (any MCPBidirectionalTransport)?
    private var requestIdCounter: Int = 1
    private var isRunning = false
    private var connectedClients: Set<String> = [] // Track connected client IDs
    public var logCallback: ((String) -> Void)?
    
    // Metrics and rate limiting
    private let metricsCollector: MCPMetricsCollector
    private let rateLimiter: MCPRateLimiter
    
    // Reusable encoder for better performance
    private let jsonEncoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .sortedKeys
        return encoder
    }()
    
    public init(configuration: MCPConfiguration,
                resourceProvider: MCPResourceProvider,
                toolHandler: MCPToolHandlerProtocol) {
        self.configuration = configuration
        self.resourceProvider = resourceProvider
        self.toolHandler = toolHandler
        
        // Initialize metrics collector if enabled
        self.metricsCollector = MCPMetricsCollector()
        
        // Initialize rate limiter with configuration
        let rateLimitConfig = MCPRateLimiter.Config(
            maxRequests: configuration.rateLimitMaxRequests,
            timeWindow: configuration.rateLimitTimeWindow,
            enabled: configuration.rateLimitEnabled
        )
        self.rateLimiter = MCPRateLimiter(config: rateLimitConfig)
    }
    
    /// Get current request metrics
    public func getMetrics() -> MCPRequestMetrics {
        guard configuration.metricsEnabled else {
            return MCPRequestMetrics()
        }
        return metricsCollector.getMetrics()
    }
    
    /// Reset metrics
    public func resetMetrics() {
        guard configuration.metricsEnabled else { return }
        metricsCollector.reset()
    }
    
    // MARK: - Server Lifecycle
    
    public func start() async throws {
        guard !isRunning else {
            throw MCPError.invalidRequest("Server is already running")
        }
        
        // Initialize transport based on configuration
        let mcpTransport: any MCPBidirectionalTransport
        
        switch configuration.serverTransport {
        case .stdio:
            let stdioTransport = MCPStdioTransport()
            stdioTransport.requestHandler = { [weak self] request, clientIdentifier in
                guard let self = self else {
                    throw MCPError.serverError("Server not available")
                }
                return try await self.handleRequest(request, clientIdentifier: clientIdentifier)
            }
            stdioTransport.notificationHandler = { [weak self] notification in
                try await self?.handleNotification(notification)
            }
            mcpTransport = stdioTransport
            
        case .http:
            let httpTransport = MCPHTTPServerTransport(port: configuration.serverPort, apiKey: configuration.apiKey, enableTLS: configuration.enableTLS)
            httpTransport.requestHandler = { [weak self] request, clientIdentifier in
                guard let self = self else {
                    throw MCPError.serverError("Server not available")
                }
                return try await self.handleRequest(request, clientIdentifier: clientIdentifier)
            }
            httpTransport.notificationHandler = { [weak self] notification in
                try await self?.handleNotification(notification)
            }
            httpTransport.logCallback = { [weak self] message in
                self?.logCallback?(message)
            }
            // Set metrics provider if metrics are enabled
            if configuration.metricsEnabled {
                httpTransport.setMetricsProvider { [weak self] in
                    guard let self = self else {
                        return MCPRequestMetrics()
                    }
                    return self.getMetrics()
                }
            }
            mcpTransport = httpTransport
            
        case .websocket:
            let wsTransport = MCPWebSocketServerTransport(port: configuration.serverPort, apiKey: configuration.apiKey)
            wsTransport.requestHandler = { [weak self] request, clientIdentifier in
                guard let self = self else {
                    throw MCPError.serverError("Server not available")
                }
                return try await self.handleRequest(request, clientIdentifier: clientIdentifier)
            }
            wsTransport.notificationHandler = { [weak self] notification in
                try await self?.handleNotification(notification)
            }
            wsTransport.setLogCallback { [weak self] message in
                // Forward logs to server's log callback if available
                self?.logCallback?(message)
            }
            mcpTransport = wsTransport
        }
        
        try await mcpTransport.connect()
        try await mcpTransport.startListening()
        
        transport = mcpTransport
        isRunning = true
        
        let transportName: String
        switch configuration.serverTransport {
        case .http:
            transportName = configuration.enableTLS ? "HTTPS" : "HTTP"
        case .websocket:
            transportName = "WebSocket"
        case .stdio:
            transportName = "Stdio"
        }
        print("MCP Server started successfully with \(transportName) transport")
    }
    
    public func stop() async {
        guard isRunning else {
            print("[MCPServer] Server already stopped")
            return
        }
        
        print("[MCPServer] Stopping server...")
        await transport?.disconnect()
        transport = nil
        isRunning = false
        connectedClients.removeAll()
        
        print("[MCPServer] Server stopped successfully")
    }
    
    // MARK: - Request Handling
    
    private func handleRequest(_ request: MCPRequest, clientIdentifier: String = "unknown") async throws -> MCPResponse {
        let startTime = Date()
        let method = request.method
        
        // Validate request ID
        if request.id <= 0 {
            print("[MCPServer] WARNING: Invalid request ID: \(request.id)")
        }
        
        // Check rate limiting
        if !rateLimiter.allowRequest(clientIdentifier: clientIdentifier) {
            let duration = Date().timeIntervalSince(startTime)
            if configuration.metricsEnabled {
                metricsCollector.recordFailure(method: method, errorType: "RateLimited", duration: duration)
            }
            throw MCPError.requestTimeout("Rate limit exceeded. Please try again later.")
        }
        
        print("[MCPServer] Handling request: method=\(method), id=\(request.id), client=\(clientIdentifier)")
        
        do {
            let response: MCPResponse
            switch method {
            case "initialize":
                response = try await handleInitialize(request)
            case "tools/list":
                response = try await handleListTools(request)
            case "tools/call":
                response = try await handleCallTool(request)
            case "resources/list":
                response = try await handleListResources(request)
            case "resources/read":
                response = try await handleReadResource(request)
            case "ping":
                response = try await handlePing(request)
            default:
                throw MCPError.invalidRequest("Unknown method: \(method)")
            }
            
            let duration = Date().timeIntervalSince(startTime)
            
            // Record successful request in metrics
            if configuration.metricsEnabled {
                metricsCollector.recordSuccess(method: method, duration: duration)
            }
            
            print("[MCPServer] Successfully handled request: method=\(method), id=\(request.id), duration=\(String(format: "%.3f", duration))s")
            return response
            
        } catch let error as MCPError {
            let duration = Date().timeIntervalSince(startTime)
            let errorType = String(describing: error)
            
            // Record failed request in metrics
            if configuration.metricsEnabled {
                metricsCollector.recordFailure(method: method, errorType: errorType, duration: duration)
            }
            
            print("[MCPServer] MCPError in request handler: \(error.localizedDescription)")
            // Return error response instead of throwing
            return MCPResponse(
                id: request.id,
                error: MCPErrorResponse(
                    code: error.code,
                    message: error.localizedDescription
                )
            )
        } catch {
            let duration = Date().timeIntervalSince(startTime)
            
            // Record unexpected error in metrics
            if configuration.metricsEnabled {
                metricsCollector.recordFailure(method: method, errorType: "UnexpectedError", duration: duration)
            }
            
            print("[MCPServer] Unexpected error in request handler: \(error.localizedDescription)")
            // Return error response for unexpected errors too
            return MCPResponse(
                id: request.id,
                error: MCPErrorResponse(
                    code: 500,
                    message: "Internal server error: \(error.localizedDescription)"
                )
            )
        }
    }
    
    private func handleNotification(_ notification: MCPNotification) async throws {
        switch notification.method {
        case "initialized":
            // Client has finished initialization
            print("[MCPServer] Client finished initialization (sent 'initialized' notification)")
        default:
            // Unknown notification - ignore
            break
        }
    }
    
    /// Get count of connected clients
    public var connectedClientCount: Int {
        return connectedClients.count
    }
    
    /// Check if any clients are connected
    public var hasConnectedClients: Bool {
        return !connectedClients.isEmpty
    }
    
    // MARK: - Specific Handlers
    
    private func handleInitialize(_ request: MCPRequest) async throws -> MCPResponse {
        // Decode initialize params properly
        // Cursor sends params as nested objects: {"protocolVersion": "...", "capabilities": {...}, "clientInfo": {...}}
        let protocolVersion: String
        let clientName: String
        
        if let params = request.params {
            // Extract protocolVersion
            if let protocolVersionValue = params["protocolVersion"],
               let versionString = protocolVersionValue.value as? String {
                protocolVersion = versionString
            } else {
                protocolVersion = "2024-11-05"
                print("[MCPServer] Initialize request missing protocolVersion, using default: \(protocolVersion)")
            }
            
            // Extract clientInfo to get client name
            if let clientInfoValue = params["clientInfo"] {
                // clientInfo is a dictionary with "name" and "version"
                if let clientInfoDict = clientInfoValue.value as? [String: Any],
                   let name = clientInfoDict["name"] as? String {
                    clientName = name
                    print("[MCPServer] Initialize request from client: \(name), protocolVersion: \(protocolVersion)")
                } else if let clientInfoCodable = clientInfoValue.value as? [String: MCPAnyCodable],
                          let nameValue = clientInfoCodable["name"],
                          let name = nameValue.value as? String {
                    clientName = name
                    print("[MCPServer] Initialize request from client: \(name), protocolVersion: \(protocolVersion)")
                } else {
                    clientName = "Unknown Client"
                    print("[MCPServer] Initialize request with unknown client, protocolVersion: \(protocolVersion)")
                }
            } else {
                clientName = "Unknown Client"
                print("[MCPServer] Initialize request missing clientInfo, protocolVersion: \(protocolVersion)")
            }
            
            // Track this client as connected
            connectedClients.insert(clientName)
            print("[MCPServer] Client '\(clientName)' connected (total: \(connectedClients.count))")
        } else {
            protocolVersion = "2024-11-05"
            clientName = "Unknown Client"
            print("[MCPServer] Initialize request missing params, using defaults")
        }
        
        // Build initialize response with the protocol version from client request
        let serverInfo = MCPServerInfo(name: "SiriMacApp", version: "1.0")
        let capabilities = MCPServerCapabilities(
            experimental: nil,
            sampling: nil
        )
        
        let initializeResult = MCPInitializeResult(
            protocolVersion: protocolVersion,
            capabilities: capabilities,
            serverInfo: serverInfo
        )
        
        // Encode the result properly - convert to MCPAnyCodable-compatible structure
        let resultData = try jsonEncoder.encode(initializeResult)
        
        // Decode back to get dictionary structure
        guard let resultDict = try JSONSerialization.jsonObject(with: resultData) as? [String: Any] else {
            throw MCPError.serverError("Failed to encode initialize result")
        }
        
        // Convert [String: Any] to [String: MCPAnyCodable] recursively
        let mcpResultDict = convertToMCPAnyCodableDict(resultDict)
        
        // Log the response structure for debugging
        let responseJSON = try JSONSerialization.data(withJSONObject: resultDict, options: .prettyPrinted)
        if let jsonString = String(data: responseJSON, encoding: .utf8) {
            print("[MCPServer] Initialize response structure:\n\(jsonString)")
        }
        
        print("[MCPServer] Initialize response sent: protocolVersion=\(protocolVersion), server=\(serverInfo.name) v\(serverInfo.version)")
        
        return MCPResponse(
            id: request.id,
            result: MCPAnyCodable(mcpResultDict)
        )
    }
    
    private func handleListTools(_ request: MCPRequest) async throws -> MCPResponse {
        let tools = MCPToolDefinitions.allTools()
        
        let toolsList = MCPListToolsResponse(tools: tools)
        
        let resultData = try jsonEncoder.encode(toolsList)
        guard let resultDict = try JSONSerialization.jsonObject(with: resultData) as? [String: Any] else {
            throw MCPError.serverError("Failed to encode tools list")
        }
        
        let mcpResultDict = convertToMCPAnyCodableDict(resultDict)
        
        return MCPResponse(
            id: request.id,
            result: MCPAnyCodable(mcpResultDict)
        )
    }
    
    private func handleCallTool(_ request: MCPRequest) async throws -> MCPResponse {
        // Parse tool call parameters
        guard let paramsDict = request.params else {
            throw MCPError.invalidParameters("Missing parameters")
        }
        
        // Convert MCPAnyCodable dictionary to usable format
        var extractedParams: [String: Any] = [:]
        for (key, value) in paramsDict {
            extractedParams[key] = value.value
        }
        
        guard let toolName = extractedParams["name"] as? String else {
            throw MCPError.invalidParameters("Missing tool name")
        }
        
        // Get arguments as MCPAnyCodable
        let arguments = paramsDict["arguments"]
        
        // Call tool handler
        let result = try await toolHandler.handleToolCall(
            name: toolName,
            arguments: arguments
        )
        
        // Encode result
        let resultData = try jsonEncoder.encode(result)
        guard let resultDict = try JSONSerialization.jsonObject(with: resultData) as? [String: Any] else {
            throw MCPError.serverError("Failed to encode tool result for '\(toolName)'")
        }
        
        let mcpResultDict = convertToMCPAnyCodableDict(resultDict)
        
        return MCPResponse(
            id: request.id,
            result: MCPAnyCodable(mcpResultDict)
        )
    }
    
    private func handleListResources(_ request: MCPRequest) async throws -> MCPResponse {
        let resources = await resourceProvider.listResources()
        
        let resourcesList = MCPListResourcesResponse(resources: resources)
        
        let resultData = try jsonEncoder.encode(resourcesList)
        guard let resultDict = try JSONSerialization.jsonObject(with: resultData) as? [String: Any] else {
            throw MCPError.serverError("Failed to encode resources list")
        }
        
        let mcpResultDict = convertToMCPAnyCodableDict(resultDict)
        
        return MCPResponse(
            id: request.id,
            result: MCPAnyCodable(mcpResultDict)
        )
    }
    
    private func handleReadResource(_ request: MCPRequest) async throws -> MCPResponse {
        // Parse read resource parameters
        guard let paramsDict = request.params else {
            throw MCPError.invalidParameters("Missing parameters for resource read")
        }
        
        // Convert MCPAnyCodable dictionary to usable format
        var extractedParams: [String: Any] = [:]
        for (key, value) in paramsDict {
            extractedParams[key] = value.value
        }
        
        guard let uri = extractedParams["uri"] as? String else {
            throw MCPError.invalidParameters("Missing required parameter: 'uri'")
        }
        
        guard !uri.isEmpty else {
            throw MCPError.invalidParameters("URI cannot be empty")
        }
        
        print("[MCPServer] Reading resource: \(uri), request id=\(request.id)")
        
        // Read resource
        guard let contents = await resourceProvider.readResource(uri: uri) else {
            print("[MCPServer] Resource not found: \(uri)")
            throw MCPError.resourceNotFound(uri)
        }
        
        // Encode result
        let resultData = try jsonEncoder.encode(contents)
        guard let resultDict = try JSONSerialization.jsonObject(with: resultData) as? [String: Any] else {
            throw MCPError.serverError("Failed to encode resource contents for URI: \(uri)")
        }
        
        print("[MCPServer] Successfully read resource: \(uri)")
        
        let mcpResultDict = convertToMCPAnyCodableDict(resultDict)
        
        return MCPResponse(
            id: request.id,
            result: MCPAnyCodable(mcpResultDict)
        )
    }
    
    private func handlePing(_ request: MCPRequest) async throws -> MCPResponse {
        return MCPResponse(
            id: request.id,
            result: MCPAnyCodable(["pong": true])
        )
    }
    
    // MARK: - Helper Methods
    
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
    
    private func generateRequestId() -> Int {
        requestIdCounter += 1
        return requestIdCounter
    }
}


