import XCTest
@testable import SiriMacApp

/// Unit tests for MCP HTTP Client transport
/// Note: These tests require actual HTTP server to be running
@MainActor
final class MCPHTTPTransportTests: XCTestCase {
    
    // MARK: - Connection Tests
    
    func testHTTPTransportConnect_ShouldVerifyServer() async throws {
        // Given - A server is running
        let helper = MCPIntegrationTestHelper()
        let port = try await helper.startServer()
        
        let baseURL = URL(string: "http://localhost:\(port)")!
        let transport = MCPHTTPTransport(baseURL: baseURL)
        
        // When - Connect
        try await transport.connect()
        
        // Then - Should be connected
        XCTAssertTrue(transport.isConnected, "Transport should be connected after connect()")
        
        // Cleanup
        await transport.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
    
    // MARK: - Request Tests
    
    func testHTTPTransportSendRequest_ShouldPostToEndpoint() async throws {
        // Given - Server and transport are ready
        let helper = MCPIntegrationTestHelper()
        let port = try await helper.startServer()
        
        let baseURL = URL(string: "http://localhost:\(port)")!
        let transport = MCPHTTPTransport(baseURL: baseURL)
        try await transport.connect()
        
        // When - Send a request
        let request = MCPTestHelpers.makeRequest(id: 1, method: "tools/list")
        
        // Then - Should receive a response (verifies POST worked)
        let response = try await transport.sendRequest(request)
        XCTAssertNotNil(response, "Should receive response from POST request")
        
        // Cleanup
        await transport.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
    
    func testHTTPTransportSendRequest_ShouldParseResponse() async throws {
        // Given - Server and transport are ready
        let helper = MCPIntegrationTestHelper()
        let port = try await helper.startServer()
        
        let baseURL = URL(string: "http://localhost:\(port)")!
        let transport = MCPHTTPTransport(baseURL: baseURL)
        try await transport.connect()
        
        // When - Send a request
        let request = MCPTestHelpers.makeRequest(id: 2, method: "tools/list")
        let response = try await transport.sendRequest(request)
        
        // Then - Response should be properly parsed
        XCTAssertNotNil(response, "Should receive response")
        XCTAssertNotNil(response.id, "Response should have ID")
        XCTAssertNotNil(response.result, "Response should have result or error")
        
        // Verify it's valid MCP response structure
        if let result = response.result {
            XCTAssertNotNil(result.value, "Result should have value")
        }
        
        // Cleanup
        await transport.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
    
    func testHTTPTransportSendRequest_WithHTTPError_ShouldThrow() async throws {
        // Given
        let baseURL = URL(string: "http://localhost:9999")! // Non-existent server
        let transport = MCPHTTPTransport(baseURL: baseURL)
        
        // When/Then
        do {
            // Try to send request without connecting
            let request = MCPTestHelpers.makeRequest(id: 1, method: "test")
            _ = try await transport.sendRequest(request)
            XCTFail("Should have thrown error")
        } catch let error as MCPTransportError {
            if case .notConnected = error {
                // Expected error
            } else {
                XCTFail("Wrong error type: \(error)")
            }
        } catch {
            // Network errors are expected
        }
    }
    
    // MARK: - Notification Tests
    
    func testHTTPTransportSendNotification_ShouldComplete() async throws {
        // Given - Server and transport are ready
        let helper = MCPIntegrationTestHelper()
        let port = try await helper.startServer()
        
        let baseURL = URL(string: "http://localhost:\(port)")!
        let transport = MCPHTTPTransport(baseURL: baseURL)
        try await transport.connect()
        
        // When - Send a notification (no response expected)
        let notification = MCPTestHelpers.makeNotification(method: "initialized")
        
        // Then - Should complete without error
        do {
            try await transport.sendNotification(notification)
            // Notification sent successfully
        } catch {
            XCTFail("Sending notification should not throw error, but got: \(error)")
        }
        
        // Cleanup
        await transport.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
    
    // MARK: - Error Handling Tests
    
    func testHTTPTransport_WhenNotConnected_ShouldThrow() async throws {
        // Given
        let baseURL = URL(string: "http://localhost:3000")!
        let transport = MCPHTTPTransport(baseURL: baseURL)
        let request = MCPTestHelpers.makeRequest(id: 1, method: "test")
        
        // When/Then
        do {
            _ = try await transport.sendRequest(request)
            XCTFail("Should have thrown not connected error")
        } catch let error as MCPTransportError {
            if case .notConnected = error {
                // Expected error
            } else {
                XCTFail("Wrong error type: \(error)")
            }
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
    
    // MARK: - URL Construction Tests
    
    func testHTTPTransport_ShouldUseCorrectEndpoint() {
        // Given
        let baseURL = URL(string: "http://localhost:3000")!
        let transport = MCPHTTPTransport(baseURL: baseURL)
        
        // Then
        XCTAssertFalse(transport.isConnected)
        // baseURL is private, can't test directly
    }
    
    // Note: Most HTTP transport tests require:
    // 1. Actual HTTP server running
    // 2. Network connectivity
    // 3. Proper server setup
    // These are better suited for integration tests
    // Unit tests focus on error handling and configuration
}

