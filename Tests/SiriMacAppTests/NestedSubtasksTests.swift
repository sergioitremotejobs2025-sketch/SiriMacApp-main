import XCTest
@testable import SiriMacApp

@MainActor
class NestedSubtasksTests: XCTestCase {
    
    var taskManager: TaskManager!
    var subtaskManager: SubtaskManager!
    
    override func setUp() async throws {
        taskManager = TaskManager.shared
        subtaskManager = SubtaskManager.shared
        
        // Clear existing tasks for clean test state
        taskManager.tasks.removeAll()
    }
    
    override func tearDown() async throws {
        // Clean up after tests
        taskManager.tasks.removeAll()
    }
    
    // MARK: - Test: Should Create Nested Subtask
    
    func testShouldCreateNestedSubtask() async throws {
        // Given: A task and a subtask
        let task = taskManager.createTask(title: "Main Task", priority: .high)
        let subtask = subtaskManager.createSubtask(title: "First Level Subtask", priority: .medium, for: task)
        
        // When: Creating a nested subtask (subtask of a subtask)
        let nestedSubtask = subtaskManager.createNestedSubtask(title: "Nested Subtask", priority: .low, for: subtask, in: task)
        
        // Then: Should create nested subtask successfully
        XCTAssertNotNil(nestedSubtask, "Nested subtask should be created")
        XCTAssertEqual(nestedSubtask.title, "Nested Subtask", "Nested subtask should have correct title")
        XCTAssertEqual(nestedSubtask.priority, .low, "Nested subtask should have correct priority")
        
        // Verify the nested subtask is associated with the parent subtask
        let nestedSubtasks = subtaskManager.getNestedSubtasks(for: subtask, in: task)
        XCTAssertEqual(nestedSubtasks.count, 1, "Should have 1 nested subtask")
        XCTAssertEqual(nestedSubtasks.first?.id, nestedSubtask.id, "Nested subtask should be retrievable")
    }
    
    // MARK: - Test: Should Handle Multiple Nested Subtasks
    
    func testShouldHandleMultipleNestedSubtasks() async throws {
        // Given: A task with a subtask
        let task = taskManager.createTask(title: "Task with Nested Subtasks", priority: .medium)
        let subtask = subtaskManager.createSubtask(title: "Parent Subtask", priority: .medium, for: task)
        
        // When: Creating multiple nested subtasks
        let nestedSubtask1 = subtaskManager.createNestedSubtask(title: "Nested 1", priority: .low, for: subtask, in: task)
        let nestedSubtask2 = subtaskManager.createNestedSubtask(title: "Nested 2", priority: .high, for: subtask, in: task)
        
        // Then: Should create multiple nested subtasks
        let nestedSubtasks = subtaskManager.getNestedSubtasks(for: subtask, in: task)
        XCTAssertEqual(nestedSubtasks.count, 2, "Should have 2 nested subtasks")
        
        // Verify both nested subtasks exist
        let nestedIds = nestedSubtasks.map { $0.id }
        XCTAssertTrue(nestedIds.contains(nestedSubtask1.id), "First nested subtask should exist")
        XCTAssertTrue(nestedIds.contains(nestedSubtask2.id), "Second nested subtask should exist")
    }
    
    // MARK: - Test: Should Toggle Nested Subtask Completion
    
    func testShouldToggleNestedSubtaskCompletion() async throws {
        // Given: A task with a subtask and a nested subtask
        let task = taskManager.createTask(title: "Task for Completion Test", priority: .high)
        let subtask = subtaskManager.createSubtask(title: "Parent Subtask", priority: .medium, for: task)
        let nestedSubtask = subtaskManager.createNestedSubtask(title: "Nested Subtask", priority: .low, for: subtask, in: task)
        
        // Initially not completed
        XCTAssertFalse(nestedSubtask.isCompleted, "Nested subtask should initially not be completed")
        
        // When: Toggling completion
        subtaskManager.toggleNestedSubtaskCompletion(nestedSubtask, for: subtask, in: task)
        
        // Then: Should be completed
        let updatedNestedSubtasks = subtaskManager.getNestedSubtasks(for: subtask, in: task)
        let updatedNestedSubtask = updatedNestedSubtasks.first { $0.id == nestedSubtask.id }
        XCTAssertNotNil(updatedNestedSubtask, "Updated nested subtask should exist")
        XCTAssertTrue(updatedNestedSubtask?.isCompleted ?? false, "Nested subtask should be completed")
        
        // When: Toggling again
        subtaskManager.toggleNestedSubtaskCompletion(nestedSubtask, for: subtask, in: task)
        
        // Then: Should not be completed
        let finalNestedSubtasks = subtaskManager.getNestedSubtasks(for: subtask, in: task)
        let finalNestedSubtask = finalNestedSubtasks.first { $0.id == nestedSubtask.id }
        XCTAssertFalse(finalNestedSubtask?.isCompleted ?? true, "Nested subtask should not be completed")
    }
    
    // MARK: - Test: Should Delete Nested Subtask
    
    func testShouldDeleteNestedSubtask() async throws {
        // Given: A task with a subtask and a nested subtask
        let task = taskManager.createTask(title: "Task for Deletion Test", priority: .medium)
        let subtask = subtaskManager.createSubtask(title: "Parent Subtask", priority: .medium, for: task)
        let nestedSubtask = subtaskManager.createNestedSubtask(title: "Nested Subtask to Delete", priority: .low, for: subtask, in: task)
        
        // Verify it exists
        let initialNestedSubtasks = subtaskManager.getNestedSubtasks(for: subtask, in: task)
        XCTAssertEqual(initialNestedSubtasks.count, 1, "Should initially have 1 nested subtask")
        
        // When: Deleting the nested subtask
        subtaskManager.deleteNestedSubtask(nestedSubtask, from: subtask, in: task)
        
        // Then: Should be deleted
        let finalNestedSubtasks = subtaskManager.getNestedSubtasks(for: subtask, in: task)
        XCTAssertEqual(finalNestedSubtasks.count, 0, "Should have 0 nested subtasks after deletion")
    }
    
    // MARK: - Test: Should Update Nested Subtask
    
    func testShouldUpdateNestedSubtask() async throws {
        // Given: A task with a subtask and a nested subtask
        let task = taskManager.createTask(title: "Task for Update Test", priority: .high)
        let subtask = subtaskManager.createSubtask(title: "Parent Subtask", priority: .medium, for: task)
        let nestedSubtask = subtaskManager.createNestedSubtask(title: "Original Title", priority: .low, for: subtask, in: task)
        
        // When: Updating the nested subtask
        subtaskManager.updateNestedSubtask(nestedSubtask, title: "Updated Title", priority: .high, for: subtask, in: task)
        
        // Then: Should be updated
        let updatedNestedSubtasks = subtaskManager.getNestedSubtasks(for: subtask, in: task)
        let updatedNestedSubtask = updatedNestedSubtasks.first { $0.id == nestedSubtask.id }
        XCTAssertNotNil(updatedNestedSubtask, "Updated nested subtask should exist")
        XCTAssertEqual(updatedNestedSubtask?.title, "Updated Title", "Title should be updated")
        XCTAssertEqual(updatedNestedSubtask?.priority, .high, "Priority should be updated")
        XCTAssertEqual(updatedNestedSubtask?.id, nestedSubtask.id, "ID should remain the same")
    }
    
    // MARK: - Test: Should Get Nested Subtask Statistics
    
    func testShouldGetNestedSubtaskStatistics() async throws {
        // Given: A task with a subtask and multiple nested subtasks
        let task = taskManager.createTask(title: "Task for Statistics Test", priority: .medium)
        let subtask = subtaskManager.createSubtask(title: "Parent Subtask", priority: .medium, for: task)
        
        let nestedSubtask1 = subtaskManager.createNestedSubtask(title: "Nested 1", priority: .low, for: subtask, in: task)
        let nestedSubtask2 = subtaskManager.createNestedSubtask(title: "Nested 2", priority: .medium, for: subtask, in: task)
        let nestedSubtask3 = subtaskManager.createNestedSubtask(title: "Nested 3", priority: .high, for: subtask, in: task)
        
        // Complete one nested subtask
        subtaskManager.toggleNestedSubtaskCompletion(nestedSubtask1, for: subtask, in: task)
        
        // When: Getting statistics
        let statistics = subtaskManager.getNestedSubtaskStatistics(for: subtask, in: task)
        
        // Then: Should have correct statistics
        XCTAssertEqual(statistics.totalSubtasks, 3, "Should have 3 total nested subtasks")
        XCTAssertEqual(statistics.completedSubtasks, 1, "Should have 1 completed nested subtask")
        XCTAssertEqual(statistics.pendingSubtasks, 2, "Should have 2 pending nested subtasks")
        XCTAssertEqual(statistics.completionPercentage, 33.33, accuracy: 0.01, "Should have correct completion percentage")
        
        // Verify all nested subtasks exist
        let nestedSubtasks = subtaskManager.getNestedSubtasks(for: subtask, in: task)
        XCTAssertEqual(nestedSubtasks.count, 3, "Should have 3 nested subtasks")
        
        let nestedIds = nestedSubtasks.map { $0.id }
        XCTAssertTrue(nestedIds.contains(nestedSubtask1.id), "First nested subtask should exist")
        XCTAssertTrue(nestedIds.contains(nestedSubtask2.id), "Second nested subtask should exist")
        XCTAssertTrue(nestedIds.contains(nestedSubtask3.id), "Third nested subtask should exist")
    }
    
    // MARK: - Test: Should Handle Deep Nesting
    
    func testShouldHandleDeepNesting() async throws {
        // Given: A task with a subtask and a nested subtask
        let task = taskManager.createTask(title: "Task for Deep Nesting Test", priority: .high)
        let subtask = subtaskManager.createSubtask(title: "Level 1 Subtask", priority: .medium, for: task)
        let nestedSubtask = subtaskManager.createNestedSubtask(title: "Level 2 Subtask", priority: .low, for: subtask, in: task)
        
        // When: Creating a deeply nested subtask (this would be level 3)
        // Note: The current implementation only supports 2 levels, but we can test the structure
        let level2Subtasks = subtaskManager.getNestedSubtasks(for: subtask, in: task)
        XCTAssertEqual(level2Subtasks.count, 1, "Should have 1 level 2 subtask")
        
        // Verify the hierarchy is maintained
        let level1Subtasks = subtaskManager.getSubtasks(for: task)
        XCTAssertEqual(level1Subtasks.count, 1, "Should have 1 level 1 subtask")
        
        // Verify the nested subtask is associated with the correct parent
        let retrievedNestedSubtasks = subtaskManager.getNestedSubtasks(for: subtask, in: task)
        XCTAssertEqual(retrievedNestedSubtasks.first?.id, nestedSubtask.id, "Nested subtask should be retrievable from parent")
    }
    
    // MARK: - Test: Should Clean Up Nested Subtasks When Parent Is Deleted
    
    func testShouldCleanUpNestedSubtasksWhenParentIsDeleted() async throws {
        // Given: A task with a subtask and nested subtasks
        let task = taskManager.createTask(title: "Task for Cleanup Test", priority: .medium)
        let subtask = subtaskManager.createSubtask(title: "Parent Subtask", priority: .medium, for: task)
        
        let nestedSubtask1 = subtaskManager.createNestedSubtask(title: "Nested 1", priority: .low, for: subtask, in: task)
        let nestedSubtask2 = subtaskManager.createNestedSubtask(title: "Nested 2", priority: .high, for: subtask, in: task)
        
        // Verify nested subtasks exist
        let initialNestedSubtasks = subtaskManager.getNestedSubtasks(for: subtask, in: task)
        XCTAssertEqual(initialNestedSubtasks.count, 2, "Should initially have 2 nested subtasks")
        
        // When: Deleting the parent subtask
        subtaskManager.deleteSubtask(subtask, from: task)
        
        // Then: Nested subtasks should be cleaned up
        let finalNestedSubtasks = subtaskManager.getNestedSubtasks(for: subtask, in: task)
        XCTAssertEqual(finalNestedSubtasks.count, 0, "Should have 0 nested subtasks after parent deletion")
    }
}
