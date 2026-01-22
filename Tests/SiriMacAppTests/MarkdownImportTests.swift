import XCTest
@testable import SiriMacApp

@MainActor
final class MarkdownImportTests: XCTestCase {
    var markdownImporter: MarkdownImporter!
    var taskManager: TaskManager!
    var subtaskManager: SubtaskManager!
    
    override func setUp() async throws {
        markdownImporter = MarkdownImporter()
        taskManager = TaskManager.shared
        subtaskManager = SubtaskManager.shared
        
        // Clean state for each test
        taskManager.tasks.removeAll()
        taskManager.saveTasks()
        subtaskManager.clearAllSubtasks()
    }
    
    override func tearDown() async throws {
        // Clean up after each test
        taskManager.tasks.removeAll()
        taskManager.saveTasks()
        subtaskManager.clearAllSubtasks()
    }
    
    // MARK: - MarkdownImporter Initialization Tests
    
    func testMarkdownImporter_ShouldInitializeSuccessfully() {
        // Given & When
        let importer = MarkdownImporter()
        
        // Then
        XCTAssertNotNil(importer)
    }
    
    // MARK: - Markdown Parsing Tests
    
    func testParseMarkdown_EmptyContent_ShouldReturnEmptyResult() throws {
        // Given
        let emptyMarkdown = ""
        
        // When
        let result = try markdownImporter.parseMarkdown(emptyMarkdown)
        
        // Then
        XCTAssertEqual(result.tasks.count, 0)
        XCTAssertEqual(result.subtasks.count, 0)
    }
    
    func testParseMarkdown_SingleTask_ShouldParseCorrectly() throws {
        // Given
        let markdown = """
        # [ ] Single Task
        """
        
        // When
        let result = try markdownImporter.parseMarkdown(markdown)
        
        // Then
        XCTAssertEqual(result.tasks.count, 1)
        XCTAssertEqual(result.tasks.first?.title, "Single Task")
        XCTAssertEqual(result.tasks.first?.isCompleted, false)
        XCTAssertEqual(result.subtasks.count, 0)
    }
    
    func testParseMarkdown_CompletedTask_ShouldParseCorrectly() throws {
        // Given
        let markdown = """
        # [x] Completed Task
        """
        
        // When
        let result = try markdownImporter.parseMarkdown(markdown)
        
        // Then
        XCTAssertEqual(result.tasks.count, 1)
        XCTAssertEqual(result.tasks.first?.title, "Completed Task")
        XCTAssertEqual(result.tasks.first?.isCompleted, true)
    }
    
    func testParseMarkdown_TaskWithSubtasks_ShouldParseCorrectly() throws {
        // Given
        let markdown = """
        # [ ] Main Task
        ## [ ] Subtask 1
        ## [x] Subtask 2
        """
        
        // When
        let result = try markdownImporter.parseMarkdown(markdown)
        
        // Then
        XCTAssertEqual(result.tasks.count, 1)
        XCTAssertEqual(result.tasks.first?.title, "Main Task")
        XCTAssertEqual(result.subtasks.count, 2)
        
        let subtask1 = result.subtasks.first { $0.title == "Subtask 1" }
        let subtask2 = result.subtasks.first { $0.title == "Subtask 2" }
        
        XCTAssertNotNil(subtask1)
        XCTAssertNotNil(subtask2)
        XCTAssertEqual(subtask1?.isCompleted, false)
        XCTAssertEqual(subtask2?.isCompleted, true)
    }
    
    func testParseMarkdown_ComplexHierarchy_ShouldParseCorrectly() throws {
        // Given
        let markdown = """
        # [ ] Project A
        ## [ ] Phase 1
        ### [ ] Task 1.1
        ### [x] Task 1.2
        ## [ ] Phase 2
        ### [ ] Task 2.1
        # [x] Project B
        ## [ ] Phase 3
        ### [ ] Task 3.1
        """
        
        // When
        let result = try markdownImporter.parseMarkdown(markdown)
        
        // Then
        XCTAssertEqual(result.tasks.count, 2)
        XCTAssertEqual(result.subtasks.count, 7) // 2 level 2 + 5 level 3 headings
        
        let projectA = result.tasks.first { $0.title == "Project A" }
        let projectB = result.tasks.first { $0.title == "Project B" }
        
        XCTAssertNotNil(projectA)
        XCTAssertNotNil(projectB)
        XCTAssertEqual(projectA?.isCompleted, false)
        XCTAssertEqual(projectB?.isCompleted, true)
    }
    
    func testParseMarkdown_InvalidFormat_ShouldThrowError() {
        // Given
        let invalidMarkdown = """
        # Invalid Task Format
        ## No checkbox
        """
        
        // When & Then
        XCTAssertThrowsError(try markdownImporter.parseMarkdown(invalidMarkdown)) { error in
            XCTAssertTrue(error is MarkdownImportError)
        }
    }
    
    // MARK: - Import Integration Tests
    
    func testImportMarkdown_ShouldCreateTasksAndSubtasks() throws {
        // Given
        let markdown = """
        # [ ] New Project
        ## [ ] Setup Phase
        ### [ ] Install dependencies
        ### [ ] Configure environment
        ## [ ] Development Phase
        ### [ ] Write tests
        ### [ ] Implement features
        """
        
        // When
        let importResult = try markdownImporter.importMarkdown(markdown)
        
        // Then
        XCTAssertEqual(importResult.importedTasks.count, 1)
        XCTAssertEqual(importResult.importedSubtasks.count, 6) // 2 level 2 + 4 level 3 headings
        XCTAssertEqual(taskManager.tasks.count, 1)
        
        let importedTask = taskManager.tasks.first
        XCTAssertEqual(importedTask?.title, "New Project")
        
        let subtasks = subtaskManager.getSubtasks(for: importedTask!)
        XCTAssertEqual(subtasks.count, 6) // 2 level 2 + 4 level 3 headings
    }
    
    func testImportMarkdown_WithExistingTasks_ShouldAddNewOnes() throws {
        // Given
        let existingTask = taskManager.createTask(title: "Existing Task", priority: .medium)
        let initialTaskCount = taskManager.tasks.count
        
        let markdown = """
        # [ ] New Task from Markdown
        """
        
        // When
        let importResult = try markdownImporter.importMarkdown(markdown)
        
        // Then
        XCTAssertEqual(taskManager.tasks.count, initialTaskCount + 1)
        XCTAssertEqual(importResult.importedTasks.count, 1)
        XCTAssertTrue(taskManager.tasks.contains { $0.title == "New Task from Markdown" })
        XCTAssertTrue(taskManager.tasks.contains { $0.id == existingTask.id })
    }
    
    func testImportMarkdown_ShouldPreserveTaskProperties() throws {
        // Given
        let markdown = """
        # [ ] High Priority Task
        ## [ ] Important Subtask
        """
        
        // When
        let importResult = try markdownImporter.importMarkdown(markdown)
        
        // Then
        let importedTask = importResult.importedTasks.first
        XCTAssertNotNil(importedTask)
        XCTAssertFalse(importedTask!.id.isEmpty)
        XCTAssertEqual(importedTask!.title, "High Priority Task")
        XCTAssertFalse(importedTask!.isCompleted)
        XCTAssertNotNil(importedTask!.createdAt)
        XCTAssertEqual(importedTask!.priority, .medium) // Default priority
    }
    
    // MARK: - Error Handling Tests
    
    func testParseMarkdown_MalformedCheckbox_ShouldThrowError() {
        // Given
        let malformedMarkdown = """
        # [ ] Task 1
        ## [invalid] Subtask
        """
        
        // When & Then
        XCTAssertThrowsError(try markdownImporter.parseMarkdown(malformedMarkdown)) { error in
            XCTAssertTrue(error is MarkdownImportError)
        }
    }
    
    func testParseMarkdown_UnclosedBrackets_ShouldThrowError() {
        // Given
        let unclosedMarkdown = """
        # [ Task 1
        ## [x Subtask
        """
        
        // When & Then
        XCTAssertThrowsError(try markdownImporter.parseMarkdown(unclosedMarkdown)) { error in
            XCTAssertTrue(error is MarkdownImportError)
        }
    }
    
    // MARK: - Edge Cases Tests
    
    func testParseMarkdown_TaskWithSpecialCharacters_ShouldParseCorrectly() throws {
        // Given
        let markdown = """
        # [ ] Task with special chars: @#$%^&*()
        ## [ ] Subtask with numbers: 12345
        """
        
        // When
        let result = try markdownImporter.parseMarkdown(markdown)
        
        // Then
        XCTAssertEqual(result.tasks.count, 1)
        XCTAssertEqual(result.tasks.first?.title, "Task with special chars: @#$%^&*()")
        XCTAssertEqual(result.subtasks.count, 1)
        XCTAssertEqual(result.subtasks.first?.title, "Subtask with numbers: 12345")
    }
    
    func testParseMarkdown_TaskWithNewlines_ShouldParseCorrectly() throws {
        // Given
        let markdown = """
        # [ ] Task with
        
        newlines
        ## [ ] Subtask
        """
        
        // When
        let result = try markdownImporter.parseMarkdown(markdown)
        
        // Then
        XCTAssertEqual(result.tasks.count, 1)
        XCTAssertEqual(result.tasks.first?.title, "Task with")
        XCTAssertEqual(result.subtasks.count, 1)
        XCTAssertEqual(result.subtasks.first?.title, "Subtask")
    }
    
    func testParseMarkdown_EmptyLines_ShouldBeIgnored() throws {
        // Given
        let markdown = """
        # [ ] Task 1
        
        
        ## [ ] Subtask 1
        
        ## [ ] Subtask 2
        """
        
        // When
        let result = try markdownImporter.parseMarkdown(markdown)
        
        // Then
        XCTAssertEqual(result.tasks.count, 1)
        XCTAssertEqual(result.subtasks.count, 2)
    }
    
    // MARK: - Performance Tests
    
    func testParseMarkdown_LargeDocument_ShouldCompleteWithinReasonableTime() throws {
        // Given
        var largeMarkdown = ""
        for i in 1...100 {
            largeMarkdown += "# [ ] Task \(i)\n"
            for j in 1...5 {
                largeMarkdown += "## [ ] Subtask \(i).\(j)\n"
            }
        }
        
        // When & Then
        measure {
            do {
                _ = try markdownImporter.parseMarkdown(largeMarkdown)
            } catch {
                XCTFail("Large document parsing failed: \(error)")
            }
        }
    }
    
    // MARK: - Validation Tests
    
    func testValidateMarkdown_ValidContent_ShouldReturnTrue() throws {
        // Given
        let validMarkdown = """
        # [ ] Valid Task
        ## [ ] Valid Subtask
        """
        
        // When
        let result = try markdownImporter.validateMarkdown(validMarkdown)
        
        // Then
        XCTAssertTrue(result.isValid)
    }
    
    func testValidateMarkdown_InvalidContent_ShouldReturnFalse() throws {
        // Given
        let invalidMarkdown = """
        # Invalid Task
        ## [invalid] Invalid Subtask
        """
        
        // When
        let result = try markdownImporter.validateMarkdown(invalidMarkdown)
        
        // Then
        XCTAssertFalse(result.isValid)
    }
    
    // MARK: - Export Functionality Tests
    
    func testExportTasksToMarkdown_ShouldIncludeAllTasks() throws {
        // Given
        let task1 = taskManager.createTask(title: "Task 1", priority: .high)
        _ = taskManager.createTask(title: "Task 2", priority: .medium)
        _ = subtaskManager.createSubtask(title: "Subtask 1", priority: .low, for: task1)
        
        // When
        let markdown = markdownImporter.exportTasksToMarkdown()
        
        // Then
        XCTAssertTrue(markdown.contains("Task 1"))
        XCTAssertTrue(markdown.contains("Task 2"))
        XCTAssertTrue(markdown.contains("Subtask 1"))
        XCTAssertTrue(markdown.contains("# [ ] Task 1"))
        XCTAssertTrue(markdown.contains("## [ ] Subtask 1"))
    }
    
    func testExportTasksToMarkdown_WithCustomOptions_ShouldRespectSettings() throws {
        // Given
        let task1 = taskManager.createTask(title: "Task 1", priority: .high)
        _ = taskManager.createTask(title: "Task 2", priority: .low)
        _ = subtaskManager.createSubtask(title: "Subtask 1", priority: .medium, for: task1)
        
        // Mark one task as completed
        taskManager.toggleTaskCompletion(task1)
        
        // Get the updated task reference from the manager
        let updatedTask1 = taskManager.tasks.first { $0.id == task1.id }!
        
        // Verify the task is actually completed
        XCTAssertTrue(updatedTask1.isCompleted, "Task 1 should be completed")
        
        // When
        let markdownWithoutCompleted = markdownImporter.exportTasksToMarkdown(
            includeCompleted: false,
            includeSubtasks: true,
            sortByPriority: true
        )
        
        let markdownWithoutSubtasks = markdownImporter.exportTasksToMarkdown(
            includeCompleted: true,
            includeSubtasks: false,
            sortByPriority: false
        )
        
        // Debug output
        print("Markdown without completed: \(markdownWithoutCompleted)")
        print("Task 1 completed: \(updatedTask1.isCompleted)")
        print("All tasks: \(taskManager.tasks.map { "\($0.title): \($0.isCompleted)" })")
        
        // Then
        XCTAssertFalse(markdownWithoutCompleted.contains("Task 1"), "Completed task should be excluded") // Completed task excluded
        XCTAssertTrue(markdownWithoutCompleted.contains("Task 2")) // Incomplete task included
        XCTAssertTrue(markdownWithoutCompleted.contains("Subtask 1")) // Subtasks included
        
        XCTAssertTrue(markdownWithoutSubtasks.contains("Task 1")) // Completed task included
        XCTAssertTrue(markdownWithoutSubtasks.contains("Task 2")) // Incomplete task included
        XCTAssertFalse(markdownWithoutSubtasks.contains("Subtask 1")) // Subtasks excluded
    }
    
    // MARK: - Statistics Tests
    
    func testGetMarkdownStatistics_ShouldReturnCorrectCounts() throws {
        // Given
        let markdown = """
        # [ ] Project A
        ## [ ] Phase 1
        ### [x] Task 1.1
        ### [ ] Task 1.2
        # [x] Project B
        ## [ ] Phase 2
        """
        
        // When
        let stats = markdownImporter.getMarkdownStatistics(markdown)
        
        // Then
        XCTAssertEqual(stats["totalTasks"] as? Int, 2)
        XCTAssertEqual(stats["totalSubtasks"] as? Int, 4) // 2 level 2 + 2 level 3 headings
        XCTAssertEqual(stats["completedTasks"] as? Int, 1)
        XCTAssertEqual(stats["completedSubtasks"] as? Int, 1)
        
        let completionRate = stats["completionRate"] as? Double
        XCTAssertNotNil(completionRate)
        XCTAssertEqual(completionRate!, 0.5, accuracy: 0.01)
        
        let subtaskCompletionRate = stats["subtaskCompletionRate"] as? Double
        XCTAssertNotNil(subtaskCompletionRate)
        XCTAssertEqual(subtaskCompletionRate!, 1.0/4.0, accuracy: 0.01) // 1 completed out of 4 total
    }
    
    func testGetMarkdownStatistics_EmptyContent_ShouldReturnZeroCounts() throws {
        // Given
        let markdown = ""
        
        // When
        let stats = markdownImporter.getMarkdownStatistics(markdown)
        
        // Then
        XCTAssertEqual(stats["totalTasks"] as? Int, 0)
        XCTAssertEqual(stats["totalSubtasks"] as? Int, 0)
        XCTAssertEqual(stats["completedTasks"] as? Int, 0)
        XCTAssertEqual(stats["completedSubtasks"] as? Int, 0)
        XCTAssertEqual(stats["completionRate"] as? Double, 0.0)
        XCTAssertEqual(stats["subtaskCompletionRate"] as? Double, 0.0)
    }
    
    // MARK: - File Import Tests
    
    func testImportMarkdownFromFile_ShouldImportCorrectly() throws {
        // Given
        let tempDir = FileManager.default.temporaryDirectory
        let tempFile = tempDir.appendingPathComponent("test_tasks.md")
        let markdownContent = """
        # [ ] Test Task
        ## [ ] Test Subtask
        """
        
        try markdownContent.write(to: tempFile, atomically: true, encoding: .utf8)
        defer { try? FileManager.default.removeItem(at: tempFile) }
        
        // When
        let result = try markdownImporter.importMarkdownFromFile(tempFile)
        
        // Then
        XCTAssertEqual(result.importedTasks.count, 1)
        XCTAssertEqual(result.importedSubtasks.count, 1)
        XCTAssertEqual(result.importedTasks.first?.title, "Test Task")
        XCTAssertEqual(result.importedSubtasks.first?.title, "Test Subtask")
    }
    
    func testImportMarkdownFromFile_InvalidFile_ShouldThrowError() {
        // Given
        let invalidFile = URL(fileURLWithPath: "/nonexistent/file.md")
        
        // When & Then
        XCTAssertThrowsError(try markdownImporter.importMarkdownFromFile(invalidFile)) { error in
            // Should throw a file system error, not our custom error
            XCTAssertFalse(error is MarkdownImportError)
        }
    }
}
