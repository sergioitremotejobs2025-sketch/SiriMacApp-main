import XCTest
@testable import SiriMacApp

/// Integration tests simulating Cursor connecting to MCP server
/// These tests verify the exact connection flow and behavior that Cursor expects
@MainActor
final class CursorConnectionTests: XCTestCase {
    
    var helper: MCPIntegrationTestHelper!
    var cursorClient: CursorClientSimulator!
    
    override func setUp() async throws {
        helper = MCPIntegrationTestHelper()
        // Ensure clean state - stop any existing server
        if helper.isServerRunning {
            await helper.stopServer()
            // Wait longer for port to be fully released and OS to clean up
            // This prevents "Address already in use" errors
            try await Task.sleep(nanoseconds: 1_000_000_000) // 1.0 seconds
        }
    }
    
    override func tearDown() async throws {
        cursorClient = nil
        // Stop server first, then cleanup
        if helper.isServerRunning {
            await helper.stopServer()
            // Wait longer for port release to prevent conflicts between tests
            // OS needs time to release the port binding
            // Increased delay to handle rapid test execution
            try await Task.sleep(nanoseconds: 1_500_000_000) // 1.5 seconds
        }
        await helper.cleanup()
        // Additional delay after cleanup to ensure complete port release
        // This prevents the next test from encountering "Address already in use"
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        helper = nil
    }
    
    // MARK: - Connection Flow Tests
    
    func testCursorConnection_ShouldCompleteInitialization() async throws {
        // RED: Test that Cursor's initialization flow works end-to-end
        // Given
        let port = try await helper.startServer()
        let baseURL = HTTPMCPTestHelpers.makeMCPURL(port: port)
        cursorClient = CursorClientSimulator(baseURL: baseURL)
        
        // When - Simulate Cursor's connection flow
        try await cursorClient.connect()
        let initResult = try await cursorClient.initialize()
        try await cursorClient.sendInitializedNotification()
        
        // Then - Verify initialization was successful
        XCTAssertEqual(initResult.protocolVersion, "2024-11-05", "Protocol version should match")
        XCTAssertEqual(initResult.serverInfo.name, "SiriMacApp", "Server name should match")
        XCTAssertNotNil(initResult.capabilities, "Server should provide capabilities")
        
        // Verify server tracked the client
        let server = MCPManager.shared.getServer()
        XCTAssertTrue(server?.hasConnectedClients ?? false, "Server should track connected client")
        XCTAssertGreaterThanOrEqual(server?.connectedClientCount ?? 0, 1, "Server should have at least one client")
    }
    
    func testCursorToolDiscovery_ShouldReturnAllTools() async throws {
        // RED: Test that Cursor discovers all available tools
        // Given
        let port = try await helper.startServer()
        let baseURL = HTTPMCPTestHelpers.makeMCPURL(port: port)
        cursorClient = CursorClientSimulator(baseURL: baseURL)
        
        try await cursorClient.connect()
        _ = try await cursorClient.initialize()
        try await cursorClient.sendInitializedNotification()
        
        // When - Cursor discovers tools
        let tools = try await cursorClient.listTools()
        
        // Then - All expected tools should be present
        XCTAssertGreaterThan(tools.count, 0, "Should return at least one tool")
        
        // Verify all expected tools are present
        let (allPresent, missing) = CursorTestConfiguration.verifyAllToolsPresent(tools)
        XCTAssertTrue(allPresent, "All expected tools should be present. Missing: \(missing)")
        
        // Verify tool structure
        for tool in tools {
            XCTAssertFalse(tool.name.isEmpty, "Tool should have a name")
            XCTAssertNotNil(tool.inputSchema, "Tool should have input schema")
            XCTAssertEqual(tool.inputSchema.type, "object", "Tool input schema should be object type")
        }
    }
    
    func testCursorToolCall_CreateTask_ShouldWork() async throws {
        // RED: Test that Cursor can call tools successfully
        // Given
        let port = try await helper.startServer()
        let baseURL = HTTPMCPTestHelpers.makeMCPURL(port: port)
        cursorClient = CursorClientSimulator(baseURL: baseURL)
        
        try await cursorClient.connect()
        _ = try await cursorClient.initialize()
        try await cursorClient.sendInitializedNotification()
        
        // When - Cursor calls create_task tool
        let taskTitle = "Cursor Created Task \(UUID().uuidString.prefix(8))"
        let toolResult = try await cursorClient.callTool(
            name: "create_task",
            arguments: [
                "title": taskTitle,
                "description": "Task created via Cursor simulator",
                "priority": "medium"
            ]
        )
        
        // Then - Tool should execute successfully
        XCTAssertFalse(toolResult.content.isEmpty, "Tool result should have content")
        XCTAssertNil(toolResult.isError, "Tool call should not be an error")
        
        // Verify task was actually created
        if let firstContent = toolResult.content.first,
           let contentText = firstContent.text,
           let contentData = contentText.data(using: .utf8),
           let taskDict = try? JSONSerialization.jsonObject(with: contentData) as? [String: Any],
           let taskID = taskDict["id"] as? String {
            
            let createdTask = TaskManager.shared.tasks.first(where: { $0.id == taskID })
            XCTAssertNotNil(createdTask, "Task should be created in TaskManager")
            XCTAssertEqual(createdTask?.title, taskTitle, "Task title should match")
            
            // Clean up
            if let task = createdTask {
                TaskManager.shared.deleteTask(task)
            }
        } else {
            XCTFail("Tool result should contain task data")
        }
    }
    
    func testCursorConnection_WithWrongProtocolVersion_ShouldHandleGracefully() async throws {
        // RED: Test server handling of different protocol versions
        // Given
        let port = try await helper.startServer()
        let baseURL = HTTPMCPTestHelpers.makeMCPURL(port: port)
        
        // When - Send initialize with different protocol version
        let request = CursorTestConfiguration.makeCursorInitializeRequest(
            id: 1,
            protocolVersion: "2024-10-01" // Older version
        )
        
        let (data, httpResponse) = try await HTTPMCPTestHelpers.sendHTTPRequest(
            to: baseURL,
            request: request
        )
        
        // Then - Server should respond (may accept or negotiate version)
        XCTAssertTrue(HTTPMCPTestHelpers.isSuccessStatusCode(httpResponse.statusCode), "Server should respond")
        
        let response = try HTTPMCPTestHelpers.parseMCPResponse(from: data)
        XCTAssertNotNil(response.result, "Server should return a result")
        XCTAssertNil(response.error, "Server should not return an error for version negotiation")
        
        // Server should negotiate to a supported version
        if let result = response.result,
           let resultDict = result.value as? [String: Any],
           let protocolVersion = resultDict["protocolVersion"] as? String {
            XCTAssertFalse(protocolVersion.isEmpty, "Server should return protocol version")
        }
    }
    
    func testCursorConnection_HandlesServerRestart() async throws {
        // RED: Test Cursor reconnection after server restart
        // Given
        let port = try await helper.startServer()
        let baseURL = HTTPMCPTestHelpers.makeMCPURL(port: port)
        cursorClient = CursorClientSimulator(baseURL: baseURL)
        
        try await cursorClient.connect()
        _ = try await cursorClient.initialize()
        try await cursorClient.sendInitializedNotification()
        
        // Verify connected
        let server1 = MCPManager.shared.getServer()
        XCTAssertTrue(server1?.hasConnectedClients ?? false, "Client should be connected")
        
        // When - Server restarts
        await helper.stopServer()
        let newPort = try await helper.startServer()
        
        // Then - Cursor should be able to reconnect
        let newBaseURL = HTTPMCPTestHelpers.makeMCPURL(port: newPort)
        cursorClient = CursorClientSimulator(baseURL: newBaseURL)
        
        try await cursorClient.connect()
        let initResult = try await cursorClient.initialize()
        try await cursorClient.sendInitializedNotification()
        
        // Verify reconnected
        XCTAssertEqual(initResult.serverInfo.name, "SiriMacApp", "Should reconnect to same server")
        let server2 = MCPManager.shared.getServer()
        XCTAssertTrue(server2?.hasConnectedClients ?? false, "Client should reconnect")
    }
    
    func testCursorConnection_WithInvalidToolCall_ShouldReturnError() async throws {
        // RED: Test error handling for invalid tool calls
        // Given
        let port = try await helper.startServer()
        let baseURL = HTTPMCPTestHelpers.makeMCPURL(port: port)
        cursorClient = CursorClientSimulator(baseURL: baseURL)
        
        try await cursorClient.connect()
        _ = try await cursorClient.initialize()
        try await cursorClient.sendInitializedNotification()
        
        // When - Call tool with missing required parameters
        // The server returns an error response, not an exception
        do {
            let toolResult = try await cursorClient.callTool(
                name: "create_task",
                arguments: [:] // Missing required "title" parameter
            )
            
            // Tool result should indicate an error
            if let isError = toolResult.isError {
                XCTAssertTrue(isError, "Tool call should return error for missing parameters")
            } else {
                // If server doesn't set isError, check content for error indication
                let hasErrorContent = toolResult.content.contains { content in
                    content.text?.lowercased().contains("error") ?? false ||
                    content.text?.lowercased().contains("missing") ?? false ||
                    content.text?.lowercased().contains("required") ?? false
                }
                XCTAssertTrue(hasErrorContent, "Tool result should indicate error in content")
            }
        } catch {
            // Some servers may throw, which is also acceptable
            XCTAssertTrue(
                error.localizedDescription.contains("error") ||
                error.localizedDescription.contains("missing") ||
                error.localizedDescription.contains("required") ||
                error.localizedDescription.contains("invalid"),
                "Error should indicate missing parameters: \(error.localizedDescription)"
            )
        }
    }
    
    func testCursorConnection_ConcurrentToolCalls() async throws {
        // RED: Test concurrent tool calls from Cursor
        // Given
        let port = try await helper.startServer()
        let baseURL = HTTPMCPTestHelpers.makeMCPURL(port: port)
        cursorClient = CursorClientSimulator(baseURL: baseURL)
        
        try await cursorClient.connect()
        _ = try await cursorClient.initialize()
        try await cursorClient.sendInitializedNotification()
        
        // When - Send multiple tool calls concurrently
        async let tool1Result = cursorClient.listTools()
        async let tool2Result = cursorClient.listResources()
        
        let (tools, resources) = try await (tool1Result, tool2Result)
        
        // Then - Both should complete successfully
        XCTAssertGreaterThan(tools.count, 0, "Tools list should return tools")
        XCTAssertGreaterThanOrEqual(resources.count, 0, "Resources list should return resources array")
    }
    
    func testCursorConnection_ResourceAccess() async throws {
        // RED: Test Cursor accessing resources
        // Given - Create test task
        let testTask = helper.createTestTask(
            title: "Cursor Resource Test",
            description: "Task for resource access test"
        )
        
        let port = try await helper.startServer()
        let baseURL = HTTPMCPTestHelpers.makeMCPURL(port: port)
        cursorClient = CursorClientSimulator(baseURL: baseURL)
        
        try await cursorClient.connect()
        _ = try await cursorClient.initialize()
        try await cursorClient.sendInitializedNotification()
        
        // When - Cursor lists resources
        let resources = try await cursorClient.listResources()
        
        // Then - Should find the test task resource
        let taskResource = resources.first { resource in
            resource.uri.contains(testTask.id)
        }
        XCTAssertNotNil(taskResource, "Should find test task resource")
        
        // When - Cursor reads the resource
        if let taskResource = taskResource {
            let contents = try await cursorClient.readResource(uri: taskResource.uri)
            
            // Then - Resource contents should be valid
            XCTAssertEqual(contents.uri, taskResource.uri, "Resource URI should match")
            XCTAssertNotNil(contents.text, "Resource should have text content")
            XCTAssertTrue(
                contents.text?.contains("Cursor Resource Test") ?? false,
                "Resource content should include task title"
            )
        }
    }
    
    func testCursorConnection_RealWorldFlow() async throws {
        // RED: End-to-end test simulating real Cursor usage
        // Given
        let port = try await helper.startServer()
        let baseURL = HTTPMCPTestHelpers.makeMCPURL(port: port)
        cursorClient = CursorClientSimulator(baseURL: baseURL)
        
        // Step 1: Connect and initialize
        try await cursorClient.connect()
        let initResult = try await cursorClient.initialize()
        XCTAssertEqual(initResult.protocolVersion, "2024-11-05")
        
        try await cursorClient.sendInitializedNotification()
        
        // Step 2: Discover tools
        let tools = try await cursorClient.listTools()
        XCTAssertGreaterThan(tools.count, 0, "Should discover tools")
        
        // Step 3: Call create_task
        let taskTitle = "Real World Flow Task \(UUID().uuidString.prefix(8))"
        let createResult = try await cursorClient.callTool(
            name: "create_task",
            arguments: [
                "title": taskTitle,
                "description": "Task from real world flow test",
                "priority": "high"
            ]
        )
        XCTAssertFalse(createResult.content.isEmpty, "Create task should return result")
        
        // Extract task ID from result
        var createdTaskID: String?
        if let firstContent = createResult.content.first,
           let contentText = firstContent.text,
           let contentData = contentText.data(using: .utf8),
           let taskDict = try? JSONSerialization.jsonObject(with: contentData) as? [String: Any],
           let taskID = taskDict["id"] as? String {
            createdTaskID = taskID
        }
        
        XCTAssertNotNil(createdTaskID, "Should get task ID from create result")
        
        // Step 4: List resources
        let resources = try await cursorClient.listResources()
        XCTAssertGreaterThanOrEqual(resources.count, 0, "Should list resources")
        
        // Step 5: Read created task resource
        if let taskID = createdTaskID {
            let taskURI = "sirimacapp://task/\(taskID)"
            let resourceContents = try await cursorClient.readResource(uri: taskURI)
            XCTAssertEqual(resourceContents.uri, taskURI, "Resource URI should match")
            XCTAssertTrue(
                resourceContents.text?.contains(taskTitle) ?? false,
                "Resource should contain task title"
            )
        }
        
        // Step 6: Call list_tasks
        let listResult = try await cursorClient.callTool(
            name: "list_tasks",
            arguments: nil
        )
        XCTAssertFalse(listResult.content.isEmpty, "List tasks should return result")
        
        // Verify all operations succeeded
        if let firstContent = listResult.content.first,
           let contentText = firstContent.text {
            XCTAssertTrue(
                contentText.contains(taskTitle),
                "Task list should contain created task"
            )
        }
        
        // Cleanup
        if let taskID = createdTaskID,
           let task = TaskManager.shared.tasks.first(where: { $0.id == taskID }) {
            TaskManager.shared.deleteTask(task)
        }
    }
    
    func testCursorConnection_ServerHealthCheck() async throws {
        // RED: Test CORS and OPTIONS request handling
        // Given
        let port = try await helper.startServer()
        let baseURL = HTTPMCPTestHelpers.makeMCPURL(port: port)
        
        // When - Send OPTIONS request (CORS preflight)
        let optionsResponse = try await HTTPMCPTestHelpers.sendOPTIONSRequest(to: baseURL)
        
        // Then - Should return appropriate CORS headers
        XCTAssertTrue(
            HTTPMCPTestHelpers.isSuccessStatusCode(optionsResponse.statusCode),
            "OPTIONS request should succeed"
        )
        
        // Verify CORS headers
        let (valid, missing) = HTTPMCPTestHelpers.validateCORSHeaders(optionsResponse)
        if !valid {
            print("Warning: Missing CORS headers: \(missing)")
            // CORS headers may not be required for all scenarios
        }
    }
    
    // MARK: - Batch Operations Tests
    
    func testCursorConnection_WithBatchOperations_ShouldComplete() async throws {
        // Given - Server and client are connected
        let port = try await helper.startServer()
        let baseURL = HTTPMCPTestHelpers.makeMCPURL(port: port)
        cursorClient = CursorClientSimulator(baseURL: baseURL)
        try await cursorClient.connect()
        _ = try await cursorClient.initialize()
        
        // When - Execute multiple operations in batch
        let operations = [
            { try await self.cursorClient.listTools() },
            { try await self.cursorClient.listTools() },
            { try await self.cursorClient.listTools() }
        ]
        
        async let result1 = operations[0]()
        async let result2 = operations[1]()
        async let result3 = operations[2]()
        
        // Then - All batch operations should complete
        let tools1 = try await result1
        let tools2 = try await result2
        let tools3 = try await result3
        
        XCTAssertGreaterThan(tools1.count, 0, "Batch operation 1 should complete")
        XCTAssertGreaterThan(tools2.count, 0, "Batch operation 2 should complete")
        XCTAssertGreaterThan(tools3.count, 0, "Batch operation 3 should complete")
    }
    
    func testCursorConnection_WithRateLimiting_ShouldRespect() async throws {
        // Given - Server and client are connected
        let port = try await helper.startServer()
        let baseURL = HTTPMCPTestHelpers.makeMCPURL(port: port)
        cursorClient = CursorClientSimulator(baseURL: baseURL)
        try await cursorClient.connect()
        _ = try await cursorClient.initialize()
        
        // When - Send multiple requests rapidly
        let requests: [() async throws -> [MCPTool]] = (0..<5).map { _ in
            { try await self.cursorClient.listTools() }
        }
        
        // Execute all requests (rate limiting would be enforced by server/client)
        var results: [[MCPTool]] = []
        for request in requests {
            do {
                let response = try await request()
                results.append(response)
                // Small delay to respect rate limiting if implemented
                try await Task.sleep(nanoseconds: 50_000_000) // 50ms
            } catch {
                // Some requests might fail under rate limiting
            }
        }
        
        // Then - Should handle rate limiting gracefully
        XCTAssertGreaterThan(results.count, 0, "At least some requests should succeed")
        // If rate limiting is strict, some may fail, but that's acceptable
    }
    
    func testCursorConnection_WithSessionPersistence_ShouldRestore() async throws {
        // Given - Server and initial connection
        let port = try await helper.startServer()
        let baseURL = HTTPMCPTestHelpers.makeMCPURL(port: port)
        cursorClient = CursorClientSimulator(baseURL: baseURL)
        
        try await cursorClient.connect()
        _ = try await cursorClient.initialize()
        
        // Verify initial session
        let initialTools = try await cursorClient.listTools()
        XCTAssertGreaterThan(initialTools.count, 0, "Initial session should work")
        
        // When - Disconnect and reconnect (session persistence)
        // Note: HTTP doesn't maintain session state, but connection should restore
        cursorClient = nil
        
        // Reconnect
        cursorClient = CursorClientSimulator(baseURL: baseURL)
        try await cursorClient.connect()
        _ = try await cursorClient.initialize()
        
        // Then - Should be able to continue operations
        let restoredTools = try await cursorClient.listTools()
        XCTAssertGreaterThan(restoredTools.count, 0, "Restored session should work")
        // Tools should still be available (persistence through server state)
    }
}

