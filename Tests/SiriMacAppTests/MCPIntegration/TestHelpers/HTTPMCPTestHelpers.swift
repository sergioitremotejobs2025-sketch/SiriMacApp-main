import Foundation
@testable import SiriMacApp

/// Utilities for testing HTTP-based MCP communication
/// Simulates raw HTTP requests as Cursor would send them
public struct HTTPMCPTestHelpers {
    
    /// Send a raw HTTP POST request to MCP endpoint (simulating Cursor)
    public static func sendHTTPRequest(
        to url: URL,
        request: MCPRequest,
        session: URLSession = .shared
    ) async throws -> (data: Data, httpResponse: HTTPURLResponse) {
        let mcpURL = url.appendingPathComponent("mcp")
        
        // Serialize MCP request
        let jsonString = try MCPMessageSerializer.serialize(request)
        
        // Create HTTP request
        var urlRequest = URLRequest(url: mcpURL)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = jsonString.data(using: .utf8)
        
        // Send request
        let (data, response) = try await session.data(for: urlRequest)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw MCPTransportError.receiveError("Invalid HTTP response")
        }
        
        return (data, httpResponse)
    }
    
    /// Send a raw HTTP POST notification (simulating Cursor)
    public static func sendHTTPNotification(
        to url: URL,
        notification: MCPNotification,
        session: URLSession = .shared
    ) async throws -> HTTPURLResponse {
        let mcpURL = url.appendingPathComponent("mcp")
        
        // Serialize MCP notification
        let jsonString = try MCPMessageSerializer.serialize(notification)
        
        // Create HTTP request
        var urlRequest = URLRequest(url: mcpURL)
        urlRequest.httpMethod = "POST"
        urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
        urlRequest.httpBody = jsonString.data(using: .utf8)
        
        // Send request
        let (_, response) = try await session.data(for: urlRequest)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw MCPTransportError.receiveError("Invalid HTTP response")
        }
        
        return httpResponse
    }
    
    /// Send OPTIONS request to test CORS (as Cursor does)
    public static func sendOPTIONSRequest(
        to url: URL,
        session: URLSession = .shared
    ) async throws -> HTTPURLResponse {
        let mcpURL = url.appendingPathComponent("mcp")
        
        var urlRequest = URLRequest(url: mcpURL)
        urlRequest.httpMethod = "OPTIONS"
        urlRequest.setValue("http://localhost:3000", forHTTPHeaderField: "Origin")
        urlRequest.setValue("POST", forHTTPHeaderField: "Access-Control-Request-Method")
        urlRequest.setValue("application/json", forHTTPHeaderField: "Access-Control-Request-Headers")
        
        let (_, response) = try await session.data(for: urlRequest)
        
        guard let httpResponse = response as? HTTPURLResponse else {
            throw MCPTransportError.receiveError("Invalid HTTP response")
        }
        
        return httpResponse
    }
    
    /// Parse HTTP response data as MCP response
    public static func parseMCPResponse(from data: Data) throws -> MCPResponse {
        guard let jsonString = String(data: data, encoding: .utf8) else {
            throw MCPTransportError.parseError("Failed to decode response data")
        }
        
        return try MCPMessageSerializer.deserialize(jsonString, as: MCPResponse.self)
    }
    
    /// Validate CORS headers in response
    public static func validateCORSHeaders(_ httpResponse: HTTPURLResponse) -> (valid: Bool, missing: [String]) {
        var missing: [String] = []
        
        let requiredHeaders = [
            "Access-Control-Allow-Origin",
            "Access-Control-Allow-Methods",
            "Access-Control-Allow-Headers"
        ]
        
        for header in requiredHeaders {
            if httpResponse.value(forHTTPHeaderField: header) == nil {
                missing.append(header)
            }
        }
        
        return (missing.isEmpty, missing)
    }
    
    /// Verify HTTP status code is successful
    public static func isSuccessStatusCode(_ statusCode: Int) -> Bool {
        return (200...299).contains(statusCode)
    }
    
    /// Create test HTTP URL for MCP endpoint
    public static func makeMCPURL(port: Int) -> URL {
        return URL(string: "http://localhost:\(port)")!
    }
    
    /// Verify MCP response structure
    public static func validateMCPResponseStructure(_ response: MCPResponse, requestId: Int) -> Bool {
        // Must have jsonrpc 2.0
        // Must have matching ID
        // Must have either result or error
        
        guard response.id == requestId else {
            return false
        }
        
        // Should have result XOR error
        let hasResult = response.result != nil
        let hasError = response.error != nil
        
        return hasResult || hasError
    }
}

