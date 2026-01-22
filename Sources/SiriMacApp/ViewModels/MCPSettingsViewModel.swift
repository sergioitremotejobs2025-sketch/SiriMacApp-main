import Foundation
import Combine

@MainActor
final class MCPSettingsViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var serverPort: String = "3000"
    @Published var serverTransport: MCPTransportType = .http
    @Published var clientEndpoint: String = "http://localhost:8080"
    @Published var clientTransport: MCPTransportType = .http
    @Published var timeout: String = "30"
    @Published var maxRetries: String = "3"
    
    @Published var isServerRunning: Bool = false
    @Published var isClientConnected: Bool = false
    @Published var connectionStatus: String = "Not Connected"
    
    @Published var availableTools: [MCPTool] = []
    @Published var availableResources: [MCPResource] = []
    
    @Published var activityLogs: [ActivityLog] = []
    @Published var errorMessage: String?
    @Published var successMessage: String?
    
    @Published var isStartingServer = false
    @Published var isConnectingClient = false
    
    // MARK: - Dependencies
    
    private let mcpManager = MCPManager.shared
    private var cancellables = Set<AnyCancellable>()
    
    // MARK: - Initialization
    
    init() {
        setupBindings()
        loadCurrentStatus()
        
        // Set up log callback to capture server activity
        mcpManager.logCallback = { [weak self] message in
            Task { @MainActor in
                self?.addLog(message, type: .info)
            }
        }
        
        Task {
            await loadAvailableTools()
        }
    }
    
    // MARK: - Server Operations
    
    func startServer() async {
        isStartingServer = true
        errorMessage = nil
        successMessage = nil
        
        do {
            // Update configuration
            let port = Int(serverPort) ?? 3000
            let timeoutValue = TimeInterval(timeout) ?? 30.0
            let retriesValue = Int(maxRetries) ?? 3
            let config = MCPConfiguration(
                serverPort: port,
                serverTransport: serverTransport,
                timeout: timeoutValue,
                maxRetries: retriesValue
            )
            mcpManager.updateConfiguration(config)
            
            try await mcpManager.startServer()
            successMessage = "MCP Server started successfully"
            let transportName = serverTransport == .http ? "HTTP" : "Stdio"
            addLog("Server started on port \(serverPort) using \(transportName)", type: .success)
            loadCurrentStatus()
        } catch {
            errorMessage = "Failed to start server: \(error.localizedDescription)"
            addLog("Server start failed: \(error.localizedDescription)", type: .error)
        }
        
        isStartingServer = false
    }
    
    func stopServer() async {
        await mcpManager.stopServer()
        successMessage = "MCP Server stopped"
        addLog("Server stopped", type: .info)
        loadCurrentStatus()
    }
    
    // MARK: - Client Operations
    
    func connectClient() async {
        isConnectingClient = true
        errorMessage = nil
        successMessage = nil
        
        do {
            try await mcpManager.connectClient(
                to: clientEndpoint,
                transport: clientTransport
            )
            successMessage = "Connected to \(clientEndpoint)"
            addLog("Client connected to \(clientEndpoint)", type: .success)
            loadCurrentStatus()
        } catch {
            // Extract detailed error information for better diagnostics
            let detailedError: String
            if let urlError = error as? URLError {
                detailedError = "Network error: \(urlError.localizedDescription) (code: \(urlError.code.rawValue))"
                addLog("Connection failed: \(detailedError)", type: .error)
            } else if let encodingError = error as? EncodingError {
                detailedError = "Encoding error: \(encodingError.localizedDescription)"
                addLog("Connection failed: \(detailedError)", type: .error)
            } else if let transportError = error as? MCPTransportError {
                detailedError = transportError.localizedDescription
                addLog("Connection failed: \(detailedError)", type: .error)
            } else if let mcpError = error as? MCPError {
                detailedError = mcpError.localizedDescription
                addLog("Connection failed: \(detailedError)", type: .error)
            } else {
                detailedError = "\(type(of: error)): \(error.localizedDescription)"
                addLog("Connection failed: \(detailedError)", type: .error)
            }
            
            errorMessage = "Connection failed: \(detailedError)"
        }
        
        isConnectingClient = false
    }
    
    func disconnectClient() async {
        await mcpManager.disconnectClient()
        successMessage = "Client disconnected"
        addLog("Client disconnected", type: .info)
        loadCurrentStatus()
    }
    
    // MARK: - Tool & Resource Discovery
    
    func loadAvailableTools() async {
        availableTools = MCPToolDefinitions.allTools()
        addLog("Loaded \(availableTools.count) available tools", type: .info)
    }
    
    func loadAvailableResources() async {
        guard isServerRunning else {
            addLog("Cannot load resources: server not running", type: .error)
            return
        }
        
        do {
            let result = try await mcpManager.sendRequest(
                method: "resources/list",
                params: nil
            )
            
            // Parse response and update availableResources
            // result is already MCPAnyCodable containing the response data
            guard let resultDict = result.value as? [String: Any],
                  let resourcesArray = resultDict["resources"] as? [[String: Any]] else {
                addLog("Failed to parse resources list response", type: .error)
                return
            }
            
            // Convert dictionaries to MCPResource objects
            var parsedResources: [MCPResource] = []
            for resourceDict in resourcesArray {
                guard let uri = resourceDict["uri"] as? String,
                      let name = resourceDict["name"] as? String else {
                    continue
                }
                
                let description = resourceDict["description"] as? String
                let mimeType = resourceDict["mimeType"] as? String
                
                parsedResources.append(MCPResource(
                    uri: uri,
                    name: name,
                    description: description,
                    mimeType: mimeType
                ))
            }
            
            await MainActor.run {
                availableResources = parsedResources
            }
            
            addLog("Loaded \(parsedResources.count) resources", type: .success)
        } catch {
            errorMessage = "Failed to load resources: \(error.localizedDescription)"
            addLog("Failed to load resources: \(error.localizedDescription)", type: .error)
        }
    }
    
    // MARK: - Helper Methods
    
    private func setupBindings() {
        mcpManager.$isServerRunning
            .assign(to: &$isServerRunning)
        
        mcpManager.$isClientConnected
            .assign(to: &$isClientConnected)
        
        mcpManager.$connectionStatus
            .assign(to: &$connectionStatus)
    }
    
    private func loadCurrentStatus() {
        isServerRunning = mcpManager.isServerRunning
        isClientConnected = mcpManager.isClientConnected
        connectionStatus = mcpManager.connectionStatus
    }
    
    private func addLog(_ message: String, type: ActivityLog.LogType = .info) {
        let log = ActivityLog(
            timestamp: Date(),
            message: message,
            type: type
        )
        activityLogs.insert(log, at: 0)
        
        // Keep only last 50 logs
        if activityLogs.count > 50 {
            activityLogs = Array(activityLogs.prefix(50))
        }
    }
}

// MARK: - Supporting Types

struct ActivityLog: Identifiable {
    let id = UUID()
    let timestamp: Date
    let message: String
    let type: LogType
    
    enum LogType {
        case info
        case success
        case error
    }
}

