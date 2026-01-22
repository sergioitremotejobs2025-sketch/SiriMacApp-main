# Cursor Control API - Developer Documentation

## Overview

This document provides comprehensive developer documentation for the Cursor Control system in SiriMacApp. The system enables programmatic control of the Cursor IDE through Siri voice commands and direct API access.

### Key Components

1. **CursorManager** - Main singleton for Cursor control operations
2. **CursorControlProtocol** - Protocol interface defining all operations
3. **CursorAccessibilityController** - UI automation via Accessibility API
4. **CursorKeyboardController** - Keyboard input simulation
5. **CursorContextManager** - Context awareness and path resolution
6. **CursorParameterExtractor** - Voice command parameter parsing
7. **App Intents** - Siri integration layer

---

## Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Core API: CursorManager](#core-api-cursormanager)
3. [Protocol Interface: CursorControlProtocol](#protocol-interface-cursorcontrolprotocol)
4. [Automation Layer](#automation-layer)
5. [Context Awareness](#context-awareness)
6. [Parameter Extraction](#parameter-extraction)
7. [Error Handling](#error-handling)
8. [App Intents Implementation](#app-intents-implementation)
9. [Extending the System](#extending-the-system)
10. [Testing](#testing)

---

## Architecture Overview

### System Architecture

```
┌─────────────────────────────────────────────────────────┐
│                   Siri / User Input                      │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────┐
│              App Intents Layer                           │
│  - OpenFileInCursorIntent                              │
│  - CreateFileInCursorIntent                                │
│  - InsertTextInCursorIntent                              │
│  - ... (16 total intents)                                │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────┐
│              CursorManager (Singleton)                   │
│  - Application lifecycle management                      │
│  - Operation coordination                                │
│  - Permission validation                                 │
│  - Error handling                                        │
└───────┬───────────────────────────┬─────────────────────┘
        │                           │
        ▼                           ▼
┌─────────────────────┐   ┌──────────────────────────────┐
│ Accessibility       │   │ Keyboard                     │
│ Controller          │   │ Controller                   │
│ - UI element        │   │ - CGEvent simulation         │
│   interaction       │   │ - Key combinations           │
│ - Window/tab        │   │ - Text input                 │
│   management        │   │                              │
└─────────────────────┘   └──────────────────────────────┘
        │                           │
        └───────────┬───────────────┘
                    ▼
        ┌───────────────────────┐
        │    Cursor IDE         │
        │  (Target Application) │
        └───────────────────────┘
```

### Key Design Principles

1. **Actor Isolation**: All managers are `@MainActor` to ensure thread safety
2. **Protocol-Oriented**: Core functionality defined via `CursorControlProtocol`
3. **Error Handling**: Comprehensive error types with descriptive messages
4. **Retry Logic**: Exponential backoff for transient failures
5. **Timeout Protection**: Operations timeout to prevent hangs
6. **Caching**: Application state cached to reduce system calls

---

## Core API: CursorManager

### Overview

`CursorManager` is the main entry point for all Cursor control operations. It's a singleton that manages application lifecycle, coordinates automation operations, and provides a unified interface to control Cursor.

### Initialization

```swift
@MainActor
public final class CursorManager: ObservableObject, CursorControlProtocol {
    public static let shared = CursorManager()
    
    private init() {
        // Auto-initializes by detecting Cursor
        Task {
            _ = await detectAndCacheApplication()
            await startStateMonitoring()
            isInitialized = true
        }
    }
}
```

**Usage:**
```swift
let cursorManager = CursorManager.shared
```

### Application Detection

#### Check Installation

```swift
func isCursorInstalled() async -> Bool
```

Checks if Cursor is installed on the system. Uses caching to optimize performance.

**Example:**
```swift
let isInstalled = await CursorManager.shared.isCursorInstalled()
if isInstalled {
    print("Cursor is installed")
}
```

**Caching**: Results are cached for 1 second to avoid redundant file system checks.

#### Check Running State

```swift
func isCursorRunning() async -> Bool
```

Checks if Cursor is currently running. Uses caching to optimize performance.

**Example:**
```swift
let isRunning = await CursorManager.shared.isCursorRunning()
```

**Caching**: Results are cached for 1 second to avoid redundant application enumeration.

#### Get Current Application

```swift
func getCurrentApplication() async -> CursorApplication?
```

Retrieves the current `CursorApplication` instance with metadata (bundle ID, path, version).

**Example:**
```swift
if let app = await CursorManager.shared.getCurrentApplication() {
    print("Cursor version: \(app.version ?? "unknown")")
    print("Cursor path: \(app.path ?? "unknown")")
}
```

### Application Lifecycle

#### Launch Cursor

```swift
func launchCursor() async throws
```

Launches Cursor if it's not already running. Throws `CursorControlError` if installation or launch fails.

**Example:**
```swift
do {
    try await CursorManager.shared.launchCursor()
    print("Cursor launched successfully")
} catch CursorControlError.applicationNotInstalled {
    print("Cursor is not installed")
} catch {
    print("Failed to launch: \(error)")
}
```

#### Activate Cursor

```swift
func activateCursor() async throws
```

Brings Cursor to the foreground and activates it. Throws if Cursor is not running.

**Example:**
```swift
try await CursorManager.shared.activateCursor()
```

### File Operations

#### Open File

```swift
func openFile(at path: String, lineNumber: Int?) async throws
```

Opens a file in Cursor, optionally navigating to a specific line number.

**Parameters:**
- `path`: Full path to the file (supports absolute, relative, and tilde paths)
- `lineNumber`: Optional 1-based line number (nil to open without navigation)

**Example:**
```swift
// Open file
try await CursorManager.shared.openFile(at: "/Users/me/project/main.swift", lineNumber: nil)

// Open file at specific line
try await CursorManager.shared.openFile(at: "/Users/me/project/main.swift", lineNumber: 42)
```

**Path Resolution:**
- Absolute paths: Used as-is
- Tilde paths (`~/Documents/file.swift`): Expanded to home directory
- Relative paths: Resolved relative to current workspace or file directory

**Implementation**: Uses Quick Open (Cmd+P) for faster, more reliable file opening.

#### Create File

```swift
func createFile(at path: String, fileName: String) async throws
```

Creates a new file in the specified directory.

**Parameters:**
- `path`: Directory path where file should be created
- `fileName`: Name of the file to create

**Example:**
```swift
try await CursorManager.shared.createFile(
    at: "/Users/me/project/src",
    fileName: "Helper.swift"
)
```

**Implementation**: Uses Cmd+N (New File) and Cmd+S (Save) shortcuts with file dialog automation.

#### Open Folder

```swift
func openFolder(at path: String) async throws
```

Opens a folder/project in Cursor.

**Example:**
```swift
try await CursorManager.shared.openFolder(at: "/Users/me/projects/my-app")
```

**Implementation**: Uses Cmd+O (Open) with folder dialog automation.

### Text Operations

#### Insert Text

```swift
func insertText(_ text: String, at filePath: String?) async throws
```

Inserts text at the current cursor position or in a specific file.

**Parameters:**
- `text`: Text content to insert
- `filePath`: Optional file path. If nil, inserts at current cursor position

**Example:**
```swift
// Insert at current cursor
try await CursorManager.shared.insertText("console.log('Hello')", at: nil)

// Insert in specific file
try await CursorManager.shared.insertText(
    "// TODO: Fix this",
    at: "/Users/me/project/main.js"
)
```

**Implementation**: Uses Accessibility API to insert text directly into the editor.

#### Search Text

```swift
func searchText(_ query: String) async throws
```

Opens search panel and searches for text.

**Example:**
```swift
try await CursorManager.shared.searchText("function")
```

**Implementation**: Uses Cmd+F to open search panel, then simulates typing.

#### Replace Text

```swift
func replaceText(searchText: String, replaceText: String) async throws
```

Finds and replaces text in the current editor.

**Example:**
```swift
try await CursorManager.shared.replaceText(
    searchText: "var",
    replaceText: "let"
)
```

**Implementation**: Opens search/replace panel and enters both search and replace terms.

### Command Execution

#### Execute Command Palette Command

```swift
func executeCommand(_ commandName: String) async throws
```

Executes a command from Cursor's command palette.

**Parameters:**
- `commandName`: Exact name of the command as it appears in the palette

**Example:**
```swift
try await CursorManager.shared.executeCommand("Format Document")
try await CursorManager.shared.executeCommand("Git: Commit")
try await CursorManager.shared.executeCommand("View: Toggle Terminal")
```

**Implementation**: Opens command palette (Cmd+Shift+P), types command name, and presses Enter.

#### Run Terminal Command

```swift
func runTerminalCommand(_ command: String) async throws
```

Executes a command in Cursor's integrated terminal.

**Example:**
```swift
try await CursorManager.shared.runTerminalCommand("npm install")
try await CursorManager.shared.runTerminalCommand("git status")
```

**Implementation**: Opens terminal (Ctrl+`) if needed, then simulates typing and Enter.

### Code Navigation

#### Go to Line

```swift
func goToLine(_ lineNumber: Int, in filePath: String?) async throws
```

Navigates to a specific line number.

**Example:**
```swift
// Go to line in current file
try await CursorManager.shared.goToLine(42, in: nil)

// Go to line in specific file
try await CursorManager.shared.goToLine(100, in: "/Users/me/project/main.swift")
```

**Implementation**: Uses Cmd+G keyboard shortcut.

#### Go to Definition

```swift
func goToDefinition() async throws
```

Navigates to the definition of the symbol at the cursor.

**Example:**
```swift
try await CursorManager.shared.goToDefinition()
```

**Implementation**: Uses F12 keyboard shortcut (standard IDE navigation).

#### Find References

```swift
func findReferences() async throws
```

Finds all references to the symbol at the cursor.

**Example:**
```swift
try await CursorManager.shared.findReferences()
```

**Implementation**: Uses Shift+F12 keyboard shortcut.

### Window Management

#### Switch Tab

```swift
func switchTab(to tabNameOrIndex: String) async throws
```

Switches to a specific editor tab.

**Parameters:**
- `tabNameOrIndex`: Tab name (e.g., "main.swift") or index as string (e.g., "1", "2")

**Example:**
```swift
// Switch by name
try await CursorManager.shared.switchTab(to: "main.swift")

// Switch by index
try await CursorManager.shared.switchTab(to: "2")
```

**Implementation**: Uses Cmd+1, Cmd+2, etc. for numbered tabs, or Accessibility API for named tabs.

#### Close Tab

```swift
func closeTab(_ tabName: String?) async throws
```

Closes a tab. Closes current tab if `tabName` is nil.

**Example:**
```swift
// Close current tab
try await CursorManager.shared.closeTab(nil)

// Close specific tab
try await CursorManager.shared.closeTab("temp.swift")
```

**Implementation**: Uses Cmd+W keyboard shortcut.

#### New Window

```swift
func newWindow() async throws
```

Opens a new Cursor window.

**Example:**
```swift
try await CursorManager.shared.newWindow()
```

**Implementation**: Uses Cmd+Shift+N keyboard shortcut.

### Permission Management

#### Check Accessibility Permission

```swift
func hasAccessibilityPermission() -> Bool
```

Checks if Accessibility permission is granted.

**Example:**
```swift
if !CursorManager.shared.hasAccessibilityPermission() {
    print("Accessibility permission required")
}
```

#### Request Accessibility Permission

```swift
func requestAccessibilityPermission() -> Bool
```

Requests Accessibility permission and prompts user if needed.

**Example:**
```swift
if !CursorManager.shared.requestAccessibilityPermission() {
    print("Permission denied by user")
}
```

### State Monitoring

#### Start State Monitoring

```swift
func startStateMonitoring() async
```

Starts monitoring Cursor lifecycle events (launch, quit, activate).

**Example:**
```swift
await CursorManager.shared.startStateMonitoring()
```

This sets up `NSWorkspace` observers to track when Cursor launches or quits.

#### Stop State Monitoring

```swift
func stopStateMonitoring()
```

Stops monitoring Cursor lifecycle events.

### Cache Management

#### Invalidate Cache

```swift
func invalidateCache()
```

Invalidates the application state cache. Call this after operations that may change Cursor's state.

**Example:**
```swift
try await CursorManager.shared.launchCursor()
CursorManager.shared.invalidateCache() // Force fresh state check
```

---

## Protocol Interface: CursorControlProtocol

### Overview

`CursorControlProtocol` defines the interface for all Cursor control operations. `CursorManager` conforms to this protocol, but you can create alternative implementations (e.g., for testing or different automation methods).

### Protocol Definition

```swift
@MainActor
public protocol CursorControlProtocol: AnyObject, Sendable {
    // Application Management
    func launchCursor() async throws
    func activateCursor() async throws
    func isCursorInstalled() async -> Bool
    func isCursorRunning() async -> Bool
    func getCurrentApplication() async -> CursorApplication?
    
    // File Operations
    func openFile(at path: String, lineNumber: Int?) async throws
    func createFile(at path: String, fileName: String) async throws
    func openFolder(at path: String) async throws
    
    // Text Operations
    func insertText(_ text: String, at filePath: String?) async throws
    func searchText(_ query: String) async throws
    func replaceText(searchText: String, replaceText: String) async throws
    
    // Command Execution
    func executeCommand(_ commandName: String) async throws
    func runTerminalCommand(_ command: String) async throws
    
    // Code Navigation
    func goToLine(_ lineNumber: Int, in filePath: String?) async throws
    func goToDefinition() async throws
    func findReferences() async throws
    
    // Window Management
    func switchTab(to tabNameOrIndex: String) async throws
    func closeTab(_ tabName: String?) async throws
    func newWindow() async throws
}
```

### Creating Custom Implementations

You can create mock implementations for testing:

```swift
@MainActor
class MockCursorManager: CursorControlProtocol {
    var mockIsRunning = false
    var openedFiles: [String] = []
    
    func isCursorRunning() async -> Bool {
        return mockIsRunning
    }
    
    func openFile(at path: String, lineNumber: Int?) async throws {
        openedFiles.append(path)
    }
    
    // Implement other required methods...
}
```

---

## Automation Layer

### CursorAccessibilityController

Handles UI automation via macOS Accessibility API.

#### Key Methods

```swift
@MainActor
public final class CursorAccessibilityController {
    // Permission checking
    func hasAccessibilityPermission() -> Bool
    
    // Window management
    func getCursorWindows() async throws -> [AXUIElement]
    func activateWindow(_ window: AXUIElement) async throws
    
    // Element finding
    func findUIElement(byRole role: String, inWindow window: AXUIElement?) async throws -> AXUIElement?
    func findUIElement(byTitle title: String, inWindow window: AXUIElement?) async throws -> AXUIElement?
    
    // Interaction
    func clickElement(_ element: AXUIElement) async throws
    func setValue(_ value: String, forElement element: AXUIElement) async throws
}
```

**Usage Example:**
```swift
let accessibility = CursorAccessibilityController()
guard accessibility.hasAccessibilityPermission() else {
    print("Permission required")
    return
}

let windows = try await accessibility.getCursorWindows()
if let firstWindow = windows.first {
    try await accessibility.activateWindow(firstWindow)
}
```

### CursorKeyboardController

Handles keyboard input simulation via `CGEvent`.

#### Key Methods

```swift
@MainActor
public final class CursorKeyboardController {
    // Key combinations
    func sendKeyCombination(_ combination: KeyCombination, delay: TimeInterval = 0.1) async throws
    
    // Text input
    func sendText(_ text: String, delay: TimeInterval = 0.05) async throws
}
```

#### KeyCombination Enum

```swift
public enum KeyCombination {
    case commandPalette  // Cmd+Shift+P
    case newFile        // Cmd+N
    case save           // Cmd+S
    case find           // Cmd+F
    case terminal       // Ctrl+`
    case formatDocument // Shift+Option+F
    case goToLine       // Cmd+G
    case goToDefinition // F12
    // ... more combinations
}
```

**Usage Example:**
```swift
let keyboard = CursorKeyboardController()
try await keyboard.sendKeyCombination(.commandPalette)
try await Task.sleep(nanoseconds: 500_000_000) // Wait 0.5s
try await keyboard.sendText("Format Document")
try await keyboard.sendKeyCombination(.enter)
```

---

## Context Awareness

### CursorContextManager

Provides context-aware information about Cursor's current state.

#### Key Methods

```swift
@MainActor
public final class CursorContextManager {
    public static let shared = CursorContextManager()
    
    // Context retrieval
    func getContext() async -> CursorContext
    func updateContext() async
    
    // File detection
    func getCurrentFile() async -> String?
    func getWorkspacePath() async -> String?
    
    // Path resolution
    func resolveRelativePath(_ path: String, relativeTo basePath: String?) async -> String?
    func resolveFileName(_ fileName: String, inDirectory searchDirectory: String?) async -> String?
    
    // Workspace detection
    func detectWorkspaceRoot(from filePath: String) -> String?
}
```

#### CursorContext Structure

```swift
public struct CursorContext: Equatable {
    public let currentFilePath: String?
    public let workspacePath: String?
    public let timestamp: Date
}
```

**Usage Example:**
```swift
let contextManager = CursorContextManager.shared
let context = await contextManager.getContext()

if let currentFile = context.currentFilePath {
    print("Current file: \(currentFile)")
}

if let workspace = context.workspacePath {
    print("Workspace: \(workspace)")
}

// Resolve relative path
let resolved = await contextManager.resolveRelativePath("../utils/helper.swift")
```

**Caching**: Context is cached for 2 seconds to avoid frequent Accessibility API calls.

---

## Parameter Extraction

### CursorParameterExtractor

Parses natural language input to extract structured parameters.

#### Key Methods

```swift
public final class CursorParameterExtractor {
    // Individual extraction methods
    func extractFilePath(from input: String) -> String?
    func extractLineNumber(from input: String) -> Int?
    func extractTextContent(from input: String) -> String?
    func extractReplaceTexts(from input: String) -> (searchText: String, replaceText: String)?
    func extractCommandName(from input: String) -> String?
    
    // Combined extraction
    func extractAllParameters(from input: String) -> ExtractedCursorParameters
}
```

#### ExtractedCursorParameters Structure

```swift
public struct ExtractedCursorParameters: Equatable {
    public var filePath: String?
    public var lineNumber: Int?
    public var textContent: String?
    public var searchText: String?
    public var replaceText: String?
    public var commandName: String?
    public var directoryPath: String?
    public var fileName: String?
    public var tabIdentifier: String?
}
```

**Usage Example:**
```swift
let extractor = CursorParameterExtractor()

let input = "open file /Users/me/project/main.swift at line 42"
let params = extractor.extractAllParameters(from: input)

print(params.filePath)      // "/Users/me/project/main.swift"
print(params.lineNumber)    // 42
```

---

## Error Handling

### CursorControlError

Comprehensive error enum for all Cursor control operations.

```swift
public enum CursorControlError: Error, LocalizedError, Codable, Equatable {
    case applicationNotInstalled
    case applicationNotRunning
    case fileNotFound(String)
    case permissionDenied(String)
    case operationTimeout(String)
    case invalidParameter(String)
    case automationError(String)
    
    public var errorDescription: String? {
        switch self {
        case .applicationNotInstalled:
            return "Cursor is not installed on this system"
        case .applicationNotRunning:
            return "Cursor is not currently running"
        case .fileNotFound(let path):
            return "File not found: \(path)"
        // ... more cases
        }
    }
}
```

**Usage Example:**
```swift
do {
    try await CursorManager.shared.openFile(at: path, lineNumber: nil)
} catch CursorControlError.fileNotFound(let path) {
    print("File not found: \(path)")
} catch CursorControlError.permissionDenied(let message) {
    print("Permission denied: \(message)")
} catch {
    print("Unknown error: \(error)")
}
```

### Timeout and Retry Helpers

`CursorManager` provides helper methods for robust operation execution:

```swift
// Timeout wrapper
func withTimeout<T: Sendable>(
    seconds: TimeInterval,
    operation: @escaping () async throws -> T
) async throws -> T

// Retry with exponential backoff
func retryOperation<T: Sendable>(
    maxAttempts: Int = 3,
    retryDelay: TimeInterval = 0.2,
    operation: @escaping () async throws -> T
) async throws -> T
```

**Usage:**
```swift
// Operation with timeout
let result = try await cursorManager.withTimeout(seconds: 5.0) {
    try await cursorManager.openFile(at: largeFile, lineNumber: nil)
}

// Operation with retry
let result = try await cursorManager.retryOperation(maxAttempts: 3) {
    try await cursorManager.executeCommand("Format Document")
}
```

---

## App Intents Implementation

### Base Protocol

All Cursor intents conform to `CursorControlIntentBase`:

```swift
@available(macOS 13.0, *)
protocol CursorControlIntentBase {
    func validateCursorInstalled() async throws
    func validateCursorRunning() async throws
    func validatePermissions() async throws
    func handleCursorError(_ error: CursorControlError) -> Error
}
```

### Creating a New Intent

Example: Adding a new "Toggle Sidebar" intent:

```swift
@available(macOS 13.0, *)
struct ToggleSidebarInCursorIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("Toggle Sidebar in Cursor")
    static let description = IntentDescription("Toggle the sidebar visibility in Cursor")
    
    init() {}
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate
        try await validatePermissions()
        try await validateCursorInstalled()
        try await validateCursorRunning()
        
        // Execute
        do {
            try await CursorManager.shared.executeCommand("View: Toggle Sidebar")
            return .result(
                value: "Sidebar toggled",
                dialog: IntentDialog("Toggled sidebar")
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        }
    }
}
```

### Registering Intent

Add to `SiriMacAppShortcuts`:

```swift
AppShortcut(
    intent: ToggleSidebarInCursorIntent(),
    phrases: [
        "Toggle sidebar in Cursor ${applicationName}",
        "Show sidebar in Cursor ${applicationName}",
        "Hide sidebar in Cursor ${applicationName}"
    ],
    shortTitle: "Toggle Sidebar in Cursor",
    systemImageName: "sidebar.left"
)
```

---

## Extending the System

### Adding New Operations

1. **Define in Protocol:**
```swift
// In CursorControlProtocol
func newOperation(param: String) async throws
```

2. **Implement in CursorManager:**
```swift
// In CursorManager
func newOperation(param: String) async throws {
    try verifyPermissions()
    // Implementation using AccessibilityController or KeyboardController
}
```

3. **Add Tests:**
```swift
func testNewOperation() async throws {
    // Test implementation
}
```

4. **Create Intent (Optional):**
```swift
struct NewOperationInCursorIntent: AppIntent, CursorControlIntentBase {
    // Intent implementation
}
```

### Custom Automation Methods

You can extend with custom automation:

```swift
extension CursorManager {
    func customOperation() async throws {
        // Use AccessibilityController for complex UI automation
        let accessibility = CursorAccessibilityController()
        let windows = try await accessibility.getCursorWindows()
        
        // Custom logic here
    }
}
```

---

## Testing

### Unit Testing

Test individual components in isolation:

```swift
@MainActor
final class CursorManagerTests: XCTestCase {
    var cursorManager: CursorManager!
    
    override func setUp() async throws {
        cursorManager = CursorManager.shared
    }
    
    func testIsCursorInstalled() async {
        let isInstalled = await cursorManager.isCursorInstalled()
        XCTAssertNotNil(isInstalled)
    }
}
```

### Integration Testing

Test complete workflows:

```swift
func testFileOperations_OpenCreateSaveWorkflow() async throws {
    guard await cursorManager.isCursorInstalled() else {
        throw XCTSkip("Cursor not installed")
    }
    
    // Test complete workflow
    try await cursorManager.createFile(at: testDir, fileName: "test.swift")
    try await cursorManager.openFile(at: filePath, lineNumber: nil)
    try await cursorManager.insertText("// Test", at: nil)
}
```

### Mock Implementations

Use protocol-based mocking:

```swift
class MockCursorManager: CursorControlProtocol {
    var openedFiles: [String] = []
    
    func openFile(at path: String, lineNumber: Int?) async throws {
        openedFiles.append(path)
    }
    
    // Implement other required methods...
}
```

---

## Performance Considerations

### Caching Strategy

- **Application State**: Cached for 1-2 seconds
- **Context Information**: Cached for 2 seconds
- **Cache Invalidation**: Call `invalidateCache()` after state-changing operations

### Timeout Guidelines

- **File Operations**: 5-10 seconds for large files
- **Command Execution**: 3-5 seconds
- **Text Operations**: 2-3 seconds

### Retry Strategy

- **Default**: 3 attempts with exponential backoff
- **Base Delay**: 0.2 seconds
- **Max Delay**: 2 seconds

---

## Security and Privacy

### Permissions

- **Accessibility Permission**: Required for all operations
- **Requested On-Demand**: Permission prompts shown when needed
- **Clear Error Messages**: Users guided to System Settings if denied

### Input Validation

- All file paths validated before use
- Text content sanitized
- Line numbers validated (must be > 0)
- Path injection prevention

---

## Troubleshooting for Developers

### Common Issues

1. **Permission Errors**: Ensure Accessibility permission is granted
2. **Application Not Found**: Verify Cursor bundle identifier matches
3. **Operation Timeouts**: Increase timeout or check system load
4. **UI Automation Failures**: Verify Cursor UI hasn't changed between versions

### Debugging

Enable detailed logging:
```swift
// Add logging in CursorManager methods
print("[CursorManager] Opening file: \(path)")
```

Check Console.app for Accessibility API errors.

---

## Additional Resources

- [macOS Accessibility Programming Guide](https://developer.apple.com/documentation/appkit/accessibility)
- [App Intents Framework](https://developer.apple.com/documentation/appintents)
- [CGEvent Reference](https://developer.apple.com/documentation/coregraphics/cgevent)
- Cursor IDE Documentation: [cursor.sh/docs](https://cursor.sh/docs)

---

**Last Updated**: January 2025  
**Version**: 1.0  
**API Version**: 1.0**

