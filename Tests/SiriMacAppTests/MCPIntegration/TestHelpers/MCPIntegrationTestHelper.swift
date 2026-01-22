import Foundation
@testable import SiriMacApp

/// Helper class for MCP integration tests
/// Provides utilities to start servers, create clients, and manage test data
@MainActor
final class MCPIntegrationTestHelper {
    
    private var server: MCPServer?
    private var client: MCPClient?
    private var serverPort: Int = 0
    private var manager: MCPManager
    private var createdTaskIDs: [String] = []
    private var createdProjectIDs: [String] = []
    private var createdNoteIDs: [String] = []
    
    @MainActor
    init(manager: MCPManager? = nil) {
        self.manager = manager ?? MCPManager.shared
    }
    
    // MARK: - Server Management
    
    /// Start MCP server on an available port
    func startServer(port: Int? = nil) async throws -> Int {
        // Find available port if not specified
        let targetPort = port ?? PortManager.findAvailablePort()
        
        // Update manager configuration
        let config = MCPConfiguration(
            serverPort: targetPort,
            serverTransport: .http
        )
        manager.updateConfiguration(config)
        
        // Start server
        print("[MCPIntegrationTestHelper] Starting server on port \(targetPort)...")
        let startTime = Date()
        
        try await manager.startServer()
        
        let serverStartElapsed = String(format: "%.2f", Date().timeIntervalSince(startTime))
        print("[MCPIntegrationTestHelper] Server start completed in \(serverStartElapsed)s, verifying HTTP accessibility...")
        
        // Server now waits for listener ready internally, but we still verify HTTP accessibility
        // Give a small buffer for HTTP server to fully initialize after listener is ready
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        // Wait for server to be ready (verify with actual HTTP request)
        // PortManager now uses actual HTTP requests which is more reliable
        let verifyStartTime = Date()
        let serverReady = await PortManager.waitForServer(port: targetPort, timeout: 10.0)
        
        let verifyElapsed = String(format: "%.2f", Date().timeIntervalSince(verifyStartTime))
        
        guard serverReady else {
            let totalElapsed = String(format: "%.2f", Date().timeIntervalSince(startTime))
            let errorMsg = "Server did not become ready in time on port \(targetPort) (total: \(totalElapsed)s, verify: \(verifyElapsed)s). Check logs for server startup errors."
            print("[MCPIntegrationTestHelper] ERROR: \(errorMsg)")
            throw MCPError.serverError(errorMsg)
        }
        
        let totalElapsed = String(format: "%.2f", Date().timeIntervalSince(startTime))
        print("[MCPIntegrationTestHelper] Server ready on port \(targetPort) (total time: \(totalElapsed)s)")
        
        self.serverPort = targetPort
        return targetPort
    }
    
    /// Stop the server
    func stopServer() async {
        await manager.stopServer()
        server = nil
        // Give OS time to fully release the port binding
        // This is critical for preventing "Address already in use" errors
        try? await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
    }
    
    // MARK: - Client Management
    
    /// Connect a client to the server
    func connectClient(to port: Int) async throws {
        let endpoint = "http://localhost:\(port)"
        let config = MCPConfiguration(
            serverPort: port,
            serverTransport: .http
        )
        
        client = MCPClient(
            configuration: config,
            endpoint: endpoint,
            transport: .http
        )
        
        try await client?.connect()
    }
    
    /// Disconnect the client
    func disconnectClient() async {
        await client?.disconnect()
        client = nil
    }
    
    /// Get the current client (if connected)
    var currentClient: MCPClient? {
        return client
    }
    
    /// Get the current server port
    var currentPort: Int {
        return serverPort
    }
    
    // MARK: - Test Data Management
    
    /// Create a test task
    func createTestTask(title: String? = nil, description: String? = nil) -> UserTask {
        let taskTitle = title ?? "Test Task \(UUID().uuidString.prefix(8))"
        let task = TaskManager.shared.createTask(
            title: taskTitle,
            description: description ?? "Integration test task",
            priority: .medium
        )
        createdTaskIDs.append(task.id)
        return task
    }
    
    /// Create a test project
    func createTestProject(name: String? = nil) -> Project {
        let projectName = name ?? "Test Project \(UUID().uuidString.prefix(8))"
        let project = ProjectManager.shared.createProject(name: projectName, description: "Integration test project")
        createdProjectIDs.append(project.id)
        return project
    }
    
    /// Create a test note
    func createTestNote(title: String? = nil, content: String? = nil) -> Note {
        let noteTitle = title ?? "Test Note \(UUID().uuidString.prefix(8))"
        let noteContent = content ?? "Integration test note content"
        NoteManager.shared.createNote(title: noteTitle, content: noteContent)
        // Find the created note (it should be the last one)
        guard let note = NoteManager.shared.notes.last else {
            fatalError("Failed to create test note")
        }
        createdNoteIDs.append(note.id)
        return note
    }
    
    /// Clean up all created test data
    func cleanupTestData() async {
        // Clean up tasks
        for taskID in createdTaskIDs {
            if let task = TaskManager.shared.tasks.first(where: { $0.id == taskID }) {
                TaskManager.shared.deleteTask(task)
            }
        }
        createdTaskIDs.removeAll()
        
        // Clean up projects
        for projectID in createdProjectIDs {
            if let project = ProjectManager.shared.projects.first(where: { $0.id == projectID }) {
                ProjectManager.shared.deleteProject(project)
            }
        }
        createdProjectIDs.removeAll()
        
        // Clean up notes
        for noteID in createdNoteIDs {
            if let index = NoteManager.shared.notes.firstIndex(where: { $0.id == noteID }) {
                NoteManager.shared.deleteNotes(at: IndexSet([index]))
            }
        }
        createdNoteIDs.removeAll()
    }
    
    // MARK: - Helper Methods
    
    /// Send a request through the client
    func sendRequest(_ request: MCPRequest) async throws -> MCPResponse {
        guard let client = client else {
            throw MCPError.invalidRequest("Client not connected")
        }
        return try await client.sendRequest(request)
    }
    
    /// Send a notification through the client
    func sendNotification(_ notification: MCPNotification) async throws {
        guard let client = client else {
            throw MCPError.invalidRequest("Client not connected")
        }
        try await client.sendNotification(notification)
    }
    
    /// Full cleanup: disconnect client, stop server, cleanup test data
    func cleanup() async {
        await disconnectClient()
        await stopServer()
        await cleanupTestData()
        serverPort = 0
        
        // Additional delay after full cleanup to ensure ports are released
        // This is especially important when tests run in parallel
        try? await Task.sleep(nanoseconds: 300_000_000) // 0.3 seconds
    }
    
    /// Check if server is running
    var isServerRunning: Bool {
        return manager.isServerRunning
    }
    
    /// Check if client is connected
    var isClientConnected: Bool {
        return client != nil
    }
    
    /// Wait for a condition with timeout
    func waitFor(condition: @escaping () -> Bool, timeout: TimeInterval = 5.0) async -> Bool {
        let startTime = Date()
        
        while Date().timeIntervalSince(startTime) < timeout {
            if condition() {
                return true
            }
            try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        }
        
        return false
    }
}

