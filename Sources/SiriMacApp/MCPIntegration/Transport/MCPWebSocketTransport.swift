import Foundation

/// WebSocket-based MCP transport implementation
/// Uses URLSessionWebSocketTask for bidirectional communication
public final class MCPWebSocketTransport: MCPBidirectionalTransport {
    
    public let transportType: MCPTransportType = .websocket
    
    public var requestHandler: ((MCPRequest, String) async throws -> MCPResponse)?
    public var notificationHandler: ((MCPNotification) async throws -> Void)?
    
    private let url: URL
    private var webSocketTask: URLSessionWebSocketTask?
    private var session: URLSession
    private var listeningTask: Task<Void, Never>?
    private var pendingRequests: [Int: CheckedContinuation<MCPResponse, Error>] = [:]
    private var _isConnected = false
    
    public var isConnected: Bool {
        return _isConnected
    }
    
    // MARK: - Initialization
    
    public init(url: URL, session: URLSession = .shared) {
        self.url = url
        self.session = session
    }
    
    // MARK: - Connection Management
    
    public func connect() async throws {
        guard !_isConnected else {
            return
        }
        
        webSocketTask = session.webSocketTask(with: url)
        webSocketTask?.resume()
        
        // Start listening for incoming messages
        listeningTask = Task {
            await listenForMessages()
        }
        
        _isConnected = true
    }
    
    public func disconnect() async {
        _isConnected = false
        
        // Cancel listening task
        listeningTask?.cancel()
        listeningTask = nil
        
        // Cancel all pending requests
        for (_, continuation) in pendingRequests {
            continuation.resume(throwing: MCPTransportError.notConnected)
        }
        pendingRequests.removeAll()
        
        // Close websocket
        webSocketTask?.cancel(with: .goingAway, reason: nil)
        webSocketTask = nil
    }
    
    // MARK: - Message Sending
    
    public func sendRequest(_ request: MCPRequest) async throws -> MCPResponse {
        guard _isConnected, let webSocketTask = webSocketTask else {
            throw MCPTransportError.notConnected
        }
        
        // Serialize request to JSON
        let jsonString = try MCPMessageSerializer.serialize(request)
        
        // Send via websocket
        let message = URLSessionWebSocketTask.Message.string(jsonString)
        try await webSocketTask.send(message)
        
        // Wait for response using continuation
        return try await withCheckedThrowingContinuation { continuation in
            pendingRequests[request.id] = continuation
        }
    }
    
    public func sendNotification(_ notification: MCPNotification) async throws {
        guard _isConnected, let webSocketTask = webSocketTask else {
            throw MCPTransportError.notConnected
        }
        
        // Serialize notification to JSON
        let jsonString = try MCPMessageSerializer.serialize(notification)
        
        // Send via websocket
        let message = URLSessionWebSocketTask.Message.string(jsonString)
        try await webSocketTask.send(message)
    }
    
    // MARK: - Message Listening
    
    public func startListening() async throws {
        guard _isConnected else {
            throw MCPTransportError.notConnected
        }
        
        // Already listening in connect()
    }
    
    private func listenForMessages() async {
        while _isConnected && !Task.isCancelled {
            guard let webSocketTask = webSocketTask else {
                break
            }
            
            do {
                let message = try await webSocketTask.receive()
                
                switch message {
                case .string(let text):
                    await processMessage(text)
                case .data(let data):
                    if let text = String(data: data, encoding: .utf8) {
                        await processMessage(text)
                    }
                @unknown default:
                    break
                }
            } catch {
                if !Task.isCancelled {
                    _isConnected = false
                }
                break
            }
        }
    }
    
    private func processMessage(_ text: String) async {
        do {
            // Try to parse as response
            if let response = try? MCPMessageSerializer.deserialize(text, as: MCPResponse.self) {
                // Check if we have a pending continuation for this response
                if let continuation = pendingRequests.removeValue(forKey: response.id) {
                    continuation.resume(returning: response)
                }
                return
            }
            
            // Try to parse as request
            if let request = try? MCPMessageSerializer.deserialize(text, as: MCPRequest.self) {
                guard let handler = requestHandler else {
                    return
                }
                
                // For WebSocket transport, use URL-based client identifier
                let clientIdentifier = url.host ?? "websocket-client"
                let response = try await handler(request, clientIdentifier)
                try await sendRawResponse(response)
                return
            }
            
            // Try to parse as notification
            if let notification = try? MCPMessageSerializer.deserialize(text, as: MCPNotification.self) {
                guard let handler = notificationHandler else {
                    return
                }
                
                try await handler(notification)
                return
            }
            
        } catch {
            // Failed to process message - continue listening
        }
    }
    
    private func sendRawResponse(_ response: MCPResponse) async throws {
        guard let webSocketTask = webSocketTask else {
            throw MCPTransportError.notConnected
        }
        
        let jsonString = try MCPMessageSerializer.serialize(response)
        let message = URLSessionWebSocketTask.Message.string(jsonString)
        try await webSocketTask.send(message)
    }
}

/// WebSocket Server transport for serving MCP over WebSocket
public final class MCPWebSocketServerTransport: MCPBidirectionalTransport {
    
    public let transportType: MCPTransportType = .websocket
    
    public var requestHandler: ((MCPRequest, String) async throws -> MCPResponse)?
    public var notificationHandler: ((MCPNotification) async throws -> Void)?
    
    private let port: Int
    private var webSocketServer: MCPWebSocketServer?
    private var _isConnected = false
    private var logCallback: ((String) -> Void)?
    
    public var isConnected: Bool {
        return _isConnected
    }
    
    public init(port: Int, apiKey: String? = nil) {
        self.port = port
        do {
            self.webSocketServer = try MCPWebSocketServer(port: UInt16(port), apiKey: apiKey)
        } catch {
            print("[MCPWebSocketServerTransport] Failed to create WebSocket server: \(error)")
        }
    }
    
    public func connect() async throws {
        guard !_isConnected else {
            return
        }
        
        guard let server = webSocketServer else {
            throw MCPTransportError.notConnected
        }
        
        // Set handlers
        server.setRequestHandler { [weak self] request, clientIdentifier in
            guard let self = self, let handler = self.requestHandler else {
                throw MCPError.serverError("No request handler available")
            }
            return try await handler(request, clientIdentifier)
        }
        
        server.setNotificationHandler { [weak self] notification in
            guard let self = self, let handler = self.notificationHandler else {
                return
            }
            try await handler(notification)
        }
        
        if let logCallback = self.logCallback {
            server.setLogCallback(logCallback)
        }
        
        _isConnected = true
    }
    
    public func disconnect() async {
        _isConnected = false
        webSocketServer?.stop()
        webSocketServer = nil
    }
    
    public func sendRequest(_ request: MCPRequest) async throws -> MCPResponse {
        throw MCPTransportError.sendError("WebSocket server transport does not support sending requests")
    }
    
    public func sendNotification(_ notification: MCPNotification) async throws {
        throw MCPTransportError.sendError("WebSocket server transport does not support sending notifications")
    }
    
    public func startListening() async throws {
        guard _isConnected, let server = webSocketServer else {
            throw MCPTransportError.notConnected
        }
        
        try await server.start()
    }
    
    public func setLogCallback(_ callback: @escaping (String) -> Void) {
        self.logCallback = callback
        webSocketServer?.setLogCallback(callback)
    }
}

