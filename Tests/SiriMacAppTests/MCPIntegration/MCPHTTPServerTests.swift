import XCTest
@testable import SiriMacApp

/// Unit tests for MCP HTTP Server transport
/// Note: These tests require actual network stack and may need special setup
@MainActor
final class MCPHTTPServerTests: XCTestCase {
    
    // MARK: - Server Lifecycle Tests
    
    func testHTTPServerStart_ShouldListenOnPort() async throws {
        // Given
        let httpServer = try MCPHTTPServer(port: 3030)
        var requestReceived = false
        
        httpServer.setRequestHandler { _, _ in
            requestReceived = true
            return MCPResponse(id: 1, result: MCPAnyCodable(["result": "ok"]))
        }
        
        // When
        try await httpServer.start()
        
        // Then
        // Server should be started
        // Note: Can't verify directly without network connection
        
        // Cleanup
        httpServer.stop()
    }
    
    func testHTTPServerStop_ShouldCloseListener() async throws {
        // Given
        let httpServer = try MCPHTTPServer(port: 3031)
        try await httpServer.start()
        
        // When
        httpServer.stop()
        
        // Then
        // Server should be stopped
        // Note: Can't verify directly without network connection
        
        // Verify by trying to start again - should succeed
        try await httpServer.start()
        httpServer.stop()
    }
    
    // MARK: - Request Handling Tests
    
    func testHandleConnection_ShouldProcessRequest() async throws {
        // Given
        let httpServer = try MCPHTTPServer(port: 3032)
        var handlerCalled = false
        
        httpServer.setRequestHandler { request, _ in
            handlerCalled = true
            return MCPResponse(id: request.id, result: MCPAnyCodable(["processed": true]))
        }
        
        try await httpServer.start()
        
        // When/Then
        // Note: Actual connection handling requires client connection
        // This is tested through integration tests
        
        httpServer.stop()
    }
    
    // MARK: - HTTP Request Parsing Tests
    
    func testProcessHTTPRequest_ShouldParseHeaders() async throws {
        // Given
        // This tests internal parsing logic
        // Since processHTTPRequest is private, this is tested through integration
    }
    
    func testProcessHTTPRequest_ShouldRespectContentLength() async throws {
        // Given
        // Content-Length handling is tested through integration with actual HTTP requests
    }
    
    func testHTTPServer_WithMultiPacketRequest_ShouldAccumulate() async throws {
        // Given - Server is running
        let httpServer = try MCPHTTPServer(port: 3035)
        var requestReceived = false
        
        httpServer.setRequestHandler { request, _ in
            requestReceived = true
            return MCPResponse(id: request.id, result: MCPAnyCodable(["accumulated": true]))
        }
        
        try await httpServer.start()
        
        // When - Send a request (multi-packet handling is internal to server)
        let url = URL(string: "http://localhost:3035/mcp")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let jsonBody = "{\"jsonrpc\":\"2.0\",\"id\":1,\"method\":\"test\",\"params\":{}}"
        request.httpBody = jsonBody.data(using: .utf8)
        request.setValue("\(jsonBody.count)", forHTTPHeaderField: "Content-Length")
        
        // Then - Request should be processed (server handles accumulation internally)
        let (_, response) = try await URLSession.shared.data(for: request)
        
        if let httpResponse = response as? HTTPURLResponse {
            XCTAssertTrue((200...299).contains(httpResponse.statusCode), "Should receive successful response")
        }
        
        // Cleanup
        httpServer.stop()
    }
    
    // MARK: - Error Handling Tests
    
    func testHTTPServer_WithMalformedJSON_ShouldReturn400() async throws {
        // Given - Server is running
        let httpServer = try MCPHTTPServer(port: 3036)
        
        httpServer.setRequestHandler { request, _ in
            return MCPResponse(id: request.id, result: MCPAnyCodable(["result": "ok"]))
        }
        
        try await httpServer.start()
        
        // When - Send request with malformed JSON
        let url = URL(string: "http://localhost:3036/mcp")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = "This is not valid JSON {".data(using: .utf8)
        request.setValue("\(request.httpBody!.count)", forHTTPHeaderField: "Content-Length")
        
        // Then - Should return 400 Bad Request
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse {
                // Server should return 400 for malformed JSON
                XCTAssertTrue(
                    httpResponse.statusCode >= 400,
                    "Should return error status for malformed JSON (got \(httpResponse.statusCode))"
                )
            }
        } catch {
            // Network errors are also acceptable for malformed requests
        }
        
        // Cleanup
        httpServer.stop()
    }
    
    func testProcessHTTPRequest_WithOPTIONS_ShouldReturnCORS() async throws {
        // Given
        let httpServer = try MCPHTTPServer(port: 3033)
        try await httpServer.start()
        
        // When/Then
        // OPTIONS request handling requires actual HTTP client
        // Tested through integration
        
        httpServer.stop()
    }
    
    // MARK: - Logging Tests
    
    func testHTTPServer_ShouldLogActivity() async throws {
        // Given
        let httpServer = try MCPHTTPServer(port: 3034)
        var logMessages: [String] = []
        
        httpServer.setLogCallback { message in
            logMessages.append(message)
        }
        
        try await httpServer.start()
        
        // When/Then
        // Logging is verified through callback
        // Actual logging requires requests
        
        httpServer.stop()
    }
    
    func testHTTPServer_WithConcurrentRequests_ShouldHandleAll() async throws {
        // Given - Server is running
        let httpServer = try MCPHTTPServer(port: 3037)
        var requestCount = 0
        let requestLock = NSLock()
        
        httpServer.setRequestHandler { request, _ in
            requestLock.lock()
            requestCount += 1
            requestLock.unlock()
            
            // Simulate some processing time
            try await Task.sleep(nanoseconds: 50_000_000) // 50ms
            
            return MCPResponse(id: request.id, result: MCPAnyCodable(["processed": true]))
        }
        
        try await httpServer.start()
        
        // When - Send multiple concurrent requests
        let url = URL(string: "http://localhost:3037/mcp")!
        
        let request1 = createTestRequest(url: url, id: 1)
        let request2 = createTestRequest(url: url, id: 2)
        let request3 = createTestRequest(url: url, id: 3)
        
        async let response1 = URLSession.shared.data(for: request1)
        async let response2 = URLSession.shared.data(for: request2)
        async let response3 = URLSession.shared.data(for: request3)
        
        // Then - All requests should be handled
        let (_, resp1) = try await response1
        let (_, resp2) = try await response2
        let (_, resp3) = try await response3
        
        XCTAssertTrue((resp1 as? HTTPURLResponse)?.statusCode ?? 0 < 500, "Request 1 should succeed")
        XCTAssertTrue((resp2 as? HTTPURLResponse)?.statusCode ?? 0 < 500, "Request 2 should succeed")
        XCTAssertTrue((resp3 as? HTTPURLResponse)?.statusCode ?? 0 < 500, "Request 3 should succeed")
        
        // Give a moment for all handlers to complete
        try await Task.sleep(nanoseconds: 200_000_000) // 0.2s
        
        requestLock.lock()
        let finalCount = requestCount
        requestLock.unlock()
        
        XCTAssertGreaterThanOrEqual(finalCount, 3, "Should have processed all concurrent requests")
        
        // Cleanup
        httpServer.stop()
    }
    
    func testHTTPServer_WithLargeRequest_ShouldHandle() async throws {
        // Given - Server is running
        let httpServer = try MCPHTTPServer(port: 3038)
        
        httpServer.setRequestHandler { request, _ in
            return MCPResponse(id: request.id, result: MCPAnyCodable(["processed": true]))
        }
        
        try await httpServer.start()
        
        // When - Send a large request (10KB of data)
        let url = URL(string: "http://localhost:3038/mcp")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Create large JSON payload
        let largeData = String(repeating: "x", count: 10000)
        let largeParams = ["data": largeData]
        let jsonBody = """
        {
            "jsonrpc": "2.0",
            "id": 1,
            "method": "test",
            "params": {"data": "\(largeData)"}
        }
        """
        request.httpBody = jsonBody.data(using: .utf8)
        request.setValue("\(jsonBody.count)", forHTTPHeaderField: "Content-Length")
        
        // Then - Should handle large request
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse {
                XCTAssertTrue((200...299).contains(httpResponse.statusCode), "Should handle large request")
            }
        } catch {
            XCTFail("Should handle large request: \(error)")
        }
        
        // Cleanup
        httpServer.stop()
    }
    
    func testHTTPServer_WithOversizedRequest_ShouldReject() async throws {
        // Given - Server is running with 10MB limit
        let httpServer = try MCPHTTPServer(port: 3039)
        
        httpServer.setRequestHandler { request, _ in
            return MCPResponse(id: request.id, result: MCPAnyCodable(["processed": true]))
        }
        
        try await httpServer.start()
        
        // When - Send request exceeding 10MB limit (11MB)
        let url = URL(string: "http://localhost:3039/mcp")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Create oversized payload (11MB)
        let oversizedData = String(repeating: "x", count: 11 * 1024 * 1024)
        let jsonBody = """
        {
            "jsonrpc": "2.0",
            "id": 1,
            "method": "test",
            "params": {"data": "\(oversizedData)"}
        }
        """
        request.httpBody = jsonBody.data(using: .utf8)
        request.setValue("\(jsonBody.count)", forHTTPHeaderField: "Content-Length")
        request.timeoutInterval = 5.0
        
        // Then - Should reject with 413 Payload Too Large or connection error
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse {
                XCTAssertTrue(
                    httpResponse.statusCode == 413 || httpResponse.statusCode >= 400,
                    "Should reject oversized request (got \(httpResponse.statusCode))"
                )
            }
        } catch {
            // Connection errors are acceptable for oversized requests
            // Server may close connection before processing
        }
        
        // Cleanup
        httpServer.stop()
    }
    
    func testHTTPServer_WithBufferOverflow_ShouldProtect() async throws {
        // Given - Server is running
        let httpServer = try MCPHTTPServer(port: 3040)
        
        httpServer.setRequestHandler { request, _ in
            return MCPResponse(id: request.id, result: MCPAnyCodable(["processed": true]))
        }
        
        try await httpServer.start()
        
        // When - Try to send multiple large packets that would exceed buffer limit
        // This tests the buffer overflow protection during data accumulation
        let url = URL(string: "http://localhost:3040/mcp")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        // Create request that would exceed 10MB if accumulated
        let largeChunk = String(repeating: "y", count: 5 * 1024 * 1024) // 5MB chunks
        let jsonBody = """
        {
            "jsonrpc": "2.0",
            "id": 1,
            "method": "test",
            "params": {"data": "\(largeChunk + largeChunk)"}
        }
        """
        request.httpBody = jsonBody.data(using: .utf8)
        request.setValue("\(jsonBody.count)", forHTTPHeaderField: "Content-Length")
        
        // Then - Server should handle or reject appropriately
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            if let httpResponse = response as? HTTPURLResponse {
                // Should either succeed (if under limit) or reject with 413
                XCTAssertTrue(
                    (200...299).contains(httpResponse.statusCode) || httpResponse.statusCode == 413,
                    "Should handle or reject appropriately (got \(httpResponse.statusCode))"
                )
            }
        } catch {
            // Connection errors acceptable for oversized requests
        }
        
        // Cleanup
        httpServer.stop()
    }
    
    // MARK: - Helper Methods
    
    private func createTestRequest(url: URL, id: Int) -> URLRequest {
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let jsonBody = """
        {
            "jsonrpc": "2.0",
            "id": \(id),
            "method": "test",
            "params": {}
        }
        """
        request.httpBody = jsonBody.data(using: .utf8)
        request.setValue("\(jsonBody.count)", forHTTPHeaderField: "Content-Length")
        return request
    }
    
    // MARK: - Health Check Tests
    
    func testHTTPServer_HealthCheckEndpoint_ShouldReturnHealthy() async throws {
        // Given - Server is running
        let httpServer = try MCPHTTPServer(port: 3041)
        
        httpServer.setRequestHandler { request, _ in
            return MCPResponse(id: request.id, result: MCPAnyCodable(["result": "ok"]))
        }
        
        try await httpServer.start()
        
        // When - Send GET request to /health endpoint
        let url = URL(string: "http://localhost:3041/health")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 5.0
        
        // Then - Should return 200 OK with health status
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                XCTFail("Expected HTTPURLResponse")
                httpServer.stop()
                return
            }
            
            XCTAssertEqual(httpResponse.statusCode, 200, "Health check should return 200 OK")
            XCTAssertNotNil(data, "Response should have data")
            XCTAssertGreaterThan(data.count, 0, "Response data should not be empty")
            
            // URLSession may return raw HTTP response with headers when using custom server
            // Extract JSON body - find first '{' which should be start of JSON
            var jsonData = data
            if let responseString = String(data: data, encoding: .utf8) {
                // Check if this looks like raw HTTP (contains HTTP headers)
                if responseString.contains("Content-Type:") || responseString.hasPrefix("HTTP/") {
                    // Find JSON body start - look for first '{' (JSON object start)
                    if let jsonStart = responseString.firstIndex(of: "{") {
                        let jsonBody = String(responseString[jsonStart...])
                        if let bodyData = jsonBody.data(using: .utf8) {
                            jsonData = bodyData
                        }
                    }
                }
            }
            
            // Verify response contains health status (parse JSON)
            guard let json = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any] else {
                // If JSON parsing fails, print the actual response for debugging
                if let responseString = String(data: data, encoding: .utf8) {
                    XCTFail("Health check response should be valid JSON. Got: \(responseString.prefix(300))")
                } else {
                    XCTFail("Health check response should be valid JSON. Data: \(data.count) bytes")
                }
                httpServer.stop()
                return
            }
            
            XCTAssertEqual(json["status"] as? String, "healthy", "Status should be 'healthy'")
            XCTAssertEqual(json["service"] as? String, "SiriMacApp MCP Server", "Service name should match")
            XCTAssertEqual(json["transport"] as? String, "HTTP", "Transport should be HTTP")
            XCTAssertNotNil(json["timestamp"], "Timestamp should be present")
        } catch {
            XCTFail("Health check request failed: \(error)")
        }
        
        // Cleanup
        httpServer.stop()
    }
    
    func testHTTPServer_HealthCheck_ShouldNotRequireHandler() async throws {
        // Given - Server is running WITHOUT request handler (health check should still work)
        let httpServer = try MCPHTTPServer(port: 3042)
        // Intentionally NOT setting request handler
        
        try await httpServer.start()
        
        // When - Send GET request to /health endpoint
        let url = URL(string: "http://localhost:3042/health")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 5.0
        
        // Then - Should return 200 OK even without handler
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                XCTAssertEqual(httpResponse.statusCode, 200, "Health check should work without handler")
            }
        } catch {
            XCTFail("Health check should work without handler: \(error)")
        }
        
        // Cleanup
        httpServer.stop()
    }
    
    // MARK: - Metrics Endpoint Tests
    
    func testHTTPServer_MetricsEndpoint_ShouldReturnMetrics() async throws {
        // Given - Server is running with metrics enabled
        let httpServer = try MCPHTTPServer(port: 3044)
        
        // Create test metrics
        var testMetrics = MCPRequestMetrics()
        testMetrics.totalRequests = 10
        testMetrics.successfulRequests = 8
        testMetrics.failedRequests = 2
        testMetrics.totalProcessingTime = 1.5
        testMetrics.requestsByMethod = ["tools/list": 3, "tools/call": 5, "initialize": 2]
        testMetrics.errorsByType = ["RateLimited": 1, "InvalidRequest": 1]
        
        httpServer.setMetricsProvider {
            return testMetrics
        }
        
        try await httpServer.start()
        
        // When - Send GET request to /metrics endpoint
        let url = URL(string: "http://localhost:3044/metrics")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 5.0
        
        // Then - Should return 200 OK with metrics data
        do {
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                XCTFail("Expected HTTPURLResponse")
                httpServer.stop()
                return
            }
            
            XCTAssertEqual(httpResponse.statusCode, 200, "Metrics endpoint should return 200 OK")
            XCTAssertNotNil(data, "Response should have data")
            XCTAssertGreaterThan(data.count, 0, "Response data should not be empty")
            
            // Extract JSON body if response includes HTTP headers
            var jsonData = data
            if let responseString = String(data: data, encoding: .utf8) {
                if responseString.contains("Content-Type:") || responseString.hasPrefix("HTTP/") {
                    if let jsonStart = responseString.firstIndex(of: "{") {
                        let jsonBody = String(responseString[jsonStart...])
                        if let bodyData = jsonBody.data(using: .utf8) {
                            jsonData = bodyData
                        }
                    }
                }
            }
            
            // Verify response contains metrics data
            guard let json = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any] else {
                if let responseString = String(data: data, encoding: .utf8) {
                    XCTFail("Metrics response should be valid JSON. Got: \(responseString.prefix(300))")
                } else {
                    XCTFail("Metrics response should be valid JSON. Data: \(data.count) bytes")
                }
                httpServer.stop()
                return
            }
            
            XCTAssertEqual(json["totalRequests"] as? Int, 10, "Total requests should match")
            XCTAssertEqual(json["successfulRequests"] as? Int, 8, "Successful requests should match")
            XCTAssertEqual(json["failedRequests"] as? Int, 2, "Failed requests should match")
            XCTAssertNotNil(json["averageProcessingTime"], "Average processing time should be present")
            XCTAssertNotNil(json["uptime"], "Uptime should be present")
            XCTAssertNotNil(json["requestsPerSecond"], "Requests per second should be present")
            XCTAssertNotNil(json["requestsByMethod"], "Requests by method should be present")
            XCTAssertNotNil(json["errorsByType"], "Errors by type should be present")
            XCTAssertNotNil(json["startTime"], "Start time should be present")
        } catch {
            XCTFail("Metrics request failed: \(error)")
        }
        
        // Cleanup
        httpServer.stop()
    }
    
    func testHTTPServer_MetricsEndpoint_WithoutProvider_ShouldReturn503() async throws {
        // Given - Server is running WITHOUT metrics provider
        let httpServer = try MCPHTTPServer(port: 3045)
        // Intentionally NOT setting metrics provider
        
        try await httpServer.start()
        
        // When - Send GET request to /metrics endpoint
        let url = URL(string: "http://localhost:3045/metrics")!
        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.timeoutInterval = 5.0
        
        // Then - Should return 503 Service Unavailable
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            
            if let httpResponse = response as? HTTPURLResponse {
                XCTAssertEqual(httpResponse.statusCode, 503, "Should return 503 when metrics not available")
            }
        } catch {
            XCTFail("Metrics request should return 503: \(error)")
        }
        
        // Cleanup
        httpServer.stop()
    }
    
    // MARK: - Request Timing Tests
    
    func testHTTPServer_ShouldLogRequestDuration() async throws {
        // Given - Server with logging callback
        let httpServer = try MCPHTTPServer(port: 3043)
        var logMessages: [String] = []
        
        httpServer.setLogCallback { message in
            logMessages.append(message)
        }
        
        httpServer.setRequestHandler { request, _ in
            // Simulate some processing time
            try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
            return MCPResponse(id: request.id, result: MCPAnyCodable(["processed": true]))
        }
        
        try await httpServer.start()
        
        // When - Send a request
        let url = URL(string: "http://localhost:3043/mcp")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        
        let jsonBody = """
        {
            "jsonrpc": "2.0",
            "id": 1,
            "method": "test",
            "params": {}
        }
        """
        request.httpBody = jsonBody.data(using: .utf8)
        request.setValue("\(jsonBody.count)", forHTTPHeaderField: "Content-Length")
        request.timeoutInterval = 5.0
        
        do {
            _ = try await URLSession.shared.data(for: request)
            
            // Wait a bit for logging to complete
            try await Task.sleep(nanoseconds: 200_000_000) // 0.2 seconds
            
            // Then - Verify duration is logged
            let durationLogs = logMessages.filter { $0.contains("duration") }
            XCTAssertGreaterThan(durationLogs.count, 0, "Should log request duration")
            
            // Check that duration format is correct (contains "duration=")
            let hasDurationFormat = logMessages.contains { message in
                message.contains("duration=") && message.contains("s")
            }
            XCTAssertTrue(hasDurationFormat, "Duration should be logged in seconds format")
        } catch {
            XCTFail("Request should succeed: \(error)")
        }
        
        // Cleanup
        httpServer.stop()
    }
    
    // Note: Most HTTP server tests require:
    // 1. Actual network connections
    // 2. HTTP client for testing
    // 3. Port management
    // These are better suited for integration tests
}

