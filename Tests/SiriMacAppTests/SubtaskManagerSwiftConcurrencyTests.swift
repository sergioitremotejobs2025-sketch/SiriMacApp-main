import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class SubtaskManagerSwiftConcurrencyTests: XCTestCase {
    
    var subtaskManager: SubtaskManager!
    var taskManager: TaskManager!
    
    override func setUp() async throws {
        try await super.setUp()
        subtaskManager = SubtaskManager.shared
        taskManager = TaskManager()
    }
    
    override func tearDown() async throws {
        subtaskManager = nil
        taskManager = nil
        try await super.tearDown()
    }
    
    // MARK: - Async Subtask Creation Tests
    
    func testCreateSubtaskAsync() async throws {
        // Test that subtasks can be created asynchronously
        let task = await taskManager.createTaskAsync(title: "Test Task", description: "Test Description", priority: .medium)
        let subtask = await subtaskManager.createSubtaskAsync(
            title: "Test Subtask",
            priority: .medium,
            for: task
        )
        
        XCTAssertNotNil(subtask)
        XCTAssertEqual(subtask.title, "Test Subtask")
        XCTAssertEqual(subtask.priority, .medium)
        XCTAssertNotNil(subtask.createdAt)
        XCTAssertNotNil(subtask.id)
        XCTAssertFalse(subtask.isCompleted)
    }
    
    func testCreateSubtaskAsyncWithTimeout() async throws {
        // Test subtask creation with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task Timeout", description: "Test Description Timeout", priority: .medium)
        let subtask = await subtaskManager.createSubtaskAsync(
            title: "Test Subtask Timeout",
            priority: .high,
            for: task,
            timeout: 5.0
        )
        
        XCTAssertNotNil(subtask)
        XCTAssertEqual(subtask.title, "Test Subtask Timeout")
        XCTAssertEqual(subtask.priority, .high)
    }
    
    func testCreateSubtaskWithValidationAsync() async throws {
        // Test async subtask creation with validation
        let task = await taskManager.createTaskAsync(title: "Test Task Validation", description: "Test Description Validation", priority: .medium)
        let subtask = try await subtaskManager.createSubtaskWithValidationAsync(
            title: "Valid Subtask",
            priority: .low,
            for: task
        )
        
        XCTAssertNotNil(subtask)
        XCTAssertEqual(subtask.title, "Valid Subtask")
        XCTAssertEqual(subtask.priority, .low)
    }
    
    // MARK: - Async Subtask Retrieval Tests
    
    func testGetSubtasksAsync() async throws {
        // Test async subtask retrieval
        let task = await taskManager.createTaskAsync(title: "Test Task for Retrieval", description: "Test Description for Retrieval", priority: .medium)
        let subtask1 = await subtaskManager.createSubtaskAsync(title: "Subtask 1", priority: .low, for: task)
        let subtask2 = await subtaskManager.createSubtaskAsync(title: "Subtask 2", priority: .high, for: task)
        
        let subtasks = await subtaskManager.getSubtasksAsync(for: task)
        XCTAssertNotNil(subtasks)
        XCTAssertEqual(subtasks.count, 2)
        XCTAssertTrue(subtasks.contains { $0.id == subtask1.id })
        XCTAssertTrue(subtasks.contains { $0.id == subtask2.id })
    }
    
    func testGetSubtasksAsyncWithTimeout() async throws {
        // Test async subtask retrieval with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Timeout Retrieval", description: "Test Description for Timeout Retrieval", priority: .medium)
        let subtasks = await subtaskManager.getSubtasksAsync(for: task, timeout: 2.0)
        XCTAssertNotNil(subtasks)
    }
    
    func testGetSubtaskByIdAsync() async throws {
        // Test async subtask retrieval by ID
        let task = await taskManager.createTaskAsync(title: "Test Task for ID Retrieval", description: "Test Description for ID Retrieval", priority: .medium)
        let subtask = await subtaskManager.createSubtaskAsync(title: "Test Subtask for ID", priority: .medium, for: task)
        
        let retrievedSubtask = await subtaskManager.getSubtaskAsync(id: subtask.id, for: task)
        XCTAssertNotNil(retrievedSubtask)
        XCTAssertEqual(retrievedSubtask?.id, subtask.id)
        XCTAssertEqual(retrievedSubtask?.title, subtask.title)
    }
    
    // MARK: - Async Subtask Update Tests
    
    func testUpdateSubtaskAsync() async throws {
        // Test async subtask update
        let task = await taskManager.createTaskAsync(title: "Test Task for Update", description: "Test Description for Update", priority: .medium)
        let subtask = await subtaskManager.createSubtaskAsync(
            title: "Original Title",
            priority: .medium,
            for: task
        )
        
        let updateResult = await subtaskManager.updateSubtaskAsync(
            id: subtask.id,
            title: "Updated Title",
            priority: .high,
            for: task
        )
        
        XCTAssertTrue(updateResult.success)
        XCTAssertNotNil(updateResult.updatedSubtask)
        XCTAssertEqual(updateResult.updatedSubtask?.title, "Updated Title")
        XCTAssertEqual(updateResult.updatedSubtask?.priority, .high)
        XCTAssertNotNil(updateResult.updateTimestamp)
    }
    
    func testUpdateSubtaskAsyncWithTimeout() async throws {
        // Test async subtask update with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Update Timeout", description: "Test Description for Update Timeout", priority: .medium)
        let subtask = await subtaskManager.createSubtaskAsync(
            title: "Original Title Timeout",
            priority: .medium,
            for: task
        )
        
        let updateResult = await subtaskManager.updateSubtaskAsync(
            id: subtask.id,
            title: "Updated Title Timeout",
            priority: .high,
            for: task,
            timeout: 2.0
        )
        
        XCTAssertTrue(updateResult.success)
        XCTAssertNotNil(updateResult.updatedSubtask)
    }
    
    // MARK: - Async Subtask Deletion Tests
    
    func testDeleteSubtaskAsync() async throws {
        // Test async subtask deletion
        let task = await taskManager.createTaskAsync(title: "Test Task for Deletion", description: "Test Description for Deletion", priority: .medium)
        let subtask = await subtaskManager.createSubtaskAsync(
            title: "Subtask to Delete",
            priority: .medium,
            for: task
        )
        
        let deleteResult = await subtaskManager.deleteSubtaskAsync(id: subtask.id, from: task)
        XCTAssertTrue(deleteResult.success)
        XCTAssertNotNil(deleteResult.deletedSubtaskId)
        XCTAssertEqual(deleteResult.deletedSubtaskId, subtask.id)
        XCTAssertNotNil(deleteResult.deletionTimestamp)
    }
    
    func testDeleteSubtaskAsyncWithTimeout() async throws {
        // Test async subtask deletion with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Deletion Timeout", description: "Test Description for Deletion Timeout", priority: .medium)
        let subtask = await subtaskManager.createSubtaskAsync(
            title: "Subtask to Delete Timeout",
            priority: .medium,
            for: task
        )
        
        let deleteResult = await subtaskManager.deleteSubtaskAsync(id: subtask.id, from: task, timeout: 1.5)
        XCTAssertTrue(deleteResult.success)
        XCTAssertNotNil(deleteResult.deletedSubtaskId)
    }
    
    // MARK: - Async Subtask Completion Tests
    
    func testToggleSubtaskCompletionAsync() async throws {
        // Test async subtask completion toggle
        let task = await taskManager.createTaskAsync(title: "Test Task for Completion", description: "Test Description for Completion", priority: .medium)
        let subtask = await subtaskManager.createSubtaskAsync(
            title: "Subtask for Completion",
            priority: .medium,
            for: task
        )
        
        let toggleResult = await subtaskManager.toggleSubtaskCompletionAsync(id: subtask.id, for: task)
        XCTAssertTrue(toggleResult.success)
        XCTAssertNotNil(toggleResult.updatedSubtask)
        XCTAssertTrue(toggleResult.updatedSubtask?.isCompleted ?? false)
        XCTAssertNotNil(toggleResult.operationTimestamp)
    }
    
    func testToggleSubtaskCompletionAsyncWithTimeout() async throws {
        // Test async subtask completion toggle with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Completion Timeout", description: "Test Description for Completion Timeout", priority: .medium)
        let subtask = await subtaskManager.createSubtaskAsync(
            title: "Subtask for Completion Timeout",
            priority: .medium,
            for: task
        )
        
        let toggleResult = await subtaskManager.toggleSubtaskCompletionAsync(id: subtask.id, for: task, timeout: 1.0)
        XCTAssertTrue(toggleResult.success)
        XCTAssertNotNil(toggleResult.updatedSubtask)
    }
    
    // MARK: - Async Subtask Search Tests
    
    func testSearchSubtasksAsync() async throws {
        // Test async subtask search
        let task = await taskManager.createTaskAsync(title: "Test Task for Search", description: "Test Description for Search", priority: .medium)
        let subtask1 = await subtaskManager.createSubtaskAsync(title: "Important Subtask", priority: .high, for: task)
        let subtask2 = await subtaskManager.createSubtaskAsync(title: "Regular Subtask", priority: .medium, for: task)
        
        let searchResults = await subtaskManager.searchSubtasksAsync(query: "important", for: task)
        XCTAssertNotNil(searchResults)
        XCTAssertTrue(searchResults.contains { $0.id == subtask1.id })
        
        let regularResults = await subtaskManager.searchSubtasksAsync(query: "regular", for: task)
        XCTAssertNotNil(regularResults)
        XCTAssertTrue(regularResults.contains { $0.id == subtask2.id })
    }
    
    func testSearchSubtasksAsyncWithTimeout() async throws {
        // Test async subtask search with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Search Timeout", description: "Test Description for Search Timeout", priority: .medium)
        let searchResults = await subtaskManager.searchSubtasksAsync(query: "test", for: task, timeout: 2.0)
        XCTAssertNotNil(searchResults)
    }
    
    // MARK: - Async Subtask Reordering Tests
    
    func testReorderSubtasksAsync() async throws {
        // Test async subtask reordering
        let task = await taskManager.createTaskAsync(title: "Test Task for Reordering", description: "Test Description for Reordering", priority: .medium)
        _ = await subtaskManager.createSubtaskAsync(title: "First Subtask", priority: .low, for: task)
        _ = await subtaskManager.createSubtaskAsync(title: "Second Subtask", priority: .medium, for: task)
        
        let reorderResult = await subtaskManager.reorderSubtasksAsync(for: task, from: 0, to: 1)
        XCTAssertTrue(reorderResult.success)
        XCTAssertNotNil(reorderResult.reorderedSubtasks)
        XCTAssertEqual(reorderResult.reorderedSubtasks?.count, 2)
    }
    
    func testReorderSubtasksAsyncWithTimeout() async throws {
        // Test async subtask reordering with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Reordering Timeout", description: "Test Description for Reordering Timeout", priority: .medium)
        _ = await subtaskManager.createSubtaskAsync(title: "First Subtask Timeout", priority: .low, for: task)
        _ = await subtaskManager.createSubtaskAsync(title: "Second Subtask Timeout", priority: .medium, for: task)
        
        let reorderResult = await subtaskManager.reorderSubtasksAsync(for: task, from: 0, to: 1, timeout: 2.5)
        XCTAssertTrue(reorderResult.success)
        XCTAssertNotNil(reorderResult.reorderedSubtasks)
    }
    
    // MARK: - Async Nested Subtask Tests
    
    func testCreateNestedSubtaskAsync() async throws {
        // Test async nested subtask creation
        let task = await taskManager.createTaskAsync(title: "Test Task for Nested", description: "Test Description for Nested", priority: .medium)
        let parentSubtask = await subtaskManager.createSubtaskAsync(title: "Parent Subtask", priority: .medium, for: task)
        
        let nestedSubtask = await subtaskManager.createNestedSubtaskAsync(
            title: "Nested Subtask",
            priority: .high,
            for: parentSubtask,
            in: task
        )
        
        XCTAssertNotNil(nestedSubtask)
        XCTAssertEqual(nestedSubtask.title, "Nested Subtask")
        XCTAssertEqual(nestedSubtask.priority, .high)
    }
    
    func testGetNestedSubtasksAsync() async throws {
        // Test async nested subtask retrieval
        let task = await taskManager.createTaskAsync(title: "Test Task for Nested Retrieval", description: "Test Description for Nested Retrieval", priority: .medium)
        let parentSubtask = await subtaskManager.createSubtaskAsync(title: "Parent Subtask for Retrieval", priority: .medium, for: task)
        let nestedSubtask = await subtaskManager.createNestedSubtaskAsync(title: "Nested Subtask for Retrieval", priority: .high, for: parentSubtask, in: task)
        
        let nestedSubtasks = await subtaskManager.getNestedSubtasksAsync(for: parentSubtask, in: task)
        XCTAssertNotNil(nestedSubtasks)
        XCTAssertEqual(nestedSubtasks.count, 1)
        XCTAssertTrue(nestedSubtasks.contains { $0.id == nestedSubtask.id })
    }
    
    // MARK: - Async Bulk Operations Tests
    
    func testDeleteMultipleSubtasksAsync() async throws {
        // Test async deletion of multiple subtasks
        let task = await taskManager.createTaskAsync(title: "Test Task for Bulk Deletion", description: "Test Description for Bulk Deletion", priority: .medium)
        let subtask1 = await subtaskManager.createSubtaskAsync(title: "Bulk Subtask 1", priority: .low, for: task)
        let subtask2 = await subtaskManager.createSubtaskAsync(title: "Bulk Subtask 2", priority: .medium, for: task)
        
        let bulkResult = await subtaskManager.deleteMultipleSubtasksAsync(ids: [subtask1.id, subtask2.id], from: task)
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.deletedSubtaskIds)
        // Note: deletedSubtaskIds is non-optional [String], remove optional chaining
        XCTAssertEqual(bulkResult.deletedSubtaskIds.count, 2)
    }
    
    func testDeleteMultipleSubtasksAsyncWithTimeout() async throws {
        // Test async deletion of multiple subtasks with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Bulk Deletion Timeout", description: "Test Description for Bulk Deletion Timeout", priority: .medium)
        let subtask1 = await subtaskManager.createSubtaskAsync(title: "Bulk Timeout Subtask 1", priority: .low, for: task)
        let subtask2 = await subtaskManager.createSubtaskAsync(title: "Bulk Timeout Subtask 2", priority: .medium, for: task)
        
        let bulkResult = await subtaskManager.deleteMultipleSubtasksAsync(ids: [subtask1.id, subtask2.id], from: task, timeout: 3.0)
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.deletedSubtaskIds)
    }
    
    // MARK: - Async Subtask Statistics Tests
    
    func testGetSubtaskStatisticsAsync() async throws {
        // Test async retrieval of subtask statistics
        let task = await taskManager.createTaskAsync(title: "Test Task for Statistics", description: "Test Description for Statistics", priority: .medium)
        _ = await subtaskManager.createSubtaskAsync(title: "Statistics Subtask 1", priority: .low, for: task)
        _ = await subtaskManager.createSubtaskAsync(title: "Statistics Subtask 2", priority: .medium, for: task)
        
        let statistics = await subtaskManager.getSubtaskStatisticsAsync(for: task)
        XCTAssertNotNil(statistics)
        XCTAssertNotNil(statistics.totalSubtasks)
        XCTAssertNotNil(statistics.completedSubtasks)
        XCTAssertNotNil(statistics.pendingSubtasks)
        XCTAssertNotNil(statistics.completionPercentage)
        XCTAssertNotNil(statistics.statisticsTimestamp)
    }
    
    func testGetSubtaskStatisticsAsyncWithTimeout() async throws {
        // Test async retrieval of subtask statistics with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Statistics Timeout", description: "Test Description for Statistics Timeout", priority: .medium)
        let statistics = await subtaskManager.getSubtaskStatisticsAsync(for: task, timeout: 1.5)
        XCTAssertNotNil(statistics)
        XCTAssertNotNil(statistics.totalSubtasks)
    }
    
    // MARK: - Async Subtask Export/Import Tests
    
    func testExportSubtasksAsync() async throws {
        // Test async subtask export
        let task = await taskManager.createTaskAsync(title: "Test Task for Export", description: "Test Description for Export", priority: .medium)
        let exportResult = await subtaskManager.exportSubtasksAsync(for: task)
        XCTAssertTrue(exportResult.success)
        XCTAssertNotNil(exportResult.exportedData)
        XCTAssertNotNil(exportResult.exportTimestamp)
        XCTAssertNotNil(exportResult.exportFormat)
    }
    
    func testExportSubtasksAsyncWithTimeout() async throws {
        // Test async subtask export with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Export Timeout", description: "Test Description for Export Timeout", priority: .medium)
        let exportResult = await subtaskManager.exportSubtasksAsync(for: task, timeout: 2.0)
        XCTAssertTrue(exportResult.success)
        XCTAssertNotNil(exportResult.exportedData)
    }
    
    func testImportSubtasksAsync() async throws {
        // Test async subtask import
        let task = await taskManager.createTaskAsync(title: "Test Task for Import", description: "Test Description for Import", priority: .medium)
        let sampleData = Data("sample subtask data".utf8)
        let importResult = await subtaskManager.importSubtasksAsync(data: sampleData, for: task)
        XCTAssertTrue(importResult.success)
        XCTAssertNotNil(importResult.importedSubtaskCount)
        XCTAssertNotNil(importResult.importTimestamp)
    }
    
    func testImportSubtasksAsyncWithTimeout() async throws {
        // Test async subtask import with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Import Timeout", description: "Test Description for Import Timeout", priority: .medium)
        let sampleData = Data("sample subtask data timeout".utf8)
        let importResult = await subtaskManager.importSubtasksAsync(data: sampleData, for: task, timeout: 2.5)
        XCTAssertTrue(importResult.success)
        XCTAssertNotNil(importResult.importedSubtaskCount)
    }
    
    // MARK: - Async Subtask Health Check Tests
    
    func testPerformSubtaskHealthCheckAsync() async throws {
        // Test async subtask health check
        let task = await taskManager.createTaskAsync(title: "Test Task for Health Check", description: "Test Description for Health Check", priority: .medium)
        let healthCheck = await subtaskManager.performSubtaskHealthCheckAsync(for: task)
        XCTAssertNotNil(healthCheck)
        XCTAssertNotNil(healthCheck.overallHealth)
        XCTAssertNotNil(healthCheck.subtaskHealth)
        XCTAssertNotNil(healthCheck.systemHealth)
        XCTAssertNotNil(healthCheck.checkTimestamp)
    }
    
    func testPerformSubtaskHealthCheckAsyncWithTimeout() async throws {
        // Test async subtask health check with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Health Check Timeout", description: "Test Description for Health Check Timeout", priority: .medium)
        let healthCheck = await subtaskManager.performSubtaskHealthCheckAsync(for: task, timeout: 3.0)
        XCTAssertNotNil(healthCheck)
        XCTAssertNotNil(healthCheck.overallHealth)
    }
}
