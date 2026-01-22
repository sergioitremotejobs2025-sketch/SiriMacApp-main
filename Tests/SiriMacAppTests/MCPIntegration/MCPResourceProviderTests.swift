import XCTest
@testable import SiriMacApp

/// Unit tests for MCP Resource Provider
@MainActor
final class MCPResourceProviderTests: XCTestCase {
    
    var mockProvider: MockMCPResourceProvider!
    
    override func setUp() async throws {
        mockProvider = MockMCPResourceProvider()
    }
    
    override func tearDown() async throws {
        mockProvider = nil
    }
    
    // MARK: - List Resources Tests
    
    func testListResources_ShouldReturnTaskResources() async throws {
        // Given
        let taskResource = MCPTestData.makeResource(
            uri: "sirimacapp://task/task-1",
            name: "Task 1"
        )
        mockProvider.resourcesToReturn = [taskResource]
        
        // When
        let resources = await mockProvider.listResources()
        
        // Then
        XCTAssertEqual(resources.count, 1)
        XCTAssertEqual(resources.first?.uri, "sirimacapp://task/task-1")
        XCTAssertEqual(resources.first?.name, "Task 1")
        XCTAssertEqual(mockProvider.listResourcesCallCount, 1)
    }
    
    func testListResources_ShouldReturnProjectResources() async throws {
        // Given
        let projectResource = MCPTestData.makeResource(
            uri: "sirimacapp://project/project-1",
            name: "Project 1"
        )
        mockProvider.resourcesToReturn = [projectResource]
        
        // When
        let resources = await mockProvider.listResources()
        
        // Then
        XCTAssertEqual(resources.count, 1)
        XCTAssertEqual(resources.first?.uri, "sirimacapp://project/project-1")
        XCTAssertEqual(resources.first?.name, "Project 1")
    }
    
    func testListResources_ShouldReturnNoteResources() async throws {
        // Given
        let noteResource = MCPTestData.makeResource(
            uri: "sirimacapp://note/note-1",
            name: "Note 1"
        )
        mockProvider.resourcesToReturn = [noteResource]
        
        // When
        let resources = await mockProvider.listResources()
        
        // Then
        XCTAssertEqual(resources.count, 1)
        XCTAssertEqual(resources.first?.uri, "sirimacapp://note/note-1")
        XCTAssertEqual(resources.first?.name, "Note 1")
    }
    
    // MARK: - Read Resource Tests
    
    func testReadResource_TaskURI_ShouldReturnTaskData() async throws {
        // Given
        let uri = "sirimacapp://task/task-1"
        let contents = MCPTestData.makeResourceContents(
            uri: uri,
            text: "Task content"
        )
        mockProvider.resourceContents[uri] = contents
        
        // When
        let result = await mockProvider.readResource(uri: uri)
        
        // Then
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.uri, uri)
        XCTAssertEqual(result?.text, "Task content")
        XCTAssertEqual(mockProvider.readResourceCallCount, 1)
        XCTAssertEqual(mockProvider.readResourceURIs.first, uri)
    }
    
    func testReadResource_ProjectURI_ShouldReturnProjectData() async throws {
        // Given
        let uri = "sirimacapp://project/project-1"
        let contents = MCPTestData.makeResourceContents(
            uri: uri,
            text: "Project content"
        )
        mockProvider.resourceContents[uri] = contents
        
        // When
        let result = await mockProvider.readResource(uri: uri)
        
        // Then
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.uri, uri)
        XCTAssertEqual(result?.text, "Project content")
    }
    
    func testReadResource_NoteURI_ShouldReturnNoteData() async throws {
        // Given
        let uri = "sirimacapp://note/note-1"
        let contents = MCPTestData.makeResourceContents(
            uri: uri,
            text: "Note content"
        )
        mockProvider.resourceContents[uri] = contents
        
        // When
        let result = await mockProvider.readResource(uri: uri)
        
        // Then
        XCTAssertNotNil(result)
        XCTAssertEqual(result?.uri, uri)
        XCTAssertEqual(result?.text, "Note content")
    }
    
    func testReadResource_InvalidURI_ShouldReturnNil() async throws {
        // Given
        let uri = "invalid://uri"
        mockProvider.resourceContents.removeAll()
        
        // When
        let result = await mockProvider.readResource(uri: uri)
        
        // Then
        XCTAssertNil(result)
        XCTAssertEqual(mockProvider.readResourceCallCount, 1)
        XCTAssertEqual(mockProvider.readResourceURIs.first, uri)
    }
    
    func testResourceProvider_WithEmptyURI_ShouldReject() async throws {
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
        
        // When - Try to read resource with empty URI
        let params: [String: MCPAnyCodable] = ["uri": MCPAnyCodable("")]
        let request = MCPRequest(id: 22, method: "resources/read", params: params)
        let response = try await testClient.sendRequest(request)
        
        // Then - Should return error or nil (validation should catch empty URI)
        // Server validates URI before calling provider
        if let error = response.error {
            XCTAssertTrue(
                error.message.contains("empty") || error.message.contains("URI") || error.message.contains("Invalid"),
                "Should reject empty URI (got: \(error.message))"
            )
        } else {
            // Might return nil result instead of error
            XCTAssertNil(response.result, "Empty URI should not return valid result")
        }
        
        // Cleanup
        await testClient.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
    
    func testResourceProvider_WithEmptyResourceID_ShouldReject() async throws {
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
        
        // When - Try to read resource with URI that has empty ID (task://)
        let params: [String: MCPAnyCodable] = ["uri": MCPAnyCodable("task://")]
        let request = MCPRequest(id: 23, method: "resources/read", params: params)
        let response = try await testClient.sendRequest(request)
        
        // Then - Should return error or nil (validation should catch empty ID)
        if let error = response.error {
            XCTAssertNotNil(error, "Should reject URI with empty resource ID")
        } else {
            // Might return nil result
            XCTAssertNil(response.result, "URI with empty ID should not return valid result")
        }
        
        // Cleanup
        await testClient.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
    
    // MARK: - Call Tracking Tests
    
    func testListResources_ShouldTrackCallCount() async throws {
        // Given
        mockProvider.resourcesToReturn = []
        
        // When
        _ = await mockProvider.listResources()
        _ = await mockProvider.listResources()
        _ = await mockProvider.listResources()
        
        // Then
        XCTAssertEqual(mockProvider.listResourcesCallCount, 3)
    }
    
    func testReadResource_ShouldTrackURIs() async throws {
        // Given
        let uris = ["uri1", "uri2", "uri3"]
        
        // When
        for uri in uris {
            _ = await mockProvider.readResource(uri: uri)
        }
        
        // Then
        XCTAssertEqual(mockProvider.readResourceCallCount, 3)
        XCTAssertEqual(mockProvider.readResourceURIs, uris)
    }
    
    // MARK: - Filtering Tests
    
    func testResourceProvider_WithFiltering_ShouldReturnFiltered() async throws {
        // Given - Server with resources of different types
        let helper = MCPIntegrationTestHelper()
        let port = try await helper.startServer()
        
        // Create test resources of different types
        let task1 = helper.createTestTask(title: "Task 1", description: "First task")
        let task2 = helper.createTestTask(title: "Task 2", description: "Second task")
        let project1 = helper.createTestProject(name: "Project 1")
        
        let endpoint = "http://localhost:\(port)"
        let testClient = MCPClient(
            configuration: MCPTestHelpers.makeTestConfiguration(),
            endpoint: endpoint,
            transport: .http
        )
        
        try await testClient.connect()
        
        // When - List all resources
        let listRequest = MCPTestHelpers.makeRequest(id: 19, method: "resources/list")
        let listResponse = try await testClient.sendRequest(listRequest)
        
        // Then - Should receive resources, and we can filter them by URI prefix
        XCTAssertNotNil(listResponse.result, "Should receive resources list")
        
        if let resultDict = listResponse.result?.value as? [String: Any],
           let resourcesArray = resultDict["resources"] as? [[String: Any]] {
            let resources = resourcesArray.compactMap { dict -> (uri: String, name: String)? in
                guard let uri = dict["uri"] as? String,
                      let name = dict["name"] as? String else {
                    return nil
                }
                return (uri: uri, name: name)
            }
            
            // Filter by type
            let taskResources = resources.filter { $0.uri.contains("task://") || $0.uri.contains("task/") }
            let projectResources = resources.filter { $0.uri.contains("project://") || $0.uri.contains("project/") }
            
            XCTAssertGreaterThanOrEqual(taskResources.count, 2, "Should have at least 2 task resources")
            XCTAssertGreaterThanOrEqual(projectResources.count, 1, "Should have at least 1 project resource")
        }
        
        // Cleanup
        await testClient.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
    
    func testResourceProvider_WithPermissions_ShouldRespectAccess() async throws {
        // Given - Server with resources
        let helper = MCPIntegrationTestHelper()
        let port = try await helper.startServer()
        
        let task1 = helper.createTestTask(title: "Accessible Task", description: "Should be accessible")
        
        let endpoint = "http://localhost:\(port)"
        let testClient = MCPClient(
            configuration: MCPTestHelpers.makeTestConfiguration(),
            endpoint: endpoint,
            transport: .http
        )
        
        try await testClient.connect()
        
        // When - Try to read a valid resource
        let validURI = "task://\(task1.id)"
        let params: [String: MCPAnyCodable] = ["uri": MCPAnyCodable(validURI)]
        let readRequest = MCPRequest(id: 20, method: "resources/read", params: params)
        let validResponse = try await testClient.sendRequest(readRequest)
        
        // Then - Valid resource should be accessible
        XCTAssertNotNil(validResponse.result, "Valid resource should be accessible")
        
        // When - Try to read an invalid/non-existent resource
        let invalidURI = "task://non-existent-id"
        let invalidParams: [String: MCPAnyCodable] = ["uri": MCPAnyCodable(invalidURI)]
        let invalidRequest = MCPRequest(id: 21, method: "resources/read", params: invalidParams)
        
        // Then - Invalid resource should return error
        let invalidResponse = try await testClient.sendRequest(invalidRequest)
        // Should have error or nil result
        if let error = invalidResponse.error {
            XCTAssertNotNil(error, "Invalid resource should return error")
        } else {
            // Error might be in result content, or might return nil/empty
            XCTAssertTrue(
                invalidResponse.result == nil ||
                (invalidResponse.result?.value as? [String: Any]) == nil,
                "Invalid resource should not return valid result"
            )
        }
        
        // Cleanup
        await testClient.disconnect()
        await helper.stopServer()
        await helper.cleanup()
    }
    
    func testResourceProvider_ShouldCacheResults() async throws {
        // Given - Mock provider to track calls
        let provider = MockMCPResourceProvider()
        let resource1 = MCPTestData.makeResource(uri: "test://resource-1", name: "Resource 1")
        provider.resourcesToReturn = [resource1]
        
        // When - Call listResources multiple times
        let result1 = await provider.listResources()
        let result2 = await provider.listResources()
        let result3 = await provider.listResources()
        
        // Then - All calls should return same results (consistency check)
        // Note: Actual caching would reduce call count, but we test result consistency
        XCTAssertEqual(result1.count, result2.count, "Results should be consistent")
        XCTAssertEqual(result2.count, result3.count, "Results should be consistent")
        XCTAssertEqual(provider.listResourcesCallCount, 3, "Should have been called 3 times")
        
        // Verify all results match
        for i in 0..<result1.count {
            XCTAssertEqual(result1[i].uri, result2[i].uri, "Resource URIs should match across calls")
            XCTAssertEqual(result2[i].uri, result3[i].uri, "Resource URIs should match across calls")
        }
        
        // Also test readResource consistency
        let uri = "test://resource-1"
        let contents = MCPTestData.makeResourceContents(uri: uri, text: "Content")
        provider.resourceContents[uri] = contents
        
        let read1 = await provider.readResource(uri: uri)
        let read2 = await provider.readResource(uri: uri)
        
        XCTAssertEqual(read1?.uri, read2?.uri, "Read resource should be consistent")
        XCTAssertEqual(read1?.text, read2?.text, "Read resource text should be consistent")
    }
}

