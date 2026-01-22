import Foundation
import SwiftUI
import Combine
import AppKit
import ApplicationServices

/// ViewModel for managing Cursor IDE Control Tab UI state and operations
/// Follows TDD principles - initial stub implementation
@MainActor
class CursorControlTabViewModel: ObservableObject {
    
    // MARK: - Dependencies
    
    private let cursorManager: CursorControlProtocol
    
    /// Context manager for workspace and file awareness (Phase 11 - Optional)
    private let contextManager = CursorContextManager.shared
    
    // MARK: - Published State
    
    /// Whether Cursor IDE is installed on the system
    @Published var isCursorInstalled: Bool = false
    
    /// Whether Cursor IDE is currently running
    @Published var isCursorRunning: Bool = false
    
    /// Current error message, if any
    @Published var errorMessage: String?
    
    /// Current success message, if any
    @Published var successMessage: String?
    
    /// Whether accessibility permission is granted
    @Published var hasPermission: Bool = false
    
    /// Current workspace path (Phase 11 - Optional)
    @Published var currentWorkspacePath: String?
    
    /// Current file path (Phase 11 - Optional)
    @Published var currentFilePath: String?
    
    // MARK: - Operation States
    
    /// Whether a launch operation is in progress
    @Published var isLaunching: Bool = false
    
    /// Whether an activation operation is in progress
    @Published var isActivating: Bool = false
    
    /// Whether a file creation operation is in progress
    @Published var isCreatingFile: Bool = false
    
    /// Whether a folder opening operation is in progress
    @Published var isOpeningFolder: Bool = false
    
    /// Whether a text insertion operation is in progress
    @Published var isInsertingText: Bool = false
    
    /// Whether a search operation is in progress
    @Published var isSearching: Bool = false
    
    /// Whether a replace operation is in progress
    @Published var isReplacing: Bool = false
    
    /// Whether a command execution is in progress
    @Published var isExecutingCommand: Bool = false
    
    /// Whether a terminal command execution is in progress
    @Published var isRunningTerminalCommand: Bool = false
    
    /// Whether a go to line operation is in progress
    @Published var isGoingToLine: Bool = false
    
    /// Whether a go to definition operation is in progress
    @Published var isGoingToDefinition: Bool = false
    
    /// Whether a find references operation is in progress
    @Published var isFindingReferences: Bool = false
    
    /// Whether a tab switching operation is in progress
    @Published var isSwitchingTab: Bool = false
    
    /// Whether a tab closing operation is in progress
    @Published var isClosingTab: Bool = false
    
    /// Whether a new window operation is in progress
    @Published var isCreatingNewWindow: Bool = false
    
    /// Timer for auto-dismissing success messages
    private var successMessageTimer: Timer?
    
    /// Timer for auto-dismissing error messages
    private var errorMessageTimer: Timer?
    
    /// Combine cancellables for subscriptions
    private var cancellables = Set<AnyCancellable>()
    
    /// Periodic timer for status updates
    private var statusUpdateTimer: Timer?
    
    // MARK: - Input Fields
    
    /// File path for file operations
    @Published var filePath: String = ""
    
    /// Optional line number for file operations (as String for TextField binding)
    @Published var lineNumber: String?
    
    // MARK: - File Creation Inputs
    
    /// Directory path for creating files
    @Published var createFileDirectory: String = ""
    
    /// File name for creating files
    @Published var createFileName: String = ""
    
    // MARK: - Folder Inputs
    
    /// Folder path for opening folders
    @Published var folderPath: String = ""
    
    // MARK: - Text Operations Inputs
    
    /// Text to insert
    @Published var textToInsert: String = ""
    
    /// Optional file path for inserting text
    @Published var insertTextFilePath: String?
    
    /// Search query for searching text
    @Published var searchQuery: String = ""
    
    /// Search text for replace operations
    @Published var searchText: String = ""
    
    /// Replace text for replace operations
    @Published var replaceText: String = ""
    
    // MARK: - Command Execution Inputs
    
    /// Command name for command palette execution
    @Published var commandName: String = ""
    
    /// Terminal command to execute
    @Published var terminalCommand: String = ""
    
    // MARK: - Navigation Inputs
    
    /// Line number for go to line operation (as String for TextField binding)
    @Published var goToLineNumber: String = ""
    
    /// Optional file path for go to line operation
    @Published var goToLineFilePath: String?
    
    // MARK: - Window Management Inputs
    
    /// Tab name or index to switch to
    @Published var tabToSwitch: String = ""
    
    /// Optional tab name to close (nil means close current tab)
    @Published var tabToClose: String?
    
    // MARK: - Initialization
    
    /// Initialize the ViewModel with a CursorControlProtocol implementation
    /// - Parameter cursorManager: The Cursor control manager (defaults to CursorManager.shared)
    init(cursorManager: CursorControlProtocol? = nil) {
        // Use provided manager or default to shared instance
        // Note: We can't use CursorManager.shared as default parameter due to actor isolation
        // So we use optional and resolve in the initializer
        if let manager = cursorManager {
            self.cursorManager = manager
        } else {
            self.cursorManager = CursorManager.shared
        }
        // TODO: Set up observers and initial state checks in GREEN phase
    }
    
    // MARK: - Lifecycle Methods
    
    /// Initialize lifecycle state (idempotent)
    func initialize() {
        // TODO: Implement in GREEN phase
    }
    
    /// Mark as visible (idempotent)
    func onAppear() {
        // Check permission status when view appears
        checkPermissionStatus()
        
        // Set up periodic status updates
        setupStatusUpdates()
        
        // Initial status checks
        Task {
            await checkInstallationStatus()
            await checkRunningStatus()
            await updateContext()
        }
    }
    
    /// Mark as not visible (idempotent)
    func onDisappear() {
        // Clean up timers
        successMessageTimer?.invalidate()
        errorMessageTimer?.invalidate()
        statusUpdateTimer?.invalidate()
        successMessageTimer = nil
        errorMessageTimer = nil
        statusUpdateTimer = nil
        
        // Cancel Combine subscriptions
        cancellables.removeAll()
    }
    
    /// Set up periodic status updates
    private func setupStatusUpdates() {
        // Update status every 2 seconds
        statusUpdateTimer?.invalidate()
        statusUpdateTimer = Timer.scheduledTimer(withTimeInterval: 2.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                guard let self = self else { return }
                await self.checkInstallationStatus()
                await self.checkRunningStatus()
                self.checkPermissionStatus()
                await self.updateContext()
            }
        }
    }
    
    /// Update context information (workspace and current file) - Phase 11
    func updateContext() async {
        guard await cursorManager.isCursorRunning() else {
            currentWorkspacePath = nil
            currentFilePath = nil
            return
        }
        
        // Get current workspace path
        if let workspace = await contextManager.getWorkspacePath() {
            currentWorkspacePath = workspace
        }
        
        // Get current file path
        if let file = await contextManager.getCurrentFile() {
            currentFilePath = file
        }
    }
    
    /// Check and update permission status
    func checkPermissionStatus() {
        // Access CursorManager directly for permission checking
        if let cursorManager = cursorManager as? CursorManager {
            hasPermission = cursorManager.hasAccessibilityPermission()
        } else {
            // Fallback: check directly via ApplicationServices
            let options: [String: Any] = ["AXTrustedCheckOptionPrompt": false]
            hasPermission = AXIsProcessTrustedWithOptions(options as CFDictionary)
        }
    }
    
    /// Request accessibility permission
    func requestPermission() {
        // Access CursorManager directly for permission requesting
        if let cursorManager = cursorManager as? CursorManager {
            _ = cursorManager.requestAccessibilityPermission()
        } else {
            // Fallback: prompt for permission
            let options: [String: Any] = ["AXTrustedCheckOptionPrompt": true]
            _ = AXIsProcessTrustedWithOptions(options as CFDictionary)
        }
        // Update status after request
        checkPermissionStatus()
    }
    
    /// Open System Settings to Accessibility permissions
    func openSystemSettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        NSWorkspace.shared.open(url)
    }
    
    /// Auto-dismiss success message after delay
    private func scheduleSuccessMessageDismissal() {
        successMessageTimer?.invalidate()
        successMessageTimer = Timer.scheduledTimer(withTimeInterval: 3.0, repeats: false) { [weak self] _ in
            Task { @MainActor in
                self?.successMessage = nil
            }
        }
    }
    
    /// Auto-dismiss error message after delay (longer than success)
    private func scheduleErrorMessageDismissal() {
        errorMessageTimer?.invalidate()
        errorMessageTimer = Timer.scheduledTimer(withTimeInterval: 5.0, repeats: false) { [weak self] _ in
            Task { @MainActor in
                self?.errorMessage = nil
            }
        }
    }
    
    /// Dispose lifecycle state and transient data (idempotent)
    func dispose() {
        // TODO: Implement in GREEN phase
    }
    
    // MARK: - Status Checking Methods (Phase 2)
    
    /// Check if Cursor is installed
    /// Updates the isCursorInstalled property based on the result
    func checkInstallationStatus() async {
        let installed = await cursorManager.isCursorInstalled()
        isCursorInstalled = installed
    }
    
    /// Check if Cursor is running
    /// Updates the isCursorRunning property based on the result
    func checkRunningStatus() async {
        let running = await cursorManager.isCursorRunning()
        isCursorRunning = running
    }
    
    // MARK: - Application Actions (To be implemented in Phase 2)
    
    /// Launch Cursor IDE
    func launchCursor() async {
        isLaunching = true
            errorMessage = nil
            successMessage = nil
            // Cancel any pending dismissals when starting new operation
            successMessageTimer?.invalidate()
            errorMessageTimer?.invalidate()
        
        do {
            try await cursorManager.launchCursor()
            successMessage = "Cursor launched successfully"
            scheduleSuccessMessageDismissal()
            // Wait a bit for the app to start, then check status
            try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
            await checkRunningStatus()
            await checkInstallationStatus()
        } catch {
            errorMessage = mapErrorToUserMessage(error)
            scheduleErrorMessageDismissal()
        }
        
        isLaunching = false
    }
    
    /// Activate Cursor IDE window
    func activateCursor() async {
        isActivating = true
        errorMessage = nil
        
        do {
            try await cursorManager.activateCursor()
            successMessage = "Cursor activated successfully"
            scheduleSuccessMessageDismissal()
            // Check status after activation
            await checkRunningStatus()
        } catch {
            errorMessage = mapErrorToUserMessage(error)
            scheduleErrorMessageDismissal()
        }
        
        isActivating = false
    }
    
    /// Map CursorControlError to user-friendly message
    /// - Parameter error: The error to map
    /// - Returns: User-friendly error message
    private func mapErrorToUserMessage(_ error: Error) -> String {
        if let cursorError = error as? CursorControlError {
            switch cursorError {
            case .applicationNotInstalled:
                return "Cursor IDE is not installed on your system"
            case .applicationNotRunning:
                return "Cursor IDE is not running. Please launch it first."
            case .permissionDenied(let message):
                return message.isEmpty ? "Accessibility permission is required. Please grant permission in System Settings." : message
            case .fileNotFound(let path):
                return path.isEmpty ? "File not found. Please check the path." : "File not found at: \(path)"
            case .invalidParameter(let parameter):
                return parameter.isEmpty ? "Invalid input. Please check your values." : "Invalid parameter: \(parameter)"
            case .operationTimeout(let operation):
                return operation.isEmpty ? "Operation timed out. Please try again." : "Operation '\(operation)' timed out. Please try again."
            case .accessibilityError(let message):
                return message.isEmpty ? "Accessibility error occurred. Please check your system settings." : message
            case .automationError(let message):
                return message.isEmpty ? "Could not complete operation. Please ensure Cursor is responsive." : message
            }
        }
        return error.localizedDescription
    }
    
    // MARK: - File Operations (Phase 3)
    
    /// Whether a file opening operation is in progress
    @Published var isOpeningFile: Bool = false
    
    /// Open a file in Cursor
    /// - Parameters:
    ///   - path: The file path
    ///   - lineNumber: Optional line number to navigate to
    func openFile(path: String, lineNumber: Int?) async {
        guard !path.isEmpty else {
            errorMessage = "File path cannot be empty"
            return
        }
        
        isOpeningFile = true
            errorMessage = nil
            successMessage = nil
            // Cancel any pending dismissals when starting new operation
            successMessageTimer?.invalidate()
            errorMessageTimer?.invalidate()
        
        do {
            try await cursorManager.openFile(at: path, lineNumber: lineNumber)
            successMessage = lineNumber != nil 
                ? "Opened file at line \(lineNumber!)" 
                : "File opened successfully"
            scheduleSuccessMessageDismissal()
            // Clear input after successful operation
            if self.filePath == path {
                self.filePath = ""
                self.lineNumber = nil
            }
        } catch {
            errorMessage = mapErrorToUserMessage(error)
            scheduleErrorMessageDismissal()
        }
        
        isOpeningFile = false
    }
    
    /// Create a file in Cursor
    func createFile() async {
        guard !createFileDirectory.isEmpty else {
            errorMessage = "Directory path cannot be empty"
            return
        }
        
        guard !createFileName.isEmpty else {
            errorMessage = "File name cannot be empty"
            return
        }
        
        isCreatingFile = true
            errorMessage = nil
            successMessage = nil
            // Cancel any pending dismissals when starting new operation
            successMessageTimer?.invalidate()
            errorMessageTimer?.invalidate()
        
        do {
            try await cursorManager.createFile(at: createFileDirectory, fileName: createFileName)
            successMessage = "File created successfully: \(createFileName)"
            scheduleSuccessMessageDismissal()
            // Clear input after successful operation
            createFileDirectory = ""
            createFileName = ""
        } catch {
            errorMessage = mapErrorToUserMessage(error)
            scheduleErrorMessageDismissal()
        }
        
        isCreatingFile = false
    }
    
    /// Open a folder in Cursor
    func openFolder() async {
        guard !folderPath.isEmpty else {
            errorMessage = "Folder path cannot be empty"
            return
        }
        
        isOpeningFolder = true
            errorMessage = nil
            successMessage = nil
            // Cancel any pending dismissals when starting new operation
            successMessageTimer?.invalidate()
            errorMessageTimer?.invalidate()
        
        do {
            try await cursorManager.openFolder(at: folderPath)
            successMessage = "Folder opened successfully"
            scheduleSuccessMessageDismissal()
            // Clear input after successful operation
            folderPath = ""
        } catch {
            errorMessage = mapErrorToUserMessage(error)
            scheduleErrorMessageDismissal()
        }
        
        isOpeningFolder = false
    }
    
    // MARK: - Text Operations (Phase 4)
    
    /// Insert text in Cursor
    func insertText() async {
        guard !textToInsert.isEmpty else {
            errorMessage = "Text cannot be empty"
            return
        }
        
        isInsertingText = true
            errorMessage = nil
            successMessage = nil
            // Cancel any pending dismissals when starting new operation
            successMessageTimer?.invalidate()
            errorMessageTimer?.invalidate()
        
        do {
            try await cursorManager.insertText(textToInsert, at: insertTextFilePath)
            successMessage = "Text inserted successfully"
            scheduleSuccessMessageDismissal()
            // Clear input after successful operation
            textToInsert = ""
            insertTextFilePath = nil
        } catch {
            errorMessage = mapErrorToUserMessage(error)
            scheduleErrorMessageDismissal()
        }
        
        isInsertingText = false
    }
    
    /// Search text in Cursor
    func searchText() async {
        guard !searchQuery.isEmpty else {
            errorMessage = "Search query cannot be empty"
            return
        }
        
        isSearching = true
            errorMessage = nil
            successMessage = nil
            // Cancel any pending dismissals when starting new operation
            successMessageTimer?.invalidate()
            errorMessageTimer?.invalidate()
        
        do {
            try await cursorManager.searchText(searchQuery)
            successMessage = "Search completed"
            scheduleSuccessMessageDismissal()
            // Note: Search results display would be added in REFACTOR phase
        } catch {
            errorMessage = mapErrorToUserMessage(error)
            scheduleErrorMessageDismissal()
        }
        
        isSearching = false
    }
    
    /// Replace text in Cursor
    func replaceText() async {
        guard !searchText.isEmpty else {
            errorMessage = "Search text cannot be empty"
            return
        }
        
        guard !replaceText.isEmpty else {
            errorMessage = "Replace text cannot be empty"
            return
        }
        
        isReplacing = true
            errorMessage = nil
            successMessage = nil
            // Cancel any pending dismissals when starting new operation
            successMessageTimer?.invalidate()
            errorMessageTimer?.invalidate()
        
        do {
            try await cursorManager.replaceText(searchText: searchText, replaceText: replaceText)
            successMessage = "Text replaced successfully"
            scheduleSuccessMessageDismissal()
            // Clear input after successful operation
            searchText = ""
            replaceText = ""
        } catch {
            errorMessage = mapErrorToUserMessage(error)
            scheduleErrorMessageDismissal()
        }
        
        isReplacing = false
    }
    
    // MARK: - Command Execution (Phase 5)
    
    /// Execute a command from the command palette
    func executeCommand() async {
        guard !commandName.isEmpty else {
            errorMessage = "Command name cannot be empty"
            return
        }
        
        isExecutingCommand = true
            errorMessage = nil
            successMessage = nil
            // Cancel any pending dismissals when starting new operation
            successMessageTimer?.invalidate()
            errorMessageTimer?.invalidate()
        
        do {
            try await cursorManager.executeCommand(commandName)
            successMessage = "Command executed successfully: \(commandName)"
            scheduleSuccessMessageDismissal()
            // Clear input after successful operation
            commandName = ""
        } catch {
            errorMessage = mapErrorToUserMessage(error)
            scheduleErrorMessageDismissal()
        }
        
        isExecutingCommand = false
    }
    
    /// Execute a quick command (for common commands)
    /// - Parameter command: The command name to execute
    func executeQuickCommand(_ command: String) async {
        guard !command.isEmpty else {
            errorMessage = "Command cannot be empty"
            return
        }
        
        isExecutingCommand = true
            errorMessage = nil
            successMessage = nil
            // Cancel any pending dismissals when starting new operation
            successMessageTimer?.invalidate()
            errorMessageTimer?.invalidate()
        
        do {
            try await cursorManager.executeCommand(command)
            successMessage = "\(command) executed successfully"
            scheduleSuccessMessageDismissal()
        } catch {
            errorMessage = mapErrorToUserMessage(error)
            scheduleErrorMessageDismissal()
        }
        
        isExecutingCommand = false
    }
    
    /// Run a terminal command
    func runTerminalCommand() async {
        guard !terminalCommand.isEmpty else {
            errorMessage = "Terminal command cannot be empty"
            return
        }
        
        isRunningTerminalCommand = true
            errorMessage = nil
            successMessage = nil
            // Cancel any pending dismissals when starting new operation
            successMessageTimer?.invalidate()
            errorMessageTimer?.invalidate()
        
        do {
            try await cursorManager.runTerminalCommand(terminalCommand)
            successMessage = "Terminal command executed successfully"
            scheduleSuccessMessageDismissal()
            // Clear input after successful operation
            terminalCommand = ""
            // Note: Command output display would be added in REFACTOR phase
        } catch {
            errorMessage = mapErrorToUserMessage(error)
            scheduleErrorMessageDismissal()
        }
        
        isRunningTerminalCommand = false
    }
    
    // MARK: - Navigation Operations (Phase 6)
    
    /// Go to a specific line in Cursor
    func goToLine() async {
        guard !goToLineNumber.isEmpty else {
            errorMessage = "Line number cannot be empty"
            return
        }
        
        guard let lineNumber = Int(goToLineNumber), lineNumber > 0 else {
            errorMessage = "Line number must be a positive integer"
            return
        }
        
        isGoingToLine = true
            errorMessage = nil
            successMessage = nil
            // Cancel any pending dismissals when starting new operation
            successMessageTimer?.invalidate()
            errorMessageTimer?.invalidate()
        
        do {
            try await cursorManager.goToLine(lineNumber, in: goToLineFilePath)
            successMessage = goToLineFilePath != nil 
                ? "Navigated to line \(lineNumber) in \(goToLineFilePath!)" 
                : "Navigated to line \(lineNumber)"
            scheduleSuccessMessageDismissal()
            // Clear input after successful operation
            goToLineNumber = ""
            goToLineFilePath = nil
        } catch {
            errorMessage = mapErrorToUserMessage(error)
            scheduleErrorMessageDismissal()
        }
        
        isGoingToLine = false
    }
    
    /// Go to definition of the symbol at the cursor
    func goToDefinition() async {
        isGoingToDefinition = true
            errorMessage = nil
            successMessage = nil
            // Cancel any pending dismissals when starting new operation
            successMessageTimer?.invalidate()
            errorMessageTimer?.invalidate()
        
        do {
            try await cursorManager.goToDefinition()
            successMessage = "Navigated to definition"
            scheduleSuccessMessageDismissal()
        } catch {
            errorMessage = mapErrorToUserMessage(error)
            scheduleErrorMessageDismissal()
        }
        
        isGoingToDefinition = false
    }
    
    /// Find references to the symbol at the cursor
    func findReferences() async {
        isFindingReferences = true
            errorMessage = nil
            successMessage = nil
            // Cancel any pending dismissals when starting new operation
            successMessageTimer?.invalidate()
            errorMessageTimer?.invalidate()
        
        do {
            try await cursorManager.findReferences()
            successMessage = "Found references"
            scheduleSuccessMessageDismissal()
        } catch {
            errorMessage = mapErrorToUserMessage(error)
            scheduleErrorMessageDismissal()
        }
        
        isFindingReferences = false
    }
    
    // MARK: - Window Management (Phase 7)
    
    /// Switch to a specific tab in Cursor
    func switchTab() async {
        guard !tabToSwitch.isEmpty else {
            errorMessage = "Tab name or index cannot be empty"
            return
        }
        
        isSwitchingTab = true
            errorMessage = nil
            successMessage = nil
            // Cancel any pending dismissals when starting new operation
            successMessageTimer?.invalidate()
            errorMessageTimer?.invalidate()
        
        do {
            try await cursorManager.switchTab(to: tabToSwitch)
            successMessage = "Switched to tab: \(tabToSwitch)"
            scheduleSuccessMessageDismissal()
            // Clear input after successful operation
            tabToSwitch = ""
        } catch {
            errorMessage = mapErrorToUserMessage(error)
            scheduleErrorMessageDismissal()
        }
        
        isSwitchingTab = false
    }
    
    /// Close a tab in Cursor
    /// - Parameter tabName: Optional tab name to close. If nil, closes current tab.
    func closeTab() async {
        isClosingTab = true
            errorMessage = nil
            successMessage = nil
            // Cancel any pending dismissals when starting new operation
            successMessageTimer?.invalidate()
            errorMessageTimer?.invalidate()
        
        do {
            try await cursorManager.closeTab(tabToClose)
            let tabInfo = tabToClose ?? "current tab"
            successMessage = "Closed \(tabInfo)"
            scheduleSuccessMessageDismissal()
            // Clear input after successful operation
            tabToClose = nil
        } catch {
            errorMessage = mapErrorToUserMessage(error)
            scheduleErrorMessageDismissal()
        }
        
        isClosingTab = false
    }
    
    /// Create a new Cursor window
    func newWindow() async {
        isCreatingNewWindow = true
            errorMessage = nil
            successMessage = nil
            // Cancel any pending dismissals when starting new operation
            successMessageTimer?.invalidate()
            errorMessageTimer?.invalidate()
        
        do {
            try await cursorManager.newWindow()
            successMessage = "New window created successfully"
            scheduleSuccessMessageDismissal()
        } catch {
            errorMessage = mapErrorToUserMessage(error)
            scheduleErrorMessageDismissal()
        }
        
        isCreatingNewWindow = false
    }
    
    // MARK: - Additional methods will be added in subsequent phases
}

