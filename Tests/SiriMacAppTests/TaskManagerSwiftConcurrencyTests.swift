import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class TaskManagerSwiftConcurrencyTests: XCTestCase {
    
    var taskManager: TaskManager!
    
    override func setUp() async throws {
        taskManager = TaskManager()
    }
    
    override func tearDown() async throws {
        taskManager = nil
    }
    
    // MARK: - Async Task Creation Tests
    
    func testCreateTaskAsync() async throws {
        // Test that tasks can be created asynchronously
        let task = await taskManager.createTaskAsync(
            title: "Test Task",
            description: "Test Description",
            priority: .medium
        )
        
        XCTAssertNotNil(task)
        XCTAssertEqual(task.title, "Test Task")
        XCTAssertEqual(task.description, "Test Description")
        XCTAssertEqual(task.priority, .medium)
        // Model does not include dueDate in current version
        XCTAssertNotNil(task.creationTimestamp)
    }
    
    func testCreateTaskAsyncWithTimeout() async throws {
        // Test task creation with timeout
        let task = await taskManager.createTaskAsync(
            title: "Test Task Timeout",
            description: "Test Description Timeout",
            priority: .high,
            timeout: 5.0
        )
        
        XCTAssertNotNil(task)
        XCTAssertEqual(task.title, "Test Task Timeout")
        XCTAssertEqual(task.priority, .high)
    }
    
    // MARK: - Async Task Retrieval Tests
    
    func testGetTaskAsync() async throws {
        // Test async task retrieval
        let task = await taskManager.createTaskAsync(
            title: "Test Task for Retrieval",
            description: "Test Description for Retrieval",
            priority: .low
        )
        
        let retrievedTask = await taskManager.getTaskAsync(id: task.id)
        XCTAssertNotNil(retrievedTask)
        XCTAssertEqual(retrievedTask?.id, task.id)
        XCTAssertEqual(retrievedTask?.title, task.title)
    }
    
    func testGetTaskAsyncWithTimeout() async throws {
        // Test async task retrieval with timeout
        let task = await taskManager.createTaskAsync(
            title: "Test Task for Timeout Retrieval",
            description: "Test Description for Timeout Retrieval",
            priority: .medium
        )
        
        let retrievedTask = await taskManager.getTaskAsync(id: task.id, timeout: 3.0)
        XCTAssertNotNil(retrievedTask)
        XCTAssertEqual(retrievedTask?.id, task.id)
    }
    
    func testGetAllTasksAsync() async throws {
        // Test async retrieval of all tasks
        let task1 = await taskManager.createTaskAsync(title: "Task 1", description: "Description 1", priority: .low)
        let task2 = await taskManager.createTaskAsync(title: "Task 2", description: "Description 2", priority: .medium)
        
        let allTasks = await taskManager.getAllTasksAsync()
        XCTAssertNotNil(allTasks)
        XCTAssertGreaterThanOrEqual(allTasks.count, 2)
        XCTAssertTrue(allTasks.contains { $0.id == task1.id })
        XCTAssertTrue(allTasks.contains { $0.id == task2.id })
    }
    
    func testGetAllTasksAsyncWithTimeout() async throws {
        // Test async retrieval of all tasks with timeout
        let allTasks = await taskManager.getAllTasksAsync(timeout: 2.0)
        XCTAssertNotNil(allTasks)
    }
    
    func testGetTasksByPriorityAsync() async throws {
        // Test async retrieval of tasks by priority
        let highPriorityTask = await taskManager.createTaskAsync(title: "High Priority", description: "High Priority Description", priority: .high)
        let mediumPriorityTask = await taskManager.createTaskAsync(title: "Medium Priority", description: "Medium Priority Description", priority: .medium)
        
        let highPriorityTasks = await taskManager.getTasksByPriorityAsync(.high)
        XCTAssertNotNil(highPriorityTasks)
        XCTAssertTrue(highPriorityTasks.contains { $0.id == highPriorityTask.id })
        
        let mediumPriorityTasks = await taskManager.getTasksByPriorityAsync(.medium)
        XCTAssertNotNil(mediumPriorityTasks)
        XCTAssertTrue(mediumPriorityTasks.contains { $0.id == mediumPriorityTask.id })
    }
    
    func testGetTasksByPriorityAsyncWithTimeout() async throws {
        // Test async retrieval of tasks by priority with timeout
        let highPriorityTasks = await taskManager.getTasksByPriorityAsync(.high, timeout: 1.5)
        XCTAssertNotNil(highPriorityTasks)
    }
    
    // MARK: - Async Task Update Tests
    
    func testUpdateTaskAsync() async throws {
        // Test async task update
        let task = await taskManager.createTaskAsync(
            title: "Original Title",
            description: "Original Description",
            priority: .low
        )
        
        let updateResult = await taskManager.updateTaskAsync(
            id: task.id,
            title: "Updated Title",
            description: "Updated Description",
            priority: .high
        )
        
        XCTAssertTrue(updateResult.success)
        XCTAssertNotNil(updateResult.updatedTask)
        XCTAssertEqual(updateResult.updatedTask?.title, "Updated Title")
        XCTAssertEqual(updateResult.updatedTask?.priority, .high)
        XCTAssertNotNil(updateResult.updateTimestamp)
    }
    
    func testUpdateTaskAsyncWithTimeout() async throws {
        // Test async task update with timeout
        let task = await taskManager.createTaskAsync(
            title: "Original Title Timeout",
            description: "Original Description Timeout",
            priority: .medium
        )
        
        let updateResult = await taskManager.updateTaskAsync(
            id: task.id,
            title: "Updated Title Timeout",
            description: "Updated Description Timeout",
            priority: .high,
            timeout: 2.0
        )
        
        XCTAssertTrue(updateResult.success)
        XCTAssertNotNil(updateResult.updatedTask)
    }
    
    // MARK: - Async Task Deletion Tests
    
    func testDeleteTaskAsync() async throws {
        // Test async task deletion
        let task = await taskManager.createTaskAsync(
            title: "Task to Delete",
            description: "Description to Delete",
            priority: .low
        )
        
        let deleteResult = await taskManager.deleteTaskAsync(id: task.id)
        XCTAssertTrue(deleteResult.success)
        XCTAssertNotNil(deleteResult.deletedTaskId)
        XCTAssertEqual(deleteResult.deletedTaskId, task.id)
        XCTAssertNotNil(deleteResult.deletionTimestamp)
    }
    
    func testDeleteTaskAsyncWithTimeout() async throws {
        // Test async task deletion with timeout
        let task = await taskManager.createTaskAsync(
            title: "Task to Delete Timeout",
            description: "Description to Delete Timeout",
            priority: .medium
        )
        
        let deleteResult = await taskManager.deleteTaskAsync(id: task.id, timeout: 1.5)
        XCTAssertTrue(deleteResult.success)
        XCTAssertNotNil(deleteResult.deletedTaskId)
    }
    
    // MARK: - Async Task Search Tests
    
    func testSearchTasksAsync() async throws {
        // Test async task search
        let task1 = await taskManager.createTaskAsync(title: "Important Meeting", description: "Team sync meeting", priority: .high)
        let task2 = await taskManager.createTaskAsync(title: "Code Review", description: "Review pull request", priority: .medium)
        
        let searchResults = await taskManager.searchTasksAsync(query: "meeting")
        XCTAssertNotNil(searchResults)
        XCTAssertTrue(searchResults.contains { $0.id == task1.id })
        
        let codeSearchResults = await taskManager.searchTasksAsync(query: "code")
        XCTAssertNotNil(codeSearchResults)
        XCTAssertTrue(codeSearchResults.contains { $0.id == task2.id })
    }
    
    func testSearchTasksAsyncWithTimeout() async throws {
        // Test async task search with timeout
        let searchResults = await taskManager.searchTasksAsync(query: "test", timeout: 2.0)
        XCTAssertNotNil(searchResults)
    }
    
    // MARK: - Async Task Completion Tests
    
    func testCompleteTaskAsync() async throws {
        // Test async task completion
        let task = await taskManager.createTaskAsync(
            title: "Task to Complete",
            description: "Description to Complete",
            priority: .medium
        )
        
        let completionResult = await taskManager.completeTaskAsync(id: task.id)
        XCTAssertTrue(completionResult.success)
        XCTAssertNotNil(completionResult.completedTask)
        XCTAssertTrue(completionResult.completedTask?.isCompleted ?? false)
        XCTAssertNotNil(completionResult.completionTimestamp)
    }
    
    func testCompleteTaskAsyncWithTimeout() async throws {
        // Test async task completion with timeout
        let task = await taskManager.createTaskAsync(
            title: "Task to Complete Timeout",
            description: "Description to Complete Timeout",
            priority: .low
        )
        
        let completionResult = await taskManager.completeTaskAsync(id: task.id, timeout: 1.0)
        XCTAssertTrue(completionResult.success)
        XCTAssertNotNil(completionResult.completedTask)
    }
    
    // MARK: - Async Bulk Operations Tests
    
    func testCompleteMultipleTasksAsync() async throws {
        // Test async completion of multiple tasks
        let task1 = await taskManager.createTaskAsync(title: "Bulk Task 1", description: "Description 1", priority: .low)
        let task2 = await taskManager.createTaskAsync(title: "Bulk Task 2", description: "Description 2", priority: .medium)
        
        let bulkResult = await taskManager.completeMultipleTasksAsync(ids: [task1.id, task2.id])
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.completedTaskIds)
        XCTAssertEqual(bulkResult.completedTaskIds.count, 2)
        XCTAssertTrue(bulkResult.completedTaskIds.contains(task1.id))
        XCTAssertTrue(bulkResult.completedTaskIds.contains(task2.id))
    }
    
    func testCompleteMultipleTasksAsyncWithTimeout() async throws {
        // Test async completion of multiple tasks with timeout
        let task1 = await taskManager.createTaskAsync(title: "Bulk Timeout Task 1", description: "Description 1", priority: .low)
        let task2 = await taskManager.createTaskAsync(title: "Bulk Timeout Task 2", description: "Description 2", priority: .medium)
        
        let bulkResult = await taskManager.completeMultipleTasksAsync(ids: [task1.id, task2.id], timeout: 3.0)
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.completedTaskIds)
    }
    
    func testDeleteMultipleTasksAsync() async throws {
        // Test async deletion of multiple tasks
        let task1 = await taskManager.createTaskAsync(title: "Bulk Delete Task 1", description: "Description 1", priority: .low)
        let task2 = await taskManager.createTaskAsync(title: "Bulk Delete Task 2", description: "Description 2", priority: .medium)
        
        let bulkResult = await taskManager.deleteMultipleTasksAsync(ids: [task1.id, task2.id])
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.deletedTaskIds)
        XCTAssertEqual(bulkResult.deletedTaskIds.count, 2)
    }
    
    func testDeleteMultipleTasksAsyncWithTimeout() async throws {
        // Test async deletion of multiple tasks with timeout
        let task1 = await taskManager.createTaskAsync(title: "Bulk Delete Timeout Task 1", description: "Description 1", priority: .low)
        let task2 = await taskManager.createTaskAsync(title: "Bulk Delete Timeout Task 2", description: "Description 2", priority: .medium)
        
        let bulkResult = await taskManager.deleteMultipleTasksAsync(ids: [task1.id, task2.id], timeout: 2.5)
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.deletedTaskIds)
    }
    
    // MARK: - Async Task Statistics Tests
    
    func testGetTaskStatisticsAsync() async throws {
        // Test async retrieval of task statistics
        let statistics = await taskManager.getTaskStatisticsAsync()
        XCTAssertNotNil(statistics)
        XCTAssertNotNil(statistics.totalTasks)
        XCTAssertNotNil(statistics.completedTasks)
        XCTAssertNotNil(statistics.pendingTasks)
        XCTAssertNotNil(statistics.overdueTasks)
        XCTAssertNotNil(statistics.statisticsTimestamp)
    }
    
    func testGetTaskStatisticsAsyncWithTimeout() async throws {
        // Test async retrieval of task statistics with timeout
        let statistics = await taskManager.getTaskStatisticsAsync(timeout: 1.5)
        XCTAssertNotNil(statistics)
        XCTAssertNotNil(statistics.totalTasks)
    }
    
    // MARK: - Async Task Export/Import Tests
    
    func testExportTasksAsync() async throws {
        // Test async task export
        let exportResult = await taskManager.exportTasksAsync()
        XCTAssertTrue(exportResult.success)
        XCTAssertNotNil(exportResult.exportedData)
        XCTAssertNotNil(exportResult.exportTimestamp)
        XCTAssertNotNil(exportResult.exportFormat)
    }
    
    func testExportTasksAsyncWithTimeout() async throws {
        // Test async task export with timeout
        let exportResult = await taskManager.exportTasksAsync(timeout: 2.0)
        XCTAssertTrue(exportResult.success)
        XCTAssertNotNil(exportResult.exportedData)
    }
    
    func testImportTasksAsync() async throws {
        // Test async task import
        let sampleData = Data("sample task data".utf8)
        let importResult = await taskManager.importTasksAsync(data: sampleData)
        XCTAssertTrue(importResult.success)
        XCTAssertNotNil(importResult.importedTaskCount)
        XCTAssertNotNil(importResult.importTimestamp)
    }
    
    func testImportTasksAsyncWithTimeout() async throws {
        // Test async task import with timeout
        let sampleData = Data("sample task data timeout".utf8)
        let importResult = await taskManager.importTasksAsync(data: sampleData, timeout: 2.5)
        XCTAssertTrue(importResult.success)
        XCTAssertNotNil(importResult.importedTaskCount)
    }
    
    // MARK: - Async Task Health Check Tests
    
    func testPerformTaskHealthCheckAsync() async throws {
        // Test async task health check
        let healthCheck = await taskManager.performTaskHealthCheckAsync()
        XCTAssertNotNil(healthCheck)
        XCTAssertNotNil(healthCheck.overallHealth)
        XCTAssertNotNil(healthCheck.taskHealth)
        XCTAssertNotNil(healthCheck.systemHealth)
        XCTAssertNotNil(healthCheck.checkTimestamp)
    }
    
    func testPerformTaskHealthCheckAsyncWithTimeout() async throws {
        // Test async task health check with timeout
        let healthCheck = await taskManager.performTaskHealthCheckAsync(timeout: 3.0)
        XCTAssertNotNil(healthCheck)
        XCTAssertNotNil(healthCheck.overallHealth)
    }
}
