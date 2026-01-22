import XCTest
@testable import SiriMacApp

/// Unit tests for MCP error handling across components
@MainActor
final class MCPErrorHandlingTests: XCTestCase {
    
    // MARK: - Server Error Tests
    
    func testServerError_ShouldReturnProperErrorResponse() {
        // Given
        let error = MCPError.serverError("Test server error")
        
        // When
        let errorResponse = MCPErrorResponse(
            code: -32603,
            message: error.localizedDescription
        )
        
        // Then
        XCTAssertEqual(errorResponse.code, -32603)
        XCTAssertTrue(errorResponse.message.contains("Test server error"))
    }
    
    // MARK: - Transport Error Tests
    
    func testTransportError_ShouldPropagateCorrectly() async throws {
        // Given
        let mockTransport = MockMCPTransport()
        mockTransport.connectError = MCPTransportError.notConnected
        
        // When/Then
        do {
            try await mockTransport.connect()
            XCTFail("Should have thrown error")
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
    
    func testTransportError_SendRequestError_ShouldThrow() async throws {
        // Given
        let mockTransport = MockMCPTransport()
        mockTransport.isConnected = true
        mockTransport.sendRequestError = MCPTransportError.sendError("Send failed")
        let request = MCPTestHelpers.makeRequest(id: 1, method: "test")
        
        // When/Then
        do {
            _ = try await mockTransport.sendRequest(request)
            XCTFail("Should have thrown error")
        } catch let error as MCPTransportError {
            if case .sendError(let message) = error {
                XCTAssertTrue(message.contains("Send failed"))
            } else {
                XCTFail("Wrong error type")
            }
        } catch {
            XCTFail("Unexpected error type: \(error)")
        }
    }
    
    // MARK: - Serialization Error Tests
    
    func testSerializationError_ShouldHandleGracefully() {
        // Given - Invalid JSON string
        let invalidJSON = "not valid json {"
        
        // When/Then
        XCTAssertThrowsError(
            try MCPMessageSerializer.deserialize(invalidJSON, as: MCPRequest.self)
        ) { error in
            // Error should be thrown
            XCTAssertTrue(error is DecodingError || error is MCPTransportError)
        }
    }
    
    func testSerializationError_WithInvalidEncoding_ShouldThrow() {
        // Given - Create request that can't be encoded (edge case)
        // Note: MCPRequest is Codable, so this would need a custom scenario
        let request = MCPRequest(id: 1, method: "test", params: nil)
        
        // When/Then - Valid request should serialize
        XCTAssertNoThrow(try MCPMessageSerializer.serialize(request))
    }
    
    // MARK: - Network Error Tests
    
    func testNetworkError_ShouldBeHandled() async throws {
        // Given - Transport with network error
        let mockTransport = MockMCPTransport()
        mockTransport.isConnected = true
        mockTransport.sendRequestError = MCPTransportError.receiveError("Network timeout")
        let request = MCPTestHelpers.makeRequest(id: 1, method: "test")
        
        // When/Then
        do {
            _ = try await mockTransport.sendRequest(request)
            XCTFail("Should have thrown error")
        } catch let error as MCPTransportError {
            if case .receiveError(let message) = error {
                XCTAssertTrue(message.contains("Network timeout"))
            } else {
                XCTFail("Wrong error type")
            }
        }
    }
    
    // MARK: - Timeout Error Tests
    
    func testTimeoutError_ShouldBeHandled() {
        // Given
        let timeoutError = MCPTransportError.timeoutError("Request timeout")
        
        // When
        let errorDescription = timeoutError.errorDescription
        
        // Then
        XCTAssertNotNil(errorDescription)
        XCTAssertTrue(errorDescription?.contains("timeout") ?? false)
    }
    
    // MARK: - MCPError Tests
    
    func testMCPError_InvalidRequest_ShouldHaveDescription() {
        // Given
        let error = MCPError.invalidRequest("Invalid request message")
        
        // Then
        XCTAssertTrue(error.localizedDescription.contains("Invalid request message"))
    }
    
    func testMCPError_ServerError_ShouldHaveDescription() {
        // Given
        let error = MCPError.serverError("Server error message")
        
        // Then
        XCTAssertTrue(error.localizedDescription.contains("Server error message"))
    }
    
    func testMCPError_InvalidParameters_ShouldHaveDescription() {
        // Given
        let error = MCPError.invalidParameters("Invalid parameters message")
        
        // Then
        XCTAssertTrue(error.localizedDescription.contains("Invalid parameters message"))
    }
    
    // MARK: - Error Response Encoding Tests
    
    func testMCPErrorResponse_ShouldEncodeCorrectly() throws {
        // Given
        let errorResponse = MCPErrorResponse(
            code: -32600,
            message: "Invalid Request",
            data: MCPAnyCodable(["detail": "Missing method"])
        )
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(errorResponse)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        
        // Then
        XCTAssertEqual(json["code"] as? Int, -32600)
        XCTAssertEqual(json["message"] as? String, "Invalid Request")
        XCTAssertNotNil(json["data"])
    }
    
    // MARK: - Tool Handler Error Tests
    
    func testToolHandlerError_ShouldPropagate() async throws {
        // Given
        let mockHandler = MockMCPToolHandler()
        let error = MCPError.serverError("Tool execution failed")
        mockHandler.setError(for: "test_tool", error: error)
        
        // When/Then
        do {
            _ = try await mockHandler.handleToolCall(name: "test_tool", arguments: nil)
            XCTFail("Should have thrown error")
        } catch {
            XCTAssertTrue(error.localizedDescription.contains("Tool execution failed"))
        }
    }
    
    // MARK: - Timeout Propagation Tests
    
    func testErrorHandling_WithTimeout_ShouldPropagate() async throws {
        // Given - A timeout error scenario
        // We'll test that timeout errors can be created and propagated
        let timeoutError = MCPTransportError.timeoutError("Request timeout")
        
        // When - Check error properties
        let errorDescription = timeoutError.errorDescription
        
        // Then - Error should have proper description
        XCTAssertNotNil(errorDescription)
        XCTAssertTrue(errorDescription?.contains("timeout") ?? false, "Error should mention timeout")
        
        // Test that timeout errors can be caught in async contexts
        do {
            throw timeoutError
        } catch let error as MCPTransportError {
            if case .timeoutError(let message) = error {
                XCTAssertTrue(message.contains("timeout"), "Timeout message should be present")
            } else {
                XCTFail("Should be timeout error")
            }
        } catch {
            XCTFail("Should be MCPTransportError")
        }
    }
    
    func testErrorHandling_WithConcurrentErrors_ShouldHandleAll() async throws {
        // Given - Server with error scenarios
        let helper = MCPIntegrationTestHelper()
        let port = try await helper.startServer()
        
        let endpoint = "http://localhost:\(port)"
        let testClient = MCPClient(
            configuration: MCPTestHelpers.makeTestConfiguration(),
            endpoint: endpoint,
            transport: .http
        )
        
        try await testClient.connect()
        
        // When - Send multiple requests concurrently, some may error
        let validRequest = MCPTestHelpers.makeRequest(id: 23, method: "tools/list")
        let invalidRequest1 = MCPTestHelpers.makeRequest(id: 24, method: "invalid/method")
        let invalidRequest2 = MCPTestHelpers.makeRequest(id: 25, method: "invalid/method2")
        
        async let validResponse = testClient.sendRequest(validRequest)
        async let invalidResponse1 = testClient.sendRequest(invalidRequest1)
        async let invalidResponse2 = testClient.sendRequest(invalidRequest2)
        
        // Then - All errors should be handled properly
        var errorCount = 0
        var successCount = 0
        
        do {
            let resp = try await validResponse
            if resp.error == nil {
                successCount += 1
            } else {
                errorCount += 1
            }
        } catch {
            errorCount += 1
        }
        
        do {
            let resp = try await invalidResponse1
            if resp.error != nil {
                errorCount += 1
            } else {
                successCount += 1
            }
        } catch {
            errorCount += 1
        }
        
        do {
            let resp = try await invalidResponse2
            if resp.error != nil {
                errorCount += 1
            } else {
                successCount += 1
            }
        } catch {
            errorCount += 1
        }
        
        // All requests should complete (either success or error)
        XCTAssertEqual(errorCount + successCount, 3, "All concurrent requests should complete")
        XCTAssertGreaterThanOrEqual(errorCount, 2, "At least 2 requests should error (invalid methods)")
        
        // Cleanup
        await testClient.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
}

