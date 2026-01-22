import Foundation

/// Main MCP Manager - Singleton coordinator for MCP operations
@MainActor
public final class MCPManager: ObservableObject {
    
    // MARK: - Singleton
    
    public static let shared = MCPManager()
    
    // MARK: - Published Properties
    
    @Published public private(set) var isServerRunning = false
    @Published public private(set) var isClientConnected = false
    @Published public private(set) var connectionStatus: String = "Not Connected"
    @Published public private(set) var lastError: MCPError?
    
    public var logCallback: ((String) -> Void)?
    
    // MARK: - Properties
    
    private var server: MCPServer?
    private var client: MCPClient?
    private var configuration: MCPConfiguration
    private var requestIdCounter: Int = 1
    
    // MARK: - Initialization
    
    private init() {
        self.configuration = MCPConfiguration()
        loadConfiguration()
    }
    
    // MARK: - Server Management
    
    /// Start the MCP server
    public func startServer() async throws {
        guard !isServerRunning else {
            throw MCPError.invalidRequest("Server is already running")
        }
        
        // Initialize with real dependencies
        let resourceProvider = SiriMacAppResourceProvider(
            taskManager: getTaskManagerAdapter(),
            projectManager: getProjectManagerAdapter(),
            noteManager: getNoteManagerAdapter()
        )
        
        let toolHandler = SiriMacAppToolHandler(
            taskManager: TaskManager.shared,
            projectManager: ProjectManager.shared,
            noteManager: NoteManager.shared,
            aiManager: AIManager.shared
        )
        
        let newServer = MCPServer(
            configuration: configuration,
            resourceProvider: resourceProvider,
            toolHandler: toolHandler
        )
        
        server = newServer
        
        // Set up log callback
        newServer.logCallback = { [weak self] message in
            self?.logCallback?(message)
        }
        
        try await newServer.start()
        
        isServerRunning = true
        updateConnectionStatus()
        lastError = nil
        
        // Monitor for client connections periodically
        // Store task reference for potential cancellation
        Task { [weak self] in
            await self?.monitorClientConnections()
        }
    }
    
    /// Stop the MCP server
    public func stopServer() async {
        guard isServerRunning else {
            print("[MCPManager] Server already stopped")
            return
        }
        
        print("[MCPManager] Stopping server...")
        await server?.stop()
        server = nil
        isServerRunning = false
        
        updateConnectionStatus()
        print("[MCPManager] Server stopped successfully")
    }
    
    /// Update connection status based on server and client state
    private func updateConnectionStatus() {
        if isServerRunning {
            if let server = server, server.hasConnectedClients {
                let clientCount = server.connectedClientCount
                connectionStatus = "Server Running (\(clientCount) client\(clientCount == 1 ? "" : "s") connected)"
            } else {
                connectionStatus = "Server Running (waiting for clients)"
            }
        } else if !isClientConnected {
            connectionStatus = "Not Connected"
        } else {
            connectionStatus = "Connected to remote server"
        }
    }
    
    /// Get server instance
    public func getServer() -> MCPServer? {
        return server
    }
    
    /// Get current request metrics
    public func getMetrics() -> MCPRequestMetrics {
        guard let server = server else {
            return MCPRequestMetrics()
        }
        return server.getMetrics()
    }
    
    /// Reset metrics
    public func resetMetrics() {
        guard let server = server else {
            return
        }
        server.resetMetrics()
    }
    
    // MARK: - Client Management
    
    /// Connect to a remote MCP server (e.g., Cursor)
    public func connectClient(to endpoint: String, transport: MCPTransportType) async throws {
        guard !isClientConnected else {
            throw MCPError.invalidRequest("Client is already connected")
        }
        
        client = MCPClient(configuration: configuration, endpoint: endpoint, transport: transport)
        try await client?.connect()
        
        isClientConnected = true
        connectionStatus = "Connected to \(endpoint)"
        lastError = nil
    }
    
    /// Disconnect the MCP client
    public func disconnectClient() async {
        await client?.disconnect()
        client = nil
        isClientConnected = false
        
        updateConnectionStatus()
    }
    
    /// Get client instance
    public func getClient() -> MCPClient? {
        return client
    }
    
    // MARK: - Request Management
    
    /// Send a request and await response
    public func sendRequest(method: String, params: [String: MCPAnyCodable]? = nil) async throws -> MCPAnyCodable {
        guard let client = client else {
            throw MCPError.invalidRequest("Client not connected")
        }
        
        guard isClientConnected else {
            throw MCPError.invalidRequest("Client connection lost")
        }
        
        let id = generateRequestId()
        let request = MCPRequest(id: id, method: method, params: params)
        
        do {
            let response = try await client.sendRequest(request)
            
            if let error = response.error {
                throw MCPError.serverError(error.message)
            }
            
            guard let result = response.result else {
                throw MCPError.invalidRequest("Empty response from server")
            }
            
            return result
        } catch let error as MCPTransportError {
            // Update connection state if transport error occurred
            if case .notConnected = error {
                isClientConnected = false
                updateConnectionStatus()
            }
            lastError = MCPError.connectionFailed(error.localizedDescription)
            throw lastError!
        } catch {
            lastError = error as? MCPError ?? MCPError.connectionFailed(error.localizedDescription)
            throw lastError ?? error
        }
    }
    
    /// Send a notification (no response expected)
    public func sendNotification(method: String, params: [String: MCPAnyCodable]? = nil) async throws {
        guard let client = client else {
            throw MCPError.invalidRequest("Client not connected")
        }
        
        guard isClientConnected else {
            throw MCPError.invalidRequest("Client connection lost")
        }
        
        let notification = MCPNotification(method: method, params: params)
        
        do {
            try await client.sendNotification(notification)
        } catch let error as MCPTransportError {
            // Update connection state if transport error occurred
            if case .notConnected = error {
                isClientConnected = false
                updateConnectionStatus()
            }
            lastError = MCPError.connectionFailed(error.localizedDescription)
            throw lastError!
        } catch {
            lastError = error as? MCPError ?? MCPError.connectionFailed(error.localizedDescription)
            throw lastError ?? error
        }
    }
    
    // MARK: - Configuration
    
    /// Load configuration from defaults
    private func loadConfiguration() {
        // Configuration loaded from MCPConfiguration
    }
    
    /// Update configuration
    public func updateConfiguration(_ config: MCPConfiguration) {
        configuration = config
    }
    
    // MARK: - Helper Methods for Manager Adapters
    
    private func getTaskManagerAdapter() -> any MCPTaskCountingService & TaskReaderService {
        // Adapter to make TaskManager conform to our protocol
        return TaskManagerAdapter()
    }
    
    private func getProjectManagerAdapter() -> any MCPProjectCountingService {
        return ProjectManagerAdapter()
    }
    
    private func getNoteManagerAdapter() -> any MCPNoteCountingService {
        return NoteManagerAdapter()
    }
    
    /// Generate unique request ID
    private func generateRequestId() -> Int {
        requestIdCounter += 1
        return requestIdCounter
    }
    
    /// Clear last error
    public func clearError() {
        lastError = nil
    }
    
    /// Monitor client connections to the server
    private func monitorClientConnections() async {
        while isServerRunning {
            // Check for cancellation
            if Task.isCancelled {
                break
            }
            
            try? await Task.sleep(nanoseconds: 2_000_000_000) // Check every 2 seconds
            
            // Check again after sleep in case server was stopped
            if isServerRunning {
                await MainActor.run {
                    updateConnectionStatus()
                }
            }
        }
        print("[MCPManager] Stopped monitoring client connections")
    }
    
    /// Reset manager state
    public func reset() async {
        await stopServer()
        await disconnectClient()
        lastError = nil
        connectionStatus = "Not Connected"
    }
}

/// Adapter to make TaskManager conform to MCPResourceProvider protocol requirements
@MainActor
private class TaskManagerAdapter: MCPTaskCountingService, TaskReaderService {
    private let manager = TaskManager.shared
    
    var taskCount: Int {
        manager.taskCount
    }
    
    func getTasksAsync() async -> [UserTask] {
        return manager.tasks
    }
}

/// Adapter to make ProjectManager conform to MCPResourceProvider protocol requirements
@MainActor
private class ProjectManagerAdapter: MCPProjectCountingService {
    private let manager = ProjectManager.shared
    
    func getProjectsAsync() async -> [Project] {
        return await manager.getProjectsAsync()
    }
}

/// Adapter to make NoteManager conform to MCPResourceProvider protocol requirements
@MainActor
private class NoteManagerAdapter: MCPNoteCountingService {
    private let manager = NoteManager.shared
    
    func getNotesAsync() async -> [Note] {
        return await manager.getAllNotesAsync()
    }
}

/// Transport type for MCP communication
public enum MCPTransportType: String, Codable {
    case stdio
    case http
    case websocket
    
    public var displayName: String {
        switch self {
        case .stdio: return "Standard I/O"
        case .http: return "HTTP"
        case .websocket: return "WebSocket"
        }
    }
}

/// MCP Configuration
public struct MCPConfiguration {
    public var serverPort: Int
    public var serverTransport: MCPTransportType
    public var enableTLS: Bool
    public var timeout: TimeInterval
    public var maxRetries: Int
    
    /// Rate limiting configuration
    public var rateLimitEnabled: Bool
    public var rateLimitMaxRequests: Int
    public var rateLimitTimeWindow: TimeInterval
    
    /// Metrics collection enabled
    public var metricsEnabled: Bool
    
    /// API key for authentication (optional)
    public var apiKey: String?
    
    public init(serverPort: Int = 3000,
                serverTransport: MCPTransportType = .stdio,
                enableTLS: Bool = false,
                timeout: TimeInterval = 30.0,
                maxRetries: Int = 3,
                rateLimitEnabled: Bool = true,
                rateLimitMaxRequests: Int = 100,
                rateLimitTimeWindow: TimeInterval = 60.0,
                metricsEnabled: Bool = true,
                apiKey: String? = nil) {
        self.serverPort = serverPort
        self.serverTransport = serverTransport
        self.enableTLS = enableTLS
        self.timeout = timeout
        self.maxRetries = maxRetries
        self.rateLimitEnabled = rateLimitEnabled
        self.rateLimitMaxRequests = rateLimitMaxRequests
        self.rateLimitTimeWindow = rateLimitTimeWindow
        self.metricsEnabled = metricsEnabled
        self.apiKey = apiKey
    }
}

// MCPServer and MCPClient implementations are in their respective files
