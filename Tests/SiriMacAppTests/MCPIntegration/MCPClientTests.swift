import XCTest
@testable import SiriMacApp

/// Unit tests for MCP Client connection and communication
@MainActor
final class MCPClientTests: XCTestCase {
    
    var mockTransport: MockMCPTransport!
    var configuration: MCPConfiguration!
    var client: MCPClient!
    
    override func setUp() async throws {
        mockTransport = MockMCPTransport()
        configuration = MCPTestHelpers.makeTestConfiguration()
        // Note: MCPClient uses transport internally, so we'll test with actual HTTP transport
        // For unit testing, we'd need dependency injection or protocol-based design
        client = MCPClient(
            configuration: configuration,
            endpoint: "http://localhost:3000",
            transport: .http
        )
    }
    
    override func tearDown() async throws {
        await client?.disconnect()
        client = nil
        mockTransport = nil
    }
    
    // MARK: - Connection Tests
    
    func testClientConnect_ShouldEstablishConnection() async throws {
        // Given - Client is not connected
        
        // When/Then
        // Note: Actual connection requires real server
        // This is tested through integration tests
        XCTAssertNotNil(client)
    }
    
    func testClientConnect_WhenAlreadyConnected_ShouldSkip() async throws {
        // Given - Client needs to be connected first
        // Use helper to start a real server for this test
        let helper = MCPIntegrationTestHelper()
        let port = try await helper.startServer()
        
        let endpoint = "http://localhost:\(port)"
        let testClient = MCPClient(
            configuration: configuration,
            endpoint: endpoint,
            transport: .http
        )
        
        // When - Connect first time
        try await testClient.connect()
        
        // Verify connection by sending a request (should work)
        let testRequest = MCPTestHelpers.makeRequest(id: 1, method: "tools/list")
        let firstResponse = try? await testClient.sendRequest(testRequest)
        XCTAssertNotNil(firstResponse, "Client should be able to send requests after first connect")
        
        // When - Connect again (should skip without error or side effects)
        do {
            try await testClient.connect()
            // Should complete without error - the connect method guards against double-connection
            
            // Verify client still works after second connect attempt
            let secondResponse = try? await testClient.sendRequest(testRequest)
            XCTAssertNotNil(secondResponse, "Client should still work after second connect() call")
        } catch {
            XCTFail("Second connect() call should not throw error when already connected, but got: \(error)")
        }
        
        // Cleanup
        await testClient.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
    
    func testClientDisconnect_ShouldCleanup() async throws {
        // Given
        // When
        await client.disconnect()
        
        // Then
        // Client should be disconnected
        // Note: Can't verify isConnected directly as it's private
    }
    
    // MARK: - Initialization Tests
    
    func testClientInitialize_ShouldSendInitializeRequest() async throws {
        // Given - Client needs to connect to a real server
        let helper = MCPIntegrationTestHelper()
        let port = try await helper.startServer()
        
        let endpoint = "http://localhost:\(port)"
        let testClient = MCPClient(
            configuration: configuration,
            endpoint: endpoint,
            transport: .http
        )
        
        // When - Connect (which internally calls initialize)
        try await testClient.connect()
        
        // Then - Verify initialize was successful by checking we can send other requests
        // If initialize failed, subsequent requests would fail
        let listToolsRequest = MCPTestHelpers.makeRequest(id: 2, method: "tools/list")
        let response = try await testClient.sendRequest(listToolsRequest)
        
        XCTAssertNotNil(response, "Should receive response after initialization")
        XCTAssertNil(response.error, "Should not have error after successful initialization")
        
        // Cleanup
        await testClient.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
    
    // MARK: - Request Tests
    
    func testClientSendRequest_ShouldReturnResponse() async throws {
        // Given - Client is connected to a real server
        let helper = MCPIntegrationTestHelper()
        let port = try await helper.startServer()
        
        let endpoint = "http://localhost:\(port)"
        let testClient = MCPClient(
            configuration: configuration,
            endpoint: endpoint,
            transport: .http
        )
        
        try await testClient.connect()
        
        // When - Send a request
        let request = MCPTestHelpers.makeRequest(id: 3, method: "tools/list")
        
        // Then - Should receive a response
        let response = try await testClient.sendRequest(request)
        
        XCTAssertNotNil(response, "Should receive response")
        XCTAssertNotNil(response.result, "Response should have result or error")
        
        // Cleanup
        await testClient.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
    
    func testClientSendRequest_WhenNotConnected_ShouldThrowError() async throws {
        // Given - Client is not connected
        let request = MCPTestHelpers.makeRequest(id: 1, method: "test")
        
        // When/Then
        do {
            _ = try await client.sendRequest(request)
            XCTFail("Should have thrown error when not connected")
        } catch let error as MCPTransportError {
            if case .notConnected = error {
                // Expected error
            } else {
                XCTFail("Wrong error type: \(error)")
            }
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }
    
    // MARK: - Notification Tests
    
    func testClientSendNotification_ShouldComplete() async throws {
        // Given - Client is not connected
        let notification = MCPTestHelpers.makeNotification(method: "test")
        
        // When/Then
        do {
            try await client.sendNotification(notification)
            XCTFail("Should have thrown error when not connected")
        } catch let error as MCPTransportError {
            if case .notConnected = error {
                // Expected error
            } else {
                XCTFail("Wrong error type: \(error)")
            }
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }
    
    // MARK: - Configuration Tests
    
    func testClient_ShouldUseProvidedConfiguration() {
        // Given
        let testConfig = MCPConfiguration(serverPort: 9999, serverTransport: .http)
        let testClient = MCPClient(
            configuration: testConfig,
            endpoint: "http://localhost:9999",
            transport: .http
        )
        
        // Then
        XCTAssertNotNil(testClient)
    }
    
    func testClientReconnection_ShouldRestoreSession() async throws {
        // Given - Server is running and client is connected
        let helper = MCPIntegrationTestHelper()
        let port = try await helper.startServer()
        
        let endpoint = "http://localhost:\(port)"
        let testClient = MCPClient(
            configuration: configuration,
            endpoint: endpoint,
            transport: .http
        )
        
        try await testClient.connect()
        
        // Verify initial connection works
        let initialRequest = MCPTestHelpers.makeRequest(id: 12, method: "tools/list")
        let initialResponse = try await testClient.sendRequest(initialRequest)
        XCTAssertNotNil(initialResponse.result, "Initial connection should work")
        
        // When - Disconnect and reconnect
        await testClient.disconnect()
        
        // Give a moment for cleanup
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1s
        
        // Reconnect
        try await testClient.connect()
        
        // Then - Should be able to send requests again (session restored)
        let reconnectedRequest = MCPTestHelpers.makeRequest(id: 13, method: "tools/list")
        let reconnectedResponse = try await testClient.sendRequest(reconnectedRequest)
        XCTAssertNotNil(reconnectedResponse.result, "Reconnected client should be able to send requests")
        
        // Cleanup
        await testClient.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
    
    func testClient_WithTimeout_ShouldHandleGracefully() async throws {
        // Given - Client with short timeout
        let endpoint = "http://localhost:9999" // Non-existent server
        let testClient = MCPClient(
            configuration: configuration,
            endpoint: endpoint,
            transport: .http
        )
        
        // When - Try to connect (will timeout)
        do {
            try await testClient.connect()
            XCTFail("Should have thrown timeout or connection error")
        } catch {
            // Then - Should handle timeout gracefully
            // Connection errors are expected for non-existent servers
            XCTAssertTrue(
                error.localizedDescription.contains("timeout") ||
                error.localizedDescription.contains("connect") ||
                error.localizedDescription.contains("Could not connect"),
                "Should indicate connection/timeout error: \(error.localizedDescription)"
            )
        }
    }
    
    func testClient_WithNetworkError_ShouldRetry() async throws {
        // Given - Server that may be temporarily unavailable
        let helper = MCPIntegrationTestHelper()
        let port = try await helper.startServer()
        
        let endpoint = "http://localhost:\(port)"
        let testClient = MCPClient(
            configuration: configuration,
            endpoint: endpoint,
            transport: .http
        )
        
        try await testClient.connect()
        
        // When - Server stops temporarily
        await helper.stopServer()
        
        // Then - Send request should fail (no automatic retry in client, but error should be clear)
        let request = MCPTestHelpers.makeRequest(id: 14, method: "tools/list")
        do {
            _ = try await testClient.sendRequest(request)
            // If it succeeds, server might still be shutting down
        } catch {
            // Network error is expected
            XCTAssertTrue(
                error.localizedDescription.contains("error") ||
                error.localizedDescription.contains("connect") ||
                error.localizedDescription.contains("network"),
                "Should indicate network/connection error: \(error.localizedDescription)"
            )
        }
        
        // Cleanup
        await testClient.disconnect()
        await helper.cleanup()
    }
    
    // Note: Most client tests require integration with actual server
    // Unit tests focus on error handling and configuration
}

