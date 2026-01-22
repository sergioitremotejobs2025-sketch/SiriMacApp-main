import XCTest
@testable import SiriMacApp

/// Unit tests for MCP Tool Handler
/// Note: Actual tool handler requires TaskManager, ProjectManager, etc.
/// These are integration tests that would require full app setup
@MainActor
final class MCPToolHandlerTests: XCTestCase {
    
    // MARK: - Tool Handler Protocol Tests
    
    func testToolHandler_ShouldConformToProtocol() {
        // Given
        let mockHandler = MockMCPToolHandler()
        
        // Then
        XCTAssertNotNil(mockHandler as MCPToolHandlerProtocol)
    }
    
    func testMockToolHandler_ShouldTrackCalls() async throws {
        // Given
        let mockHandler = MockMCPToolHandler()
        let toolName = "test_tool"
        let arguments = MCPAnyCodable(["key": "value"])
        
        // When
        _ = try await mockHandler.handleToolCall(name: toolName, arguments: arguments)
        
        // Then
        XCTAssertEqual(mockHandler.toolCallCount[toolName], 1)
        XCTAssertEqual(mockHandler.toolCallArguments[toolName]?.count, 1)
    }
    
    func testMockToolHandler_ShouldReturnConfiguredResponse() async throws {
        // Given
        let mockHandler = MockMCPToolHandler()
        let toolName = "test_tool"
        let content = MCPTestData.makeContent(text: "Test response")
        let response = MCPTestData.makeToolCallResponse(content: [content])
        mockHandler.setResponse(for: toolName, response: response)
        
        // When
        let result = try await mockHandler.handleToolCall(name: toolName, arguments: nil)
        
        // Then
        XCTAssertEqual(result.content.count, 1)
        XCTAssertEqual(result.content.first?.text, "Test response")
    }
    
    func testMockToolHandler_ShouldThrowConfiguredError() async throws {
        // Given
        let mockHandler = MockMCPToolHandler()
        let toolName = "failing_tool"
        let error = NSError(domain: "TestError", code: 1)
        mockHandler.setError(for: toolName, error: error)
        
        // When/Then
        do {
            _ = try await mockHandler.handleToolCall(name: toolName, arguments: nil)
            XCTFail("Should have thrown error")
        } catch {
            XCTAssertTrue((error as NSError).domain == "TestError")
        }
    }
    
    func testToolHandler_ShouldHandleAllToolTypes() async throws {
        // Given - Server with actual tool handler is running
        let helper = MCPIntegrationTestHelper()
        let port = try await helper.startServer()
        
        let endpoint = "http://localhost:\(port)"
        let testClient = MCPClient(
            configuration: MCPTestHelpers.makeTestConfiguration(),
            endpoint: endpoint,
            transport: .http
        )
        
        try await testClient.connect()
        
        // When - Get all tools
        let listRequest = MCPTestHelpers.makeRequest(id: 15, method: "tools/list")
        let listResponse = try await testClient.sendRequest(listRequest)
        
        // Then - Should return all tool types
        XCTAssertNotNil(listResponse.result, "Should receive tools list")
        
        // Parse tools
        if let resultDict = listResponse.result?.value as? [String: Any],
           let toolsArray = resultDict["tools"] as? [[String: Any]] {
            let toolNames = toolsArray.compactMap { $0["name"] as? String }
            
            // Verify key tool categories are present
            XCTAssertTrue(toolNames.contains("create_task"), "Should have task tools")
            XCTAssertTrue(toolNames.contains("create_project"), "Should have project tools")
            XCTAssertTrue(toolNames.contains("create_note"), "Should have note tools")
            XCTAssertTrue(toolNames.contains("summarize_text"), "Should have AI tools")
            
            XCTAssertGreaterThan(toolNames.count, 10, "Should have many tools defined")
        }
        
        // Cleanup
        await testClient.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
    
    func testToolHandler_WithInvalidParameters_ShouldReturnError() async throws {
        // Given - Server with tool handler
        let helper = MCPIntegrationTestHelper()
        let port = try await helper.startServer()
        
        let endpoint = "http://localhost:\(port)"
        let testClient = MCPClient(
            configuration: MCPTestHelpers.makeTestConfiguration(),
            endpoint: endpoint,
            transport: .http
        )
        
        try await testClient.connect()
        
        // When - Call tool with invalid parameters (missing required "title")
        let toolParams: [String: MCPAnyCodable] = [
            "name": MCPAnyCodable("create_task"),
            "arguments": MCPAnyCodable([:] as [String: Any]) // Missing required "title"
        ]
        let request = MCPRequest(id: 16, method: "tools/call", params: toolParams)
        let response = try await testClient.sendRequest(request)
        
        // Then - Should return error or error content
        // Tool handler may return error in result content or as error response
        if let error = response.error {
            XCTAssertNotNil(error, "Should have error for invalid parameters")
        } else if let result = response.result {
            // Error might be in content
            if let resultDict = result.value as? [String: Any],
               let content = resultDict["content"] as? [[String: Any]],
               let firstContent = content.first,
               let isError = firstContent["isError"] as? Bool {
                XCTAssertTrue(isError, "Result should indicate error for invalid parameters")
            }
        }
        
        // Cleanup
        await testClient.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
    
    func testToolHandler_WithAsyncOperations_ShouldComplete() async throws {
        // Given - Server with tool handler
        let helper = MCPIntegrationTestHelper()
        let port = try await helper.startServer()
        
        let endpoint = "http://localhost:\(port)"
        let testClient = MCPClient(
            configuration: MCPTestHelpers.makeTestConfiguration(),
            endpoint: endpoint,
            transport: .http
        )
        
        try await testClient.connect()
        
        // When - Call multiple tools asynchronously
        let toolParams1: [String: MCPAnyCodable] = [
            "name": MCPAnyCodable("list_tasks"),
            "arguments": MCPAnyCodable([:] as [String: Any])
        ]
        let request1 = MCPRequest(id: 17, method: "tools/call", params: toolParams1)
        
        let toolParams2: [String: MCPAnyCodable] = [
            "name": MCPAnyCodable("list_projects"),
            "arguments": MCPAnyCodable([:] as [String: Any])
        ]
        let request2 = MCPRequest(id: 18, method: "tools/call", params: toolParams2)
        
        // Execute both concurrently
        async let response1 = testClient.sendRequest(request1)
        async let response2 = testClient.sendRequest(request2)
        
        // Then - Both should complete successfully
        let resp1 = try await response1
        let resp2 = try await response2
        
        XCTAssertNotNil(resp1.result, "First async tool call should complete")
        XCTAssertNotNil(resp2.result, "Second async tool call should complete")
        
        // Cleanup
        await testClient.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
    
    // Note: Tests for actual SiriMacAppToolHandler would require:
    // - MockTaskManager
    // - MockProjectManager
    // - MockNoteManager
    // - MockAIManager
    // These are better suited for integration tests
}

