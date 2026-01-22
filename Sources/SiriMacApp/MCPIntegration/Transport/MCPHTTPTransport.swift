import Foundation

/// HTTP-based MCP transport implementation
/// Uses URLSession for HTTP communication
public final class MCPHTTPTransport: MCPTransport {
    
    public let transportType: MCPTransportType = .http
    
    private let baseURL: URL
    private let session: URLSession
    private let timeout: TimeInterval
    private let maxRetries: Int
    private let apiKey: String?
    private var _isConnected = false
    
    public var isConnected: Bool {
        return _isConnected
    }
    
    // MARK: - Initialization
    
    public init(baseURL: URL, 
                session: URLSession = .shared,
                timeout: TimeInterval = 30.0,
                maxRetries: Int = 3,
                apiKey: String? = nil) {
        self.baseURL = baseURL
        self.session = session
        self.timeout = timeout
        self.maxRetries = maxRetries
        self.apiKey = apiKey
    }
    
    /// Add authentication headers to a URLRequest
    private func addAuthHeaders(to request: inout URLRequest) {
        if let apiKey = apiKey {
            // Support both Authorization: Bearer and X-API-Key headers
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
            request.setValue(apiKey, forHTTPHeaderField: "X-API-Key")
        }
    }
    
    // MARK: - Connection Management
    
    public func connect() async throws {
        guard !_isConnected else {
            print("[MCPHTTPTransport] Already connected")
            return
        }
        
        // For HTTP transport, "connection" means verifying the server is reachable
        // Try health endpoint first, then fallback to MCP endpoint
        var connectionVerified = false
        
        // Try health endpoint
        let healthURL = baseURL.appendingPathComponent("health")
        var healthRequest = URLRequest(url: healthURL)
        healthRequest.timeoutInterval = min(timeout, 5.0) // Use shorter timeout for health check
        addAuthHeaders(to: &healthRequest)
        
        do {
            let (_, response) = try await session.data(for: healthRequest)
            
            if let httpResponse = response as? HTTPURLResponse,
               (200...299).contains(httpResponse.statusCode) {
                connectionVerified = true
                print("[MCPHTTPTransport] Health check successful")
            } else {
                print("[MCPHTTPTransport] Health check returned status: \((response as? HTTPURLResponse)?.statusCode ?? 0)")
            }
        } catch {
            print("[MCPHTTPTransport] Health endpoint not available (this is okay): \(error.localizedDescription)")
        }
        
        // If health check failed, try MCP endpoint as fallback
        if !connectionVerified {
            let mcpURL = baseURL.appendingPathComponent("mcp")
            var testRequest = URLRequest(url: mcpURL)
            testRequest.httpMethod = "POST"
            testRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
            testRequest.timeoutInterval = min(timeout, 5.0)
            addAuthHeaders(to: &testRequest)
            
            // Send a ping request to verify connectivity
            let pingRequest = MCPRequest(id: 0, method: "ping", params: nil)
            do {
                let jsonString = try MCPMessageSerializer.serialize(pingRequest)
                if let jsonData = jsonString.data(using: .utf8) {
                    testRequest.httpBody = jsonData
                    
                    let (_, response) = try await session.data(for: testRequest)
                    
                    if let httpResponse = response as? HTTPURLResponse,
                       (200...299).contains(httpResponse.statusCode) || httpResponse.statusCode == 400 {
                        // 400 is acceptable - means server is reachable and parsing requests
                        connectionVerified = true
                        print("[MCPHTTPTransport] MCP endpoint verification successful")
                    }
                }
            } catch {
                print("[MCPHTTPTransport] MCP endpoint verification failed: \(error.localizedDescription)")
                throw MCPTransportError.receiveError("Cannot connect to MCP server: \(error.localizedDescription)")
            }
        }
        
        if connectionVerified {
            _isConnected = true
            print("[MCPHTTPTransport] Connection verified successfully")
        } else {
            // If we couldn't verify but want to allow connection anyway
            _isConnected = true
            print("[MCPHTTPTransport] Connected (could not verify, will attempt on first request)")
        }
    }
    
    public func disconnect() async {
        guard _isConnected else {
            return
        }
        
        _isConnected = false
        print("[MCPHTTPTransport] Disconnected from \(baseURL.absoluteString)")
    }
    
    // MARK: - Message Sending
    
    public func sendRequest(_ request: MCPRequest) async throws -> MCPResponse {
        guard _isConnected else {
            throw MCPTransportError.notConnected
        }
        
        let requestURL = baseURL.appendingPathComponent("mcp")
        
        var urlRequest = URLRequest(url: requestURL)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.timeoutInterval = timeout
        addAuthHeaders(to: &urlRequest)
        
        // Serialize request to JSON
        let jsonString = try MCPMessageSerializer.serialize(request)
        print("[MCPHTTPTransport] Serialized request JSON (first 200 chars): \(jsonString.prefix(200))")
        
        // Validate JSON can be converted to Data
        guard let httpBodyData = jsonString.data(using: .utf8) else {
            print("[MCPHTTPTransport] ERROR: Failed to encode JSON string as UTF-8")
            throw MCPTransportError.parseError("Failed to encode JSON string as UTF-8 data")
        }
        
        // Validate JSON is actually valid
        do {
            _ = try JSONSerialization.jsonObject(with: httpBodyData, options: [])
            print("[MCPHTTPTransport] JSON validation passed, size: \(httpBodyData.count) bytes")
        } catch {
            print("[MCPHTTPTransport] ERROR: Serialized JSON is invalid: \(error)")
            throw MCPTransportError.parseError("Serialized JSON is invalid: \(error.localizedDescription)")
        }
        
        urlRequest.httpBody = httpBodyData
        print("[MCPHTTPTransport] Sending request to \(requestURL) (timeout: \(timeout)s, max retries: \(maxRetries))")
        
        // Retry logic with exponential backoff
        var lastError: Error?
        for attempt in 0..<maxRetries {
            do {
                let (data, response) = try await session.data(for: urlRequest)
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw MCPTransportError.receiveError("Invalid HTTP response")
                }
                
                guard (200...299).contains(httpResponse.statusCode) else {
                    let errorBody = String(data: data, encoding: .utf8) ?? "No error message"
                    print("[MCPHTTPTransport] HTTP error \(httpResponse.statusCode): \(errorBody.prefix(200))")
                    throw MCPTransportError.receiveError("HTTP error: \(httpResponse.statusCode) - \(errorBody.prefix(100))")
                }
                
                guard let jsonString = String(data: data, encoding: .utf8) else {
                    print("[MCPHTTPTransport] ERROR: Failed to decode response data as UTF-8, size: \(data.count) bytes")
                    throw MCPTransportError.parseError("Failed to decode response data")
                }
                
                print("[MCPHTTPTransport] Received response (first 200 chars): \(jsonString.prefix(200))")
                let mcpResponse = try MCPMessageSerializer.deserialize(jsonString, as: MCPResponse.self)
                
                // Validate response ID matches request ID
                if mcpResponse.id != request.id {
                    print("[MCPHTTPTransport] WARNING: Response ID \(mcpResponse.id) does not match request ID \(request.id)")
                }
                
                print("[MCPHTTPTransport] Successfully parsed MCP response (id: \(mcpResponse.id))")
                return mcpResponse
                
            } catch let error as MCPTransportError {
                // Don't retry transport errors (parse errors, etc.)
                throw error
            } catch let urlError as URLError {
                lastError = urlError
                
                // Check if error is retryable
                let isRetryable = isRetryableError(urlError)
                
                if !isRetryable || attempt == maxRetries - 1 {
                    // Last attempt or non-retryable error
                    print("[MCPHTTPTransport] URLError (final): \(urlError.localizedDescription) (code: \(urlError.code.rawValue))")
                    throw MCPTransportError.receiveError("Network error: \(urlError.localizedDescription) (code: \(urlError.code.rawValue))")
                }
                
                // Exponential backoff: 0.5s, 1s, 2s
                let delay = pow(2.0, Double(attempt)) * 0.5
                print("[MCPHTTPTransport] Retryable error (attempt \(attempt + 1)/\(maxRetries)): \(urlError.localizedDescription), retrying in \(String(format: "%.1f", delay))s")
                try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                
            } catch let encodingError as EncodingError {
                // Don't retry encoding errors
                print("[MCPHTTPTransport] EncodingError: \(encodingError)")
                throw MCPTransportError.parseError("Encoding error: \(encodingError.localizedDescription)")
            } catch {
                lastError = error
                
                if attempt == maxRetries - 1 {
                    print("[MCPHTTPTransport] Unexpected error type (final): \(type(of: error)), description: \(error.localizedDescription)")
                    print("[MCPHTTPTransport] Error details: \(error)")
                    throw MCPTransportError.receiveError("Unexpected error: \(error.localizedDescription)")
                }
                
                // Exponential backoff for unexpected errors
                let delay = pow(2.0, Double(attempt)) * 0.5
                print("[MCPHTTPTransport] Unexpected error (attempt \(attempt + 1)/\(maxRetries)): \(error.localizedDescription), retrying in \(String(format: "%.1f", delay))s")
                try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            }
        }
        
        // Should never reach here, but handle it just in case
        if let lastError = lastError {
            throw MCPTransportError.receiveError("Request failed after \(maxRetries) attempts: \(lastError.localizedDescription)")
        } else {
            throw MCPTransportError.receiveError("Request failed after \(maxRetries) attempts")
        }
    }
    
    /// Determine if a URLError is retryable
    private func isRetryableError(_ error: URLError) -> Bool {
        switch error.code {
        case .timedOut, .cannotConnectToHost, .networkConnectionLost, .notConnectedToInternet, .dnsLookupFailed:
            return true
        case .badURL, .unsupportedURL, .dataNotAllowed, .httpTooManyRedirects, .redirectToNonExistentLocation:
            return false
        default:
            // Default to retryable for unknown errors
            return true
        }
    }
    
    public func sendNotification(_ notification: MCPNotification) async throws {
        guard _isConnected else {
            throw MCPTransportError.notConnected
        }
        
        let notificationURL = baseURL.appendingPathComponent("mcp")
        // Note: Notifications typically use the same endpoint as requests, some servers use /mcp/notify
        
        var urlRequest = URLRequest(url: notificationURL)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.timeoutInterval = timeout
        addAuthHeaders(to: &urlRequest)
        
        // Serialize notification to JSON
        let jsonString = try MCPMessageSerializer.serialize(notification)
        print("[MCPHTTPTransport] Serialized notification JSON (first 200 chars): \(jsonString.prefix(200))")
        
        // Validate JSON can be converted to Data
        guard let httpBodyData = jsonString.data(using: .utf8) else {
            print("[MCPHTTPTransport] ERROR: Failed to encode notification JSON as UTF-8")
            throw MCPTransportError.parseError("Failed to encode notification JSON string as UTF-8 data")
        }
        
        // Validate JSON is actually valid
        do {
            _ = try JSONSerialization.jsonObject(with: httpBodyData, options: [])
        } catch {
            print("[MCPHTTPTransport] ERROR: Serialized notification JSON is invalid: \(error)")
            throw MCPTransportError.parseError("Serialized notification JSON is invalid: \(error.localizedDescription)")
        }
        
        urlRequest.httpBody = httpBodyData
        print("[MCPHTTPTransport] Sending notification to \(notificationURL) (timeout: \(timeout)s, max retries: \(maxRetries))")
        
        // Retry logic with exponential backoff (same as sendRequest)
        var lastError: Error?
        for attempt in 0..<maxRetries {
            do {
                let (_, response) = try await session.data(for: urlRequest)
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    throw MCPTransportError.receiveError("Invalid HTTP response")
                }
                
                if (200...299).contains(httpResponse.statusCode) {
                    print("[MCPHTTPTransport] Notification sent successfully")
                    return // Success
                } else {
                    let errorBody = "HTTP error: \(httpResponse.statusCode)"
                    print("[MCPHTTPTransport] HTTP error in notification \(httpResponse.statusCode)")
                    
                    // Check if retryable (5xx errors might be transient)
                    let isRetryable = (500...599).contains(httpResponse.statusCode)
                    if !isRetryable || attempt == maxRetries - 1 {
                        throw MCPTransportError.receiveError(errorBody)
                    }
                    
                    // Retry for 5xx errors
                    lastError = MCPTransportError.receiveError(errorBody)
                }
                
            } catch let error as MCPTransportError {
                // Don't retry transport errors (parse errors, etc.)
                throw error
            } catch let urlError as URLError {
                lastError = urlError
                
                // Check if error is retryable
                let isRetryable = isRetryableError(urlError)
                
                if !isRetryable || attempt == maxRetries - 1 {
                    print("[MCPHTTPTransport] URLError in notification (final): \(urlError.localizedDescription) (code: \(urlError.code.rawValue))")
                    throw MCPTransportError.receiveError("Network error: \(urlError.localizedDescription) (code: \(urlError.code.rawValue))")
                }
                
                // Exponential backoff: 0.5s, 1s, 2s
                let delay = pow(2.0, Double(attempt)) * 0.5
                print("[MCPHTTPTransport] Retryable error in notification (attempt \(attempt + 1)/\(maxRetries)): \(urlError.localizedDescription), retrying in \(String(format: "%.1f", delay))s")
                try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                
            } catch let encodingError as EncodingError {
                // Don't retry encoding errors
                print("[MCPHTTPTransport] EncodingError in notification: \(encodingError)")
                throw MCPTransportError.parseError("Encoding error: \(encodingError.localizedDescription)")
            } catch {
                lastError = error
                
                if attempt == maxRetries - 1 {
                    print("[MCPHTTPTransport] Unexpected error in notification (final): \(type(of: error)), description: \(error.localizedDescription)")
                    throw MCPTransportError.receiveError("Unexpected error: \(error.localizedDescription)")
                }
                
                // Exponential backoff for unexpected errors
                let delay = pow(2.0, Double(attempt)) * 0.5
                print("[MCPHTTPTransport] Unexpected error in notification (attempt \(attempt + 1)/\(maxRetries)): \(error.localizedDescription), retrying in \(String(format: "%.1f", delay))s")
                try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
            }
        }
        
        // Should never reach here, but handle it just in case
        if let lastError = lastError {
            throw MCPTransportError.receiveError("Notification failed after \(maxRetries) attempts: \(lastError.localizedDescription)")
        } else {
            throw MCPTransportError.receiveError("Notification failed after \(maxRetries) attempts")
        }
    }
}

/// HTTP Server transport for serving MCP over HTTP
public final class MCPHTTPServerTransport: MCPBidirectionalTransport {
    
    public let transportType: MCPTransportType = .http
    
    public var requestHandler: ((MCPRequest, String) async throws -> MCPResponse)?
    public var notificationHandler: ((MCPNotification) async throws -> Void)?
    public var logCallback: ((String) -> Void)?
    
    private let port: Int
    private var apiKey: String?
    private var enableTLS: Bool
    private var metricsProvider: (() -> MCPRequestMetrics)?
    private var httpServer: MCPHTTPServer?
    private var _isConnected = false
    
    public var isConnected: Bool {
        return _isConnected
    }
    
    public init(port: Int, apiKey: String? = nil, enableTLS: Bool = false) {
        self.port = port
        self.apiKey = apiKey
        self.enableTLS = enableTLS
    }
    
    /// Set metrics provider for /metrics endpoint
    public func setMetricsProvider(_ provider: @escaping () -> MCPRequestMetrics) {
        self.metricsProvider = provider
        httpServer?.setMetricsProvider(provider)
    }
    
    public func connect() async throws {
        guard !_isConnected else {
            return
        }
        
        do {
            httpServer = try MCPHTTPServer(port: UInt16(port), enableTLS: enableTLS)
            httpServer?.setRequestHandler { [weak self] request, clientIdentifier in
                guard let handler = self?.requestHandler else {
                    throw MCPError.serverError("No request handler available")
                }
                // Pass both request and client identifier to handler
                return try await handler(request, clientIdentifier)
            }
            httpServer?.setLogCallback { [weak self] message in
                self?.logCallback?(message)
            }
            // Set API key if provided
            httpServer?.setAPIKey(self.apiKey)
            // Set metrics provider if provided
            if let metricsProvider = self.metricsProvider {
                httpServer?.setMetricsProvider(metricsProvider)
            }
            _isConnected = true
        } catch {
            throw MCPError.serverError("Failed to create HTTP server: \(error.localizedDescription)")
        }
    }
    
    public func disconnect() async {
        httpServer?.stop()
        httpServer = nil
        _isConnected = false
    }
    
    public func sendRequest(_ request: MCPRequest) async throws -> MCPResponse {
        throw MCPTransportError.sendError("HTTP server transport does not support sending requests")
    }
    
    public func sendNotification(_ notification: MCPNotification) async throws {
        throw MCPTransportError.sendError("HTTP server transport does not support sending notifications")
    }
    
    public func startListening() async throws {
        guard _isConnected else {
            throw MCPTransportError.notConnected
        }
        
        try await httpServer?.start()
    }
}

