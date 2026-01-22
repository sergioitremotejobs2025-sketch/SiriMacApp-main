import XCTest
@testable import SiriMacApp

@MainActor
class MarkdownImportButtonTests: XCTestCase {
    
    var markdownImporter: MarkdownImporter!
    var taskManager: TaskManager!
    var subtaskManager: SubtaskManager!
    
    override func setUp() async throws {
        markdownImporter = MarkdownImporter()
        taskManager = TaskManager.shared
        subtaskManager = SubtaskManager.shared
        
        // Clear existing tasks for clean test state
        taskManager.tasks.removeAll()
    }
    
    override func tearDown() async throws {
        // Clean up after tests
        taskManager.tasks.removeAll()
    }
    
    // MARK: - Test: Import Button Should Import Valid Markdown
    
    func testImportButtonShouldImportValidMarkdown() async throws {
        // Given: Valid markdown content
        let markdownContent = """
        # [ ] Test Task 1
        ## [ ] Test Subtask 1
        # [x] Test Task 2 (Completed)
        """
        
        // When: Parsing the markdown
        let parseResult = try markdownImporter.parseMarkdown(markdownContent)
        
        // Then: Should parse successfully
        XCTAssertNotNil(parseResult, "Markdown should parse successfully")
        XCTAssertEqual(parseResult.tasks.count, 2, "Should have 2 tasks")
        XCTAssertEqual(parseResult.subtasks.count, 1, "Should have 1 subtask")
        
        // When: Importing the parsed content
        let importResult = try markdownImporter.importMarkdown(markdownContent)
        
        // Then: Should import successfully
        XCTAssertNotNil(importResult, "Import should succeed")
        XCTAssertEqual(importResult.importedTasks.count, 2, "Should import 2 tasks")
        XCTAssertEqual(importResult.importedSubtasks.count, 1, "Should import 1 subtask")
        
        // Verify tasks are in the task manager
        XCTAssertEqual(taskManager.tasks.count, 2, "Task manager should have 2 tasks")
        
        // Verify first task is not completed
        let firstTask = taskManager.tasks.first
        XCTAssertNotNil(firstTask, "First task should exist")
        XCTAssertFalse(firstTask?.isCompleted ?? true, "First task should not be completed")
        XCTAssertEqual(firstTask?.title, "Test Task 1", "First task should have correct title")
        
        // Verify second task is completed
        let secondTask = taskManager.tasks.last
        XCTAssertNotNil(secondTask, "Second task should exist")
        XCTAssertTrue(secondTask?.isCompleted ?? false, "Second task should be completed")
        XCTAssertEqual(secondTask?.title, "Test Task 2 (Completed)", "Second task should have correct title")
        
        // Verify subtask is associated with first task
        let subtasks = subtaskManager.getSubtasks(for: firstTask!)
        XCTAssertEqual(subtasks.count, 1, "Should have 1 subtask for first task")
        XCTAssertEqual(subtasks.first?.title, "Test Subtask 1", "Subtask should have correct title")
    }
    
    // MARK: - Test: Import Button Should Handle Invalid Markdown
    
    func testImportButtonShouldHandleInvalidMarkdown() async throws {
        // Given: Invalid markdown content
        let invalidMarkdown = """
        This is not valid markdown
        No task markers
        Just plain text
        """
        
        // When & Then: Should throw error when parsing
        do {
            _ = try markdownImporter.parseMarkdown(invalidMarkdown)
            XCTFail("Should throw error for invalid markdown")
        } catch {
            // Expected to throw an error
        }
        
        // When & Then: Should throw error when validating
        do {
            _ = try markdownImporter.validateMarkdown(invalidMarkdown)
            XCTFail("Should throw error when validating invalid markdown")
        } catch {
            // Expected to throw an error
        }
    }
    
    // MARK: - Test: Import Button Should Handle Empty Content
    
    func testImportButtonShouldHandleEmptyContent() async throws {
        // Given: Empty markdown content
        let emptyMarkdown = ""
        
        // When & Then: Should handle empty content gracefully
        do {
            _ = try markdownImporter.parseMarkdown(emptyMarkdown)
            XCTFail("Should throw error for empty markdown")
        } catch {
            // Expected to throw an error
        }
    }
}
