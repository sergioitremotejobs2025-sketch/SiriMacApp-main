import XCTest
@testable import SiriMacApp

@MainActor
class MarkdownNestedSubtasksTests: XCTestCase {
    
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
    
    // MARK: - Test: Should Import Nested Subtasks Correctly
    
    func testShouldImportNestedSubtasksCorrectly() async throws {
        // Given: Markdown content with nested subtasks
        let markdown = """
        # [ ] Main Project Task
        ## [ ] Design Phase
        ### [ ] Create wireframes
        ### [ ] Design mockups
        ## [ ] Development Phase
        ### [ ] Set up development environment
        ### [ ] Implement core features
        """
        
        // When: Importing the markdown
        let result = try markdownImporter.importMarkdown(markdown)
        
        // Then: Should have correct structure
        XCTAssertEqual(result.importedTasks.count, 1, "Should import 1 task")
        XCTAssertEqual(result.importedSubtasks.count, 2, "Should import 2 subtasks")
        XCTAssertEqual(result.importedNestedSubtasks.count, 4, "Should import 4 nested subtasks")
        
        // Verify task
        let task = result.importedTasks.first!
        XCTAssertEqual(task.title, "Main Project Task")
        XCTAssertFalse(task.isCompleted)
        
        // Verify subtasks
        let designPhase = result.importedSubtasks.first { $0.title == "Design Phase" }
        let developmentPhase = result.importedSubtasks.first { $0.title == "Development Phase" }
        
        XCTAssertNotNil(designPhase, "Design Phase subtask should exist")
        XCTAssertNotNil(developmentPhase, "Development Phase subtask should exist")
        
        // Verify nested subtasks for Design Phase
        let designNestedSubtasks = subtaskManager.getNestedSubtasks(for: designPhase!, in: task)
        XCTAssertEqual(designNestedSubtasks.count, 2, "Design Phase should have 2 nested subtasks")
        
        let wireframes = designNestedSubtasks.first { $0.title == "Create wireframes" }
        let mockups = designNestedSubtasks.first { $0.title == "Design mockups" }
        
        XCTAssertNotNil(wireframes, "Create wireframes nested subtask should exist")
        XCTAssertNotNil(mockups, "Design mockups nested subtask should exist")
        
        // Verify nested subtasks for Development Phase
        let devNestedSubtasks = subtaskManager.getNestedSubtasks(for: developmentPhase!, in: task)
        XCTAssertEqual(devNestedSubtasks.count, 2, "Development Phase should have 2 nested subtasks")
        
        let setupEnv = devNestedSubtasks.first { $0.title == "Set up development environment" }
        let implementFeatures = devNestedSubtasks.first { $0.title == "Implement core features" }
        
        XCTAssertNotNil(setupEnv, "Set up development environment nested subtask should exist")
        XCTAssertNotNil(implementFeatures, "Implement core features nested subtask should exist")
    }
    
    // MARK: - Test: Should Handle Completion Status
    
    func testShouldHandleCompletionStatus() async throws {
        // Given: Markdown content with completed items
        let markdown = """
        # [x] Completed Task
        ## [x] Completed Subtask
        ### [x] Completed Nested Subtask
        ## [ ] Pending Subtask
        ### [ ] Pending Nested Subtask
        """
        
        // When: Importing the markdown
        let result = try markdownImporter.importMarkdown(markdown)
        
        // Then: Should have correct completion status
        let task = result.importedTasks.first!
        XCTAssertTrue(task.isCompleted, "Task should be completed")
        
        let completedSubtask = result.importedSubtasks.first { $0.title == "Completed Subtask" }
        let pendingSubtask = result.importedSubtasks.first { $0.title == "Pending Subtask" }
        
        XCTAssertNotNil(completedSubtask)
        XCTAssertNotNil(pendingSubtask)
        XCTAssertTrue(completedSubtask!.isCompleted, "Completed subtask should be completed")
        XCTAssertFalse(pendingSubtask!.isCompleted, "Pending subtask should not be completed")
        
        // Check nested subtask completion status
        let completedNested = subtaskManager.getNestedSubtasks(for: completedSubtask!, in: task).first
        let pendingNested = subtaskManager.getNestedSubtasks(for: pendingSubtask!, in: task).first
        
        XCTAssertNotNil(completedNested)
        XCTAssertNotNil(pendingNested)
        XCTAssertTrue(completedNested!.isCompleted, "Completed nested subtask should be completed")
        XCTAssertFalse(pendingNested!.isCompleted, "Pending nested subtask should not be completed")
    }
    
    // MARK: - Test: Should Export Nested Subtasks Correctly
    
    func testShouldExportNestedSubtasksCorrectly() async throws {
        // Given: Create tasks with nested subtasks programmatically
        let task = taskManager.createTask(title: "Test Task", priority: .medium)
        let subtask = subtaskManager.createSubtask(title: "Test Subtask", priority: .medium, for: task)
        let nestedSubtask = subtaskManager.createNestedSubtask(title: "Test Nested Subtask", priority: .low, for: subtask, in: task)
        
        // When: Exporting to markdown
        let markdown = markdownImporter.exportTasksToMarkdown()
        
        // Then: Should contain the nested structure
        XCTAssertTrue(markdown.contains("# [ ] Test Task"), "Should contain task")
        XCTAssertTrue(markdown.contains("## [ ] Test Subtask"), "Should contain subtask")
        XCTAssertTrue(markdown.contains("### [ ] Test Nested Subtask"), "Should contain nested subtask")
        
        // Verify the structure is correct
        let lines = markdown.components(separatedBy: .newlines)
        let taskIndex = lines.firstIndex { $0.contains("Test Task") }
        let subtaskIndex = lines.firstIndex { $0.contains("Test Subtask") }
        let nestedSubtaskIndex = lines.firstIndex { $0.contains("Test Nested Subtask") }
        
        XCTAssertNotNil(taskIndex, "Task should be found")
        XCTAssertNotNil(subtaskIndex, "Subtask should be found")
        XCTAssertNotNil(nestedSubtaskIndex, "Nested subtask should be found")
        
        // Verify hierarchy (nested subtask should come after its parent subtask)
        XCTAssertTrue(subtaskIndex! > taskIndex!, "Subtask should come after task")
        XCTAssertTrue(nestedSubtaskIndex! > subtaskIndex!, "Nested subtask should come after its parent subtask")
    }
    
    // MARK: - Test: Should Parse Complex Nested Structure
    
    func testShouldParseComplexNestedStructure() async throws {
        // Given: Complex markdown with multiple levels (only level 3 for nested subtasks)
        let markdown = """
        # [ ] Project A
        ## [ ] Phase 1
        ### [ ] Step 1.1
        ### [ ] Step 1.2
        ## [ ] Phase 2
        ### [ ] Step 2.1
        
        # [ ] Project B
        ## [ ] Planning
        ### [ ] Research
        ### [ ] Design
        """
        
        // When: Parsing the markdown
        let parseResult = try markdownImporter.parseMarkdown(markdown)
        
        // Then: Should parse correctly
        XCTAssertEqual(parseResult.tasks.count, 2, "Should have 2 tasks")
        XCTAssertEqual(parseResult.subtasks.count, 3, "Should have 3 subtasks")
        XCTAssertEqual(parseResult.nestedSubtasks.count, 5, "Should have 5 nested subtasks")
        
        // Verify task titles
        let taskTitles = parseResult.tasks.map { $0.title }
        XCTAssertTrue(taskTitles.contains("Project A"))
        XCTAssertTrue(taskTitles.contains("Project B"))
        
        // Verify subtask titles
        let subtaskTitles = parseResult.subtasks.map { $0.title }
        XCTAssertTrue(subtaskTitles.contains("Phase 1"))
        XCTAssertTrue(subtaskTitles.contains("Phase 2"))
        XCTAssertTrue(subtaskTitles.contains("Planning"))
        
        // Verify nested subtask titles
        let nestedSubtaskTitles = parseResult.nestedSubtasks.map { $0.title }
        XCTAssertTrue(nestedSubtaskTitles.contains("Step 1.1"))
        XCTAssertTrue(nestedSubtaskTitles.contains("Step 1.2"))
        XCTAssertTrue(nestedSubtaskTitles.contains("Step 2.1"))
        XCTAssertTrue(nestedSubtaskTitles.contains("Research"))
        XCTAssertTrue(nestedSubtaskTitles.contains("Design"))
    }
}
