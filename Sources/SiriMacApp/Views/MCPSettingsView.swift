import SwiftUI

struct MCPSettingsView: View {
    // MARK: - Properties
    
    @StateObject private var viewModel = MCPSettingsViewModel()
    @Environment(\.userFontSizeScale) var userFontSizeScale
    
    // MARK: - Body
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Connection Status Section
                connectionStatusSection
                
                // Error and Success Messages
                if let errorMessage = viewModel.errorMessage {
                    errorMessageView(errorMessage)
                }
                
                if let successMessage = viewModel.successMessage {
                    successMessageView(successMessage)
                }
                
                // Server Configuration Section
                serverConfigurationSection
                
                // Client Configuration Section
                clientConfigurationSection
                
                // Available Tools Section
                availableToolsSection
                
                // Resources Section
                resourcesSection
                
                // Activity Log Section
                activityLogsSection
            }
            .padding()
        }
        .frame(minWidth: 600, minHeight: 400)
    }
    
    // MARK: - Section Views
    
    /// Connection Status Section
    private var connectionStatusSection: some View {
        GroupBox {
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
        }
    }
    
    /// Server Configuration Section
    private var serverConfigurationSection: some View {
        GroupBox {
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
        }
    }
    
    /// Client Configuration Section
    private var clientConfigurationSection: some View {
        GroupBox {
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
        }
    }
    
    /// Available Tools Section
    private var availableToolsSection: some View {
        GroupBox {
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
                            if let description = tool.description {
                                Text(description)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                            }
                        }
                    }
                    .frame(height: 200)
                }
            }
        }
    }
    
    /// Resources Section
    private var resourcesSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Resources")
                        .font(.headline)
                    Spacer()
                    Button("Load Resources") {
                        Task {
                            await viewModel.loadAvailableResources()
                        }
                    }
                    .disabled(!viewModel.isServerRunning)
                }
                
                if viewModel.availableResources.isEmpty {
                    Text("No resources loaded")
                        .foregroundColor(.secondary)
                } else {
                    List(viewModel.availableResources) { resource in
                        VStack(alignment: .leading, spacing: 4) {
                            Text(resource.name)
                                .font(.subheadline)
                                .fontWeight(.medium)
                            Text(resource.uri)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                    }
                    .frame(height: 150)
                }
            }
        }
    }
    
    /// Activity Log Section
    private var activityLogsSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                Text("Activity Log")
                    .font(.headline)
                
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 4) {
                        ForEach(viewModel.activityLogs) { log in
                            HStack {
                                Circle()
                                    .fill(logColor(for: log.type))
                                    .frame(width: 8, height: 8)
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
        }
    }
    
    // MARK: - Message Views
    
    /// Error Message View
    private func errorMessageView(_ message: String) -> some View {
        HStack {
            Image(systemName: "exclamationmark.triangle.fill")
                .foregroundColor(.red)
            Text(message)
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
    
    /// Success Message View
    private func successMessageView(_ message: String) -> some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
            Text(message)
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
    
    // MARK: - Helper Methods
    
    private func logColor(for type: ActivityLog.LogType) -> Color {
        switch type {
        case .info:
            return .blue
        case .success:
            return .green
        case .error:
            return .red
        }
    }
}

// MARK: - Preview

#Preview {
    MCPSettingsView()
        .frame(width: 800, height: 600)
}

