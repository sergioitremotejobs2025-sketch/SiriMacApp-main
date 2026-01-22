<!-- 6d8760d0-3321-4b0e-8224-7add4e52c4e1 a4255cf1-510f-407b-ba62-960c64c5652d -->
# Add MCP Settings Tab to SiriMacApp

## Overview

Create a new tab in the main navigation (next to Cursor IDE) for configuring MCP server/client settings, monitoring connection status, and managing MCP operations.

## Implementation Steps

### 1. Create MCP Settings View

**File**: `Sources/SiriMacApp/Views/MCPSettingsView.swift`

Create a new SwiftUI view following the same pattern as `CursorControlTabView.swift`.

**Structure**:

```swift
import SwiftUI

struct MCPSettingsView: View {
    @StateObject private var viewModel = MCPSettingsViewModel()
    @Environment(\.userFontSizeScale) var userFontSizeScale
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Connection Status Section
                connectionStatusSection
                
                // Server Configuration Section
                serverConfigurationSection
                
                // Client Configuration Section
                clientConfigurationSection
                
                // Available Tools Section
                availableToolsSection
                
                // Resources Section
                resourcesSection
                
                // Logs/Activity Section
                activityLogsSection
            }
            .padding()
        }
        .frame(minWidth: 600, minHeight: 400)
    }
}
```

**Key Sections**:

1. **Connection Status Section**:

   - Server status indicator (running/stopped)
   - Client connection status
   - Current endpoint display
   - Transport type indicator

2. **Server Configuration Section**:

   - Start/Stop server button
   - Port configuration (TextField)
   - Transport type picker (stdio/HTTP/WebSocket)
   - Timeout setting
   - Max retries setting

3. **Client Configuration Section**:

   - Connect/Disconnect button
   - Endpoint URL input
   - Transport type picker
   - Connection test button

4. **Available Tools Section**:

   - List of 23 MCP tools
   - Tool descriptions
   - Test tool execution

5. **Resources Section**:

   - List available resources (tasks, projects, notes)
   - Resource count display
   - Refresh button

6. **Activity Logs Section**:

   - Recent MCP operations
   - Error messages
   - Success notifications

### 2. Create MCP Settings ViewModel

**File**: `Sources/SiriMacApp/ViewModels/MCPSettingsViewModel.swift`

**Structure**:

```swift
import Foundation
import Combine

@MainActor
final class MCPSettingsViewModel: ObservableObject {
    // MARK: - Published Properties
    
    @Published var serverPort: String = "3000"
    @Published var serverTransport: MCPTransportType = .stdio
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
    }
    
    // MARK: - Server Operations
    
    func startServer() async {
        isStartingServer = true
        errorMessage = nil
        successMessage = nil
        
        do {
            try await mcpManager.startServer()
            successMessage = "MCP Server started successfully"
            addLog("Server started on port \(serverPort)")
            loadCurrentStatus()
        } catch {
            errorMessage = "Failed to start server: \(error.localizedDescription)"
            addLog("Server start failed: \(error.localizedDescription)")
        }
        
        isStartingServer = false
    }
    
    func stopServer() async {
        await mcpManager.stopServer()
        successMessage = "MCP Server stopped"
        addLog("Server stopped")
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
            addLog("Client connected to \(clientEndpoint)")
            loadCurrentStatus()
        } catch {
            errorMessage = "Connection failed: \(error.localizedDescription)"
            addLog("Connection failed: \(error.localizedDescription)")
        }
        
        isConnectingClient = false
    }
    
    func disconnectClient() async {
        await mcpManager.disconnectClient()
        successMessage = "Client disconnected"
        addLog("Client disconnected")
        loadCurrentStatus()
    }
    
    // MARK: - Tool & Resource Discovery
    
    func loadAvailableTools() async {
        // Load tools from server
        availableTools = MCPToolDefinitions.allTools()
        addLog("Loaded \(availableTools.count) available tools")
    }
    
    func loadAvailableResources() async {
        // Load resources from server
        do {
            let response = try await mcpManager.sendRequest(
                method: "resources/list",
                params: nil
            )
            // Parse response and update availableResources
            addLog("Loaded available resources")
        } catch {
            errorMessage = "Failed to load resources: \(error.localizedDescription)"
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
    
    private func addLog(_ message: String) {
        let log = ActivityLog(
            timestamp: Date(),
            message: message,
            type: .info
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
```

### 3. Add Tab to Navigation

**File**: `Sources/SiriMacApp/Views/NavigationViewComponent.swift`

Add the new tab after the Cursor IDE tab (line 82):

```swift
// Cursor IDE Control Tab (Phase 10)
CursorControlTabView()
    .environment(\.userFontSizeScale, userFontSizeScale)
    .tabItem {
        Label("Cursor IDE", systemImage: "cursorarrow.click.2")
    }
    .accessibilityIdentifier("CursorIDE")

// MCP Settings Tab
MCPSettingsView()
    .environment(\.userFontSizeScale, userFontSizeScale)
    .tabItem {
        Label("MCP Settings", systemImage: "network")
    }
    .accessibilityIdentifier("MCPSettings")
```

### 4. Implement View Sections

**In MCPSettingsView.swift**, implement each section:

**Connection Status Section**:

```swift
private var connectionStatusSection: some View {
    VStack(alignment: .leading, spacing: 12) {
        Text("Connection Status")
            .font(.headline)
        
        HStack {
            Circle()
                .fill(viewModel.isServerRunning ? Color.green : Color.gray)
                .frame(width: 12, height: 12)
            Text("Server: \(viewModel.isServerRunning ? "Running" : "Stopped")")
        }
        
        HStack {
            Circle()
                .fill(viewModel.isClientConnected ? Color.green : Color.gray)
                .frame(width: 12, height: 12)
            Text("Client: \(viewModel.isClientConnected ? "Connected" : "Disconnected")")
        }
        
        Text(viewModel.connectionStatus)
            .font(.caption)
            .foregroundColor(.secondary)
    }
    .padding()
    .background(Color(NSColor.controlBackgroundColor))
    .cornerRadius(8)
}
```

**Server Configuration Section**:

```swift
private var serverConfigurationSection: some View {
    VStack(alignment: .leading, spacing: 12) {
        Text("Server Configuration")
            .font(.headline)
        
        HStack {
            Text("Port:")
            TextField("3000", text: $viewModel.serverPort)
                .frame(width: 100)
                .disabled(viewModel.isServerRunning)
        }
        
        HStack {
            Text("Transport:")
            Picker("", selection: $viewModel.serverTransport) {
                Text("stdio").tag(MCPTransportType.stdio)
                Text("HTTP").tag(MCPTransportType.http)
                Text("WebSocket").tag(MCPTransportType.websocket)
            }
            .pickerStyle(SegmentedPickerStyle())
            .disabled(viewModel.isServerRunning)
        }
        
        HStack {
            if viewModel.isServerRunning {
                Button("Stop Server") {
                    Task {
                        await viewModel.stopServer()
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
            } else {
                Button("Start Server") {
                    Task {
                        await viewModel.startServer()
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.isStartingServer)
                
                if viewModel.isStartingServer {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
        }
    }
    .padding()
    .background(Color(NSColor.controlBackgroundColor))
    .cornerRadius(8)
}
```

**Client Configuration Section**:

```swift
private var clientConfigurationSection: some View {
    VStack(alignment: .leading, spacing: 12) {
        Text("Client Configuration")
            .font(.headline)
        
        HStack {
            Text("Endpoint:")
            TextField("http://localhost:8080", text: $viewModel.clientEndpoint)
                .disabled(viewModel.isClientConnected)
        }
        
        HStack {
            Text("Transport:")
            Picker("", selection: $viewModel.clientTransport) {
                Text("HTTP").tag(MCPTransportType.http)
                Text("WebSocket").tag(MCPTransportType.websocket)
            }
            .pickerStyle(SegmentedPickerStyle())
            .disabled(viewModel.isClientConnected)
        }
        
        HStack {
            if viewModel.isClientConnected {
                Button("Disconnect") {
                    Task {
                        await viewModel.disconnectClient()
                    }
                }
                .buttonStyle(.borderedProminent)
                .tint(.red)
            } else {
                Button("Connect to Cursor") {
                    Task {
                        await viewModel.connectClient()
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(viewModel.isConnectingClient)
                
                if viewModel.isConnectingClient {
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
        }
    }
    .padding()
    .background(Color(NSColor.controlBackgroundColor))
    .cornerRadius(8)
}
```

**Available Tools Section**:

```swift
private var availableToolsSection: some View {
    VStack(alignment: .leading, spacing: 12) {
        HStack {
            Text("Available Tools")
                .font(.headline)
            Spacer()
            Button("Refresh") {
                Task {
                    await viewModel.loadAvailableTools()
                }
            }
        }
        
        if viewModel.availableTools.isEmpty {
            Text("No tools loaded")
                .foregroundColor(.secondary)
        } else {
            List(viewModel.availableTools) { tool in
                VStack(alignment: .leading, spacing: 4) {
                    Text(tool.name)
                        .font(.subheadline)
                        .fontWeight(.medium)
                    Text(tool.description)
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .frame(height: 200)
        }
    }
    .padding()
    .background(Color(NSColor.controlBackgroundColor))
    .cornerRadius(8)
}
```

**Activity Logs Section**:

```swift
private var activityLogsSection: some View {
    VStack(alignment: .leading, spacing: 12) {
        Text("Activity Log")
            .font(.headline)
        
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 4) {
                ForEach(viewModel.activityLogs) { log in
                    HStack {
                        Text(log.timestamp, style: .time)
                            .font(.caption)
                            .foregroundColor(.secondary)
                        Text(log.message)
                            .font(.caption)
                    }
                }
            }
        }
        .frame(height: 150)
    }
    .padding()
    .background(Color(NSColor.controlBackgroundColor))
    .cornerRadius(8)
}
```

### 5. Add Error/Success Message Views

**In MCPSettingsView.swift**:

```swift
@ViewBuilder
private var messageViews: some View {
    if let error = viewModel.errorMessage {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.red)
            Text(error)
                .foregroundColor(.red)
            Spacer()
            Button("Dismiss") {
                viewModel.errorMessage = nil
            }
        }
        .padding()
        .background(Color.red.opacity(0.1))
        .cornerRadius(8)
    }
    
    if let success = viewModel.successMessage {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
            Text(success)
                .foregroundColor(.green)
            Spacer()
            Button("Dismiss") {
                viewModel.successMessage = nil
            }
        }
        .padding()
        .background(Color.green.opacity(0.1))
        .cornerRadius(8)
    }
}
```

### 6. Add Preview Provider

**At the end of MCPSettingsView.swift**:

```swift
#Preview {
    MCPSettingsView()
        .frame(width: 800, height: 600)
}
```

### 7. Update Info.plist (if needed)

If any new permissions are required for MCP operations, add them to `Sources/SiriMacApp/Info.plist`.

## Testing Checklist

1. Tab appears in navigation next to Cursor IDE
2. Server can start/stop successfully
3. Client can connect/disconnect
4. Status indicators update correctly
5. Configuration changes are saved
6. Tools list displays correctly
7. Activity log shows operations
8. Error messages display properly
9. Success messages display properly
10. UI is responsive and accessible

## Design Considerations

- Follow existing UI patterns from CursorControlTabView
- Use consistent spacing (20pt between sections)
- Match color scheme with app theme
- Ensure accessibility identifiers for testing
- Support dynamic font scaling
- Provide clear visual feedback for all actions
- Display real-time status updates

## Files to Create/Modify

**New Files**:

1. `Sources/SiriMacApp/Views/MCPSettingsView.swift`
2. `Sources/SiriMacApp/ViewModels/MCPSettingsViewModel.swift`

**Modified Files**:

1. `Sources/SiriMacApp/Views/NavigationViewComponent.swift` (add new tab)

## Icon Suggestion

Use `"network"` or `"point.3.connected.trianglepath.dotted"` as the system image for the MCP Settings tab to represent network/protocol connectivity.

### To-dos

- [x] Create MCP protocol models and core manager (Phase 1)
- [x] Implement stdio, HTTP, and WebSocket transport layers (Phase 2)
- [x] Build MCP server with resource providers and tool handlers (Phase 3)
- [x] Implement MCP client and Cursor AI integration (Phase 4)
- [x] Add configuration management and security layer (Phase 5)
- [x] Create App Intents for MCP control via Siri (Phase 6)
- [x] Write comprehensive unit, integration, and UI tests (Phase 7)
- [x] Create user guide and developer documentation (Phase 8)