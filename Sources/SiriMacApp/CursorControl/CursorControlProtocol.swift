import Foundation

/// Protocol defining the interface for controlling Cursor application
/// All methods are async and can throw CursorControlError
@MainActor
public protocol CursorControlProtocol: AnyObject, Sendable {
    
    // MARK: - Application Management
    
    /// Launches Cursor application if it's not already running
    /// - Throws: CursorControlError.applicationNotInstalled if Cursor is not installed
    /// - Throws: CursorControlError.applicationNotRunning if launch fails
    func launchCursor() async throws
    
    /// Activates Cursor application (brings it to foreground)
    /// - Throws: CursorControlError.applicationNotRunning if Cursor is not running
    func activateCursor() async throws
    
    /// Checks if Cursor is installed on the system
    /// - Returns: true if Cursor is installed, false otherwise
    func isCursorInstalled() async -> Bool
    
    /// Checks if Cursor is currently running
    /// - Returns: true if Cursor is running, false otherwise
    func isCursorRunning() async -> Bool
    
    /// Gets the current CursorApplication instance
    /// - Returns: CursorApplication if found, nil otherwise
    func getCurrentApplication() async -> CursorApplication?
    
    // MARK: - File Operations
    
    /// Opens a file in Cursor
    /// - Parameters:
    ///   - path: Full path to the file
    ///   - lineNumber: Optional line number to navigate to (1-based)
    /// - Throws: CursorControlError.fileNotFound if file doesn't exist
    /// - Throws: CursorControlError.applicationNotRunning if Cursor is not running
    /// - Throws: CursorControlError.invalidParameter if path is invalid
    func openFile(at path: String, lineNumber: Int?) async throws
    
    /// Creates a new file in Cursor
    /// - Parameters:
    ///   - path: Directory path where the file should be created
    ///   - fileName: Name of the file to create
    /// - Throws: CursorControlError.applicationNotRunning if Cursor is not running
    /// - Throws: CursorControlError.invalidParameter if path or fileName is invalid
    func createFile(at path: String, fileName: String) async throws
    
    /// Opens a folder/project in Cursor
    /// - Parameter path: Full path to the folder
    /// - Throws: CursorControlError.fileNotFound if folder doesn't exist
    /// - Throws: CursorControlError.applicationNotRunning if Cursor is not running
    /// - Throws: CursorControlError.invalidParameter if path is invalid
    func openFolder(at path: String) async throws
    
    // MARK: - Text Operations
    
    /// Inserts text at the current cursor position or at a specific file
    /// - Parameters:
    ///   - text: Text content to insert
    ///   - filePath: Optional file path. If nil, inserts at current cursor position
    /// - Throws: CursorControlError.applicationNotRunning if Cursor is not running
    /// - Throws: CursorControlError.fileNotFound if filePath is provided and file doesn't exist
    func insertText(_ text: String, at filePath: String?) async throws
    
    /// Searches for text in the current editor or across files
    /// - Parameter query: Search query string
    /// - Throws: CursorControlError.applicationNotRunning if Cursor is not running
    /// - Throws: CursorControlError.invalidParameter if query is empty
    func searchText(_ query: String) async throws
    
    /// Replaces text in the current editor
    /// - Parameters:
    ///   - searchText: Text to find
    ///   - replaceText: Text to replace with
    /// - Throws: CursorControlError.applicationNotRunning if Cursor is not running
    /// - Throws: CursorControlError.invalidParameter if searchText is empty
    func replaceText(searchText: String, replaceText: String) async throws
    
    // MARK: - Command Execution
    
    /// Executes a command via Cursor's command palette
    /// - Parameter commandName: Name of the command to execute
    /// - Throws: CursorControlError.applicationNotRunning if Cursor is not running
    /// - Throws: CursorControlError.invalidParameter if commandName is empty
    /// - Throws: CursorControlError.operationTimeout if command execution times out
    func executeCommand(_ commandName: String) async throws
    
    /// Runs a command in Cursor's integrated terminal
    /// - Parameter command: Shell command to execute
    /// - Throws: CursorControlError.applicationNotRunning if Cursor is not running
    /// - Throws: CursorControlError.invalidParameter if command is empty
    /// - Throws: CursorControlError.operationTimeout if command execution times out
    func runTerminalCommand(_ command: String) async throws
    
    // MARK: - Code Navigation
    
    /// Navigates to a specific line number in a file
    /// - Parameters:
    ///   - lineNumber: Line number to navigate to (1-based)
    ///   - filePath: Optional file path. If nil, uses current file
    /// - Throws: CursorControlError.applicationNotRunning if Cursor is not running
    /// - Throws: CursorControlError.invalidParameter if lineNumber is invalid (< 1)
    /// - Throws: CursorControlError.fileNotFound if filePath is provided and file doesn't exist
    func goToLine(_ lineNumber: Int, in filePath: String?) async throws
    
    /// Navigates to the definition of the symbol at the cursor
    /// - Throws: CursorControlError.applicationNotRunning if Cursor is not running
    /// - Throws: CursorControlError.automationError if navigation fails
    func goToDefinition() async throws
    
    /// Finds all references to the symbol at the cursor
    /// - Throws: CursorControlError.applicationNotRunning if Cursor is not running
    /// - Throws: CursorControlError.automationError if search fails
    func findReferences() async throws
    
    // MARK: - Window Management
    
    /// Switches to a specific editor tab
    /// - Parameter tabNameOrIndex: Tab name or index (as string, e.g., "1" or "Main.swift")
    /// - Throws: CursorControlError.applicationNotRunning if Cursor is not running
    /// - Throws: CursorControlError.automationError if tab switching fails
    func switchTab(to tabNameOrIndex: String) async throws
    
    /// Closes a tab
    /// - Parameter tabName: Optional tab name. If nil, closes current tab
    /// - Throws: CursorControlError.applicationNotRunning if Cursor is not running
    /// - Throws: CursorControlError.automationError if closing fails
    func closeTab(_ tabName: String?) async throws
    
    /// Opens a new Cursor window
    /// - Throws: CursorControlError.applicationNotRunning if Cursor is not running
    /// - Throws: CursorControlError.automationError if window creation fails
    func newWindow() async throws
}

