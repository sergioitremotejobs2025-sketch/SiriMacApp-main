import Foundation
import Network

/// HTTP Server implementation for MCP using Network framework
public final class MCPHTTPServer {
    
    private let port: UInt16
    private let listener: NWListener?
    private var requestHandler: ((MCPRequest, String) async throws -> MCPResponse)?
    private var logCallback: ((String) -> Void)?
    private var isListening = false
    private var apiKey: String? // Optional API key for authentication
    private var metricsProvider: (() -> MCPRequestMetrics)? // Optional metrics provider for /metrics endpoint
    private var isTLSEnabled: Bool = false // Track TLS state
    
    public init(port: UInt16, enableTLS: Bool = false) throws {
        self.port = port
        self.isTLSEnabled = enableTLS
        
        // Create listener on specified port with TLS support if enabled
        let parameters = NWParameters.tcp
        parameters.allowLocalEndpointReuse = true
        
        // Configure TLS if enabled
        if enableTLS {
            // Add TLS protocol to the protocol stack
            let tlsOptions = NWProtocolTLS.Options()
            
            // For now, we'll use system certificate validation
            // In production, you would load your own certificate and key
            // Example (commented out):
            // let secIdentity = ... // Load your identity from certificate/key files
            // sec_protocol_options_set_local_identity(tlsOptions.securityProtocolOptions, secIdentity)
            
            // Set TLS as the application protocol
            parameters.defaultProtocolStack.applicationProtocols.insert(tlsOptions, at: 0)
        }
        
        guard let listener = try? NWListener(using: parameters, on: NWEndpoint.Port(rawValue: port) ?? 3000) else {
            throw MCPError.serverError("Failed to create network listener")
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
                // Use stored TLS state for protocol name
                let protocolName = self?.isTLSEnabled == true ? "HTTPS" : "HTTP"
                let message = "MCP \(protocolName) Server listening on port \(port)"
                self?.log(message)
            case .failed(let error):
                let message = "MCP HTTP Server failed: \(error.localizedDescription)"
                self?.log(message)
            default:
                break
            }
        }
    }
    
    public func setRequestHandler(_ handler: @escaping (MCPRequest, String) async throws -> MCPResponse) {
        self.requestHandler = handler
    }
    
    // Backward compatibility - handler without client identifier
    private var simpleRequestHandler: ((MCPRequest) async throws -> MCPResponse)?
    
    public func setSimpleRequestHandler(_ handler: @escaping (MCPRequest) async throws -> MCPResponse) {
        self.simpleRequestHandler = handler
        // Wrap it to include client identifier
        self.requestHandler = { request, _ in
            return try await handler(request)
        }
    }
    
    public func setLogCallback(_ callback: @escaping (String) -> Void) {
        self.logCallback = callback
    }
    
    /// Set API key for authentication (optional)
    /// If set, all requests must include this API key in the Authorization header
    public func setAPIKey(_ apiKey: String?) {
        self.apiKey = apiKey
    }
    
    /// Set metrics provider for /metrics endpoint
    public func setMetricsProvider(_ provider: @escaping () -> MCPRequestMetrics) {
        self.metricsProvider = provider
    }
    
    private func log(_ message: String) {
        print("[MCPHTTPServer] \(message)")
        logCallback?(message)
    }
    
    public func start() async throws {
        guard let listener = listener else {
            throw MCPError.serverError("Listener not initialized")
        }
        
        guard !isListening else {
            throw MCPError.invalidRequest("Server already listening")
        }
        
        // Start listening and wait for ready state
        listener.start(queue: .global(qos: .userInitiated))
        isListening = true
        
        // Wait for listener to actually become ready
        // The listener transitions to .ready state asynchronously
        try await waitForListenerReady(listener: listener, timeout: 5.0)
    }
    
    /// Wait for the listener to transition to ready state
    private func waitForListenerReady(listener: NWListener, timeout: TimeInterval) async throws {
        let startTime = Date()
        var lastState: NWListener.State = listener.state
        
        log("Waiting for listener to become ready (current state: \(stateDescription(listener.state)))...")
        
        while Date().timeIntervalSince(startTime) < timeout {
            let currentState = listener.state
            
            // Log state changes
            if currentState != lastState {
                log("Listener state changed: \(stateDescription(lastState)) → \(stateDescription(currentState))")
                lastState = currentState
            }
            
            switch currentState {
            case .ready:
                let elapsed = String(format: "%.2f", Date().timeIntervalSince(startTime))
                log("Listener ready after \(elapsed)s")
                return
            case .failed(let error):
                // Use error description for compatibility across macOS versions
                let errorCode = (error as NSError).code
                let errorMsg = "Listener failed: \(error.localizedDescription) (code: \(errorCode))"
                log(errorMsg)
                throw MCPError.serverError(errorMsg)
            case .cancelled:
                log("Listener was cancelled")
                throw MCPError.serverError("Listener was cancelled")
            case .setup, .waiting:
                // Still transitioning to ready, wait a bit
                try await Task.sleep(nanoseconds: 50_000_000) // 50ms
            @unknown default:
                // Unknown state, wait and retry
                try await Task.sleep(nanoseconds: 50_000_000) // 50ms
            }
        }
        
        // Timeout reached
        let elapsed = String(format: "%.2f", Date().timeIntervalSince(startTime))
        let timeoutMsg = "Listener did not become ready within \(timeout)s (elapsed: \(elapsed)s, final state: \(stateDescription(listener.state)))"
        log(timeoutMsg)
        throw MCPError.serverError(timeoutMsg)
    }
    
    /// Get a human-readable description of listener state
    private func stateDescription(_ state: NWListener.State) -> String {
        switch state {
        case .setup: return "setup"
        case .waiting: return "waiting"
        case .ready: return "ready"
        case .failed(let error): return "failed(\(error.localizedDescription))"
        case .cancelled: return "cancelled"
        @unknown default: return "unknown"
        }
    }
    
    public func stop() {
        guard let listener = listener else { return }
        
        // Store the original state handler
        let originalHandler = listener.stateUpdateHandler
        
        // Cancel the listener to stop accepting new connections
        listener.cancel()
        
        // Wait a moment for the listener to fully stop and release the port
        // This helps prevent "Address already in use" errors in rapid test runs
        // We temporarily set a handler to detect cancellation, then restore the original
        let semaphore = DispatchSemaphore(value: 0)
        var cleanupDone = false
        
        listener.stateUpdateHandler = { state in
            // Call original handler first if it exists
            originalHandler?(state)
            
            // Check if cleanup is done
            if case .cancelled = state, !cleanupDone {
                cleanupDone = true
                semaphore.signal()
            } else if case .failed = state, !cleanupDone {
                cleanupDone = true
                semaphore.signal()
            }
        }
        
        // Give sufficient timeout for cleanup (1.5 seconds)
        // This ensures the OS has time to fully release the port binding
        _ = semaphore.wait(timeout: .now() + 1.5)
        
        // If cleanup didn't complete, wait a bit more for OS to release port
        if !cleanupDone {
            // Give OS additional time to release the port binding
            Thread.sleep(forTimeInterval: 0.5)
            listener.stateUpdateHandler = originalHandler
        } else {
            // Cleanup completed, but give OS a moment to fully release the port
            // This is especially important for rapid test runs
            Thread.sleep(forTimeInterval: 0.2)
        }
        
        isListening = false
        requestHandler = nil
        logCallback = nil
    }
    
    private func handleConnection(_ connection: NWConnection) {
        log("New connection received")
        connection.start(queue: .global())
        
        // Accumulate data for multi-packet requests (using a class to allow mutation in closures)
        final class DataAccumulator: @unchecked Sendable {
            var data = Data()
        }
        let accumulator = DataAccumulator()
        
        func receiveMore() {
            connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { [weak self] data, _, isComplete, error in
                guard let self = self else {
                    connection.cancel()
                    return
                }
                
                if let error = error {
                    self.log("Connection error: \(error.localizedDescription)")
                    connection.cancel()
                    return
                }
                
                if let data = data, !data.isEmpty {
                    // Prevent buffer overflow attacks - maximum 10MB total request
                    let maxRequestSize = 10 * 1024 * 1024 // 10MB
                    if accumulator.data.count + data.count > maxRequestSize {
                        self.log("Request size exceeds maximum allowed size (10MB)")
                        connection.cancel()
                        return
                    }
                    
                    accumulator.data.append(data)
                    let currentData = accumulator.data
                    
                    // Check if we have complete request by parsing headers
                    if let contentLength = self.parseContentLength(from: currentData) {
                        let headerEnd = self.findHeaderEnd(in: currentData)
                        if let headerEnd = headerEnd {
                            let expectedTotalSize = headerEnd + contentLength
                            if currentData.count >= expectedTotalSize {
                                // We have complete request
                                let bodyData = currentData.subdata(in: headerEnd..<expectedTotalSize)
                                Task {
                                    await self.processHTTPRequest(headerData: currentData.subdata(in: 0..<headerEnd), bodyData: bodyData, connection: connection)
                                }
                                return
                            } else {
                                // Need more data
                                if !isComplete {
                                    receiveMore()
                                } else {
                                    self.log("Connection closed before complete request received")
                                    connection.cancel()
                                }
                                return
                            }
                        } else {
                            // Headers not complete yet
                            if !isComplete {
                                receiveMore()
                            } else {
                                self.log("Connection closed with incomplete headers")
                                connection.cancel()
                            }
                            return
                        }
                    } else {
                        // Try to find header end to see if we can process
                        if let headerEnd = self.findHeaderEnd(in: currentData) {
                            // We have headers but no Content-Length - might be GET or other without body
                            let headerData = currentData.subdata(in: 0..<headerEnd)
                            Task {
                                await self.processHTTPRequest(headerData: headerData, bodyData: Data(), connection: connection)
                            }
                            return
                        } else {
                            // Still building headers
                            if !isComplete {
                                receiveMore()
                            } else {
                                self.log("Connection closed with incomplete request")
                                connection.cancel()
                            }
                            return
                        }
                    }
                } else if isComplete {
                    // Connection closed with no more data
                    if accumulator.data.isEmpty {
                        connection.cancel()
                    } else {
                        self.log("Connection closed with incomplete request")
                        connection.cancel()
                    }
                } else {
                    // No data but not complete - continue receiving
                    receiveMore()
                }
            }
        }
        
        receiveMore()
    }
    
    private func parseContentLength(from data: Data) -> Int? {
        guard let headerString = String(data: data, encoding: .utf8) else { return nil }
        
        let lines = headerString.components(separatedBy: "\r\n")
        for line in lines {
            if line.lowercased().hasPrefix("content-length:") {
                let lengthString = line.dropFirst("content-length:".count).trimmingCharacters(in: .whitespacesAndNewlines)
                if let length = Int(lengthString), length >= 0 {
                    return length
                }
            }
        }
        return nil
    }
    
    private func findHeaderEnd(in data: Data) -> Int? {
        guard let dataString = String(data: data, encoding: .utf8) else { return nil }
        
        if let range = dataString.range(of: "\r\n\r\n") {
            // Return the byte offset after \r\n\r\n
            let headerString = String(dataString[..<range.upperBound])
            return headerString.data(using: .utf8)?.count
        }
        return nil
    }
    
    private func extractClientIdentifier(from connection: NWConnection) -> String {
        // Try to get remote endpoint information for client identification
        if let remoteEndpoint = connection.currentPath?.remoteEndpoint,
           case .hostPort(let host, _) = remoteEndpoint {
            // Use IP address as client identifier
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
        // Fallback to connection-based identifier
        return "connection-\(ObjectIdentifier(connection).debugDescription)"
    }
    
    /// Extract API key from HTTP headers
    /// Supports both "Authorization: Bearer <key>" and "X-API-Key: <key>" formats
    private func extractAPIKey(from headerString: String) -> String? {
        let lines = headerString.components(separatedBy: "\r\n")
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespacesAndNewlines)
            
            // Check for Authorization: Bearer <key>
            if trimmed.lowercased().hasPrefix("authorization:") {
                let value = String(trimmed.dropFirst("authorization:".count)).trimmingCharacters(in: .whitespacesAndNewlines)
                if value.lowercased().hasPrefix("bearer ") {
                    let key = String(value.dropFirst("bearer ".count)).trimmingCharacters(in: .whitespacesAndNewlines)
                    return key.isEmpty ? nil : key
                }
            }
            
            // Check for X-API-Key: <key>
            if trimmed.lowercased().hasPrefix("x-api-key:") {
                let key = String(trimmed.dropFirst("x-api-key:".count)).trimmingCharacters(in: .whitespacesAndNewlines)
                return key.isEmpty ? nil : key
            }
        }
        
        return nil
    }
    
    private func processHTTPRequest(headerData: Data, bodyData: Data, connection: NWConnection) async {
        // Parse HTTP headers
        guard let headerString = String(data: headerData, encoding: .utf8) else {
            print("[MCPHTTPServer] Failed to decode headers as UTF-8")
            await sendHTTPErrorResponse(connection: connection, statusCode: 400, message: "Invalid request encoding")
            return
        }
        
        let lines = headerString.components(separatedBy: "\r\n")
        guard !lines.isEmpty else {
            print("[MCPHTTPServer] Empty request headers")
            await sendHTTPErrorResponse(connection: connection, statusCode: 400, message: "Invalid request")
            return
        }
        
        let requestLine = lines[0]
        let components = requestLine.components(separatedBy: " ")
        
        guard components.count >= 2 else {
            print("[MCPHTTPServer] Invalid request line: \(requestLine)")
            await sendHTTPErrorResponse(connection: connection, statusCode: 400, message: "Invalid request line")
            return
        }
        
        let method = components[0]
        let path = components[1]
        
        log("Received \(method) \(path) from client")
        
        // Handle OPTIONS for CORS
        if method == "OPTIONS" {
            await sendCORSResponse(connection: connection)
            return
        }
        
        // Handle GET requests to /health endpoint
        if method == "GET" && path == "/health" {
            await sendHealthCheckResponse(connection: connection)
            return
        }
        
        // Handle GET requests to /metrics endpoint
        if method == "GET" && path == "/metrics" {
            await sendMetricsResponse(connection: connection)
            return
        }
        
        // Only handle POST requests to /mcp endpoint
        guard method == "POST" && path == "/mcp" else {
            print("[MCPHTTPServer] Rejected request: \(method) \(path)")
            await sendHTTPErrorResponse(connection: connection, statusCode: 404, message: "Not found")
            return
        }
        
        // Validate API key if authentication is required
        if let requiredAPIKey = apiKey, !requiredAPIKey.isEmpty {
            let providedKey = extractAPIKey(from: headerString)
            guard let providedKey = providedKey, providedKey == requiredAPIKey else {
                log("Authentication failed: Invalid or missing API key for client: \(extractClientIdentifier(from: connection))")
                await sendHTTPErrorResponse(connection: connection, statusCode: 401, message: "Authentication failed: Invalid or missing API key")
                return
            }
            log("Request authenticated successfully for client: \(extractClientIdentifier(from: connection))")
        }
        
        // Validate request body size (prevent DoS attacks)
        // Maximum 10MB body size
        let maxBodySize = 10 * 1024 * 1024 // 10MB
        if bodyData.count > maxBodySize {
            print("[MCPHTTPServer] Request body too large: \(bodyData.count) bytes (max: \(maxBodySize))")
            await sendHTTPErrorResponse(connection: connection, statusCode: 413, message: "Request entity too large")
            return
        }
        
        // Parse body
        guard let bodyString = String(data: bodyData, encoding: .utf8) else {
            print("[MCPHTTPServer] Failed to decode body as UTF-8, body size: \(bodyData.count)")
            await sendHTTPErrorResponse(connection: connection, statusCode: 400, message: "Invalid body encoding")
            return
        }
        
        // Parse MCP request
        let mcpRequest: MCPRequest
        do {
            mcpRequest = try MCPMessageSerializer.deserialize(bodyString, as: MCPRequest.self)
            log("Parsed MCP request: method=\(mcpRequest.method), id=\(mcpRequest.id)")
        } catch {
            log("Failed to parse MCP request: \(error.localizedDescription)")
            print("[MCPHTTPServer] Body content (first 200 chars): \(String(bodyString.prefix(200)))")
            await sendHTTPErrorResponse(connection: connection, statusCode: 400, message: "Invalid MCP request: \(error.localizedDescription)")
            return
        }
        
        // Handle request
        guard let handler = requestHandler else {
            log("No request handler configured")
            await sendHTTPErrorResponse(connection: connection, statusCode: 500, message: "No handler configured")
            return
        }
        
        // Extract client identifier for rate limiting and metrics
        let clientIdentifier = extractClientIdentifier(from: connection)
        
        do {
            let startTime = Date()
            let mcpResponse = try await handler(mcpRequest, clientIdentifier)
            let duration = Date().timeIntervalSince(startTime)
            
            // Log response structure before serialization with timing
            log("Response created for request id=\(mcpRequest.id), method=\(mcpRequest.method), duration=\(String(format: "%.2f", duration))s")
            if let result = mcpResponse.result {
                print("[MCPHTTPServer] Response has result, type: \(type(of: result.value))")
            }
            
            let responseJSON = try MCPMessageSerializer.serialize(mcpResponse)
            log("Sending response for request id=\(mcpRequest.id), size=\(responseJSON.utf8.count) bytes, duration=\(String(format: "%.2f", duration))s")
            await sendHTTPResponse(connection: connection, statusCode: 200, body: responseJSON)
        } catch let error as MCPError {
            // Handle MCP-specific errors with appropriate HTTP status codes
            let statusCode: Int
            let errorMessage: String
            
            switch error {
            case .requestTimeout(let message):
                // Rate limiting errors should return 429 Too Many Requests
                if message.contains("Rate limit") || message.contains("rate limit") {
                    statusCode = 429
                    errorMessage = message
                    log("Rate limit exceeded for client: \(clientIdentifier)")
                    // Calculate retry after (default to 60 seconds if we can't determine)
                    // This is a simple default - in production, you'd query the rate limiter
                    let retryAfter = 60 // Default retry after 60 seconds
                    await sendHTTPErrorResponse(connection: connection, statusCode: statusCode, message: errorMessage, retryAfter: retryAfter)
                    return
                } else {
                    statusCode = 408
                    errorMessage = message
                }
            case .authenticationFailed:
                statusCode = 401
                errorMessage = error.localizedDescription
            case .permissionDenied:
                statusCode = 403
                errorMessage = error.localizedDescription
            case .invalidRequest, .invalidParameters:
                statusCode = 400
                errorMessage = error.localizedDescription
            case .resourceNotFound:
                statusCode = 404
                errorMessage = error.localizedDescription
            case .toolNotFound:
                statusCode = 404
                errorMessage = error.localizedDescription
            default:
                statusCode = 500
                errorMessage = error.localizedDescription
            }
            
            log("MCP error handling request id=\(mcpRequest.id): \(errorMessage) (status: \(statusCode))")
            await sendHTTPErrorResponse(connection: connection, statusCode: statusCode, message: errorMessage)
        } catch {
            log("Error handling MCP request id=\(mcpRequest.id): \(error.localizedDescription)")
            print("[MCPHTTPServer] Error type: \(type(of: error))")
            if let encodingError = error as? EncodingError {
                print("[MCPHTTPServer] EncodingError details: \(encodingError)")
            }
            await sendHTTPErrorResponse(connection: connection, statusCode: 500, message: "Internal server error: \(error.localizedDescription)")
        }
    }
    
    private func sendHTTPResponse(connection: NWConnection, statusCode: Int, body: String) async {
        let statusText: String
        switch statusCode {
        case 200: statusText = "OK"
        case 204: statusText = "No Content"
        case 400: statusText = "Bad Request"
        case 401: statusText = "Unauthorized"
        case 403: statusText = "Forbidden"
        case 404: statusText = "Not Found"
        case 408: statusText = "Request Timeout"
        case 413: statusText = "Payload Too Large"
        case 429: statusText = "Too Many Requests"
        case 500: statusText = "Internal Server Error"
        default: statusText = "Unknown"
        }
        
        let response = """
        HTTP/1.1 \(statusCode) \(statusText)\r\n
        Content-Type: application/json\r\n
        Content-Length: \(body.utf8.count)\r\n
        Access-Control-Allow-Origin: *\r\n
        Access-Control-Allow-Methods: POST, OPTIONS\r\n
        Access-Control-Allow-Headers: Content-Type\r\n
        \r\n
        \(body)
        """
        
        guard let responseData = response.data(using: .utf8) else {
            print("[MCPHTTPServer] Failed to encode response as UTF-8")
            return
        }
        
        await withCheckedContinuation { continuation in
            connection.send(content: responseData, completion: .contentProcessed({ error in
                if let error = error {
                    print("[MCPHTTPServer] Error sending HTTP response: \(error.localizedDescription)")
                } else {
                    print("[MCPHTTPServer] Response sent successfully")
                }
                connection.cancel()
                continuation.resume()
            }))
        }
    }
    
    private func sendHTTPErrorResponse(connection: NWConnection, statusCode: Int, message: String, retryAfter: Int? = nil) async {
        var headers: [String: String] = [
            "Content-Type": "application/json"
        ]
        
        // Add Retry-After header for rate limiting (429)
        if statusCode == 429, let retryAfter = retryAfter {
            headers["Retry-After"] = "\(retryAfter)"
        }
        
        let statusText: String
        switch statusCode {
        case 200: statusText = "OK"
        case 204: statusText = "No Content"
        case 400: statusText = "Bad Request"
        case 401: statusText = "Unauthorized"
        case 403: statusText = "Forbidden"
        case 404: statusText = "Not Found"
        case 408: statusText = "Request Timeout"
        case 413: statusText = "Payload Too Large"
        case 429: statusText = "Too Many Requests"
        case 500: statusText = "Internal Server Error"
        default: statusText = "Unknown"
        }
        
        let errorBody = """
        {"error":"\(message)"}
        """
        
        // Build HTTP response with custom headers
        var responseHeaders = """
        HTTP/1.1 \(statusCode) \(statusText)\r\n
        Content-Type: application/json\r\n
        Content-Length: \(errorBody.utf8.count)\r\n
        Access-Control-Allow-Origin: *\r\n
        Access-Control-Allow-Methods: POST, OPTIONS\r\n
        Access-Control-Allow-Headers: Content-Type\r\n
        """
        
        // Add Retry-After header if provided
        if let retryAfter = headers["Retry-After"] {
            responseHeaders += "Retry-After: \(retryAfter)\r\n"
        }
        
        responseHeaders += "\r\n"
        responseHeaders += errorBody
        
        guard let responseData = responseHeaders.data(using: .utf8) else {
            print("[MCPHTTPServer] Failed to encode error response as UTF-8")
            return
        }
        
        await withCheckedContinuation { continuation in
            connection.send(content: responseData, completion: .contentProcessed({ error in
                if let error = error {
                    print("[MCPHTTPServer] Error sending HTTP error response: \(error.localizedDescription)")
                }
                connection.cancel()
                continuation.resume()
            }))
        }
    }
    
    private func sendCORSResponse(connection: NWConnection) async {
        let response = """
        HTTP/1.1 204 No Content\r\n
        Access-Control-Allow-Origin: *\r\n
        Access-Control-Allow-Methods: POST, OPTIONS\r\n
        Access-Control-Allow-Headers: Content-Type\r\n
        \r\n
        """
        
        guard let responseData = response.data(using: .utf8) else {
            print("[MCPHTTPServer] Failed to encode CORS response as UTF-8")
            return
        }
        
        await withCheckedContinuation { continuation in
            connection.send(content: responseData, completion: .contentProcessed({ error in
                if let error = error {
                    print("[MCPHTTPServer] Error sending CORS response: \(error.localizedDescription)")
                }
                connection.cancel()
                continuation.resume()
            }))
        }
    }
    
    private func sendHealthCheckResponse(connection: NWConnection) async {
        // Health check response indicating server is running
        let healthData: [String: Any] = [
            "status": "healthy",
            "service": "SiriMacApp MCP Server",
            "timestamp": ISO8601DateFormatter().string(from: Date()),
            "transport": "HTTP"
        ]
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: healthData, options: .prettyPrinted),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            await sendHTTPErrorResponse(connection: connection, statusCode: 500, message: "Failed to generate health check response")
            return
        }
        
        log("Health check requested - server is healthy")
        await sendHTTPResponse(connection: connection, statusCode: 200, body: jsonString)
    }
    
    private func sendMetricsResponse(connection: NWConnection) async {
        guard let metricsProvider = metricsProvider else {
            await sendHTTPErrorResponse(connection: connection, statusCode: 503, message: "Metrics collection not available")
            return
        }
        
        let metrics = metricsProvider()
        
        // Convert metrics to JSON-compatible dictionary
        var metricsDict: [String: Any] = [
            "totalRequests": metrics.totalRequests,
            "successfulRequests": metrics.successfulRequests,
            "failedRequests": metrics.failedRequests,
            "totalProcessingTime": metrics.totalProcessingTime,
            "averageProcessingTime": metrics.averageProcessingTime,
            "uptime": metrics.uptime,
            "requestsPerSecond": metrics.requestsPerSecond,
            "requestsByMethod": metrics.requestsByMethod,
            "errorsByType": metrics.errorsByType,
            "startTime": ISO8601DateFormatter().string(from: metrics.startTime)
        ]
        
        if let lastRequestTime = metrics.lastRequestTime {
            metricsDict["lastRequestTime"] = ISO8601DateFormatter().string(from: lastRequestTime)
        }
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: metricsDict, options: .prettyPrinted),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            await sendHTTPErrorResponse(connection: connection, statusCode: 500, message: "Failed to generate metrics response")
            return
        }
        
        log("Metrics requested - returning metrics data")
        await sendHTTPResponse(connection: connection, statusCode: 200, body: jsonString)
    }
}

