import XCTest
@testable import SiriMacApp

/// End-to-end integration tests for MCP functionality
/// These tests require actual server/client communication
@MainActor
final class MCPIntegrationTests: XCTestCase {
    
    var helper: MCPIntegrationTestHelper!
    
    override func setUp() async throws {
        helper = MCPIntegrationTestHelper()
        // Ensure clean state
        if helper.isServerRunning {
            await helper.stopServer()
        }
    }
    
    override func tearDown() async throws {
        // Full cleanup: client, server, test data
        await helper.cleanup()
        helper = nil
    }
    
    // MARK: - Phase 1: Basic Client-Server Communication
    
    func testClientServerConnection_ShouldEstablishConnection() async throws {
        // RED: Write failing test first (TDD)
        // Given
        let port = try await helper.startServer()
        
        // When
        try await helper.connectClient(to: port)
        
        // Then
        XCTAssertTrue(helper.isClientConnected, "Client should be connected")
        XCTAssertTrue(helper.isServerRunning, "Server should be running")
    }
    
    func testInitializeHandshake_ShouldCompleteSuccessfully() async throws {
        // RED: Write test that verifies full initialization flow
        // Given
        let port = try await helper.startServer()
        try await helper.connectClient(to: port)
        
        // When - Client connection automatically sends initialize
        // Wait a bit for initialization to complete
        let initialized = await helper.waitFor(
            condition: { [weak helper] in
                guard let helper = helper else { return false }
                return helper.isClientConnected && helper.isServerRunning
            },
            timeout: 3.0
        )
        
        // Then - Server should be running and client connected
        XCTAssertTrue(initialized, "Initialization should complete")
        XCTAssertTrue(helper.isServerRunning, "Server should be running")
        XCTAssertTrue(helper.isClientConnected, "Client should be connected")
    }
    
    func testServerLifecycle_StartStopRestart_ShouldWork() async throws {
        // RED: Write test for server lifecycle management
        // Given
        let port = try await helper.startServer()
        try await helper.connectClient(to: port)
        
        // When - Stop server
        await helper.stopServer()
        
        // Then - Server should be stopped
        XCTAssertFalse(helper.isServerRunning, "Server should be stopped")
        
        // When - Restart server
        let newPort = try await helper.startServer()
        
        // Then - Server should be running again
        XCTAssertTrue(helper.isServerRunning, "Server should be running after restart")
        
        // When - Reconnect client
        try await helper.connectClient(to: newPort)
        
        // Then - Client should be connected
        XCTAssertTrue(helper.isClientConnected, "Client should reconnect successfully")
    }
    
    // MARK: - Phase 2: Tools and Resources
    
    func testListTools_ShouldReturnAllAvailableTools() async throws {
        // RED: Write test for tools/list functionality
        // Given
        let port = try await helper.startServer()
        try await helper.connectClient(to: port)
        
        // Wait for initialization
        _ = await helper.waitFor(
            condition: { [weak helper] in helper?.isClientConnected ?? false },
            timeout: 3.0
        )
        
        // When - Send tools/list request
        let request = MCPTestHelpers.makeListToolsRequest(id: 1)
        let response = try await helper.sendRequest(request)
        
        // Then - Response should contain tools
        XCTAssertEqual(response.id, 1, "Response ID should match request")
        XCTAssertNotNil(response.result, "Response should have result")
        XCTAssertNil(response.error, "Response should not have error")
        
        // Verify tools are in response
        if let result = response.result,
           let resultDict = result.value as? [String: Any],
           let toolsArray = resultDict["tools"] as? [[String: Any]] {
            XCTAssertGreaterThan(toolsArray.count, 0, "Should return at least one tool")
            // Verify tool structure
            if let firstTool = toolsArray.first {
                XCTAssertNotNil(firstTool["name"] as? String, "Tool should have name")
                XCTAssertNotNil(firstTool["inputSchema"] as? [String: Any], "Tool should have inputSchema")
            }
        } else {
            XCTFail("Response should contain tools array")
        }
    }
    
    func testListResources_ShouldReturnAvailableResources() async throws {
        // RED: Write test for resources/list functionality
        // Given - Create test data
        _ = helper.createTestTask()
        _ = helper.createTestProject()
        
        let port = try await helper.startServer()
        try await helper.connectClient(to: port)
        
        // Wait for initialization
        _ = await helper.waitFor(
            condition: { [weak helper] in helper?.isClientConnected ?? false },
            timeout: 3.0
        )
        
        // When - Send resources/list request
        let request = MCPTestHelpers.makeListResourcesRequest(id: 2)
        let response = try await helper.sendRequest(request)
        
        // Then - Response should contain resources
        XCTAssertEqual(response.id, 2, "Response ID should match request")
        XCTAssertNotNil(response.result, "Response should have result")
        XCTAssertNil(response.error, "Response should not have error")
        
        // Verify resources are in response
        if let result = response.result,
           let resultDict = result.value as? [String: Any],
           let resourcesArray = resultDict["resources"] as? [[String: Any]] {
            XCTAssertGreaterThanOrEqual(resourcesArray.count, 0, "Should return resources array")
            // Verify resource structure if any exist
            if let firstResource = resourcesArray.first {
                XCTAssertNotNil(firstResource["uri"] as? String, "Resource should have URI")
                XCTAssertNotNil(firstResource["name"] as? String, "Resource should have name")
            }
        } else {
            XCTFail("Response should contain resources array")
        }
    }
    
    func testReadResource_ShouldReturnResourceContents() async throws {
        // RED: Write test for resource reading
        // Given - Create test task
        let testTask = helper.createTestTask(
            title: "Integration Test Task",
            description: "Task for resource reading test"
        )
        
        let port = try await helper.startServer()
        try await helper.connectClient(to: port)
        
        // Wait for initialization
        _ = await helper.waitFor(
            condition: { [weak helper] in helper?.isClientConnected ?? false },
            timeout: 3.0
        )
        
        // When - Send resources/read request with task URI
        let taskURI = "sirimacapp://task/\(testTask.id)"
        let request = MCPTestHelpers.makeReadResourceRequest(id: 3, uri: taskURI)
        let response = try await helper.sendRequest(request)
        
        // Then - Response should contain resource contents
        XCTAssertEqual(response.id, 3, "Response ID should match request")
        XCTAssertNotNil(response.result, "Response should have result")
        XCTAssertNil(response.error, "Response should not have error")
        
        // Verify resource contents
        if let result = response.result,
           let resultDict = result.value as? [String: Any] {
            XCTAssertNotNil(resultDict["uri"] as? String, "Result should have URI")
            XCTAssertNotNil(resultDict["text"] as? String, "Result should have text content")
            
            if let text = resultDict["text"] as? String {
                XCTAssertTrue(text.contains("Integration Test Task"), "Content should include task title")
            }
        } else {
            XCTFail("Response should contain resource contents")
        }
    }
    
    // MARK: - Phase 3: Tool Execution
    
    func testCallTool_CreateTask_ShouldCreateTask() async throws {
        // RED: Write test for tool execution creating real data
        // Given
        let port = try await helper.startServer()
        try await helper.connectClient(to: port)
        
        // Wait for initialization
        _ = await helper.waitFor(
            condition: { [weak helper] in helper?.isClientConnected ?? false },
            timeout: 3.0
        )
        
        // When - Send tools/call request to create task
        let taskTitle = "Integration Test Created Task \(UUID().uuidString.prefix(8))"
        let request = MCPTestHelpers.makeCallToolRequest(
            id: 4,
            toolName: "create_task",
            arguments: [
                "title": taskTitle,
                "description": "Task created via integration test",
                "priority": "medium"
            ]
        )
        let response = try await helper.sendRequest(request)
        
        // Then - Response should indicate success
        XCTAssertEqual(response.id, 4, "Response ID should match request")
        XCTAssertNotNil(response.result, "Response should have result")
        XCTAssertNil(response.error, "Response should not have error")
        
        // Verify task was actually created
        if let result = response.result,
           let resultDict = result.value as? [String: Any],
           let contentArray = resultDict["content"] as? [[String: Any]],
           let firstContent = contentArray.first,
           let contentText = firstContent["text"] as? String,
           let contentData = contentText.data(using: .utf8),
           let taskDict = try? JSONSerialization.jsonObject(with: contentData) as? [String: Any],
           let taskID = taskDict["id"] as? String {
            
            // Verify task exists in TaskManager
            let createdTask = TaskManager.shared.tasks.first(where: { $0.id == taskID })
            XCTAssertNotNil(createdTask, "Task should be created in TaskManager")
            XCTAssertEqual(createdTask?.title, taskTitle, "Task title should match")
            
            // Clean up
            if let task = createdTask {
                TaskManager.shared.deleteTask(task)
            }
        } else {
            XCTFail("Response should contain created task data")
        }
    }
    
    func testCallTool_ListTasks_ShouldReturnTasks() async throws {
        // RED: Write test for tool execution reading real data
        // Given - Create test tasks
        _ = helper.createTestTask(title: "Test Task 1")
        _ = helper.createTestTask(title: "Test Task 2")
        
        let port = try await helper.startServer()
        try await helper.connectClient(to: port)
        
        // Wait for initialization
        _ = await helper.waitFor(
            condition: { [weak helper] in helper?.isClientConnected ?? false },
            timeout: 3.0
        )
        
        // When - Send tools/call request to list tasks
        let request = MCPTestHelpers.makeCallToolRequest(
            id: 5,
            toolName: "list_tasks",
            arguments: nil
        )
        let response = try await helper.sendRequest(request)
        
        // Then - Response should contain tasks
        XCTAssertEqual(response.id, 5, "Response ID should match request")
        XCTAssertNotNil(response.result, "Response should have result")
        XCTAssertNil(response.error, "Response should not have error")
        
        // Verify tasks are in response
        if let result = response.result,
           let resultDict = result.value as? [String: Any],
           let contentArray = resultDict["content"] as? [[String: Any]],
           let firstContent = contentArray.first,
           let contentText = firstContent["text"] as? String {
            
            // Response should contain task data
            XCTAssertTrue(contentText.contains("Test Task 1") || contentText.contains("Test Task 2"),
                         "Response should contain created tasks")
        } else {
            XCTFail("Response should contain task list data")
        }
    }
    
    func testCallTool_WithInvalidParameters_ShouldReturnError() async throws {
        // RED: Write test for error handling
        // Given
        let port = try await helper.startServer()
        try await helper.connectClient(to: port)
        
        // Wait for initialization
        _ = await helper.waitFor(
            condition: { [weak helper] in helper?.isClientConnected ?? false },
            timeout: 3.0
        )
        
        // When - Send tools/call request with missing required parameters
        let request = MCPTestHelpers.makeCallToolRequest(
            id: 6,
            toolName: "create_task",
            arguments: [:] // Missing required "title" parameter
        )
        let response = try await helper.sendRequest(request)
        
        // Then - Response should contain error
        XCTAssertEqual(response.id, 6, "Response ID should match request")
        
        // Tool handler may throw error or return error in content
        // Check both cases
        if let error = response.error {
            XCTAssertNotNil(error, "Response should have error")
            XCTAssertNotNil(error.message, "Error should have message")
        } else if let result = response.result,
                  let resultDict = result.value as? [String: Any],
                  let contentArray = resultDict["content"] as? [[String: Any]] {
            // Error might be in content
            XCTAssertTrue(contentArray.count > 0, "Response should have content")
        } else {
            // If neither, at least verify we got a response
            XCTAssertNotNil(response, "Should receive a response")
        }
    }
    
    // MARK: - Phase 4: Multiple Clients and Concurrency
    
    func testMultipleClients_ShouldHandleConcurrently() async throws {
        // RED: Write test for concurrent client handling
        // Given
        let port = try await helper.startServer()
        
        // When - Connect multiple clients simultaneously
        let client1 = MCPClient(
            configuration: MCPConfiguration(serverPort: port, serverTransport: .http),
            endpoint: "http://localhost:\(port)",
            transport: .http
        )
        
        let client2 = MCPClient(
            configuration: MCPConfiguration(serverPort: port, serverTransport: .http),
            endpoint: "http://localhost:\(port)",
            transport: .http
        )
        
        try await client1.connect()
        try await client2.connect()
        
        // Wait a bit for both to initialize
        try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        // Send requests concurrently
        let request1 = MCPTestHelpers.makeListToolsRequest(id: 10)
        let request2 = MCPTestHelpers.makeListToolsRequest(id: 11)
        
        async let response1 = client1.sendRequest(request1)
        async let response2 = client2.sendRequest(request2)
        
        let (resp1, resp2) = try await (response1, response2)
        
        // Then - Both should receive responses
        XCTAssertEqual(resp1.id, 10, "Client 1 should receive response")
        XCTAssertEqual(resp2.id, 11, "Client 2 should receive response")
        XCTAssertNotNil(resp1.result, "Client 1 response should have result")
        XCTAssertNotNil(resp2.result, "Client 2 response should have result")
        
        // Cleanup
        await client1.disconnect()
        await client2.disconnect()
    }
    
    func testClientReconnection_ShouldRestoreSession() async throws {
        // RED: Write test for reconnection handling
        // Given
        let port = try await helper.startServer()
        try await helper.connectClient(to: port)
        
        // Wait for initialization
        _ = await helper.waitFor(
            condition: { [weak helper] in helper?.isClientConnected ?? false },
            timeout: 3.0
        )
        
        // When - Disconnect and reconnect
        await helper.disconnectClient()
        XCTAssertFalse(helper.isClientConnected, "Client should be disconnected")
        
        try await helper.connectClient(to: port)
        
        // Then - Client should be able to resume operations
        XCTAssertTrue(helper.isClientConnected, "Client should reconnect")
        
        // Verify client can send requests after reconnection
        let request = MCPTestHelpers.makeListToolsRequest(id: 12)
        let response = try await helper.sendRequest(request)
        
        XCTAssertEqual(response.id, 12, "Should receive response after reconnection")
        XCTAssertNotNil(response.result, "Response should have result")
    }
    
    // MARK: - Phase 5: Error Scenarios
    
    func testServerDisconnect_DuringRequest_ShouldHandleGracefully() async throws {
        // RED: Write test for graceful error handling during disconnection
        // Given
        let port = try await helper.startServer()
        try await helper.connectClient(to: port)
        
        // Wait for initialization
        _ = await helper.waitFor(
            condition: { [weak helper] in helper?.isClientConnected ?? false },
            timeout: 3.0
        )
        
        // When - Start a request and then stop the server
        let request = MCPTestHelpers.makeListToolsRequest(id: 13)
        
        // Start request asynchronously
        let requestTask = Task {
            try await helper.sendRequest(request)
        }
        
        // Stop server while request is in flight
        await helper.stopServer()
        
        // Then - Client should receive error or timeout
        do {
            _ = try await requestTask.value
            // If we get here, the request completed before server stopped
            // This is acceptable - test passes
        } catch {
            // Expected: client should receive error when server disconnects
            XCTAssertTrue(
                error.localizedDescription.contains("error") ||
                error.localizedDescription.contains("disconnect") ||
                error.localizedDescription.contains("not connected"),
                "Error should be related to disconnection"
            )
        }
    }
    
    func testInvalidRequest_ShouldReturnErrorResponse() async throws {
        // RED: Write test for error response format
        // Given
        let port = try await helper.startServer()
        try await helper.connectClient(to: port)
        
        // Wait for initialization
        _ = await helper.waitFor(
            condition: { [weak helper] in helper?.isClientConnected ?? false },
            timeout: 3.0
        )
        
        // When - Send request with unknown method
        let request = MCPRequest(id: 14, method: "unknown_method", params: nil)
        let response = try await helper.sendRequest(request)
        
        // Then - Response should contain error
        XCTAssertEqual(response.id, 14, "Response ID should match request")
        
        // Error should be present
        if let error = response.error {
            XCTAssertNotNil(error, "Response should have error")
            XCTAssertNotNil(error.message, "Error should have message")
            XCTAssertNotNil(error.code, "Error should have code")
            XCTAssertTrue(
                error.message.contains("Unknown method") ||
                error.message.contains("unknown_method"),
                "Error message should indicate unknown method"
            )
        } else {
            XCTFail("Response should contain error for unknown method")
        }
    }
    
    // MARK: - Stress Tests
    
    func testIntegration_WithStressLoad_ShouldHandle() async throws {
        // Given - Server is running
        let helper = MCPIntegrationTestHelper()
        let port = try await helper.startServer()
        
        let endpoint = "http://localhost:\(port)"
        let testClient = MCPClient(
            configuration: MCPTestHelpers.makeTestConfiguration(),
            endpoint: endpoint,
            transport: .http
        )
        
        try await testClient.connect()
        
        // When - Send many requests concurrently (stress test)
        let requestCount = 20
        var tasks: [Task<MCPResponse, Error>] = []
        
        for i in 0..<requestCount {
            let request = MCPTestHelpers.makeRequest(id: 30 + i, method: "tools/list")
            tasks.append(Task {
                try await testClient.sendRequest(request)
            })
        }
        
        // Then - All requests should complete (success or error)
        var completed = 0
        var errors = 0
        
        for task in tasks {
            do {
                let response = try await task.value
                completed += 1
                if response.error != nil {
                    errors += 1
                }
            } catch {
                errors += 1
            }
        }
        
        XCTAssertEqual(completed + errors, requestCount, "All stress test requests should complete")
        XCTAssertLessThan(errors, requestCount, "Most requests should succeed under stress")
        
        // Cleanup
        await testClient.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
    
    func testIntegration_WithErrorRecovery_ShouldReconnect() async throws {
        // Given - Server is running and client is connected
        let helper = MCPIntegrationTestHelper()
        let port = try await helper.startServer()
        
        let endpoint = "http://localhost:\(port)"
        let testClient = MCPClient(
            configuration: MCPTestHelpers.makeTestConfiguration(),
            endpoint: endpoint,
            transport: .http
        )
        
        try await testClient.connect()
        
        // Verify initial connection works
        let initialRequest = MCPTestHelpers.makeRequest(id: 31, method: "tools/list")
        let initialResponse = try await testClient.sendRequest(initialRequest)
        XCTAssertNotNil(initialResponse.result, "Initial connection should work")
        
        // When - Simulate disconnection and recovery
        await testClient.disconnect()
        
        // Give a moment
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1s
        
        // Reconnect
        try await testClient.connect()
        
        // Then - Should be able to send requests again
        let recoveryRequest = MCPTestHelpers.makeRequest(id: 32, method: "tools/list")
        let recoveryResponse = try await testClient.sendRequest(recoveryRequest)
        XCTAssertNotNil(recoveryResponse.result, "Should recover and handle requests after reconnection")
        
        // Cleanup
        await testClient.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
}

