import Foundation
import AppKit
import ApplicationServices

/// Manager for controlling Cursor application
/// Implements CursorControlProtocol and provides singleton access
@MainActor
public final class CursorManager: ObservableObject, CursorControlProtocol {
    
    // MARK: - Singleton
    
    public static let shared = CursorManager()
    
    // MARK: - Properties
    
    @Published private(set) var currentApplication: CursorApplication?
    @Published private(set) var isInitialized = false
    
    private let workspace = NSWorkspace.shared
    private var applicationStateCache: CursorApplication?
    private var cacheTimestamp: Date?
    private let cacheTimeout: TimeInterval = 2.0 // Cache for 2 seconds
    
    // Separate caches for installed and running state for better performance
    private var installedCache: (value: Bool, timestamp: Date)?
    private var runningCache: (value: Bool, timestamp: Date)?
    private let stateCacheTimeout: TimeInterval = 1.0 // Shorter timeout for state checks
    
    // State monitoring observers
    private var workspaceObservers: [NSObjectProtocol] = []
    private var isMonitoringState = false
    
    // MARK: - Permission Checking
    
    /// Checks if Accessibility permission is granted
    /// - Returns: true if permission is granted, false otherwise
    public func hasAccessibilityPermission() -> Bool {
        let options: [String: Any] = [
            "AXTrustedCheckOptionPrompt": false
        ]
        return AXIsProcessTrustedWithOptions(options as CFDictionary)
    }
    
    /// Requests Accessibility permission if not granted
    /// - Returns: true if permission is granted or was already granted, false otherwise
    public func requestAccessibilityPermission() -> Bool {
        if hasAccessibilityPermission() {
            return true
        }
        
        let options: [String: Any] = [
            "AXTrustedCheckOptionPrompt": true
        ]
        return AXIsProcessTrustedWithOptions(options as CFDictionary)
    }
    
    /// Verifies that required permissions are available before operations
    /// - Throws: CursorControlError.permissionDenied if permissions are not available
    private func verifyPermissions() throws {
        guard hasAccessibilityPermission() else {
            throw CursorControlError.permissionDenied(
                "Accessibility permission is required to control Cursor. " +
                "Please grant permission in System Settings > Privacy & Security > Accessibility"
            )
        }
    }
    
    // MARK: - Initialization
    
    private init() {
        // Initialize by detecting Cursor
        Task {
            _ = await detectAndCacheApplication()
            await startStateMonitoring()
            isInitialized = true
        }
    }
    
    deinit {
        // Clean up observers synchronously (deinit must be synchronous)
        // Remove observers without marking as stopStateMonitoring to avoid actor isolation issues
        let notificationCenter = workspace.notificationCenter
        for observer in workspaceObservers {
            notificationCenter.removeObserver(observer)
        }
    }
    
    // MARK: - Application Detection (CursorControlProtocol)
    
    /// Checks if Cursor is installed on the system
    /// Uses caching to avoid redundant file system checks
    public func isCursorInstalled() async -> Bool {
        // Check cache first
        if let cached = installedCache,
           Date().timeIntervalSince(cached.timestamp) < stateCacheTimeout {
            return cached.value
        }
        
        // Perform detection
        let isInstalled: Bool
        
        // Try to find application by bundle identifier first
        if let appURL = workspace.urlForApplication(withBundleIdentifier: CursorApplication.defaultBundleIdentifier) {
            // Verify the file actually exists
            isInstalled = FileManager.default.fileExists(atPath: appURL.path)
        } else {
            // Fallback: check default path
            isInstalled = FileManager.default.fileExists(atPath: CursorApplication.defaultApplicationPath)
        }
        
        // Update cache
        installedCache = (isInstalled, Date())
        return isInstalled
    }
    
    /// Checks if Cursor is currently running
    /// Uses caching to avoid redundant enumeration of running applications
    public func isCursorRunning() async -> Bool {
        // Check cache first
        if let cached = runningCache,
           Date().timeIntervalSince(cached.timestamp) < stateCacheTimeout {
            return cached.value
        }
        
        // Perform detection
        let runningApps = workspace.runningApplications
        let isRunning = runningApps.contains { app in
            app.bundleIdentifier == CursorApplication.defaultBundleIdentifier
        }
        
        // Update cache
        runningCache = (isRunning, Date())
        return isRunning
    }
    
    /// Invalidates the application state cache
    /// Call this when you know the state may have changed (e.g., after launch/quit)
    public func invalidateCache() {
        applicationStateCache = nil
        cacheTimestamp = nil
        installedCache = nil
        runningCache = nil
    }
    
    // MARK: - State Monitoring
    
    /// Starts monitoring Cursor application lifecycle events
    /// Observes launch, termination, and activation events
    public func startStateMonitoring() async {
        guard !isMonitoringState else {
            return // Already monitoring
        }
        
        let notificationCenter = workspace.notificationCenter
        
        // Observe application launch
        let launchObserver = notificationCenter.addObserver(
            forName: NSWorkspace.didLaunchApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self = self,
                  let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
                  app.bundleIdentifier == CursorApplication.defaultBundleIdentifier else {
                return
            }
            
            Task { @MainActor in
                // Clear caches and refresh state
                self.invalidateCache()
                _ = await self.detectAndCacheApplication()
            }
        }
        workspaceObservers.append(launchObserver)
        
        // Observe application termination
        let terminateObserver = notificationCenter.addObserver(
            forName: NSWorkspace.didTerminateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self = self,
                  let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
                  app.bundleIdentifier == CursorApplication.defaultBundleIdentifier else {
                return
            }
            
            Task { @MainActor in
                // Clear running state
                self.runningCache = (false, Date())
                if var cachedApp = self.applicationStateCache {
                    cachedApp.isRunning = false
                    cachedApp.isActive = false
                    cachedApp.windowCount = 0
                    self.applicationStateCache = cachedApp
                    self.currentApplication = cachedApp
                }
            }
        }
        workspaceObservers.append(terminateObserver)
        
        // Observe application activation (becoming frontmost)
        let activateObserver = notificationCenter.addObserver(
            forName: NSWorkspace.didActivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self = self,
                  let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
                  app.bundleIdentifier == CursorApplication.defaultBundleIdentifier else {
                return
            }
            
            Task { @MainActor in
                // Update active state and refresh cache
                self.runningCache = nil // Invalidate to force refresh
                _ = await self.detectAndCacheApplication()
            }
        }
        workspaceObservers.append(activateObserver)
        
        // Observe when another application becomes active (Cursor loses focus)
        let deactivateObserver = notificationCenter.addObserver(
            forName: NSWorkspace.didDeactivateApplicationNotification,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self = self else { return }
            
            // Check if the deactivated app was Cursor
            if let app = notification.userInfo?[NSWorkspace.applicationUserInfoKey] as? NSRunningApplication,
               app.bundleIdentifier == CursorApplication.defaultBundleIdentifier {
                Task { @MainActor in
                    // Update active state
                    if var cachedApp = self.applicationStateCache {
                        cachedApp.isActive = false
                        self.applicationStateCache = cachedApp
                        self.currentApplication = cachedApp
                    }
                }
            }
        }
        workspaceObservers.append(deactivateObserver)
        
        isMonitoringState = true
    }
    
    /// Stops monitoring Cursor application lifecycle events
    public func stopStateMonitoring() {
        guard isMonitoringState else {
            return // Not monitoring
        }
        
        let notificationCenter = workspace.notificationCenter
        for observer in workspaceObservers {
            notificationCenter.removeObserver(observer)
        }
        workspaceObservers.removeAll()
        isMonitoringState = false
    }
    
    public func getCurrentApplication() async -> CursorApplication? {
        // Use cached version if recent
        if let cached = applicationStateCache,
           let timestamp = cacheTimestamp,
           Date().timeIntervalSince(timestamp) < cacheTimeout {
            return cached
        }
        
        // Detect fresh state
        return await detectAndCacheApplication()
    }
    
    // MARK: - Application Management (CursorControlProtocol)
    
    public func launchCursor() async throws {
        // Verify permissions
        try verifyPermissions()
        
        // Check if already running
        if await isCursorRunning() {
            return // Already running
        }
        
        // Check if installed
        guard await isCursorInstalled() else {
            throw CursorControlError.applicationNotInstalled
        }
        
        // Try to get application URL
        let appURL: URL
        if let url = workspace.urlForApplication(withBundleIdentifier: CursorApplication.defaultBundleIdentifier) {
            appURL = url
        } else if FileManager.default.fileExists(atPath: CursorApplication.defaultApplicationPath) {
            appURL = URL(fileURLWithPath: CursorApplication.defaultApplicationPath)
        } else {
            throw CursorControlError.applicationNotInstalled
        }
        
        // Launch the application
        let configuration = NSWorkspace.OpenConfiguration()
        configuration.activates = false // Don't activate immediately
        
        do {
            _ = try await workspace.openApplication(at: appURL, configuration: configuration)
            
            // Wait a moment for the app to start
            try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
            
            // Verify it's running (with retry logic for slow launches)
            var isRunning = false
            let maxRetries = 5
            let retryDelay: UInt64 = 200_000_000 // 0.2 seconds
            
            for _ in 0..<maxRetries {
                isRunning = await isCursorRunning()
                if isRunning {
                    break
                }
                try await Task.sleep(nanoseconds: retryDelay)
            }
            
            if !isRunning {
                invalidateCache()
                throw CursorControlError.applicationNotRunning
            }
            
            // Invalidate caches and update full state
            invalidateCache()
            _ = await detectAndCacheApplication()
        } catch {
            if let nsError = error as NSError? {
                throw CursorControlError.automationError("Failed to launch Cursor: \(nsError.localizedDescription)")
            }
            throw CursorControlError.applicationNotRunning
        }
    }
    
    public func activateCursor() async throws {
        // Verify permissions
        try verifyPermissions()
        
        guard await isCursorRunning() else {
            throw CursorControlError.applicationNotRunning
        }
        
        let runningApps = workspace.runningApplications
        guard let cursorApp = runningApps.first(where: { $0.bundleIdentifier == CursorApplication.defaultBundleIdentifier }) else {
            throw CursorControlError.applicationNotRunning
        }
        
        // Activate the application
        cursorApp.activate(options: [])
        
        // Wait a moment for activation
        try await Task.sleep(nanoseconds: 200_000_000) // 0.2 seconds
        
        // Invalidate running cache and update full state cache
        runningCache = nil
        _ = await detectAndCacheApplication()
    }
    
    // MARK: - File Operations (CursorControlProtocol)
    
    private let keyboardController = CursorKeyboardController()
    
    /// Validates and normalizes a file or folder path
    /// - Parameters:
    ///   - path: The path to validate (can be relative or absolute, with or without ~)
    ///   - mustExist: Whether the path must exist (default: true)
    ///   - mustBeFile: If true, validates it's a file. If false, validates it's a directory. If nil, either is acceptable.
    /// - Returns: Normalized absolute path
    /// - Throws: CursorControlError if path is invalid
    private func validateAndNormalizePath(
        _ path: String,
        mustExist: Bool = true,
        mustBeFile: Bool? = nil
    ) throws -> String {
        // Trim whitespace
        let trimmedPath = path.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPath.isEmpty else {
            throw CursorControlError.invalidParameter("Path cannot be empty")
        }
        
        // Expand tilde and resolve relative paths
        var absolutePath = (trimmedPath as NSString).expandingTildeInPath
        absolutePath = (absolutePath as NSString).standardizingPath
        
        // Resolve symlinks if the path is a symlink
        // This ensures we work with the actual file/directory, not the symlink
        if let resolvedPath = try? FileManager.default.destinationOfSymbolicLink(atPath: absolutePath) {
            // If it's a relative symlink, make it absolute relative to the symlink's directory
            if (resolvedPath as NSString).isAbsolutePath {
                absolutePath = resolvedPath
            } else {
                let symlinkDir = (absolutePath as NSString).deletingLastPathComponent
                absolutePath = (symlinkDir as NSString).appendingPathComponent(resolvedPath)
            }
        }
        
        // Further resolve using URL standardizing (handles .., ., etc.)
        let fileURL = URL(fileURLWithPath: absolutePath).standardized
        absolutePath = fileURL.path
        
        // Check if path exists
        if mustExist {
            guard FileManager.default.fileExists(atPath: absolutePath) else {
                throw CursorControlError.fileNotFound(absolutePath)
            }
            
            // Validate file vs directory if specified
            if let mustBeFile = mustBeFile {
                var isDirectory: ObjCBool = false
                guard FileManager.default.fileExists(atPath: absolutePath, isDirectory: &isDirectory) else {
                    throw CursorControlError.fileNotFound(absolutePath)
                }
                
                if mustBeFile && isDirectory.boolValue {
                    throw CursorControlError.invalidParameter("Path '\(absolutePath)' is a directory, but a file was expected")
                } else if !mustBeFile && !isDirectory.boolValue {
                    throw CursorControlError.invalidParameter("Path '\(absolutePath)' is a file, but a directory was expected")
                }
            }
        }
        
        return absolutePath
    }
    
    public func openFile(at path: String, lineNumber: Int?) async throws {
        // Wrap operation with timeout and retry for reliability
        try await retryOperation(maxAttempts: 2, retryDelay: 0.5) { [self] in
            try await withTimeout(seconds: 10.0) { [self] in
                // Verify permissions
                try verifyPermissions()
                
                // Validate and normalize path
                let absolutePath = try validateAndNormalizePath(path, mustExist: true, mustBeFile: true)
                
                // Ensure Cursor is running
                guard await isCursorRunning() else {
                    throw CursorControlError.applicationNotRunning
                }
                
                // Activate Cursor first (this also verifies permissions)
                try await activateCursor()
                
                // Use Quick Open (Cmd+P) instead of command palette for faster file opening
                // Quick Open supports direct file path input
                let quickOpenShortcut = CursorKeyboardShortcut(
                    keyCode: 35, // P
                    modifiers: [.command],
                    name: "Quick Open"
                )
                try await keyboardController.sendKeyCombination(quickOpenShortcut, delay: 0.2)
                
                // Wait for Quick Open to appear
                try await Task.sleep(nanoseconds: 300_000_000) // 0.3 seconds
                
                // Clear any existing text in Quick Open (Cmd+A then Delete or just type over)
                // Type file path - Quick Open supports both file names and full paths
                try await keyboardController.sendText(absolutePath)
                
                // Wait a moment for results to appear
                try await Task.sleep(nanoseconds: 300_000_000)
                
                // Press Enter to confirm and open
                let enterShortcut = CursorKeyboardShortcut(keyCode: 36, modifiers: [], name: "Enter")
                try await keyboardController.sendKeyCombination(enterShortcut)
                
                // Wait for file to open with a timeout
                try await Task.sleep(nanoseconds: 500_000_000)
                
                // If line number is specified, navigate to it
                if let line = lineNumber, line > 0 {
                    try await goToLine(line, in: absolutePath)
                }
            }
        }
    }
    
    public func createFile(at path: String, fileName: String) async throws {
        // Verify permissions
        try verifyPermissions()
        
        // Validate inputs
        let trimmedPath = path.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedPath.isEmpty else {
            throw CursorControlError.invalidParameter("Directory path cannot be empty")
        }
        
        let trimmedFileName = fileName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedFileName.isEmpty else {
            throw CursorControlError.invalidParameter("File name cannot be empty")
        }
        
        // Validate file name doesn't contain invalid characters
        let invalidChars = CharacterSet(charactersIn: "/\\<>:\"|?*")
        if trimmedFileName.rangeOfCharacter(from: invalidChars) != nil {
            throw CursorControlError.invalidParameter("File name contains invalid characters: \(trimmedFileName)")
        }
        
        // Validate and normalize directory path
        let directoryPath = try validateAndNormalizePath(trimmedPath, mustExist: true, mustBeFile: false)
        
        // Construct full file path
        let fullPath = (directoryPath as NSString).appendingPathComponent(trimmedFileName)
        
        // Check if file already exists
        if FileManager.default.fileExists(atPath: fullPath) {
            throw CursorControlError.invalidParameter("File already exists at path: \(fullPath)")
        }
        
        // Ensure Cursor is running
        guard await isCursorRunning() else {
            throw CursorControlError.applicationNotRunning
        }
        
        // Activate Cursor
        try await activateCursor()
        
        // First, open the directory if not already open
        // Use Quick Open to navigate to the directory
        let quickOpenShortcut = CursorKeyboardShortcut(
            keyCode: 35, // P
            modifiers: [.command],
            name: "Quick Open"
        )
        try await keyboardController.sendKeyCombination(quickOpenShortcut, delay: 0.2)
        try await Task.sleep(nanoseconds: 300_000_000)
        
        // Type directory path to open it
        try await keyboardController.sendText(directoryPath)
        try await Task.sleep(nanoseconds: 200_000_000)
        
        // Press Enter to open directory (if needed)
        let enterShortcut = CursorKeyboardShortcut(keyCode: 36, modifiers: [], name: "Enter")
        try await keyboardController.sendKeyCombination(enterShortcut)
        try await Task.sleep(nanoseconds: 300_000_000)
        
        // Now create new file using Cmd+N (simpler and more reliable than command palette)
        try await keyboardController.sendKeyCombination(.newFile, delay: 0.1)
        
        // Wait for new file to be created
        try await Task.sleep(nanoseconds: 200_000_000)
        
        // Save the file with the specified name using Cmd+S
        try await keyboardController.sendKeyCombination(.save, delay: 0.1)
        try await Task.sleep(nanoseconds: 300_000_000)
        
        // Type the full file path in the save dialog
        try await keyboardController.sendText(fullPath)
        try await Task.sleep(nanoseconds: 200_000_000)
        
        // Press Enter to save
        try await keyboardController.sendKeyCombination(enterShortcut)
    }
    
    public func openFolder(at path: String) async throws {
        // Verify permissions
        try verifyPermissions()
        
        // Validate and normalize path
        let absolutePath = try validateAndNormalizePath(path, mustExist: true, mustBeFile: false)
        
        // Ensure Cursor is running
        guard await isCursorRunning() else {
            throw CursorControlError.applicationNotRunning
        }
        
        // Activate Cursor
        try await activateCursor()
        
        // Use command palette to open folder (more reliable than file picker for paths)
        try await keyboardController.sendKeyCombination(.commandPalette, delay: 0.2)
        
        // Wait for palette
        try await Task.sleep(nanoseconds: 300_000_000)
        
        // Type "File: Open Folder"
        try await keyboardController.sendText("File: Open Folder")
        
        // Press Enter
        try await Task.sleep(nanoseconds: 200_000_000)
        let enterShortcut = CursorKeyboardShortcut(keyCode: 36, modifiers: [], name: "Enter")
        try await keyboardController.sendKeyCombination(enterShortcut)
        
        // Wait for file picker to appear
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // In file picker, use Cmd+Shift+G to go to folder (shows hidden Go to Folder dialog)
        let goToFolderShortcut = CursorKeyboardShortcut(
            keyCode: 5, // G
            modifiers: [.command, .shift],
            name: "Go to Folder"
        )
        try await keyboardController.sendKeyCombination(goToFolderShortcut, delay: 0.1)
        
        // Wait for Go to Folder dialog
        try await Task.sleep(nanoseconds: 200_000_000)
        
        // Type the folder path
        try await keyboardController.sendText(absolutePath)
        
        // Press Enter to confirm
        try await Task.sleep(nanoseconds: 200_000_000)
        try await keyboardController.sendKeyCombination(enterShortcut)
        
        // Wait for folder to open
        try await Task.sleep(nanoseconds: 500_000_000)
    }
    
    // MARK: - Text Operations (CursorControlProtocol)
    
    public func insertText(_ text: String, at filePath: String?) async throws {
        // Validate text
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw CursorControlError.invalidParameter("Text cannot be empty")
        }
        
        // Ensure Cursor is running
        guard await isCursorRunning() else {
            throw CursorControlError.applicationNotRunning
        }
        
        // Activate Cursor
        try await activateCursor()
        
        // If file path is provided, open the file first
        if let path = filePath {
            try await openFile(at: path, lineNumber: nil)
            // Wait for file to open
            try await Task.sleep(nanoseconds: 500_000_000)
        }
        
        // Insert text at current cursor position
        try await keyboardController.sendText(text)
    }
    
    public func searchText(_ query: String) async throws {
        // Validate query
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw CursorControlError.invalidParameter("Search query cannot be empty")
        }
        
        // Ensure Cursor is running
        guard await isCursorRunning() else {
            throw CursorControlError.applicationNotRunning
        }
        
        // Activate Cursor
        try await activateCursor()
        
        // Open find panel (Cmd+F)
        try await keyboardController.sendKeyCombination(.find, delay: 0.1)
        
        // Wait for find panel
        try await Task.sleep(nanoseconds: 200_000_000)
        
        // Type the search query
        try await keyboardController.sendText(query)
    }
    
    public func replaceText(searchText: String, replaceText: String) async throws {
        // Validate inputs
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw CursorControlError.invalidParameter("Search text cannot be empty")
        }
        
        // Ensure Cursor is running
        guard await isCursorRunning() else {
            throw CursorControlError.applicationNotRunning
        }
        
        // Activate Cursor
        try await activateCursor()
        
        // Open find and replace panel (Cmd+Option+F in VS Code/Cursor)
        // Or use Cmd+F then toggle replace
        try await keyboardController.sendKeyCombination(.find, delay: 0.1)
        
        // Wait for find panel
        try await Task.sleep(nanoseconds: 200_000_000)
        
        // Type search text
        try await keyboardController.sendText(searchText)
        
        // Open replace mode (Option+F in VS Code/Cursor, or use Cmd+Option+F)
        try await Task.sleep(nanoseconds: 100_000_000)
        let replaceShortcut = CursorKeyboardShortcut(
            keyCode: 3, // F
            modifiers: [.command, .option],
            name: "Find and Replace"
        )
        try await keyboardController.sendKeyCombination(replaceShortcut, delay: 0.1)
        
        // Wait for replace panel
        try await Task.sleep(nanoseconds: 200_000_000)
        
        // Tab to replace field (or use Down arrow)
        let tabShortcut = CursorKeyboardShortcut(keyCode: 48, modifiers: [], name: "Tab")
        try await keyboardController.sendKeyCombination(tabShortcut)
        
        // Type replace text
        try await Task.sleep(nanoseconds: 100_000_000)
        try await keyboardController.sendText(replaceText)
        
        // Press Enter to replace first occurrence
        // Or use Cmd+Option+Enter to replace all
        try await Task.sleep(nanoseconds: 100_000_000)
        let enterShortcut = CursorKeyboardShortcut(keyCode: 36, modifiers: [], name: "Enter")
        try await keyboardController.sendKeyCombination(enterShortcut)
    }
    
    // MARK: - Command Execution (CursorControlProtocol)
    
    public func executeCommand(_ commandName: String) async throws {
        // Wrap operation with timeout for reliability
        try await withTimeout(seconds: 8.0) { [self] in
            try await retryOperation(maxAttempts: 2, retryDelay: 0.3) { [self] in
                // Validate command name
                guard !commandName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                    throw CursorControlError.invalidParameter("Command name cannot be empty")
                }
                
                // Ensure Cursor is running
                guard await isCursorRunning() else {
                    throw CursorControlError.applicationNotRunning
                }
                
                // Activate Cursor
                try await activateCursor()
                
                // Open command palette
                try await keyboardController.sendKeyCombination(.commandPalette, delay: 0.2)
                
                // Wait for palette to open
                try await Task.sleep(nanoseconds: 300_000_000)
                
                // Type the command name
                try await keyboardController.sendText(commandName)
                
                // Wait a moment for command to appear in list
                try await Task.sleep(nanoseconds: 200_000_000)
                
                // Press Enter to execute
                let enterShortcut = CursorKeyboardShortcut(keyCode: 36, modifiers: [], name: "Enter")
                try await keyboardController.sendKeyCombination(enterShortcut)
            }
        }
    }
    
    public func runTerminalCommand(_ command: String) async throws {
        // Validate command
        guard !command.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw CursorControlError.invalidParameter("Terminal command cannot be empty")
        }
        
        // Ensure Cursor is running
        guard await isCursorRunning() else {
            throw CursorControlError.applicationNotRunning
        }
        
        // Activate Cursor
        try await activateCursor()
        
        // Open terminal (Ctrl+`)
        try await keyboardController.sendKeyCombination(.terminal, delay: 0.1)
        
        // Wait for terminal to open
        try await Task.sleep(nanoseconds: 300_000_000)
        
        // Type the command
        try await keyboardController.sendText(command)
        
        // Press Enter to execute
        try await Task.sleep(nanoseconds: 100_000_000)
        let enterShortcut = CursorKeyboardShortcut(keyCode: 36, modifiers: [], name: "Enter")
        try await keyboardController.sendKeyCombination(enterShortcut)
    }
    
    // MARK: - Code Navigation (CursorControlProtocol)
    
    public func goToLine(_ lineNumber: Int, in filePath: String?) async throws {
        // Wrap operation with timeout for reliability
        try await withTimeout(seconds: 8.0) { [self] in
            // Validate line number
            guard lineNumber > 0 else {
                throw CursorControlError.invalidParameter("Line number must be greater than 0")
            }
            
            // Ensure Cursor is running
            guard await isCursorRunning() else {
                throw CursorControlError.applicationNotRunning
            }
            
            // Activate Cursor if needed
            try await activateCursor()
            
            // If file path is provided, open the file first
            if let path = filePath {
                try await openFile(at: path, lineNumber: nil)
                // Wait for file to open
                try await Task.sleep(nanoseconds: 500_000_000)
            }
            
            // Open "Go to Line" dialog (Cmd+G or Cmd+Shift+G in Cursor/VS Code)
            // Cursor/VS Code uses Cmd+G for "Go to Line" (actually "Go to Line in File")
            try await keyboardController.sendKeyCombination(.goToLineInFile, delay: 0.1)
            
            // Wait for dialog
            try await Task.sleep(nanoseconds: 200_000_000)
            
            // Type the line number
            try await keyboardController.sendText("\(lineNumber)")
            
            // Press Enter
            try await Task.sleep(nanoseconds: 100_000_000)
            let enterShortcut = CursorKeyboardShortcut(keyCode: 36, modifiers: [], name: "Enter")
            try await keyboardController.sendKeyCombination(enterShortcut)
        }
    }
    
    public func goToDefinition() async throws {
        // Ensure Cursor is running
        guard await isCursorRunning() else {
            throw CursorControlError.applicationNotRunning
        }
        
        // Activate Cursor
        try await activateCursor()
        
        // Use F12 or Cmd+Click equivalent
        // In Cursor/VS Code, this is typically F12 or "Go to Definition" command
        try await keyboardController.sendKeyCombination(.goToDefinition, delay: 0.1)
        
        // Alternative: use command palette
        // try await executeCommand("Go to Definition")
    }
    
    public func findReferences() async throws {
        // Ensure Cursor is running
        guard await isCursorRunning() else {
            throw CursorControlError.applicationNotRunning
        }
        
        // Activate Cursor
        try await activateCursor()
        
        // Use command palette to find references
        try await executeCommand("References: Find All References")
    }
    
    // MARK: - Window Management (CursorControlProtocol)
    
    public func switchTab(to tabNameOrIndex: String) async throws {
        // Validate input
        guard !tabNameOrIndex.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw CursorControlError.invalidParameter("Tab name or index cannot be empty")
        }
        
        // Ensure Cursor is running
        guard await isCursorRunning() else {
            throw CursorControlError.applicationNotRunning
        }
        
        // Activate Cursor
        try await activateCursor()
        
        // If it's a number (index), use Cmd+<number> shortcut
        if let index = Int(tabNameOrIndex), index >= 1 && index <= 9 {
            // VS Code/Cursor uses Cmd+1 through Cmd+9 for switching tabs
            let keyCode: UInt16 = UInt16(17 + index) // 18 = 1, 19 = 2, etc.
            let shortcut = CursorKeyboardShortcut(
                keyCode: keyCode,
                modifiers: [.command],
                name: "Switch to Tab \(index)"
            )
            try await keyboardController.sendKeyCombination(shortcut, delay: 0.1)
        } else {
            // For tab name, use Quick Open (Cmd+P) and type the file name
            // Or use command palette "View: Show All Editors"
            try await executeCommand("View: Show All Editors")
            // Wait and type tab name
            try await Task.sleep(nanoseconds: 300_000_000)
            try await keyboardController.sendText(tabNameOrIndex)
            // Press Enter
            let enterShortcut = CursorKeyboardShortcut(keyCode: 36, modifiers: [], name: "Enter")
            try await Task.sleep(nanoseconds: 200_000_000)
            try await keyboardController.sendKeyCombination(enterShortcut)
        }
    }
    
    public func closeTab(_ tabName: String?) async throws {
        // Ensure Cursor is running
        guard await isCursorRunning() else {
            throw CursorControlError.applicationNotRunning
        }
        
        // Activate Cursor
        try await activateCursor()
        
        // If specific tab name provided, switch to it first, then close
        if let tabName = tabName {
            try await switchTab(to: tabName)
            try await Task.sleep(nanoseconds: 200_000_000)
        }
        
        // Close current tab (Cmd+W)
        let closeShortcut = CursorKeyboardShortcut(
            keyCode: 13, // W
            modifiers: [.command],
            name: "Close Tab"
        )
        try await keyboardController.sendKeyCombination(closeShortcut, delay: 0.1)
    }
    
    public func newWindow() async throws {
        // Ensure Cursor is running
        guard await isCursorRunning() else {
            throw CursorControlError.applicationNotRunning
        }
        
        // Activate Cursor
        try await activateCursor()
        
        // Use command palette or shortcut (Cmd+Shift+N in VS Code/Cursor)
        let newWindowShortcut = CursorKeyboardShortcut(
            keyCode: 45, // N
            modifiers: [.command, .shift],
            name: "New Window"
        )
        try await keyboardController.sendKeyCombination(newWindowShortcut, delay: 0.1)
    }
    
    // MARK: - Timeout and Retry Helpers
    
    /// Executes an operation with a timeout
    /// - Parameters:
    ///   - seconds: Timeout duration in seconds
    ///   - operation: The operation to execute
    /// - Returns: The result of the operation
    /// - Throws: CursorControlError.operationTimeout if the operation exceeds the timeout
    func withTimeout<T: Sendable>(
        seconds: TimeInterval,
        operation: @escaping () async throws -> T
    ) async throws -> T {
        return try await withThrowingTaskGroup(of: T.self) { group in
            // Add the operation task
            group.addTask {
                try await operation()
            }
            
            // Add the timeout task
            group.addTask {
                try await Task.sleep(nanoseconds: UInt64(seconds * 1_000_000_000))
                throw CursorControlError.operationTimeout("Operation exceeded timeout of \(seconds) seconds")
            }
            
            // Wait for first task to complete
            guard let result = try await group.next() else {
                throw CursorControlError.operationTimeout("Operation failed to complete")
            }
            
            // Cancel remaining tasks
            group.cancelAll()
            
            return result
        }
    }
    
    /// Retries an operation with exponential backoff
    /// - Parameters:
    ///   - maxAttempts: Maximum number of attempts (including initial attempt)
    ///   - retryDelay: Initial delay between retries in seconds
    ///   - operation: The operation to retry
    /// - Returns: The result of the operation
    /// - Throws: The last error if all attempts fail
    func retryOperation<T: Sendable>(
        maxAttempts: Int = 3,
        retryDelay: TimeInterval = 0.2,
        operation: @escaping () async throws -> T
    ) async throws -> T {
        var lastError: Error?
        let exponentialBase: TimeInterval = 1.5
        
        for attempt in 0..<maxAttempts {
            do {
                return try await operation()
            } catch {
                lastError = error
                
                // If this is the last attempt, throw the error
                if attempt == maxAttempts - 1 {
                    if let cursorError = error as? CursorControlError {
                        throw cursorError
                    } else {
                        throw CursorControlError.automationError("Operation failed after \(maxAttempts) attempts: \(error.localizedDescription)")
                    }
                }
                
                // Calculate exponential backoff delay
                let backoffMultiplier = pow(exponentialBase, Double(attempt))
                let delay = retryDelay * backoffMultiplier
                let cappedDelay = min(delay, 2.0) // Cap at 2 seconds
                
                // Wait before retrying
                try await Task.sleep(nanoseconds: UInt64(cappedDelay * 1_000_000_000))
            }
        }
        
        // Should never reach here, but provide fallback
        if let error = lastError {
            throw error
        } else {
            throw CursorControlError.operationTimeout("Operation failed after \(maxAttempts) attempts")
        }
    }
    
    // MARK: - Private Helpers
    
    /// Detects Cursor application and updates cache
    /// - Returns: CursorApplication if found and detected, nil otherwise
    /// - Note: This method performs file system checks and should be used sparingly
    private func detectAndCacheApplication() async -> CursorApplication? {
        // Try to detect application using the model's detection method
        guard let detectedApp = CursorApplication.detect() else {
            // Application not installed - clear all caches
            currentApplication = nil
            applicationStateCache = nil
            cacheTimestamp = nil
            installedCache = (false, Date())
            return nil
        }
        
        var app = detectedApp
        
        // Update installed cache
        installedCache = (true, Date())
        
        // Check running state (this uses its own cache)
        app.isRunning = await isCursorRunning()
        
        // Update active state and window count (only if running)
        if app.isRunning {
            // Get the actual running application instance
            let runningApps = workspace.runningApplications
            let cursorNSApp = runningApps.first { app in
                app.bundleIdentifier == CursorApplication.defaultBundleIdentifier
            }
            
            // Determine if it's the frontmost application
            let frontmostApp = workspace.frontmostApplication
            app.isActive = frontmostApp?.bundleIdentifier == CursorApplication.defaultBundleIdentifier
            
            // Try to count windows (basic heuristic - improved with Accessibility API in future)
            // For now, we assume at least 1 window if active, or check the NSRunningApplication
            if let cursorNSApp = cursorNSApp {
                // NSRunningApplication doesn't directly provide window count,
                // but we can infer based on activation state
                // TODO: Use Accessibility API for accurate window counting
                app.windowCount = cursorNSApp.isActive ? 1 : 0
            } else {
                app.windowCount = app.isActive ? 1 : 0
            }
        } else {
            // Not running, so not active and no windows
            app.isActive = false
            app.windowCount = 0
        }
        
        // Update caches
        applicationStateCache = app
        cacheTimestamp = Date()
        currentApplication = app
        
        return app
    }
}

