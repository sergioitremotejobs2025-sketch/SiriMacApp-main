import SwiftUI
import AppKit
import UniformTypeIdentifiers

/// View for controlling Cursor IDE application
/// Follows TDD principles - initial stub implementation
struct CursorControlTabView: View {
    
    // MARK: - Properties
    
    /// ViewModel managing the view state
    @StateObject private var viewModel = CursorControlTabViewModel()
    
    // MARK: - File/Folder Picker State
    
    @State private var showingFilePicker = false
    @State private var showingDirectoryPicker = false
    @State private var showingFolderPicker = false
    
    // MARK: - Body
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Permission Status Section (Phase 8)
                permissionSection
                
                // Context Awareness Section (Phase 11 - Optional)
                contextAwarenessSection
                
                // Application Status Section (Phase 2)
                applicationStatusSection
                
                // Error and Success Messages (Phase 8)
                if let errorMessage = viewModel.errorMessage {
                    errorMessageView(errorMessage)
                }
                
                if let successMessage = viewModel.successMessage {
                    successMessageView(successMessage)
                }
                
                // File Operations Section (Phase 3)
                fileOperationsSection
                
                // Text Operations Section (Phase 4)
                textOperationsSection
                
                // Command Execution Section (Phase 5)
                commandExecutionSection
                
                // Navigation Section (Phase 6)
                navigationSection
                
                // Window Management Section (Phase 7)
                windowManagementSection
            }
            .padding()
        }
        .frame(minWidth: 600, minHeight: 400)
        .onAppear {
            viewModel.onAppear()
        }
        .onDisappear {
            viewModel.onDisappear()
        }
        .fileImporter(
            isPresented: $showingFilePicker,
            allowedContentTypes: [.item],
            allowsMultipleSelection: false
        ) { result in
            handleFilePickerResult(result) { url in
                viewModel.filePath = url.path
            }
        }
        .onChange(of: showingDirectoryPicker) { isShowing in
            if isShowing {
                selectDirectory { path in
                    if let path = path {
                        viewModel.createFileDirectory = path
                    }
                    showingDirectoryPicker = false
                }
            }
        }
        .onChange(of: showingFolderPicker) { isShowing in
            if isShowing {
                selectDirectory { path in
                    if let path = path {
                        viewModel.folderPath = path
                    }
                    showingFolderPicker = false
                }
            }
        }
    }
    
    // MARK: - File/Folder Picker Helpers
    
    /// Handle file picker result
    private func handleFilePickerResult(_ result: Result<[URL], Error>, completion: @escaping (URL) -> Void) {
        switch result {
        case .success(let urls):
            if let url = urls.first {
                completion(url)
            }
        case .failure(let error):
            viewModel.errorMessage = "Failed to select file: \(error.localizedDescription)"
        }
    }
    
    /// Select a directory using NSOpenPanel
    private func selectDirectory(completion: @escaping (String?) -> Void) {
        let panel = NSOpenPanel()
        panel.title = "Select Directory"
        panel.allowsMultipleSelection = false
        panel.canChooseDirectories = true
        panel.canChooseFiles = false
        panel.canCreateDirectories = true
        
        panel.begin { response in
            if response == .OK {
                completion(panel.url?.path)
            } else {
                completion(nil)
            }
        }
    }
    
    // MARK: - Section Views
    
    /// Permission Status Section (Phase 8)
    private var permissionSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Image(systemName: viewModel.hasPermission ? "lock.open.fill" : "lock.fill")
                        .foregroundColor(viewModel.hasPermission ? .green : .orange)
                    Text("Accessibility Permission")
                        .font(.headline)
                    Spacer()
                    Text(viewModel.hasPermission ? "Granted" : "Required")
                        .font(.subheadline)
                        .foregroundColor(viewModel.hasPermission ? .green : .orange)
                }
                
                if !viewModel.hasPermission {
                    Text("Accessibility permission is required to control Cursor IDE. Please grant permission in System Settings > Privacy & Security > Accessibility.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.top, 4)
                    
                    HStack(spacing: 12) {
                        Button(action: {
                            viewModel.requestPermission()
                        }) {
                            Label("Request Permission", systemImage: "lock.open")
                        }
                        .accessibilityIdentifier("RequestPermissionButton")
                        
                        Button(action: {
                            viewModel.openSystemSettings()
                        }) {
                            Label("Open System Settings", systemImage: "gear")
                        }
                        .buttonStyle(.bordered)
                        .accessibilityIdentifier("OpenSystemSettingsButton")
                        .accessibilityHint("Opens System Settings to manually grant accessibility permissions")
                    }
                } else {
                    Text("Permission granted. You can control Cursor IDE through this interface.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .padding(.top, 4)
                }
            }
            .padding(.vertical, 8)
        } label: {
            Label("Permissions", systemImage: "key")
        }
        .accessibilityIdentifier("PermissionSection")
    }
    
    /// Context Awareness Section (Phase 11 - Optional)
    private var contextAwarenessSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                Text("Current Context")
                    .font(.headline)
                
                if let workspace = viewModel.currentWorkspacePath {
                    HStack {
                        Image(systemName: "folder.fill")
                            .foregroundColor(.blue)
                        Text("Workspace:")
                            .foregroundColor(.secondary)
                        Text(workspace)
                            .font(.system(.body, design: .monospaced))
                            .textSelection(.enabled)
                        Spacer()
                    }
                }
                
                if let file = viewModel.currentFilePath {
                    HStack {
                        Image(systemName: "doc.fill")
                            .foregroundColor(.blue)
                        Text("Current File:")
                            .foregroundColor(.secondary)
                        Text(file)
                            .font(.system(.body, design: .monospaced))
                            .textSelection(.enabled)
                        Spacer()
                    }
                }
                
                if viewModel.currentWorkspacePath == nil && viewModel.currentFilePath == nil {
                    Text("No active workspace or file detected")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
            }
            .padding(.vertical, 8)
        } label: {
            Label("Context", systemImage: "map")
        }
        .accessibilityIdentifier("ContextAwarenessSection")
    }
    
    /// Application Status Section
    private var applicationStatusSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 12) {
                Text("Application Status")
                    .font(.headline)
                
                // Installation Status
                HStack {
                    Text("Installed:")
                        .foregroundColor(.secondary)
                    installationStatusIndicator(isInstalled: viewModel.isCursorInstalled)
                    Text(viewModel.isCursorInstalled ? "Yes" : "No")
                        .foregroundColor(viewModel.isCursorInstalled ? .green : .red)
                }
                
                // Running Status
                HStack {
                    Text("Running:")
                        .foregroundColor(.secondary)
                    runningStatusIndicator(isRunning: viewModel.isCursorRunning)
                    Text(viewModel.isCursorRunning ? "Yes" : "No")
                        .foregroundColor(viewModel.isCursorRunning ? .green : .orange)
                }
                
                Divider()
                
                // Action Buttons
                HStack(spacing: 12) {
                    Button(action: {
                        Task {
                            await viewModel.launchCursor()
                        }
                    }) {
                        if viewModel.isLaunching {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("Launching...")
                        } else {
                            Label("Launch Cursor", systemImage: "play.circle")
                        }
                    }
                    .disabled(viewModel.isLaunching || viewModel.isCursorRunning)
                    .accessibilityIdentifier("LaunchCursorButton")
                    
                    Button(action: {
                        Task {
                            await viewModel.activateCursor()
                        }
                    }) {
                        if viewModel.isActivating {
                            ProgressView()
                                .scaleEffect(0.8)
                            Text("Activating...")
                        } else {
                            Label("Activate Cursor", systemImage: "arrow.up.circle")
                        }
                    }
                    .disabled(viewModel.isActivating || !viewModel.isCursorRunning)
                    .accessibilityIdentifier("ActivateCursorButton")
                    
                    Button(action: {
                        Task {
                            await viewModel.checkInstallationStatus()
                            await viewModel.checkRunningStatus()
                        }
                    }) {
                        Label("Refresh Status", systemImage: "arrow.clockwise.circle")
                    }
                    .accessibilityIdentifier("RefreshStatusButton")
                }
            }
            .padding(.vertical, 8)
        } label: {
            Label("Application Status", systemImage: "app.badge")
        }
        .accessibilityIdentifier("ApplicationStatusSection")
    }
    
    /// Status indicator dot for installation status
    /// - Parameter isInstalled: Whether Cursor is installed
    /// - Returns: A colored circle indicator
    @ViewBuilder
    private func installationStatusIndicator(isInstalled: Bool) -> some View {
        Circle()
            .fill(isInstalled ? Color.green : Color.red)
            .frame(width: 8, height: 8)
    }
    
    /// Status indicator dot for running status
    /// - Parameter isRunning: Whether Cursor is running
    /// - Returns: A colored circle indicator
    @ViewBuilder
    private func runningStatusIndicator(isRunning: Bool) -> some View {
        Circle()
            .fill(isRunning ? Color.green : Color.orange)
            .frame(width: 8, height: 8)
    }
    
    /// Error message view with auto-dismiss
    /// - Parameter message: The error message to display
    /// - Returns: A styled error message view
    @ViewBuilder
    private func errorMessageView(_ message: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "exclamationmark.triangle.fill")
                    .foregroundColor(.red)
                Text(message)
                    .foregroundColor(.red)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer()
                Button(action: {
                    viewModel.errorMessage = nil
                }) {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(.plain)
                .accessibilityLabel("Dismiss error message")
            }
            
            // Show "Open System Settings" button if error is related to permissions
            if message.localizedCaseInsensitiveContains("permission") ||
               message.localizedCaseInsensitiveContains("accessibility") ||
               message.localizedCaseInsensitiveContains("System Settings") {
                Button(action: {
                    viewModel.openSystemSettings()
                }) {
                    Label("Open System Settings", systemImage: "gear")
                }
                .buttonStyle(.bordered)
                .controlSize(.small)
            }
        }
        .padding()
        .background(Color.red.opacity(0.1))
        .cornerRadius(8)
        .accessibilityIdentifier("ErrorMessageView")
        .transition(.opacity.combined(with: .move(edge: .top)))
    }
    
    /// Success message view
    /// - Parameter message: The success message to display
    /// - Returns: A styled success message view
    @ViewBuilder
    private func successMessageView(_ message: String) -> some View {
        HStack {
            Image(systemName: "checkmark.circle.fill")
                .foregroundColor(.green)
            Text(message)
                .foregroundColor(.primary)
            Spacer()
            Button(action: {
                viewModel.successMessage = nil
            }) {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.secondary)
            }
            .buttonStyle(.plain)
        }
        .padding()
        .background(Color.green.opacity(0.1))
        .cornerRadius(8)
        .accessibilityIdentifier("SuccessMessageView")
    }
    
    // MARK: - File Operations Section
    
    /// File Operations Section (Open File, Create File, Open Folder)
    private var fileOperationsSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 16) {
                Text("File Operations")
                    .font(.headline)
                
                // Open File Section
                openFileSection
                
                Divider()
                
                // Create File Section
                createFileSection
                
                Divider()
                
                // Open Folder Section
                openFolderSection
            }
            .padding(.vertical, 8)
        } label: {
            Label("File Operations", systemImage: "doc.on.doc")
        }
        .accessibilityIdentifier("FileOperationsSection")
    }
    
    /// Open File Section
    private var openFileSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Open File")
                .font(.subheadline)
                .fontWeight(.semibold)
            
            HStack {
                TextField("File path", text: $viewModel.filePath)
                    .accessibilityIdentifier("FilePathTextField")
                
                Button("Browse...") {
                    showingFilePicker = true
                }
                .accessibilityIdentifier("BrowseFileButton")
            }
            
            HStack {
                TextField("Line number (optional)", text: Binding(
                    get: { viewModel.lineNumber ?? "" },
                    set: { viewModel.lineNumber = $0.isEmpty ? nil : $0 }
                ))
                .accessibilityIdentifier("LineNumberTextField")
                .frame(width: 120)
                
                Text("Optional")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Button(action: {
                    let lineNum = viewModel.lineNumber != nil ? Int(viewModel.lineNumber!) : nil
                    Task {
                        await viewModel.openFile(path: viewModel.filePath, lineNumber: lineNum)
                    }
                }) {
                    if viewModel.isOpeningFile {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Opening...")
                    } else {
                        Label("Open File", systemImage: "doc.badge.plus")
                    }
                }
                .disabled(viewModel.isOpeningFile || viewModel.filePath.isEmpty)
                .accessibilityIdentifier("OpenFileButton")
            }
        }
    }
    
    /// Create File Section
    private var createFileSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Create File")
                .font(.subheadline)
                .fontWeight(.semibold)
            
            HStack {
                TextField("Directory path", text: $viewModel.createFileDirectory)
                    .accessibilityIdentifier("CreateFileDirectoryTextField")
                
                Button("Browse...") {
                    showingDirectoryPicker = true
                }
                .accessibilityIdentifier("BrowseDirectoryButton")
            }
            
            HStack {
                TextField("File name", text: $viewModel.createFileName)
                    .accessibilityIdentifier("CreateFileNameTextField")
                
                Spacer()
                
                Button(action: {
                    Task {
                        await viewModel.createFile()
                    }
                }) {
                    if viewModel.isCreatingFile {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Creating...")
                    } else {
                        Label("Create File", systemImage: "doc.badge.plus")
                    }
                }
                .disabled(viewModel.isCreatingFile || viewModel.createFileDirectory.isEmpty || viewModel.createFileName.isEmpty)
                .accessibilityIdentifier("CreateFileButton")
            }
        }
    }
    
    /// Open Folder Section
    private var openFolderSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Open Folder")
                .font(.subheadline)
                .fontWeight(.semibold)
            
            HStack {
                TextField("Folder path", text: $viewModel.folderPath)
                    .accessibilityIdentifier("FolderPathTextField")
                
                Button("Browse...") {
                    showingFolderPicker = true
                }
                .accessibilityIdentifier("BrowseFolderButton")
                
                Button(action: {
                    Task {
                        await viewModel.openFolder()
                    }
                }) {
                    if viewModel.isOpeningFolder {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Opening...")
                    } else {
                        Label("Open Folder", systemImage: "folder.badge.plus")
                    }
                }
                .disabled(viewModel.isOpeningFolder || viewModel.folderPath.isEmpty)
                .accessibilityIdentifier("OpenFolderButton")
            }
        }
    }
    
    // MARK: - Text Operations Section
    
    /// Text Operations Section (Insert, Search, Replace)
    private var textOperationsSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 16) {
                Text("Text Operations")
                    .font(.headline)
                
                // Insert Text Section
                insertTextSection
                
                Divider()
                
                // Search Text Section
                searchTextSection
                
                Divider()
                
                // Replace Text Section
                replaceTextSection
            }
            .padding(.vertical, 8)
        } label: {
            Label("Text Operations", systemImage: "text.bubble")
        }
        .accessibilityIdentifier("TextOperationsSection")
    }
    
    /// Insert Text Section
    private var insertTextSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Insert Text")
                .font(.subheadline)
                .fontWeight(.semibold)
            
            // Multi-line text input
            TextEditor(text: $viewModel.textToInsert)
                .frame(minHeight: 80, maxHeight: 200)
                .font(.system(.body, design: .monospaced))
                .accessibilityIdentifier("InsertTextEditor")
            
            // Optional file path input
            HStack {
                TextField("File path (optional)", text: Binding(
                    get: { viewModel.insertTextFilePath ?? "" },
                    set: { viewModel.insertTextFilePath = $0.isEmpty ? nil : $0 }
                ))
                .accessibilityIdentifier("InsertTextFilePathTextField")
                
                Text("Optional")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
                
                Button(action: {
                    Task {
                        await viewModel.insertText()
                    }
                }) {
                    if viewModel.isInsertingText {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Inserting...")
                    } else {
                        Label("Insert Text", systemImage: "text.insert")
                    }
                }
                .disabled(viewModel.isInsertingText || viewModel.textToInsert.isEmpty)
                .accessibilityIdentifier("InsertTextButton")
            }
        }
    }
    
    /// Search Text Section
    private var searchTextSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Search Text")
                .font(.subheadline)
                .fontWeight(.semibold)
            
            HStack {
                TextField("Search query", text: $viewModel.searchQuery)
                    .accessibilityIdentifier("SearchQueryTextField")
                
                Button(action: {
                    Task {
                        await viewModel.searchText()
                    }
                }) {
                    if viewModel.isSearching {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Searching...")
                    } else {
                        Label("Search", systemImage: "magnifyingglass")
                    }
                }
                .disabled(viewModel.isSearching || viewModel.searchQuery.isEmpty)
                .accessibilityIdentifier("SearchTextButton")
            }
        }
    }
    
    /// Replace Text Section
    private var replaceTextSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Replace Text")
                .font(.subheadline)
                .fontWeight(.semibold)
            
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Find:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    TextField("Search text", text: $viewModel.searchText)
                        .accessibilityIdentifier("ReplaceSearchTextField")
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("Replace with:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    TextField("Replace text", text: $viewModel.replaceText)
                        .accessibilityIdentifier("ReplaceReplaceTextField")
                }
                
                Spacer()
                
                Button(action: {
                    Task {
                        await viewModel.replaceText()
                    }
                }) {
                    if viewModel.isReplacing {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Replacing...")
                    } else {
                        Label("Replace", systemImage: "arrow.triangle.2.circlepath")
                    }
                }
                .disabled(viewModel.isReplacing || viewModel.searchText.isEmpty || viewModel.replaceText.isEmpty)
                .accessibilityIdentifier("ReplaceTextButton")
            }
        }
    }
    
    // MARK: - Command Execution Section
    
    /// Command Execution Section (Command Palette, Terminal, Quick Actions)
    private var commandExecutionSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 16) {
                Text("Command Execution")
                    .font(.headline)
                
                // Command Palette Section
                commandPaletteSection
                
                Divider()
                
                // Terminal Command Section
                terminalCommandSection
                
                Divider()
                
                // Quick Actions Section
                quickActionsSection
            }
            .padding(.vertical, 8)
        } label: {
            Label("Command Execution", systemImage: "terminal")
        }
        .accessibilityIdentifier("CommandExecutionSection")
    }
    
    /// Command Palette Section
    private var commandPaletteSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Command Palette")
                .font(.subheadline)
                .fontWeight(.semibold)
            
            HStack {
                TextField("Command name (e.g., 'Format Document')", text: $viewModel.commandName)
                    .accessibilityIdentifier("CommandNameTextField")
                
                Button(action: {
                    Task {
                        await viewModel.executeCommand()
                    }
                }) {
                    if viewModel.isExecutingCommand {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Executing...")
                    } else {
                        Label("Execute", systemImage: "play.circle")
                    }
                }
                .disabled(viewModel.isExecutingCommand || viewModel.commandName.isEmpty)
                .accessibilityIdentifier("ExecuteCommandButton")
            }
        }
    }
    
    /// Terminal Command Section
    private var terminalCommandSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Terminal Command")
                .font(.subheadline)
                .fontWeight(.semibold)
            
            HStack {
                TextField("Terminal command (e.g., 'npm install')", text: $viewModel.terminalCommand)
                    .font(.system(.body, design: .monospaced))
                    .accessibilityIdentifier("TerminalCommandTextField")
                
                Button(action: {
                    Task {
                        await viewModel.runTerminalCommand()
                    }
                }) {
                    if viewModel.isRunningTerminalCommand {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Running...")
                    } else {
                        Label("Run", systemImage: "terminal")
                    }
                }
                .disabled(viewModel.isRunningTerminalCommand || viewModel.terminalCommand.isEmpty)
                .accessibilityIdentifier("RunTerminalCommandButton")
            }
        }
    }
    
    /// Quick Actions Section
    private var quickActionsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Quick Actions")
                .font(.subheadline)
                .fontWeight(.semibold)
            
            // Common commands as quick action buttons
            let commonCommands = [
                ("Save", "doc.badge.plus", "workbench.action.files.save"),
                ("Format Document", "text.format", "editor.action.formatDocument"),
                ("Reload Window", "arrow.clockwise", "workbench.action.reloadWindow"),
                ("Find in Files", "magnifyingglass", "workbench.action.findInFiles"),
                ("Toggle Terminal", "terminal", "workbench.action.terminal.toggleTerminal")
            ]
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ForEach(commonCommands, id: \.0) { command in
                    Button(action: {
                        Task {
                            await viewModel.executeQuickCommand(command.2)
                        }
                    }) {
                        VStack(spacing: 4) {
                            Image(systemName: command.1)
                                .font(.title3)
                            Text(command.0)
                                .font(.caption)
                        }
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 8)
                        .background(Color.secondary.opacity(0.1))
                        .cornerRadius(8)
                    }
                    .disabled(viewModel.isExecutingCommand)
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("QuickCommandButton_\(command.0)")
                }
            }
        }
    }
    
    // MARK: - Navigation Section
    
    /// Navigation Section (Go to Line, Code Navigation)
    private var navigationSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 16) {
                Text("Navigation")
                    .font(.headline)
                
                // Go to Line Section
                goToLineSection
                
                Divider()
                
                // Code Navigation Section
                codeNavigationSection
            }
            .padding(.vertical, 8)
        } label: {
            Label("Navigation", systemImage: "location")
        }
        .accessibilityIdentifier("NavigationSection")
    }
    
    /// Go to Line Section
    private var goToLineSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Go to Line")
                .font(.subheadline)
                .fontWeight(.semibold)
            
            HStack {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Line number:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    TextField("Line number", text: $viewModel.goToLineNumber)
                        .accessibilityIdentifier("GoToLineNumberTextField")
                        .frame(width: 120)
                        .accessibilityHint("Enter a positive line number")
                }
                
                VStack(alignment: .leading, spacing: 8) {
                    Text("File (optional):")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    TextField("File path", text: Binding(
                        get: { viewModel.goToLineFilePath ?? "" },
                        set: { viewModel.goToLineFilePath = $0.isEmpty ? nil : $0 }
                    ))
                    .accessibilityIdentifier("GoToLineFilePathTextField")
                }
                
                Spacer()
                
                Button(action: {
                    Task {
                        await viewModel.goToLine()
                    }
                }) {
                    if viewModel.isGoingToLine {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Navigating...")
                    } else {
                        Label("Go to Line", systemImage: "arrow.down.to.line")
                    }
                }
                .disabled(viewModel.isGoingToLine || viewModel.goToLineNumber.isEmpty)
                .accessibilityIdentifier("GoToLineButton")
            }
        }
    }
    
    /// Code Navigation Section
    private var codeNavigationSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Code Navigation")
                .font(.subheadline)
                .fontWeight(.semibold)
            
            HStack(spacing: 12) {
                Button(action: {
                    Task {
                        await viewModel.goToDefinition()
                    }
                }) {
                    if viewModel.isGoingToDefinition {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Navigating...")
                    } else {
                        Label("Go to Definition", systemImage: "arrow.turn.down.right")
                    }
                }
                .disabled(viewModel.isGoingToDefinition || !viewModel.isCursorRunning)
                .accessibilityIdentifier("GoToDefinitionButton")
                .accessibilityHint("Navigate to the definition of the symbol at the cursor position")
                
                Button(action: {
                    Task {
                        await viewModel.findReferences()
                    }
                }) {
                    if viewModel.isFindingReferences {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Finding...")
                    } else {
                        Label("Find References", systemImage: "list.bullet.rectangle")
                    }
                }
                .disabled(viewModel.isFindingReferences || !viewModel.isCursorRunning)
                .accessibilityIdentifier("FindReferencesButton")
                .accessibilityHint("Find all references to the symbol at the cursor position")
            }
            
            if !viewModel.isCursorRunning {
                Text("Cursor must be running to use code navigation features")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.top, 4)
            }
        }
    }
    
    // MARK: - Window Management Section
    
    /// Window Management Section (Tab Management, Window Operations)
    private var windowManagementSection: some View {
        GroupBox {
            VStack(alignment: .leading, spacing: 16) {
                Text("Window Management")
                    .font(.headline)
                
                // Tab Management Section
                tabManagementSection
                
                Divider()
                
                // Window Operations Section
                windowOperationsSection
            }
            .padding(.vertical, 8)
        } label: {
            Label("Window Management", systemImage: "rectangle.on.rectangle")
        }
        .accessibilityIdentifier("WindowManagementSection")
    }
    
    /// Tab Management Section
    private var tabManagementSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Tab Management")
                .font(.subheadline)
                .fontWeight(.semibold)
            
            // Switch Tab
            HStack {
                TextField("Tab name or index", text: $viewModel.tabToSwitch)
                    .accessibilityIdentifier("TabToSwitchTextField")
                    .accessibilityHint("Enter tab name (e.g., 'main.swift') or index (1-9)")
                
                Button(action: {
                    Task {
                        await viewModel.switchTab()
                    }
                }) {
                    if viewModel.isSwitchingTab {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Switching...")
                    } else {
                        Label("Switch Tab", systemImage: "arrow.left.arrow.right.square")
                    }
                }
                .disabled(viewModel.isSwitchingTab || viewModel.tabToSwitch.isEmpty)
                .accessibilityIdentifier("SwitchTabButton")
                .accessibilityHint("Switch to the specified tab by name or index")
            }
            
            // Close Tab
            HStack {
                TextField("Tab name (leave empty for current)", text: Binding(
                    get: { viewModel.tabToClose ?? "" },
                    set: { viewModel.tabToClose = $0.isEmpty ? nil : $0 }
                ))
                .accessibilityIdentifier("TabToCloseTextField")
                .accessibilityHint("Enter tab name to close, or leave empty to close current tab")
                
                Button(action: {
                    Task {
                        await viewModel.closeTab()
                    }
                }) {
                    if viewModel.isClosingTab {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Closing...")
                    } else {
                        Label("Close Tab", systemImage: "xmark.square")
                    }
                }
                .disabled(viewModel.isClosingTab)
                .accessibilityIdentifier("CloseTabButton")
                .accessibilityHint("Close the specified tab or current tab if empty")
            }
        }
    }
    
    /// Window Operations Section
    private var windowOperationsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Window Operations")
                .font(.subheadline)
                .fontWeight(.semibold)
            
            HStack {
                Button(action: {
                    Task {
                        await viewModel.newWindow()
                    }
                }) {
                    if viewModel.isCreatingNewWindow {
                        ProgressView()
                            .scaleEffect(0.8)
                        Text("Creating...")
                    } else {
                        Label("New Window", systemImage: "plus.rectangle.on.rectangle")
                    }
                }
                .disabled(viewModel.isCreatingNewWindow)
                .accessibilityIdentifier("NewWindowButton")
                .accessibilityHint("Create a new Cursor window")
                
                Spacer()
            }
        }
    }
}

// MARK: - Preview

#Preview {
    CursorControlTabView()
}
