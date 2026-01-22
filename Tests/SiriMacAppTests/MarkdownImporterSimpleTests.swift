import XCTest
import Foundation
@testable import SiriMacApp

// MARK: - Simple Markdown Importer Tests

/// Simple tests for the MarkdownImporter functionality
@MainActor
final class MarkdownImporterSimpleTests: XCTestCase {

    // MARK: - Test Properties

    var markdownImporter: MarkdownImporter!

    // MARK: - Test Setup

    override func setUp() async throws {
        try await super.setUp()
        markdownImporter = MarkdownImporter()
    }

    override func tearDown() async throws {
        markdownImporter = nil
        try await super.tearDown()
    }

    // MARK: - Basic Functionality Tests

    func testMarkdownImporterInitialization() {
        // Given & When: MarkdownImporter is initialized
        let importer = MarkdownImporter()
        
        // Then: Should be properly initialized
        XCTAssertNotNil(importer)
    }

    func testBasicTaskParsing() throws {
        // Given: Simple markdown with basic tasks
        let markdown = """
        # [ ] Task 1
        # [x] Task 2
        ## [ ] Subtask 1
        ### [x] Nested Subtask 1
        """

        // When: Parse the markdown
        let result = try markdownImporter.parseMarkdown(markdown)

        // Then: Should parse correctly
        XCTAssertEqual(result.tasks.count, 2)
        XCTAssertEqual(result.subtasks.count, 1)
        XCTAssertEqual(result.nestedSubtasks.count, 1)
        
        // Check first task
        let firstTask = result.tasks[0]
        XCTAssertEqual(firstTask.title, "Task 1")
        XCTAssertFalse(firstTask.isCompleted)
        
        // Check second task
        let secondTask = result.tasks[1]
        XCTAssertEqual(secondTask.title, "Task 2")
        XCTAssertTrue(secondTask.isCompleted)
        
        // Check subtask
        let subtask = result.subtasks[0]
        XCTAssertEqual(subtask.title, "Subtask 1")
        XCTAssertFalse(subtask.isCompleted)
        
        // Check nested subtask
        let nestedSubtask = result.nestedSubtasks[0]
        XCTAssertEqual(nestedSubtask.title, "Nested Subtask 1")
        XCTAssertTrue(nestedSubtask.isCompleted)
    }

    func testEmptyMarkdown() throws {
        // Given: Empty markdown
        let markdown = ""

        // When: Parse the markdown
        let result = try markdownImporter.parseMarkdown(markdown)

        // Then: Should return empty result
        XCTAssertEqual(result.tasks.count, 0)
        XCTAssertEqual(result.subtasks.count, 0)
        XCTAssertEqual(result.nestedSubtasks.count, 0)
    }

    func testWhitespaceOnlyMarkdown() throws {
        // Given: Markdown with only whitespace
        let markdown = "   \n  \n  "

        // When: Parse the markdown
        let result = try markdownImporter.parseMarkdown(markdown)

        // Then: Should return empty result
        XCTAssertEqual(result.tasks.count, 0)
        XCTAssertEqual(result.subtasks.count, 0)
        XCTAssertEqual(result.nestedSubtasks.count, 0)
    }

    func testInvalidMarkdownFormat() {
        // Given: Invalid markdown format
        let markdown = """
        # Invalid Task
        ## Another Invalid
        """

        // When & Then: Should throw error
        XCTAssertThrowsError(try markdownImporter.parseMarkdown(markdown)) { error in
            XCTAssertTrue(error is MarkdownImportError)
        }
    }

    func testValidMarkdownWithMixedContent() throws {
        // Given: Valid markdown with mixed content
        let markdown = """
        # [ ] Main Task
        Some description here
        ## [x] Completed Subtask
        More description
        ### [ ] Nested Task
        Final description
        """

        // When: Parse the markdown
        let result = try markdownImporter.parseMarkdown(markdown)

        // Then: Should parse correctly, ignoring non-heading lines
        XCTAssertEqual(result.tasks.count, 1)
        XCTAssertEqual(result.subtasks.count, 1)
        XCTAssertEqual(result.nestedSubtasks.count, 1)
        
        // Check main task
        let mainTask = result.tasks[0]
        XCTAssertEqual(mainTask.title, "Main Task")
        XCTAssertFalse(mainTask.isCompleted)
        
        // Check subtask
        let subtask = result.subtasks[0]
        XCTAssertEqual(subtask.title, "Completed Subtask")
        XCTAssertTrue(subtask.isCompleted)
        
        // Check nested task
        let nestedTask = result.nestedSubtasks[0]
        XCTAssertEqual(nestedTask.title, "Nested Task")
        XCTAssertFalse(nestedTask.isCompleted)
    }

    func testMarkdownExport() throws {
        // Given: Parsed markdown result
        let markdown = """
        # [ ] Task 1
        ## [x] Subtask 1
        ### [ ] Nested 1
        """

        let parseResult = try markdownImporter.parseMarkdown(markdown)

        // When: Export to markdown
        let exportedMarkdown = markdownImporter.exportTasksToMarkdown(
            includeCompleted: true,
            includeSubtasks: true,
            sortByPriority: false
        )

        // Then: Should export correctly
        XCTAssertTrue(exportedMarkdown.contains("# [ ] Task 1"))
        XCTAssertTrue(exportedMarkdown.contains("## [x] Subtask 1"))
        XCTAssertTrue(exportedMarkdown.contains("### [ ] Nested 1"))
    }

    func testMarkdownStatistics() throws {
        // Given: Markdown with mixed completion status
        let markdown = """
        # [ ] Main Task
        ## [x] Completed Subtask
        ## [ ] Pending Subtask
        ### [x] Completed Nested
        ### [ ] Pending Nested
        """

        // When: Get statistics
        let stats = markdownImporter.getMarkdownStatistics(markdown)

        // Then: Should calculate statistics correctly
        XCTAssertEqual(stats["totalTasks"] as? Int, 1)
        XCTAssertEqual(stats["totalSubtasks"] as? Int, 2)
        XCTAssertEqual(stats["totalNestedSubtasks"] as? Int, 2)
        XCTAssertEqual(stats["completedTasks"] as? Int, 0)
        XCTAssertEqual(stats["completedSubtasks"] as? Int, 1)
        XCTAssertEqual(stats["completedNestedSubtasks"] as? Int, 1)
        
        // Check completion rates
        let mainCompletionRate = stats["completionRate"] as? Double
        XCTAssertEqual(mainCompletionRate, 0.0)
        
        let subtaskCompletionRate = stats["subtaskCompletionRate"] as? Double
        XCTAssertEqual(subtaskCompletionRate, 0.5)
        
        let nestedCompletionRate = stats["nestedSubtaskCompletionRate"] as? Double
        XCTAssertEqual(nestedCompletionRate, 0.5)
    }
}

// MARK: - Note on MarkdownImportError
// MarkdownImportError is defined in SiriMacApp module - no need for duplicate definition
