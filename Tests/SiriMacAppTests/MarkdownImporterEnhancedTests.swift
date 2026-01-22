import XCTest
import SwiftUI
@testable import SiriMacApp

// MARK: - Enhanced Markdown Importer Tests

/// Tests for the enhanced markdown import functionality
@MainActor
final class MarkdownImporterEnhancedTests: XCTestCase {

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

    // MARK: - Enhanced Task Format Tests

    func testParseEnhancedTaskFormat() async throws {
        // Given: Enhanced task format with status indicators
        let markdown = """
        # [ ] 1. Large File Refactoring
        ## [x] 1.1 ContentView.swift Refactoring (1526 lines) ✅ **COMPLETED**
        ### [x] 1.1.1 Extract task list view component ✅ **COMPLETED**
        - **Status**: ✅ Successfully extracted and tested
        - **Component**: `TaskListViewComponent.swift`
        - **Tests**: 11/11 passing
        - **TDD Cycle**: Red-Green-Refactor ✅
        ### [ ] 1.1.2 Extract task details view component
        - **Status**: 🔄 In Progress
        - **Component**: `TaskDetailsViewComponent.swift`
        """

        // When: Parse the enhanced markdown
        let result = try await markdownImporter.parseEnhancedMarkdown(markdown)

        // Then: Should parse correctly
        XCTAssertEqual(result.tasks.count, 1)
        XCTAssertEqual(result.subtasks.count, 2)
        XCTAssertEqual(result.nestedSubtasks.count, 2)
        
        // Check main task
        let mainTask = result.tasks.first
        XCTAssertEqual(mainTask?.title, "1. Large File Refactoring")
        XCTAssertFalse(mainTask?.isCompleted ?? true)
        
        // Check subtask
        let subtask = result.subtasks.first
        XCTAssertEqual(subtask?.title, "1.1 ContentView.swift Refactoring (1526 lines)")
        XCTAssertTrue(subtask?.isCompleted ?? false)
        XCTAssertEqual(subtask?.status, "✅ **COMPLETED**")
        
        // Check nested subtask
        let nestedSubtask = result.nestedSubtasks.first
        XCTAssertEqual(nestedSubtask?.title, "1.1.1 Extract task list view component")
        XCTAssertTrue(nestedSubtask?.isCompleted ?? false)
        XCTAssertEqual(nestedSubtask?.status, "✅ **COMPLETED**")
    }

    func testParseTaskWithMetadata() async throws {
        // Given: Task with detailed metadata
        let markdown = """
        ### [x] 1.1.1 Extract task list view component ✅ **COMPLETED**
        - **Status**: ✅ Successfully extracted and tested
        - **Component**: `TaskListViewComponent.swift`
        - **Tests**: 11/11 passing
        - **TDD Cycle**: Red-Green-Refactor ✅
        - **Files Created**: 
          - `Sources/SiriMacApp/Views/TaskListViewComponent.swift`
          - `Tests/SiriMacAppTests/TaskListViewComponentTests.swift`
        """

        // When: Parse the markdown
        let result = try await markdownImporter.parseEnhancedMarkdown(markdown)

        // Then: Should extract metadata correctly
        XCTAssertEqual(result.nestedSubtasks.count, 1)
        
        let task = result.nestedSubtasks.first
        XCTAssertEqual(task?.title, "1.1.1 Extract task list view component")
        XCTAssertTrue(task?.isCompleted ?? false)
        XCTAssertEqual(task?.status, "✅ **COMPLETED**")
        
        // Check metadata
        XCTAssertEqual(task?.metadata["Status"], "✅ Successfully extracted and tested")
        XCTAssertEqual(task?.metadata["Component"], "`TaskListViewComponent.swift`")
        XCTAssertEqual(task?.metadata["Tests"], "11/11 passing")
        XCTAssertEqual(task?.metadata["TDD Cycle"], "Red-Green-Refactor ✅")
    }

    func testParseProgressIndicators() async throws {
        // Given: Tasks with various progress indicators
        let markdown = """
        # [ ] 1. Large File Refactoring
        ## [x] 1.1 ContentView.swift Refactoring ✅ **COMPLETED**
        ## [ ] 1.2 GlobalAccessibilityManager.swift Refactoring 🔄 **IN PROGRESS**
        ## [ ] 1.3 AIManager.swift Refactoring ⏳ **PENDING**
        ## [ ] 1.4 ConfigurationManager.swift Refactoring ❌ **BLOCKED**
        """

        // When: Parse the markdown
        let result = try await markdownImporter.parseEnhancedMarkdown(markdown)

        // Then: Should parse progress indicators correctly
        XCTAssertEqual(result.tasks.count, 1)
        XCTAssertEqual(result.subtasks.count, 4)
        
        let completedSubtask = result.subtasks[0]
        XCTAssertTrue(completedSubtask.isCompleted)
        XCTAssertEqual(completedSubtask.status, "✅ **COMPLETED**")
        
        let inProgressSubtask = result.subtasks[1]
        XCTAssertFalse(inProgressSubtask.isCompleted)
        XCTAssertEqual(inProgressSubtask.status, "🔄 **IN PROGRESS**")
        
        let pendingSubtask = result.subtasks[2]
        XCTAssertFalse(pendingSubtask.isCompleted)
        XCTAssertEqual(pendingSubtask.status, "⏳ **PENDING**")
        
        let blockedSubtask = result.subtasks[3]
        XCTAssertFalse(blockedSubtask.isCompleted)
        XCTAssertEqual(blockedSubtask.status, "❌ **BLOCKED**")
    }

    func testParseComplexHierarchy() async throws {
        // Given: Complex hierarchical structure
        let markdown = """
        # [ ] 1. Large File Refactoring
        ## [x] 1.1 ContentView.swift Refactoring ✅ **COMPLETED**
        ### [x] 1.1.1 Extract task list view component ✅ **COMPLETED**
        ### [x] 1.1.2 Extract task details view component ✅ **COMPLETED**
        ### [x] 1.1.3 Extract settings view component ✅ **COMPLETED**
        ## [ ] 1.2 GlobalAccessibilityManager.swift Refactoring 🔄 **IN PROGRESS**
        ### [x] 1.2.1 Extract accessibility permission manager ✅ **COMPLETED**
        ### [x] 1.2.2 Extract accessibility compliance manager ✅ **COMPLETED**
        ### [ ] 1.2.3 Extract accessibility enhancement manager 🔄 **IN PROGRESS**
        """

        // When: Parse the markdown
        let result = try await markdownImporter.parseEnhancedMarkdown(markdown)

        // Then: Should handle complex hierarchy correctly
        XCTAssertEqual(result.tasks.count, 1)
        XCTAssertEqual(result.subtasks.count, 2)
        XCTAssertEqual(result.nestedSubtasks.count, 7)
        
        // Check completion counts
        let completedSubtasks = result.subtasks.filter { $0.isCompleted }
        XCTAssertEqual(completedSubtasks.count, 1)
        
        let completedNestedSubtasks = result.nestedSubtasks.filter { $0.isCompleted }
        XCTAssertEqual(completedNestedSubtasks.count, 6)
    }

    func testParseStatusWithEmojis() async throws {
        // Given: Tasks with emoji status indicators
        let markdown = """
        ### [x] 1.1.1 Extract task list view component ✅ **COMPLETED**
        ### [ ] 1.1.2 Extract task details view component 🔄 **IN PROGRESS**
        ### [ ] 1.1.3 Extract settings view component ⏳ **PENDING**
        ### [ ] 1.1.4 Extract navigation component ❌ **BLOCKED**
        """

        // When: Parse the markdown
        let result = try await markdownImporter.parseEnhancedMarkdown(markdown)

        // Then: Should parse emoji status correctly
        XCTAssertEqual(result.nestedSubtasks.count, 4)
        
        let completed = result.nestedSubtasks[0]
        XCTAssertTrue(completed.isCompleted)
        XCTAssertEqual(completed.status, "✅ **COMPLETED**")
        
        let inProgress = result.nestedSubtasks[1]
        XCTAssertFalse(inProgress.isCompleted)
        XCTAssertEqual(inProgress.status, "🔄 **IN PROGRESS**")
        
        let pending = result.nestedSubtasks[2]
        XCTAssertFalse(pending.isCompleted)
        XCTAssertEqual(pending.status, "⏳ **PENDING**")
        
        let blocked = result.nestedSubtasks[3]
        XCTAssertFalse(blocked.isCompleted)
        XCTAssertEqual(blocked.status, "❌ **BLOCKED**")
    }

    func testParseMetadataWithSpecialCharacters() async throws {
        // Given: Task with special characters in metadata
        let markdown = """
        ### [x] 1.1.1 Extract task list view component ✅ **COMPLETED**
        - **Status**: ✅ Successfully extracted and tested
        - **Component**: `TaskListViewComponent.swift`
        - **Tests**: 11/11 passing
        - **TDD Cycle**: Red-Green-Refactor ✅
        - **Files Created**: 
          - `Sources/SiriMacApp/Views/TaskListViewComponent.swift`
          - `Tests/SiriMacAppTests/TaskListViewComponentTests.swift`
        - **Integration**: ✅ Successfully integrated with ContentView.swift
        - **Lines Extracted**: ~25 lines from ContentView.swift
        """

        // When: Parse the markdown
        let result = try await markdownImporter.parseEnhancedMarkdown(markdown)

        // Then: Should handle special characters correctly
        XCTAssertEqual(result.nestedSubtasks.count, 1)
        
        let task = result.nestedSubtasks.first
        XCTAssertEqual(task?.metadata["Component"], "`TaskListViewComponent.swift`")
        XCTAssertEqual(task?.metadata["Tests"], "11/11 passing")
        XCTAssertEqual(task?.metadata["Lines Extracted"], "~25 lines from ContentView.swift")
    }

    func testParseEmptyOrInvalidContent() async throws {
        // Given: Empty or invalid content
        let emptyMarkdown = ""
        let invalidMarkdown = "This is not a valid task format"
        let partialMarkdown = "# [ ] Incomplete task"

        // When & Then: Should handle gracefully
        do {
            let emptyResult = try await markdownImporter.parseEnhancedMarkdown(emptyMarkdown)
            XCTAssertEqual(emptyResult.tasks.count, 0)
            XCTAssertEqual(emptyResult.subtasks.count, 0)
            XCTAssertEqual(emptyResult.nestedSubtasks.count, 0)
        } catch {
            XCTFail("Should not throw error for empty content: \(error)")
        }
        
        do {
            let invalidResult = try await markdownImporter.parseEnhancedMarkdown(invalidMarkdown)
            XCTAssertEqual(invalidResult.tasks.count, 0)
            XCTAssertEqual(invalidResult.subtasks.count, 0)
            XCTAssertEqual(invalidResult.nestedSubtasks.count, 0)
        } catch {
            XCTFail("Should not throw error for invalid content: \(error)")
        }
        
        do {
            let partialResult = try await markdownImporter.parseEnhancedMarkdown(partialMarkdown)
            XCTAssertEqual(partialResult.tasks.count, 1)
            XCTAssertEqual(partialResult.subtasks.count, 0)
            XCTAssertEqual(partialResult.nestedSubtasks.count, 0)
        } catch {
            XCTFail("Should not throw error for partial content: \(error)")
        }
    }

    func testExportEnhancedMarkdown() async throws {
        // Given: Parsed task data
        let markdown = """
        # [ ] 1. Large File Refactoring
        ## [x] 1.1 ContentView.swift Refactoring ✅ **COMPLETED**
        ### [x] 1.1.1 Extract task list view component ✅ **COMPLETED**
        - **Status**: ✅ Successfully extracted and tested
        - **Component**: `TaskListViewComponent.swift`
        """

        // When: Parse and then export
        let parseResult = try await markdownImporter.parseEnhancedMarkdown(markdown)
        let exportedMarkdown = markdownImporter.exportEnhancedMarkdown(parseResult)

        // Then: Should export in enhanced format
        XCTAssertTrue(exportedMarkdown.contains("# [ ] 1. Large File Refactoring"))
        XCTAssertTrue(exportedMarkdown.contains("## [x] 1.1 ContentView.swift Refactoring ✅ **COMPLETED**"))
        XCTAssertTrue(exportedMarkdown.contains("### [x] 1.1.1 Extract task list view component ✅ **COMPLETED**"))
        XCTAssertTrue(exportedMarkdown.contains("- **Status**: ✅ Successfully extracted and tested"))
        XCTAssertTrue(exportedMarkdown.contains("- **Component**: `TaskListViewComponent.swift`"))
    }
}

// MARK: - Enhanced Markdown Data Models

struct EnhancedMarkdownParseResult {
    let tasks: [EnhancedParsedTask]
    let subtasks: [EnhancedParsedSubtask]
    let nestedSubtasks: [EnhancedParsedNestedSubtask]
}

struct EnhancedParsedTask {
    let title: String
    let isCompleted: Bool
    let status: String?
    let metadata: [String: String]
}

struct EnhancedParsedSubtask {
    let title: String
    let isCompleted: Bool
    let status: String?
    let metadata: [String: String]
}

struct EnhancedParsedNestedSubtask {
    let title: String
    let isCompleted: Bool
    let status: String?
    let metadata: [String: String]
}
