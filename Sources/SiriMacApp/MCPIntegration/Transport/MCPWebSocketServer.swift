import Foundation
import Network
import CryptoKit

/// WebSocket Server implementation for MCP using Network framework
/// Handles WebSocket upgrade handshake and frame-based communication
public final class MCPWebSocketServer {
    
    private let port: UInt16
    private let listener: NWListener?
    private var requestHandler: ((MCPRequest, String) async throws -> MCPResponse)?
    private var notificationHandler: ((MCPNotification) async throws -> Void)?
    private var logCallback: ((String) -> Void)?
    private var isListening = false
    private var apiKey: String? // Optional API key for authentication
    private var activeConnections: [String: NWConnection] = [:] // Track active WebSocket connections
    private let connectionQueue = DispatchQueue(label: "com.sirimacapp.mcp.websocket.connections", attributes: .concurrent)
    
    // WebSocket magic string for handshake
    private static let websocketMagicString = "258EAFA5-E914-47DA-95CA-C5AB0DC85B11"
    
    public init(port: UInt16, apiKey: String? = nil) throws {
        self.port = port
        self.apiKey = apiKey
        
        // Create listener on specified port
        let parameters = NWParameters.tcp
        parameters.allowLocalEndpointReuse = true
        
        guard let listener = try? NWListener(using: parameters, on: NWEndpoint.Port(rawValue: port) ?? 3000) else {
            throw MCPError.serverError("Failed to create WebSocket network listener")
        }
        
        self.listener = listener
        setupListener()
    }
    
    private func setupListener() {
        guard let listener = listener else { return }
        
        listener.newConnectionHandler = { [weak self] connection in
            self?.handleConnection(connection)
        }
        
        listener.stateUpdateHandler = { [weak self] state in
            switch state {
            case .ready:
                let port = listener.port?.rawValue ?? 0
                let message = "MCP WebSocket Server listening on port \(port)"
                self?.log(message)
            case .failed(let error):
                let message = "MCP WebSocket Server failed: \(error.localizedDescription)"
                self?.log(message)
            default:
                break
            }
        }
    }
    
    public func setRequestHandler(_ handler: @escaping (MCPRequest, String) async throws -> MCPResponse) {
        self.requestHandler = handler
    }
    
    public func setNotificationHandler(_ handler: @escaping (MCPNotification) async throws -> Void) {
        self.notificationHandler = handler
    }
    
    public func setLogCallback(_ callback: @escaping (String) -> Void) {
        self.logCallback = callback
    }
    
    /// Set API key for authentication (optional)
    public func setAPIKey(_ apiKey: String?) {
        self.apiKey = apiKey
    }
    
    private func log(_ message: String) {
        print("[MCPWebSocketServer] \(message)")
        logCallback?(message)
    }
    
    // MARK: - Server Lifecycle
    
    public func start() async throws {
        guard let listener = listener else {
            throw MCPError.serverError("Listener not initialized")
        }
        
        guard !isListening else {
            throw MCPError.serverError("Server is already listening")
        }
        
        // Start listening
        listener.start(queue: DispatchQueue.global(qos: .userInitiated))
        isListening = true
        
        // Wait for listener to be ready
        try await waitForListenerReady()
    }
    
    private func waitForListenerReady() async throws {
        guard let listener = listener else { return }
        
        return try await withCheckedThrowingContinuation { continuation in
            let startTime = Date()
            let timeout: TimeInterval = 5.0
            
            // Check current state
            switch listener.state {
            case .ready:
                continuation.resume()
                return
            case .failed(let error):
                continuation.resume(throwing: MCPError.serverError("Listener failed: \(error.localizedDescription)"))
                return
            default:
                break
            }
            
            // Set up state handler to wait for ready
            let originalHandler = listener.stateUpdateHandler
            listener.stateUpdateHandler = { state in
                switch state {
                case .ready:
                    listener.stateUpdateHandler = originalHandler
                    let elapsed = Date().timeIntervalSince(startTime)
                    self.log("Listener became ready after \(String(format: "%.2f", elapsed))s")
                    continuation.resume()
                case .failed(let error):
                    listener.stateUpdateHandler = originalHandler
                    continuation.resume(throwing: MCPError.serverError("Listener failed: \(error.localizedDescription)"))
                default:
                    break
                }
            }
            
            // Timeout protection
            Task {
                try? await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
                if case .ready = listener.state {
                    return // Already resolved
                }
                listener.stateUpdateHandler = originalHandler
                continuation.resume(throwing: MCPError.serverError("Listener did not become ready in time"))
            }
        }
    }
    
    public func stop() {
        guard isListening else {
            log("Server already stopped")
            return
        }
        
        log("Stopping WebSocket server...")
        
        // Close all active connections
        connectionQueue.sync {
            for (_, connection) in activeConnections {
                connection.cancel()
            }
            activeConnections.removeAll()
        }
        
        // Stop listener
        guard let listener = listener else {
            isListening = false
            return
        }
        
        // Store original handler
        let originalHandler = listener.stateUpdateHandler
        
        // Wait for listener to be cancelled
        let semaphore = DispatchSemaphore(value: 0)
        var cleanupDone = false
        
        listener.stateUpdateHandler = { state in
            originalHandler?(state)
            if case .cancelled = state, !cleanupDone {
                cleanupDone = true
                semaphore.signal()
            } else if case .failed = state, !cleanupDone {
                cleanupDone = true
                semaphore.signal()
            }
        }
        
        listener.cancel()
        
        // Wait up to 1.5 seconds for cancellation
        _ = semaphore.wait(timeout: .now() + 1.5)
        
        // If cleanup didn't complete, wait a bit more
        if !cleanupDone {
            Thread.sleep(forTimeInterval: 0.5)
            listener.stateUpdateHandler = originalHandler
        } else {
            // Cleanup completed, but give OS time to fully release the port
            Thread.sleep(forTimeInterval: 0.2)
        }
        
        isListening = false
        log("WebSocket server stopped")
    }
    
    // MARK: - Connection Handling
    
    private func handleConnection(_ connection: NWConnection) {
        let connectionId = UUID().uuidString
        log("New connection: \(connectionId)")
        
        connection.stateUpdateHandler = { [weak self] state in
            guard let self = self else { return }
            switch state {
            case .ready:
                self.log("Connection \(connectionId) ready, starting to receive data")
                self.startReceiving(connection: connection, connectionId: connectionId)
            case .failed(let error):
                self.log("Connection \(connectionId) failed: \(error.localizedDescription)")
                self.connectionQueue.async(flags: .barrier) {
                    self.activeConnections.removeValue(forKey: connectionId)
                }
                connection.cancel()
            case .cancelled:
                self.log("Connection \(connectionId) cancelled")
                self.connectionQueue.async(flags: .barrier) {
                    self.activeConnections.removeValue(forKey: connectionId)
                }
            default:
                break
            }
        }
        
        connection.start(queue: DispatchQueue.global(qos: .userInitiated))
    }
    
    private func startReceiving(connection: NWConnection, connectionId: String) {
        connection.receive(minimumIncompleteLength: 1, maximumLength: 8192) { [weak self] content, context, isComplete, error in
            guard let self = self else { return }
            
            if let error = error {
                self.log("Error receiving data on connection \(connectionId): \(error.localizedDescription)")
                connection.cancel()
                return
            }
            
            if let content = content, !content.isEmpty {
                self.processIncomingData(content, connection: connection, connectionId: connectionId)
            }
            
            if !isComplete {
                self.startReceiving(connection: connection, connectionId: connectionId)
            }
        }
    }
    
    private func processIncomingData(_ data: Data, connection: NWConnection, connectionId: String) {
        guard let text = String(data: data, encoding: .utf8) else {
            log("Received non-UTF-8 data on connection \(connectionId)")
            return
        }
        
        // Check if this looks like an HTTP upgrade request
        if text.hasPrefix("GET ") && text.contains("Upgrade: websocket") {
            Task {
                await handleWebSocketUpgrade(data: data, connection: connection, connectionId: connectionId)
            }
        } else {
            // Assume it's a WebSocket frame (after handshake)
            Task {
                await handleWebSocketFrame(data: data, connection: connection, connectionId: connectionId)
            }
        }
    }
    
    // MARK: - WebSocket Handshake
    
    private func handleWebSocketUpgrade(data: Data, connection: NWConnection, connectionId: String) async {
        guard let requestString = String(data: data, encoding: .utf8) else {
            log("Failed to decode upgrade request for connection \(connectionId)")
            await sendHTTPError(connection: connection, statusCode: 400, message: "Invalid request")
            return
        }
        
        let lines = requestString.components(separatedBy: "\r\n")
        guard !lines.isEmpty else {
            await sendHTTPError(connection: connection, statusCode: 400, message: "Invalid request")
            return
        }
        
        // Parse request line
        let requestLine = lines[0]
        guard requestLine.hasPrefix("GET ") else {
            await sendHTTPError(connection: connection, statusCode: 400, message: "Invalid method")
            return
        }
        
        // Extract headers
        var headers: [String: String] = [:]
        for line in lines.dropFirst() {
            if line.isEmpty {
                break
            }
            let parts = line.components(separatedBy: ": ")
            if parts.count >= 2 {
                headers[parts[0].lowercased()] = parts.dropFirst().joined(separator: ": ")
            }
        }
        
        // Validate WebSocket headers
        guard let upgrade = headers["upgrade"]?.lowercased(),
              upgrade == "websocket",
              let connectionHeader = headers["connection"]?.lowercased(),
              connectionHeader.contains("upgrade"),
              let secWebSocketKey = headers["sec-websocket-key"],
              let secWebSocketVersion = headers["sec-websocket-version"],
              secWebSocketVersion == "13" else {
            log("Invalid WebSocket upgrade request on connection \(connectionId)")
            await sendHTTPError(connection: connection, statusCode: 400, message: "Invalid WebSocket upgrade request")
            return
        }
        
        // Validate API key if required
        if let requiredAPIKey = apiKey, !requiredAPIKey.isEmpty {
            let authHeader = headers["authorization"] ?? headers["x-api-key"]
            guard let authHeader = authHeader else {
                log("Missing authentication for WebSocket connection \(connectionId)")
                await sendHTTPError(connection: connection, statusCode: 401, message: "Authentication required")
                return
            }
            
            let providedKey: String
            if authHeader.hasPrefix("Bearer ") {
                providedKey = String(authHeader.dropFirst("Bearer ".count))
            } else {
                providedKey = authHeader
            }
            
            guard providedKey == requiredAPIKey else {
                log("Invalid API key for WebSocket connection \(connectionId)")
                await sendHTTPError(connection: connection, statusCode: 401, message: "Invalid authentication")
                return
            }
        }
        
        // Generate accept key
        let acceptKey = generateWebSocketAccept(key: secWebSocketKey)
        
        // Send upgrade response
        let response = """
        HTTP/1.1 101 Switching Protocols\r\n
        Upgrade: websocket\r\n
        Connection: Upgrade\r\n
        Sec-WebSocket-Accept: \(acceptKey)\r\n
        \r\n
        """
        
        guard let responseData = response.data(using: .utf8) else {
            log("Failed to encode WebSocket upgrade response")
            return
        }
        
        await sendData(connection: connection, data: responseData)
        log("WebSocket handshake completed for connection \(connectionId)")
        
        // Store connection as active WebSocket
        connectionQueue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            self.activeConnections[connectionId] = connection
        }
        
        // Start receiving WebSocket frames
        startReceiving(connection: connection, connectionId: connectionId)
    }
    
    private func generateWebSocketAccept(key: String) -> String {
        let combined = key + Self.websocketMagicString
        guard let combinedData = combined.data(using: .utf8) else {
            return ""
        }
        
        // Compute SHA-1 hash using CryptoKit's Insecure.SHA1
        // WebSocket spec requires SHA-1 for the handshake, so we use Insecure.SHA1
        let hash = Insecure.SHA1.hash(data: combinedData)
        
        // Base64 encode
        return Data(hash).base64EncodedString()
    }
    
    // MARK: - WebSocket Frame Handling
    
    private func handleWebSocketFrame(data: Data, connection: NWConnection, connectionId: String) async {
        // Parse WebSocket frame
        guard data.count >= 2 else {
            log("WebSocket frame too short on connection \(connectionId)")
            return
        }
        
        let byte1 = data[0]
        let byte2 = data[1]
        
        let fin = (byte1 & 0x80) != 0
        let opcode = byte1 & 0x0F
        let masked = (byte2 & 0x80) != 0
        var payloadLength = Int(byte2 & 0x7F)
        
        var offset = 2
        
        // Extended payload length
        if payloadLength == 126 {
            guard data.count >= 4 else { return }
            payloadLength = Int(data[offset]) << 8 | Int(data[offset + 1])
            offset += 2
        } else if payloadLength == 127 {
            guard data.count >= 10 else { return }
            // For simplicity, we'll limit to 32-bit (skip first 4 bytes)
            payloadLength = Int(data[offset + 4]) << 24 | Int(data[offset + 5]) << 16 | Int(data[offset + 6]) << 8 | Int(data[offset + 7])
            offset += 8
        }
        
        // Masking key (client must mask)
        var maskingKey: [UInt8]?
        if masked {
            guard data.count >= offset + 4 else { return }
            maskingKey = Array(data[offset..<offset + 4])
            offset += 4
        }
        
        // Payload
        guard data.count >= offset + payloadLength else {
            // Need more data
            return
        }
        
        var payload = Array(data[offset..<offset + payloadLength])
        
        // Unmask payload if needed
        if let maskingKey = maskingKey {
            for i in 0..<payload.count {
                payload[i] ^= maskingKey[i % 4]
            }
        }
        
        // Handle frame based on opcode
        switch opcode {
        case 0x1: // Text frame
            guard let text = String(bytes: payload, encoding: .utf8) else {
                log("Invalid UTF-8 in WebSocket text frame on connection \(connectionId)")
                return
            }
            await processMessage(text, connection: connection, connectionId: connectionId)
            
        case 0x2: // Binary frame
            // For MCP, we primarily use text frames, but support binary
            if let text = String(bytes: payload, encoding: .utf8) {
                await processMessage(text, connection: connection, connectionId: connectionId)
            }
            
        case 0x8: // Close frame
            log("Received close frame on connection \(connectionId)")
            await sendCloseFrame(connection: connection)
            connection.cancel()
            
        case 0x9: // Ping frame
            await sendPongFrame(connection: connection)
            
        case 0xA: // Pong frame
            // No action needed
            break
            
        default:
            log("Unsupported WebSocket opcode \(opcode) on connection \(connectionId)")
        }
        
        // If this wasn't the final frame, continue receiving
        if !fin {
            startReceiving(connection: connection, connectionId: connectionId)
        }
    }
    
    // MARK: - Message Processing
    
    private func processMessage(_ text: String, connection: NWConnection, connectionId: String) async {
        do {
            // Try to parse as request
            if let request = try? MCPMessageSerializer.deserialize(text, as: MCPRequest.self) {
                guard let handler = requestHandler else {
                    return
                }
                
                let response = try await handler(request, connectionId)
                await sendWebSocketMessage(connection: connection, text: try MCPMessageSerializer.serialize(response))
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
            
            log("Received unparseable message on connection \(connectionId): \(text.prefix(100))")
        } catch {
            log("Error processing message on connection \(connectionId): \(error.localizedDescription)")
        }
    }
    
    // MARK: - WebSocket Frame Sending
    
    private func sendWebSocketMessage(connection: NWConnection, text: String) async {
        guard let textData = text.data(using: .utf8) else {
            log("Failed to encode WebSocket message")
            return
        }
        
        let frame = buildWebSocketFrame(opcode: 0x1, payload: Array(textData), fin: true)
        await sendData(connection: connection, data: Data(frame))
    }
    
    private func sendCloseFrame(connection: NWConnection) async {
        let frame = buildWebSocketFrame(opcode: 0x8, payload: [], fin: true)
        await sendData(connection: connection, data: Data(frame))
    }
    
    private func sendPongFrame(connection: NWConnection) async {
        let frame = buildWebSocketFrame(opcode: 0xA, payload: [], fin: true)
        await sendData(connection: connection, data: Data(frame))
    }
    
    private func buildWebSocketFrame(opcode: UInt8, payload: [UInt8], fin: Bool) -> [UInt8] {
        var frame: [UInt8] = []
        
        // Byte 1: FIN (1 bit) + RSV (3 bits) + Opcode (4 bits)
        let byte1: UInt8 = (fin ? 0x80 : 0x00) | opcode
        frame.append(byte1)
        
        // Byte 2: MASK (1 bit) + Payload length (7 bits)
        var byte2: UInt8 = 0x00 // Server doesn't mask
        
        let payloadLength = payload.count
        if payloadLength < 126 {
            byte2 |= UInt8(payloadLength)
            frame.append(byte2)
        } else if payloadLength < 65536 {
            byte2 |= 126
            frame.append(byte2)
            frame.append(UInt8((payloadLength >> 8) & 0xFF))
            frame.append(UInt8(payloadLength & 0xFF))
        } else {
            byte2 |= 127
            frame.append(byte2)
            // For simplicity, limit to 32-bit length
            frame.append(0)
            frame.append(0)
            frame.append(0)
            frame.append(0)
            frame.append(UInt8((payloadLength >> 24) & 0xFF))
            frame.append(UInt8((payloadLength >> 16) & 0xFF))
            frame.append(UInt8((payloadLength >> 8) & 0xFF))
            frame.append(UInt8(payloadLength & 0xFF))
        }
        
        // Payload
        frame.append(contentsOf: payload)
        
        return frame
    }
    
    // MARK: - HTTP Error Response
    
    private func sendHTTPError(connection: NWConnection, statusCode: Int, message: String) async {
        let statusText: String
        switch statusCode {
        case 400: statusText = "Bad Request"
        case 401: statusText = "Unauthorized"
        case 404: statusText = "Not Found"
        case 500: statusText = "Internal Server Error"
        default: statusText = "Error"
        }
        
        let errorBody = """
        {"error":"\(message)"}
        """
        
        let response = """
        HTTP/1.1 \(statusCode) \(statusText)\r\n
        Content-Type: application/json\r\n
        Content-Length: \(errorBody.utf8.count)\r\n
        \r\n
        \(errorBody)
        """
        
        guard let responseData = response.data(using: .utf8) else {
            return
        }
        
        await sendData(connection: connection, data: responseData)
    }
    
    private func sendData(connection: NWConnection, data: Data) async {
        await withCheckedContinuation { continuation in
            connection.send(content: data, completion: .contentProcessed({ error in
                if let error = error {
                    print("[MCPWebSocketServer] Error sending data: \(error.localizedDescription)")
                }
                continuation.resume()
            }))
        }
    }
    
    // MARK: - Client Identifier Extraction
    
    private func extractClientIdentifier(from connection: NWConnection) -> String {
        if let remoteEndpoint = connection.currentPath?.remoteEndpoint,
           case .hostPort(let host, _) = remoteEndpoint {
            switch host {
            case .ipv4(let ipv4):
                return ipv4.debugDescription
            case .ipv6(let ipv6):
                return ipv6.debugDescription
            case .name(let name, _):
                return name
            @unknown default:
                return "unknown"
            }
        }
        return "websocket-\(UUID().uuidString.prefix(8))"
    }
}

