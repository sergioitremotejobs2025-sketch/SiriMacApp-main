import Foundation
@testable import SiriMacApp

/// Simulates Cursor's exact connection behavior to MCP servers
/// This class mimics how Cursor connects, initializes, and communicates with MCP servers
@MainActor
final class CursorClientSimulator {
    
    private let baseURL: URL
    private let session: URLSession
    private var requestIdCounter: Int = 1
    private var protocolVersion: String?
    private var serverInfo: MCPServerInfo?
    
    init(baseURL: URL, session: URLSession = .shared) {
        self.baseURL = baseURL
        self.session = session
    }
    
    // MARK: - Connection Flow
    
    /// Simulate Cursor's connection flow:
    /// 1. Connect (verify server is reachable)
    /// 2. Initialize (send initialize request)
    /// 3. Send initialized notification
    func connect() async throws {
        // Step 1: Verify server is reachable (Cursor does this implicitly)
        // For HTTP transport, we don't need an explicit connect step
        // The actual initialize request will fail if server isn't ready
        // This method is a no-op for HTTP - server readiness is verified by actual requests
        return
    }
    
    /// Simulate Cursor's initialize request
    /// Cursor sends: {jsonrpc: "2.0", id: N, method: "initialize", params: {protocolVersion, capabilities, clientInfo}}
    func initialize() async throws -> MCPInitializeResult {
        let id = generateRequestId()
        
        // Create Cursor's client info
        let clientInfo = MCPClientInfo(
            name: "Cursor",
            version: "1.0.0-test"
        )
        
        // Create Cursor's capabilities (empty by default)
        let capabilities = MCPClientCapabilities()
        
        // Create initialize params as Cursor would
        let initParams = MCPInitializeParams(
            protocolVersion: "2024-11-05",
            capabilities: capabilities,
            clientInfo: clientInfo
        )
        
        // Encode params to dictionary, then recursively convert to MCPAnyCodable
        // This matches how MCPClient does it
        let encoder = JSONEncoder()
        let paramsData = try encoder.encode(initParams)
        let paramsDict = try JSONSerialization.jsonObject(with: paramsData) as? [String: Any] ?? [:]
        
        // Recursively convert nested dictionaries to MCPAnyCodable
        func convertToMCPAnyCodable(_ value: Any) -> MCPAnyCodable {
            if let dict = value as? [String: Any] {
                let converted = dict.mapValues { convertToMCPAnyCodable($0) }
                return MCPAnyCodable(converted)
            } else {
                return MCPAnyCodable(value)
            }
        }
        
        let paramsCodable = paramsDict.mapValues { convertToMCPAnyCodable($0) }
        
        // Create initialize request
        let request = MCPRequest(id: id, method: "initialize", params: paramsCodable)
        
        // Send request via HTTP POST to /mcp endpoint
        // Retry on transient failures
        let response = try await sendHTTPRequestWithRetry(request, maxRetries: 3)
        
        // Parse response
        guard let result = response.result,
              let resultDict = result.value as? [String: Any],
              let resultData = try? JSONSerialization.data(withJSONObject: resultDict),
              let initResult = try? JSONDecoder().decode(MCPInitializeResult.self, from: resultData) else {
            throw MCPError.serverError("Failed to parse initialize response")
        }
        
        // Store protocol version for future use
        protocolVersion = initResult.protocolVersion
        serverInfo = initResult.serverInfo
        
        return initResult
    }
    
    /// Simulate Cursor sending initialized notification
    /// Cursor sends: {jsonrpc: "2.0", method: "initialized"}
    func sendInitializedNotification() async throws {
        let notification = MCPNotification(method: "initialized", params: nil)
        try await sendHTTPNotification(notification)
    }
    
    // MARK: - Tool Operations
    
    /// Simulate Cursor discovering tools via tools/list
    func listTools() async throws -> [MCPTool] {
        let id = generateRequestId()
        let request = MCPRequest(id: id, method: "tools/list", params: nil)
        
        let response = try await sendHTTPRequest(request)
        
        guard let result = response.result,
              let resultDict = result.value as? [String: Any],
              let toolsData = try? JSONSerialization.data(withJSONObject: resultDict),
              let toolsResponse = try? JSONDecoder().decode(MCPListToolsResponse.self, from: toolsData) else {
            throw MCPError.serverError("Failed to parse tools/list response")
        }
        
        return toolsResponse.tools
    }
    
    /// Simulate Cursor calling a tool
    func callTool(name: String, arguments: [String: Any]? = nil) async throws -> MCPToolResult {
        let id = generateRequestId()
        
        var params: [String: MCPAnyCodable] = ["name": MCPAnyCodable(name)]
        
        if let arguments = arguments {
            let argsCodable = arguments.mapValues { MCPAnyCodable($0) }
            params["arguments"] = MCPAnyCodable(argsCodable)
        }
        
        let request = MCPRequest(id: id, method: "tools/call", params: params)
        let response = try await sendHTTPRequest(request)
        
        guard let result = response.result,
              let resultDict = result.value as? [String: Any],
              let resultData = try? JSONSerialization.data(withJSONObject: resultDict),
              let toolResult = try? JSONDecoder().decode(MCPToolResult.self, from: resultData) else {
            throw MCPError.serverError("Failed to parse tools/call response")
        }
        
        return toolResult
    }
    
    // MARK: - Resource Operations
    
    /// Simulate Cursor listing resources
    func listResources() async throws -> [MCPResource] {
        let id = generateRequestId()
        let request = MCPRequest(id: id, method: "resources/list", params: nil)
        
        let response = try await sendHTTPRequest(request)
        
        guard let result = response.result,
              let resultDict = result.value as? [String: Any],
              let resourcesData = try? JSONSerialization.data(withJSONObject: resultDict),
              let resourcesResponse = try? JSONDecoder().decode(MCPListResourcesResponse.self, from: resourcesData) else {
            throw MCPError.serverError("Failed to parse resources/list response")
        }
        
        return resourcesResponse.resources
    }
    
    /// Simulate Cursor reading a resource
    func readResource(uri: String) async throws -> MCPResourceContents {
        let id = generateRequestId()
        let params: [String: MCPAnyCodable] = ["uri": MCPAnyCodable(uri)]
        let request = MCPRequest(id: id, method: "resources/read", params: params)
        
        let response = try await sendHTTPRequest(request)
        
        guard let result = response.result else {
            throw MCPError.serverError("resources/read response missing result")
        }
        
        // The server returns MCPResourceContents directly
        let resultDict = result.value as? [String: Any]
        let resultData = try JSONSerialization.data(withJSONObject: resultDict ?? [:])
        let resourceContents = try JSONDecoder().decode(MCPResourceContents.self, from: resultData)
        
        return resourceContents
    }
    
    // MARK: - HTTP Communication
    
    /// Send an MCP request via HTTP POST with retry logic for transient failures
    private func sendHTTPRequestWithRetry(_ request: MCPRequest, maxRetries: Int = 3) async throws -> MCPResponse {
        var lastError: Error?
        
        for attempt in 0..<maxRetries {
            do {
                return try await sendHTTPRequest(request)
            } catch {
                lastError = error
                
                // Check if error is retryable (connection refused, timeout, etc.)
                let isRetryable = isRetryableError(error)
                
                if !isRetryable {
                    // Not retryable, fail immediately
                    throw error
                }
                
                // If this is not the last attempt, wait and retry
                if attempt < maxRetries - 1 {
                    let delay = min(UInt64(attempt + 1) * 200_000_000, 1_000_000_000) // Exponential backoff, max 1s
                    try await Task.sleep(nanoseconds: delay)
                }
            }
        }
        
        // All retries exhausted
        throw lastError ?? MCPTransportError.receiveError("Request failed after \(maxRetries) attempts")
    }
    
    /// Check if an error is retryable (transient network issues)
    private func isRetryableError(_ error: Error) -> Bool {
        if let urlError = error as? URLError {
            switch urlError.code {
            case .timedOut, .cannotConnectToHost, .networkConnectionLost, .notConnectedToInternet:
                return true
            default:
                return false
            }
        }
        
        // Check for connection-related error messages
        let errorString = error.localizedDescription.lowercased()
        return errorString.contains("could not connect") ||
               errorString.contains("connection refused") ||
               errorString.contains("timed out") ||
               errorString.contains("network")
    }
    
    /// Send an MCP request via HTTP POST (as Cursor does)
    private func sendHTTPRequest(_ request: MCPRequest) async throws -> MCPResponse {
        let mcpURL = baseURL.appendingPathComponent("mcp")
        
        // Serialize request
        let jsonString = try MCPMessageSerializer.serialize(request)
        
        // Create HTTP request
        var urlRequest = URLRequest(url: mcpURL)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = jsonString.data(using: .utf8)
        urlRequest.timeoutInterval = 10.0 // 10 second timeout
        
        // Send request
        let (data, response) = try await session.data(for: urlRequest)
        
        // Check HTTP status
        guard let httpResponse = response as? HTTPURLResponse else {
            throw MCPTransportError.receiveError("Invalid HTTP response")
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            // For non-2xx responses, try to get error message from response body
            let errorBody = String(data: data, encoding: .utf8) ?? "No error message"
            throw MCPTransportError.receiveError("HTTP error \(httpResponse.statusCode): \(errorBody.prefix(100))")
        }
        
        // Validate response content type is JSON
        let contentType = httpResponse.value(forHTTPHeaderField: "Content-Type") ?? ""
        if !contentType.contains("application/json") && !contentType.isEmpty {
            let responsePreview = String(data: data.prefix(100), encoding: .utf8) ?? "Unable to decode"
            throw MCPTransportError.parseError("Expected JSON response but got \(contentType). Response preview: \(responsePreview)")
        }
        
        // Validate data is not empty
        guard !data.isEmpty else {
            throw MCPTransportError.parseError("Empty response from server")
        }
        
        // Parse MCP response
        guard let responseString = String(data: data, encoding: .utf8) else {
            throw MCPTransportError.parseError("Failed to decode response data as UTF-8")
        }
        
        // Extract JSON body from HTTP response if needed
        // URLSession should parse this automatically, but handle both cases
        let responseBody: String
        if responseString.hasPrefix("HTTP/") || responseString.contains("Content-Type:") {
            // Response includes HTTP headers - extract JSON body
            // Look for the empty line that separates headers from body
            if let bodyRange = responseString.range(of: "\r\n\r\n") {
                let bodyStart = responseString.index(after: bodyRange.upperBound)
                responseBody = String(responseString[bodyStart...])
            } else if let bodyRange = responseString.range(of: "\n\n") {
                // Fallback for \n\n instead of \r\n\r\n
                let bodyStart = responseString.index(after: bodyRange.upperBound)
                responseBody = String(responseString[bodyStart...])
            } else {
                // Try to find first { or [ character
                if let jsonStart = responseString.firstIndex(where: { $0 == "{" || $0 == "[" }) {
                    responseBody = String(responseString[jsonStart...])
                } else {
                    throw MCPTransportError.parseError("Could not extract JSON body from HTTP response. First 100 chars: \(responseString.prefix(100))")
                }
            }
        } else {
            // Response is already just JSON
            responseBody = responseString
        }
        
        // Validate it looks like JSON (starts with { or [)
        let trimmed = responseBody.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
        guard trimmed.hasPrefix("{") || trimmed.hasPrefix("[") else {
            throw MCPTransportError.parseError("Response is not valid JSON. First 100 chars: \(trimmed.prefix(100))")
        }
        
        return try MCPMessageSerializer.deserialize(responseBody, as: MCPResponse.self)
    }
    
    /// Send an MCP notification via HTTP POST (as Cursor does)
    private func sendHTTPNotification(_ notification: MCPNotification) async throws {
        let mcpURL = baseURL.appendingPathComponent("mcp")
        
        // Serialize notification
        let jsonString = try MCPMessageSerializer.serialize(notification)
        
        // Create HTTP request
        var urlRequest = URLRequest(url: mcpURL)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = jsonString.data(using: .utf8)
        
        // Send request (notifications don't have responses)
        let (_, response) = try await session.data(for: urlRequest)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw MCPTransportError.receiveError("Invalid HTTP response")
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw MCPTransportError.receiveError("HTTP error: \(httpResponse.statusCode)")
        }
    }
    
    // MARK: - Helper Methods
    
    private func generateRequestId() -> Int {
        let id = requestIdCounter
        requestIdCounter += 1
        return id
    }
    
    /// Get the protocol version negotiated during initialization
    var negotiatedProtocolVersion: String? {
        return protocolVersion
    }
    
    /// Get server info from initialization
    var serverInformation: MCPServerInfo? {
        return serverInfo
    }
}

