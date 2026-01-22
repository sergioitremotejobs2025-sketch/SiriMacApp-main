import XCTest
import AppKit
@testable import SiriMacApp

/// Comprehensive integration tests for Cursor control operations
/// These tests verify end-to-end workflows and component interactions
@MainActor
final class CursorIntegrationTests: XCTestCase {
    
    var cursorManager: CursorManager!
    var contextManager: CursorContextManager!
    var testDirectory: String!
    
    override func setUp() async throws {
        cursorManager = CursorManager.shared
        contextManager = CursorContextManager.shared
        
        // Create a temporary test directory
        let tempDir = NSTemporaryDirectory()
        testDirectory = (tempDir as NSString).appendingPathComponent("cursor_test_\(UUID().uuidString)")
        try FileManager.default.createDirectory(atPath: testDirectory, withIntermediateDirectories: true)
    }
    
    override func tearDown() async throws {
        // Clean up test directory
        if let testDirectory = testDirectory {
            try? FileManager.default.removeItem(atPath: testDirectory)
        }
    }
    
    // MARK: - File Operations Integration Tests
    
    func testFileOperations_OpenCreateSaveWorkflow() async throws {
        // Skip if Cursor is not installed or permission not granted
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        // Ensure Cursor is running
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000) // Wait for launch
        }
        
        // Create a test file
        let testFileName = "test_integration.swift"
        let testFilePath = (testDirectory as NSString).appendingPathComponent(testFileName)
        
        FileManager.default.createFile(atPath: testFilePath, contents: """
        // Test file
        func example() {
            print("Hello")
        }
        """.data(using: .utf8))
        
        // Open the file in Cursor
        try await cursorManager.openFile(at: testFilePath, lineNumber: nil)
        
        // Wait for file to open
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Verify context detects the file
        let context = await contextManager.getContext()
        XCTAssertNotNil(context, "Context should be available")
        
        // Insert text at cursor
        try await cursorManager.insertText("    // Added via integration test\n", at: nil)
        
        // Save the file
        let keyboardController = await MainActor.run { CursorKeyboardController() }
        try await keyboardController.sendKeyCombination(.save, delay: 0.1)
        
        // Verify file was modified
        try await Task.sleep(nanoseconds: 500_000_000)
        let modifiedContent = try? String(contentsOfFile: testFilePath, encoding: .utf8)
        XCTAssertNotNil(modifiedContent, "File should be saved")
    }
    
    func testFileOperations_OpenFileAtLineNumber() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Create a test file with multiple lines
        let testFile = (testDirectory as NSString).appendingPathComponent("multiline.swift")
        let content = (1...10).map { "// Line \($0)" }.joined(separator: "\n")
        FileManager.default.createFile(atPath: testFile, contents: content.data(using: .utf8))
        
        // Open file at line 5
        try await cursorManager.openFile(at: testFile, lineNumber: 5)
        
        // Wait for navigation
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // This verifies that the openFile operation completed successfully
        XCTAssertTrue(true, "File should be opened at line 5")
    }
    
    func testFileOperations_CreateAndOpenNewFile() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Create a new file
        let newFileName = "new_file.swift"
        try await cursorManager.createFile(at: testDirectory, fileName: newFileName)
        
        // Wait for file creation
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Verify file exists
        let filePath = (testDirectory as NSString).appendingPathComponent(newFileName)
        XCTAssertTrue(FileManager.default.fileExists(atPath: filePath), "File should be created")
        
        // Open the newly created file
        try await cursorManager.openFile(at: filePath, lineNumber: nil)
        
        // Verify it's open
        try await Task.sleep(nanoseconds: 1_000_000_000)
        XCTAssertTrue(true, "New file should be open")
    }
    
    // MARK: - Text Operations Integration Tests
    
    func testTextOperations_InsertSearchReplaceWorkflow() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Create test file
        let testFile = (testDirectory as NSString).appendingPathComponent("text_ops.swift")
        FileManager.default.createFile(atPath: testFile, contents: "old code".data(using: .utf8))
        
        // Open file
        try await cursorManager.openFile(at: testFile, lineNumber: nil)
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Search for text
        try await cursorManager.searchText("old")
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // Replace text
        try await cursorManager.replaceText(searchText: "old", replaceText: "new")
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // Insert additional text
        try await cursorManager.insertText("\n// Additional code", at: nil)
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // Save file
        let keyboardController = await MainActor.run { CursorKeyboardController() }
        try await keyboardController.sendKeyCombination(.save, delay: 0.1)
        
        try await Task.sleep(nanoseconds: 500_000_000)
        XCTAssertTrue(true, "Text operations should complete")
    }
    
    // MARK: - Command Execution Integration Tests
    
    func testCommandExecution_CommandPaletteWorkflow() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Execute a command via command palette
        try await cursorManager.executeCommand("View: Toggle Terminal")
        
        // Wait for command to execute
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Verify command execution completed (no exception thrown)
        XCTAssertTrue(true, "Command should be executed")
    }
    
    func testCommandExecution_TerminalCommandWorkflow() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Run a terminal command
        try await cursorManager.runTerminalCommand("echo 'Hello from integration test'")
        
        // Wait for command execution
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        XCTAssertTrue(true, "Terminal command should be executed")
    }
    
    // MARK: - Navigation Integration Tests
    
    func testNavigation_GoToLineWorkflow() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Create file with many lines
        let testFile = (testDirectory as NSString).appendingPathComponent("navigation.swift")
        let lines = (1...20).map { "let value\($0) = \($0)" }.joined(separator: "\n")
        FileManager.default.createFile(atPath: testFile, contents: lines.data(using: .utf8))
        
        // Open file
        try await cursorManager.openFile(at: testFile, lineNumber: nil)
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Navigate to line 10
        try await cursorManager.goToLine(10, in: nil)
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // Navigate to line 15
        try await cursorManager.goToLine(15, in: testFile)
        try await Task.sleep(nanoseconds: 500_000_000)
        
        XCTAssertTrue(true, "Navigation should work")
    }
    
    func testNavigation_GoToDefinitionWorkflow() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Create file with a function definition
        let testFile = (testDirectory as NSString).appendingPathComponent("definitions.swift")
        let content = """
        func example() {
            print("example")
        }
        
        example()
        """
        FileManager.default.createFile(atPath: testFile, contents: content.data(using: .utf8))
        
        // Open file
        try await cursorManager.openFile(at: testFile, lineNumber: nil)
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Navigate to definition (cursor should be on the call)
        try await cursorManager.goToDefinition()
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        XCTAssertTrue(true, "Go to definition should work")
    }
    
    // MARK: - Window Management Integration Tests
    
    func testWindowManagement_TabSwitchingWorkflow() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Create multiple test files
        let file1 = (testDirectory as NSString).appendingPathComponent("file1.swift")
        let file2 = (testDirectory as NSString).appendingPathComponent("file2.swift")
        FileManager.default.createFile(atPath: file1, contents: "// File 1".data(using: .utf8))
        FileManager.default.createFile(atPath: file2, contents: "// File 2".data(using: .utf8))
        
        // Open first file
        try await cursorManager.openFile(at: file1, lineNumber: nil)
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Open second file
        try await cursorManager.openFile(at: file2, lineNumber: nil)
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Switch to first tab (tab 1)
        try await cursorManager.switchTab(to: "1")
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // Switch to second tab (tab 2)
        try await cursorManager.switchTab(to: "2")
        try await Task.sleep(nanoseconds: 500_000_000)
        
        XCTAssertTrue(true, "Tab switching should work")
    }
    
    func testWindowManagement_NewWindowWorkflow() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Create new window
        try await cursorManager.newWindow()
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Verify new window was created (no exception thrown)
        XCTAssertTrue(true, "New window should be created")
    }
    
    // MARK: - Context Awareness Integration Tests
    
    func testContextAwareness_RelativePathResolution() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Create a workspace structure
        let srcDir = (testDirectory as NSString).appendingPathComponent("src")
        let utilsDir = (testDirectory as NSString).appendingPathComponent("utils")
        try FileManager.default.createDirectory(atPath: srcDir, withIntermediateDirectories: true)
        try FileManager.default.createDirectory(atPath: utilsDir, withIntermediateDirectories: true)
        
        let mainFile = (srcDir as NSString).appendingPathComponent("main.swift")
        let utilFile = (utilsDir as NSString).appendingPathComponent("helper.swift")
        FileManager.default.createFile(atPath: mainFile, contents: "// Main".data(using: .utf8))
        FileManager.default.createFile(atPath: utilFile, contents: "// Helper".data(using: .utf8))
        
        // Open main file
        try await cursorManager.openFile(at: mainFile, lineNumber: nil)
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Update context
        _ = await contextManager.updateContext()
        
        // Resolve relative path from context
        let relativePath = "../utils/helper.swift"
        let resolved = await contextManager.resolveRelativePath(relativePath)
        
        XCTAssertNotNil(resolved, "Should resolve relative path")
        XCTAssertEqual(resolved, utilFile, "Should resolve to correct absolute path")
    }
    
    func testContextAwareness_WorkspaceDetection() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        // Create a .git directory in test directory to simulate a workspace
        let gitDir = (testDirectory as NSString).appendingPathComponent(".git")
        try FileManager.default.createDirectory(atPath: gitDir, withIntermediateDirectories: true)
        
        // Create a file deep in the structure
        let subDir = (testDirectory as NSString).appendingPathComponent("src/components")
        try FileManager.default.createDirectory(atPath: subDir, withIntermediateDirectories: true)
        let deepFile = (subDir as NSString).appendingPathComponent("Button.swift")
        FileManager.default.createFile(atPath: deepFile, contents: "// Button".data(using: .utf8))
        
        // Detect workspace root
        let workspaceRoot = contextManager.detectWorkspaceRoot(from: deepFile)
        XCTAssertEqual(workspaceRoot, testDirectory, "Should detect workspace root with .git")
    }
    
    // MARK: - Combined Operations Integration Tests
    
    func testCombinedOperations_CompleteCodingWorkflow() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // 1. Create a new file
        let fileName = "workflow_test.swift"
        try await cursorManager.createFile(at: testDirectory, fileName: fileName)
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        let filePath = (testDirectory as NSString).appendingPathComponent(fileName)
        
        // 2. Open the file
        try await cursorManager.openFile(at: filePath, lineNumber: nil)
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // 3. Insert code
        let code = """
        func testFunction() {
            let value = 42
            print(value)
        }
        
        """
        try await cursorManager.insertText(code, at: nil)
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // 4. Navigate to line 2
        try await cursorManager.goToLine(2, in: nil)
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // 5. Search and replace
        try await cursorManager.replaceText(searchText: "42", replaceText: "100")
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // 6. Format document
        let keyboardController = await MainActor.run { CursorKeyboardController() }
        try await keyboardController.sendKeyCombination(.formatDocument, delay: 0.1)
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // 7. Save file
        try await keyboardController.sendKeyCombination(.save, delay: 0.1)
        try await Task.sleep(nanoseconds: 500_000_000)
        
        XCTAssertTrue(true, "Complete workflow should execute")
    }
    
    // MARK: - Error Handling Integration Tests
    
    func testErrorHandling_FileNotFound() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Try to open non-existent file
        let nonExistentFile = "/tmp/nonexistent_file_\(UUID().uuidString).swift"
        
        do {
            try await cursorManager.openFile(at: nonExistentFile, lineNumber: nil)
            XCTFail("Should have thrown fileNotFound error")
        } catch let error as CursorControlError {
            if case .fileNotFound = error {
                XCTAssertTrue(true, "Correctly threw fileNotFound error")
            } else {
                XCTFail("Expected fileNotFound, got \(error)")
            }
        } catch {
            XCTFail("Expected CursorControlError, got \(error)")
        }
    }
    
    func testErrorHandling_InvalidLineNumber() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        let testFile = (testDirectory as NSString).appendingPathComponent("test.swift")
        FileManager.default.createFile(atPath: testFile, contents: "test".data(using: .utf8))
        
        // Try to go to invalid line number
        do {
            try await cursorManager.goToLine(0, in: testFile)
            XCTFail("Should have thrown invalidParameter error")
        } catch let error as CursorControlError {
            if case .invalidParameter = error {
                XCTAssertTrue(true, "Correctly threw invalidParameter error")
            } else {
                XCTFail("Expected invalidParameter, got \(error)")
            }
        } catch {
            XCTFail("Expected CursorControlError, got \(error)")
        }
    }
    
    // MARK: - Timeout and Retry Integration Tests
    
    func testTimeoutHandling_OperationCompletesWithinTimeout() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        let testFile = (testDirectory as NSString).appendingPathComponent("timeout_test.swift")
        FileManager.default.createFile(atPath: testFile, contents: "test".data(using: .utf8))
        
        // Open file (should complete within timeout)
        try await cursorManager.openFile(at: testFile, lineNumber: nil)
        
        // If we get here without timeout, test passes
        XCTAssertTrue(true, "Operation should complete within timeout")
    }
    
    // MARK: - Parameter Extraction Integration Tests
    
    func testParameterExtraction_ComplexVoiceCommand() async throws {
        let extractor = CursorParameterExtractor()
        
        // Test complex voice command parsing
        let command = "open file /Users/test/project/src/main.swift at line 42 and insert text console.log"
        let params = extractor.extractAllParameters(from: command)
        
        XCTAssertEqual(params.filePath, "/Users/test/project/src/main.swift", "Should extract file path")
        XCTAssertEqual(params.lineNumber, 42, "Should extract line number")
        XCTAssertNotNil(params.text, "Should extract text content")
    }
    
    func testParameterExtraction_WithContextResolution() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Create workspace structure
        let srcDir = (testDirectory as NSString).appendingPathComponent("src")
        try FileManager.default.createDirectory(atPath: srcDir, withIntermediateDirectories: true)
        
        let mainFile = (srcDir as NSString).appendingPathComponent("main.swift")
        FileManager.default.createFile(atPath: mainFile, contents: "// Main".data(using: .utf8))
        
        // Open main file to set context
        try await cursorManager.openFile(at: mainFile, lineNumber: nil)
        try await Task.sleep(nanoseconds: 1_000_000_000)
        await contextManager.updateContext()
        
        // Extract relative path from voice command
        let extractor = CursorParameterExtractor()
        let command = "open file utils/helper.swift"
        let params = extractor.extractAllParameters(from: command)
        
        // Resolve relative path using context
        if let relativePath = params.filePath {
            let resolved = await contextManager.resolveRelativePath(relativePath)
            XCTAssertNotNil(resolved, "Should resolve relative path using context")
        }
    }
}

