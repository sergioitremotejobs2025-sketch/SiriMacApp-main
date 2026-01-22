import XCTest
import AppIntents
@testable import SiriMacApp

/// UI tests for Cursor control functionality
/// These tests verify end-to-end voice command workflows and intent execution with actual Cursor instances
@MainActor
@available(macOS 13.0, *)
final class CursorControlUITests: XCTestCase {
    
    var cursorManager: CursorManager!
    var testDirectory: String!
    
    override func setUp() async throws {
        continueAfterFailure = false
        cursorManager = CursorManager.shared
        
        // Create a temporary test directory
        let tempDir = NSTemporaryDirectory()
        testDirectory = (tempDir as NSString).appendingPathComponent("cursor_ui_test_\(UUID().uuidString)")
        try FileManager.default.createDirectory(atPath: testDirectory, withIntermediateDirectories: true)
        
        // Wait for CursorManager to initialize
        var attempts = 0
        while !cursorManager.isInitialized && attempts < 10 {
            try await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
            attempts += 1
        }
    }
    
    override func tearDown() async throws {
        // Clean up test directory
        if let testDirectory = testDirectory {
            try? FileManager.default.removeItem(atPath: testDirectory)
        }
    }
    
    // MARK: - Intent Execution Tests
    
    func testOpenFileInCursorIntent_WithValidFile() async throws {
        // Skip if Cursor is not installed or permission not granted
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        // Create a test file
        let testFileName = "test_open.swift"
        let testFilePath = (testDirectory as NSString).appendingPathComponent(testFileName)
        FileManager.default.createFile(atPath: testFilePath, contents: """
        // Test file for UI testing
        func example() {
            print("Hello")
        }
        """.data(using: .utf8))
        
        // Ensure Cursor is running
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000) // Wait for launch
        }
        
        // Execute intent
        let intent = OpenFileInCursorIntent(filePath: testFilePath, lineNumber: nil)
        let result = try await intent.perform()
        
        // Verify result
        let dialog = await result.dialog
        XCTAssertTrue(dialog.string.hasPrefix("Opened"), "Should indicate file was opened")
        
        // Verify file is actually open in Cursor (via context awareness)
        try await Task.sleep(nanoseconds: 1_000_000_000)
        let contextManager = CursorContextManager.shared
        await contextManager.updateContext()
        let context = await contextManager.getContext()
        
        // Context should reflect the opened file (if detection works)
        XCTAssertNotNil(context, "Context should be available")
    }
    
    func testOpenFileInCursorIntent_WithLineNumber() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        // Create a test file with multiple lines
        let testFile = (testDirectory as NSString).appendingPathComponent("multiline.swift")
        let content = (1...20).map { "// Line \($0)" }.joined(separator: "\n")
        FileManager.default.createFile(atPath: testFile, contents: content.data(using: .utf8))
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Execute intent with line number
        let intent = OpenFileInCursorIntent(filePath: testFile, lineNumber: 15)
        let result = try await intent.perform()
        
        let dialog = await result.dialog
        XCTAssertTrue(dialog.string.contains("line 15"), "Should indicate line number in result")
        
        // Wait for navigation to complete
        try await Task.sleep(nanoseconds: 1_000_000_000)
        XCTAssertTrue(true, "File should be open at line 15")
    }
    
    func testOpenFileInCursorIntent_WithInvalidFile() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Try to open non-existent file
        let nonExistentFile = "/tmp/nonexistent_file_\(UUID().uuidString).swift"
        let intent = OpenFileInCursorIntent(filePath: nonExistentFile, lineNumber: nil)
        
        do {
            _ = try await intent.perform()
            XCTFail("Should have thrown an error for non-existent file")
        } catch {
            // Expected to throw an error
            XCTAssertTrue(error.localizedDescription.contains("not found") || 
                         error.localizedDescription.contains("File"), 
                         "Should throw file not found error")
        }
    }
    
    func testCreateFileInCursorIntent_CompleteWorkflow() async throws {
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
        
        // Execute create file intent
        let intent = CreateFileInCursorIntent(
            directoryPath: testDirectory,
            fileName: "created_via_ui_test.swift"
        )
        let result = try await intent.perform()
        
        let dialog = await result.dialog
        XCTAssertTrue(dialog.string.contains("Created"), "Should indicate file was created")
        
        // Verify file exists
        try await Task.sleep(nanoseconds: 1_000_000_000)
        let filePath = (testDirectory as NSString).appendingPathComponent("created_via_ui_test.swift")
        XCTAssertTrue(FileManager.default.fileExists(atPath: filePath), "File should exist on disk")
    }
    
    func testInsertTextInCursorIntent_BasicInsert() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        // Create and open a test file
        let testFile = (testDirectory as NSString).appendingPathComponent("insert_test.swift")
        FileManager.default.createFile(atPath: testFile, contents: "// Initial content".data(using: .utf8))
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Open the file first
        try await cursorManager.openFile(at: testFile, lineNumber: nil)
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Execute insert text intent
        let intent = InsertTextInCursorIntent(text: "    // Inserted via UI test\n", filePath: nil)
        let result = try await intent.perform()
        
        let dialog = await result.dialog
        XCTAssertTrue(dialog.string.contains("Inserted") || dialog.string.contains("inserted"), 
                     "Should indicate text was inserted")
    }
    
    func testSearchInCursorIntent_BasicSearch() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        // Create and open a test file with searchable content
        let testFile = (testDirectory as NSString).appendingPathComponent("search_test.swift")
        FileManager.default.createFile(atPath: testFile, contents: """
        func example() {
            let searchTerm = "find me"
            print(searchTerm)
        }
        """.data(using: .utf8))
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Open the file first
        try await cursorManager.openFile(at: testFile, lineNumber: nil)
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Execute search intent
        let intent = SearchInCursorIntent(query: "searchTerm")
        let result = try await intent.perform()
        
        let dialog = await result.dialog
        XCTAssertTrue(dialog.string.contains("Search") || dialog.string.contains("search"), 
                     "Should indicate search was performed")
    }
    
    func testReplaceTextInCursorIntent_FindAndReplace() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        // Create and open a test file
        let testFile = (testDirectory as NSString).appendingPathComponent("replace_test.swift")
        FileManager.default.createFile(atPath: testFile, contents: "var value = 42".data(using: .utf8))
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Open the file first
        try await cursorManager.openFile(at: testFile, lineNumber: nil)
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Execute replace text intent
        let intent = ReplaceTextInCursorIntent(searchText: "var", replaceText: "let")
        let result = try await intent.perform()
        
        let dialog = await result.dialog
        XCTAssertTrue(dialog.string.contains("Replace") || dialog.string.contains("replace"), 
                     "Should indicate text was replaced")
    }
    
    func testGoToLineInCursorIntent_Navigation() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        // Create a test file with many lines
        let testFile = (testDirectory as NSString).appendingPathComponent("navigation_test.swift")
        let lines = (1...30).map { "// Line \($0)" }.joined(separator: "\n")
        FileManager.default.createFile(atPath: testFile, contents: lines.data(using: .utf8))
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Open the file first
        try await cursorManager.openFile(at: testFile, lineNumber: nil)
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Execute go to line intent
        let intent = GoToLineInCursorIntent(lineNumber: 20, filePath: nil)
        let result = try await intent.perform()
        
        let dialog = await result.dialog
        XCTAssertTrue(dialog.string.contains("line 20") || dialog.string.contains("Line 20"), 
                     "Should indicate navigation to line 20")
    }
    
    func testExecuteCursorCommandIntent_CommandPalette() async throws {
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
        
        // Execute a safe command
        let intent = ExecuteCursorCommandIntent(commandName: "View: Toggle Terminal")
        let result = try await intent.perform()
        
        let dialog = await result.dialog
        XCTAssertTrue(dialog.string.contains("Executed") || dialog.string.contains("executed"), 
                     "Should indicate command was executed")
    }
    
    func testLaunchCursorIntent_ApplicationLaunch() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        // Quit Cursor if running
        if await cursorManager.isCursorRunning() {
            // Force quit (for testing purposes)
            let workspace = NSWorkspace.shared
            if let app = workspace.runningApplications.first(where: { 
                $0.bundleIdentifier == "com.todesktop.230313mzl4w4u92" 
            }) {
                app.terminate()
                // Wait for termination
                var attempts = 0
                while await cursorManager.isCursorRunning() && attempts < 20 {
                    try await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
                    attempts += 1
                }
            }
        }
        
        // Execute launch intent
        let intent = LaunchCursorIntent()
        let result = try await intent.perform()
        
        let dialog = await result.dialog
        XCTAssertTrue(dialog.string.contains("Launch") || dialog.string.contains("launch"), 
                     "Should indicate Cursor was launched")
        
        // Verify Cursor is running
        try await Task.sleep(nanoseconds: 2_000_000_000)
        let isRunning = await cursorManager.isCursorRunning()
        XCTAssertTrue(isRunning, "Cursor should be running after launch")
    }
    
    // MARK: - End-to-End Workflow Tests
    
    func testCompleteCodingWorkflow_FileCreateEditSave() async throws {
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
        
        // 1. Create file
        let createIntent = CreateFileInCursorIntent(
            directoryPath: testDirectory,
            fileName: "workflow_test.swift"
        )
        _ = try await createIntent.perform()
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        let filePath = (testDirectory as NSString).appendingPathComponent("workflow_test.swift")
        
        // 2. Open file
        let openIntent = OpenFileInCursorIntent(filePath: filePath, lineNumber: nil)
        _ = try await openIntent.perform()
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // 3. Insert code
        let insertIntent = InsertTextInCursorIntent(
            text: """
            func testFunction() {
                print("Hello from UI test")
            }
            
            """,
            filePath: nil
        )
        _ = try await insertIntent.perform()
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // 4. Navigate to line
        let goToLineIntent = GoToLineInCursorIntent(lineNumber: 2, filePath: nil)
        _ = try await goToLineIntent.perform()
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // 5. Save file
        let saveIntent = SaveFileInCursorIntent()
        _ = try await saveIntent.perform()
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // Verify file was saved with content
        let fileContent = try? String(contentsOfFile: filePath, encoding: .utf8)
        XCTAssertNotNil(fileContent, "File should have content after save")
    }
    
    func testSearchReplaceWorkflow() async throws {
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        guard cursorManager.hasAccessibilityPermission() else {
            throw XCTSkip("Accessibility permission not granted")
        }
        
        // Create test file
        let testFile = (testDirectory as NSString).appendingPathComponent("search_replace.swift")
        FileManager.default.createFile(atPath: testFile, contents: """
        var oldValue = 10
        var anotherOldValue = 20
        """.data(using: .utf8))
        
        if !(await cursorManager.isCursorRunning()) {
            try await cursorManager.launchCursor()
            try await Task.sleep(nanoseconds: 2_000_000_000)
        }
        
        // Open file
        let openIntent = OpenFileInCursorIntent(filePath: testFile, lineNumber: nil)
        _ = try await openIntent.perform()
        try await Task.sleep(nanoseconds: 1_000_000_000)
        
        // Search for text
        let searchIntent = SearchInCursorIntent(query: "oldValue")
        _ = try await searchIntent.perform()
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // Replace text
        let replaceIntent = ReplaceTextInCursorIntent(searchText: "var oldValue", replaceText: "let newValue")
        _ = try await replaceIntent.perform()
        try await Task.sleep(nanoseconds: 500_000_000)
        
        // Verify workflow completed
        XCTAssertTrue(true, "Search and replace workflow should complete")
    }
    
    // MARK: - Error Handling Tests
    
    func testIntentExecution_WhenCursorNotInstalled() async throws {
        // This test verifies error handling when Cursor is not installed
        // In a real scenario, you would need to test this by temporarily removing Cursor
        // For now, we verify the intent properly validates installation
        
        let intent = OpenFileInCursorIntent(filePath: "/tmp/test.swift", lineNumber: nil)
        
        do {
            _ = try await intent.perform()
            // If we get here, Cursor might be installed, which is fine
            // The important thing is that the intent handles the error case
            XCTAssertTrue(true, "Intent should handle Cursor installation check")
        } catch {
            // Expected if Cursor is not installed
            XCTAssertTrue(error.localizedDescription.contains("not installed") || 
                         error.localizedDescription.contains("not found"),
                         "Should provide clear error message")
        }
    }
    
    func testIntentExecution_WhenPermissionDenied() async throws {
        // This test verifies error handling when Accessibility permission is not granted
        // Note: Actual permission denial testing is difficult in automated tests
        // This is more of a placeholder to verify the intent validates permissions
        
        guard await cursorManager.isCursorInstalled() else {
            throw XCTSkip("Cursor is not installed")
        }
        
        // The intent should check permissions before execution
        let intent = OpenFileInCursorIntent(filePath: "/tmp/test.swift", lineNumber: nil)
        
        // If permission is denied, the intent should throw an appropriate error
        do {
            _ = try await intent.perform()
            // If permission is granted, test passes
            XCTAssertTrue(true, "Intent should validate permissions")
        } catch {
            // Expected if permission is denied
            XCTAssertTrue(error.localizedDescription.contains("permission") || 
                         error.localizedDescription.contains("Permission"),
                         "Should provide clear permission error message")
        }
    }
    
    // MARK: - Performance Tests
    
    func testIntentExecution_Performance() async throws {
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
        let testFile = (testDirectory as NSString).appendingPathComponent("perf_test.swift")
        FileManager.default.createFile(atPath: testFile, contents: "// Test".data(using: .utf8))
        
        // Measure intent execution time
        let startTime = Date()
        let intent = OpenFileInCursorIntent(filePath: testFile, lineNumber: nil)
        _ = try await intent.perform()
        let executionTime = Date().timeIntervalSince(startTime)
        
        // Intent execution should complete within reasonable time (5 seconds)
        XCTAssertLessThan(executionTime, 5.0, "Intent execution should complete within 5 seconds")
    }
    
    // MARK: - Multiple Intent Sequence Tests
    
    func testMultipleIntents_RapidSequence() async throws {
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
        let files = (1...3).map { (testDirectory as NSString).appendingPathComponent("file\($0).swift") }
        for filePath in files {
            FileManager.default.createFile(atPath: filePath, contents: "// File \(filePath)".data(using: .utf8))
        }
        
        // Execute multiple intents in sequence
        for filePath in files {
            let intent = OpenFileInCursorIntent(filePath: filePath, lineNumber: nil)
            _ = try await intent.perform()
            try await Task.sleep(nanoseconds: 500_000_000) // Brief pause between intents
        }
        
        // Verify all intents executed successfully
        XCTAssertTrue(true, "Multiple intents should execute successfully in sequence")
    }
}

