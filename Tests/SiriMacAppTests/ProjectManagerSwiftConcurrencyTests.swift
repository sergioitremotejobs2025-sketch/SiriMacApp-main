import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class ProjectManagerSwiftConcurrencyTests: XCTestCase {
    
    var projectManager: ProjectManager!
    var taskManager: TaskManager!
    
    override func setUp() async throws {
        try await super.setUp()
        projectManager = ProjectManager.shared
        taskManager = TaskManager()
    }
    
    override func tearDown() async throws {
        projectManager = nil
        taskManager = nil
        try await super.tearDown()
    }
    
    // MARK: - Async Project Creation Tests
    
    func testCreateProjectAsync() async throws {
        // Test that projects can be created asynchronously
        let project = await projectManager.createProjectAsync(
            name: "Test Project",
            description: "Test Description"
        )
        
        XCTAssertNotNil(project)
        XCTAssertEqual(project.name, "Test Project")
        XCTAssertEqual(project.description, "Test Description")
        XCTAssertNotNil(project.createdAt)
        XCTAssertNotNil(project.id)
        XCTAssertFalse(project.isArchived)
    }
    
    func testCreateProjectAsyncWithTimeout() async throws {
        // Test project creation with timeout
        let project = await projectManager.createProjectAsync(
            name: "Test Project Timeout",
            description: "Test Description Timeout",
            timeout: 5.0
        )
        
        XCTAssertNotNil(project)
        XCTAssertEqual(project.name, "Test Project Timeout")
        XCTAssertEqual(project.description, "Test Description Timeout")
    }
    
    // MARK: - Async Project Retrieval Tests
    
    func testGetProjectAsync() async throws {
        // Test async project retrieval
        let project = await projectManager.createProjectAsync(
            name: "Test Project for Retrieval",
            description: "Test Description for Retrieval"
        )
        
        let retrievedProject = await projectManager.getProjectAsync(id: project.id)
        XCTAssertNotNil(retrievedProject)
        XCTAssertEqual(retrievedProject?.id, project.id)
        XCTAssertEqual(retrievedProject?.name, project.name)
    }
    
    func testGetProjectAsyncWithTimeout() async throws {
        // Test async project retrieval with timeout
        let project = await projectManager.createProjectAsync(
            name: "Test Project for Timeout Retrieval",
            description: "Test Description for Timeout Retrieval"
        )
        
        let retrievedProject = await projectManager.getProjectAsync(id: project.id, timeout: 3.0)
        XCTAssertNotNil(retrievedProject)
        XCTAssertEqual(retrievedProject?.id, project.id)
    }
    
    func testGetAllProjectsAsync() async throws {
        // Test async retrieval of all projects
        let project1 = await projectManager.createProjectAsync(name: "Project 1", description: "Description 1")
        let project2 = await projectManager.createProjectAsync(name: "Project 2", description: "Description 2")
        
        let allProjects = await projectManager.getAllProjectsAsync()
        XCTAssertNotNil(allProjects)
        XCTAssertGreaterThanOrEqual(allProjects.count, 2)
        XCTAssertTrue(allProjects.contains { $0.id == project1.id })
        XCTAssertTrue(allProjects.contains { $0.id == project2.id })
    }
    
    func testGetAllProjectsAsyncWithTimeout() async throws {
        // Test async retrieval of all projects with timeout
        let allProjects = await projectManager.getAllProjectsAsync(timeout: 2.0)
        XCTAssertNotNil(allProjects)
    }
    
    func testGetProjectsByNameAsync() async throws {
        // Test async retrieval of projects by name
        let importantProject = await projectManager.createProjectAsync(name: "Important Project", description: "Important project description")
        let regularProject = await projectManager.createProjectAsync(name: "Regular Project", description: "Regular project description")
        
        let importantProjects = await projectManager.getProjectsByNameAsync("Important")
        XCTAssertNotNil(importantProjects)
        XCTAssertTrue(importantProjects.contains { $0.id == importantProject.id })
        
        let regularProjects = await projectManager.getProjectsByNameAsync("Regular")
        XCTAssertNotNil(regularProjects)
        XCTAssertTrue(regularProjects.contains { $0.id == regularProject.id })
    }
    
    func testGetProjectsByNameAsyncWithTimeout() async throws {
        // Test async retrieval of projects by name with timeout
        let projects = await projectManager.getProjectsByNameAsync("Test", timeout: 1.5)
        XCTAssertNotNil(projects)
    }
    
    // MARK: - Async Project Update Tests
    
    func testUpdateProjectAsync() async throws {
        // Test async project update
        let project = await projectManager.createProjectAsync(
            name: "Original Name",
            description: "Original Description"
        )
        
        let updateResult = await projectManager.updateProjectAsync(
            id: project.id,
            name: "Updated Name",
            description: "Updated Description"
        )
        
        XCTAssertTrue(updateResult.success)
        XCTAssertNotNil(updateResult.updatedProject)
        XCTAssertEqual(updateResult.updatedProject?.name, "Updated Name")
        XCTAssertEqual(updateResult.updatedProject?.description, "Updated Description")
        XCTAssertNotNil(updateResult.updateTimestamp)
    }
    
    func testUpdateProjectAsyncWithTimeout() async throws {
        // Test async project update with timeout
        let project = await projectManager.createProjectAsync(
            name: "Original Name Timeout",
            description: "Original Description Timeout"
        )
        
        let updateResult = await projectManager.updateProjectAsync(
            id: project.id,
            name: "Updated Name Timeout",
            description: "Updated Description Timeout",
            timeout: 2.0
        )
        
        XCTAssertTrue(updateResult.success)
        XCTAssertNotNil(updateResult.updatedProject)
    }
    
    // MARK: - Async Project Deletion Tests
    
    func testDeleteProjectAsync() async throws {
        // Test async project deletion
        let project = await projectManager.createProjectAsync(
            name: "Project to Delete",
            description: "Description to Delete"
        )
        
        let deleteResult = await projectManager.deleteProjectAsync(id: project.id)
        XCTAssertTrue(deleteResult.success)
        XCTAssertNotNil(deleteResult.deletedProjectId)
        XCTAssertEqual(deleteResult.deletedProjectId, project.id)
        XCTAssertNotNil(deleteResult.deletionTimestamp)
    }
    
    func testDeleteProjectAsyncWithTimeout() async throws {
        // Test async project deletion with timeout
        let project = await projectManager.createProjectAsync(
            name: "Project to Delete Timeout",
            description: "Description to Delete Timeout"
        )
        
        let deleteResult = await projectManager.deleteProjectAsync(id: project.id, timeout: 1.5)
        XCTAssertTrue(deleteResult.success)
        XCTAssertNotNil(deleteResult.deletedProjectId)
    }
    
    // MARK: - Async Project Archiving Tests
    
    func testArchiveProjectAsync() async throws {
        // Test async project archiving
        let project = await projectManager.createProjectAsync(
            name: "Project to Archive",
            description: "Description to Archive"
        )
        
        let archiveResult = await projectManager.archiveProjectAsync(id: project.id)
        XCTAssertTrue(archiveResult.success)
        XCTAssertNotNil(archiveResult.archivedProject)
        XCTAssertTrue(archiveResult.archivedProject?.isArchived ?? false)
        XCTAssertNotNil(archiveResult.archiveTimestamp)
    }
    
    func testArchiveProjectAsyncWithTimeout() async throws {
        // Test async project archiving with timeout
        let project = await projectManager.createProjectAsync(
            name: "Project to Archive Timeout",
            description: "Description to Archive Timeout"
        )
        
        let archiveResult = await projectManager.archiveProjectAsync(id: project.id, timeout: 1.0)
        XCTAssertTrue(archiveResult.success)
        XCTAssertNotNil(archiveResult.archivedProject)
    }
    
    func testUnarchiveProjectAsync() async throws {
        // Test async project unarchiving
        let project = await projectManager.createProjectAsync(
            name: "Project to Unarchive",
            description: "Description to Unarchive"
        )
        
        // First archive the project
        _ = await projectManager.archiveProjectAsync(id: project.id)
        
        // Then unarchive it
        let unarchiveResult = await projectManager.unarchiveProjectAsync(id: project.id)
        XCTAssertTrue(unarchiveResult.success)
        XCTAssertNotNil(unarchiveResult.unarchivedProject)
        XCTAssertFalse(unarchiveResult.unarchivedProject?.isArchived ?? true)
    }
    
    // MARK: - Async Project Search Tests
    
    func testSearchProjectsAsync() async throws {
        // Test async project search
        let project1 = await projectManager.createProjectAsync(name: "Important Meeting Project", description: "Team sync meeting project")
        let project2 = await projectManager.createProjectAsync(name: "Code Review Project", description: "Review pull request project")
        
        let searchResults = await projectManager.searchProjectsAsync(query: "meeting")
        XCTAssertNotNil(searchResults)
        XCTAssertTrue(searchResults.contains { $0.id == project1.id })
        
        let codeSearchResults = await projectManager.searchProjectsAsync(query: "code")
        XCTAssertNotNil(codeSearchResults)
        XCTAssertTrue(codeSearchResults.contains { $0.id == project2.id })
    }
    
    func testSearchProjectsAsyncWithTimeout() async throws {
        // Test async project search with timeout
        let searchResults = await projectManager.searchProjectsAsync(query: "test", timeout: 2.0)
        XCTAssertNotNil(searchResults)
    }
    
    // MARK: - Async Task Management Tests
    
    func testAddTaskToProjectAsync() async throws {
        // Test async task addition to project
        let project = await projectManager.createProjectAsync(name: "Test Project", description: "Test Description")
        let task = await taskManager.createTaskAsync(title: "Test Task", description: "Test Description", priority: .medium)
        
        let addResult = await projectManager.addTaskToProjectAsync(taskId: task.id, projectId: project.id)
        XCTAssertTrue(addResult.success)
        XCTAssertNotNil(addResult.updatedProject)
        XCTAssertTrue(addResult.updatedProject?.taskIds.contains(task.id) ?? false)
    }
    
    func testRemoveTaskFromProjectAsync() async throws {
        // Test async task removal from project
        let project = await projectManager.createProjectAsync(name: "Test Project", description: "Test Description")
        let task = await taskManager.createTaskAsync(title: "Test Task", description: "Test Description", priority: .medium)
        
        // First add the task
        _ = await projectManager.addTaskToProjectAsync(taskId: task.id, projectId: project.id)
        
        // Then remove it
        let removeResult = await projectManager.removeTaskFromProjectAsync(taskId: task.id, projectId: project.id)
        XCTAssertTrue(removeResult.success)
        XCTAssertNotNil(removeResult.updatedProject)
        XCTAssertFalse(removeResult.updatedProject?.taskIds.contains(task.id) ?? true)
    }
    
    func testGetTasksForProjectAsync() async throws {
        // Test async retrieval of tasks for a project
        let project = await projectManager.createProjectAsync(name: "Test Project", description: "Test Description")
        let task1 = await taskManager.createTaskAsync(title: "Task 1", description: "Description 1", priority: .low)
        let task2 = await taskManager.createTaskAsync(title: "Task 2", description: "Description 2", priority: .medium)
        
        _ = await projectManager.addTaskToProjectAsync(taskId: task1.id, projectId: project.id)
        _ = await projectManager.addTaskToProjectAsync(taskId: task2.id, projectId: project.id)
        
        let tasks = await projectManager.getTasksForProjectAsync(projectId: project.id)
        XCTAssertNotNil(tasks)
        XCTAssertEqual(tasks.count, 2)
        XCTAssertTrue(tasks.contains { $0.id == task1.id })
        XCTAssertTrue(tasks.contains { $0.id == task2.id })
    }
    
    func testGetProjectForTaskAsync() async throws {
        // Test async retrieval of project for a task
        let project = await projectManager.createProjectAsync(name: "Test Project", description: "Test Description")
        let task = await taskManager.createTaskAsync(title: "Test Task", description: "Test Description", priority: .medium)
        
        _ = await projectManager.addTaskToProjectAsync(taskId: task.id, projectId: project.id)
        
        let foundProject = await projectManager.getProjectForTaskAsync(taskId: task.id)
        XCTAssertNotNil(foundProject)
        XCTAssertEqual(foundProject?.id, project.id)
    }
    
    // MARK: - Async Bulk Operations Tests
    
    func testArchiveMultipleProjectsAsync() async throws {
        // Test async archiving of multiple projects
        let project1 = await projectManager.createProjectAsync(name: "Bulk Project 1", description: "Description 1")
        let project2 = await projectManager.createProjectAsync(name: "Bulk Project 2", description: "Description 2")
        
        let bulkResult = await projectManager.archiveMultipleProjectsAsync(ids: [project1.id, project2.id])
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.archivedProjectIds)
        // Note: archivedProjectIds is non-optional [String], remove optional chaining
        XCTAssertEqual(bulkResult.archivedProjectIds.count, 2)
        XCTAssertTrue(bulkResult.archivedProjectIds.contains(project1.id))
        XCTAssertTrue(bulkResult.archivedProjectIds.contains(project2.id))
    }
    
    func testArchiveMultipleProjectsAsyncWithTimeout() async throws {
        // Test async archiving of multiple projects with timeout
        let project1 = await projectManager.createProjectAsync(name: "Bulk Timeout Project 1", description: "Description 1")
        let project2 = await projectManager.createProjectAsync(name: "Bulk Timeout Project 2", description: "Description 2")
        
        let bulkResult = await projectManager.archiveMultipleProjectsAsync(ids: [project1.id, project2.id], timeout: 3.0)
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.archivedProjectIds)
    }
    
    func testDeleteMultipleProjectsAsync() async throws {
        // Test async deletion of multiple projects
        let project1 = await projectManager.createProjectAsync(name: "Bulk Delete Project 1", description: "Description 1")
        let project2 = await projectManager.createProjectAsync(name: "Bulk Delete Project 2", description: "Description 2")
        
        let bulkResult = await projectManager.deleteMultipleProjectsAsync(ids: [project1.id, project2.id])
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.deletedProjectIds)
        // Note: deletedProjectIds is non-optional [String], remove optional chaining
        XCTAssertEqual(bulkResult.deletedProjectIds.count, 2)
    }
    
    func testDeleteMultipleProjectsAsyncWithTimeout() async throws {
        // Test async deletion of multiple projects with timeout
        let project1 = await projectManager.createProjectAsync(name: "Bulk Delete Timeout Project 1", description: "Description 1")
        let project2 = await projectManager.createProjectAsync(name: "Bulk Delete Timeout Project 2", description: "Description 2")
        
        let bulkResult = await projectManager.deleteMultipleProjectsAsync(ids: [project1.id, project2.id], timeout: 2.5)
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.deletedProjectIds)
    }
    
    // MARK: - Async Project Statistics Tests
    
    func testGetProjectStatisticsAsync() async throws {
        // Test async retrieval of project statistics
        let project = await projectManager.createProjectAsync(name: "Test Project", description: "Test Description")
        let task1 = await taskManager.createTaskAsync(title: "Task 1", description: "Description 1", priority: .low)
        let task2 = await taskManager.createTaskAsync(title: "Task 2", description: "Description 2", priority: .medium)
        
        _ = await projectManager.addTaskToProjectAsync(taskId: task1.id, projectId: project.id)
        _ = await projectManager.addTaskToProjectAsync(taskId: task2.id, projectId: project.id)
        
        let statistics = await projectManager.getProjectStatisticsAsync(projectId: project.id)
        XCTAssertNotNil(statistics)
        XCTAssertNotNil(statistics.totalTasks)
        XCTAssertNotNil(statistics.completedTasks)
        XCTAssertNotNil(statistics.pendingTasks)
        XCTAssertNotNil(statistics.completionPercentage)
        XCTAssertNotNil(statistics.statisticsTimestamp)
    }
    
    func testGetProjectStatisticsAsyncWithTimeout() async throws {
        // Test async retrieval of project statistics with timeout
        let project = await projectManager.createProjectAsync(name: "Test Project Timeout", description: "Test Description Timeout")
        let statistics = await projectManager.getProjectStatisticsAsync(projectId: project.id, timeout: 1.5)
        XCTAssertNotNil(statistics)
        XCTAssertNotNil(statistics.totalTasks)
    }
    
    // MARK: - Async Project Export/Import Tests
    
    func testExportProjectsAsync() async throws {
        // Test async project export
        let exportResult = await projectManager.exportProjectsAsync()
        XCTAssertTrue(exportResult.success)
        XCTAssertNotNil(exportResult.exportedData)
        XCTAssertNotNil(exportResult.exportTimestamp)
        XCTAssertNotNil(exportResult.exportFormat)
    }
    
    func testExportProjectsAsyncWithTimeout() async throws {
        // Test async project export with timeout
        let exportResult = await projectManager.exportProjectsAsync(timeout: 2.0)
        XCTAssertTrue(exportResult.success)
        XCTAssertNotNil(exportResult.exportedData)
    }
    
    func testImportProjectsAsync() async throws {
        // Test async project import
        let sampleData = Data("sample project data".utf8)
        let importResult = await projectManager.importProjectsAsync(data: sampleData)
        XCTAssertTrue(importResult.success)
        XCTAssertNotNil(importResult.importedProjectCount)
        XCTAssertNotNil(importResult.importTimestamp)
    }
    
    func testImportProjectsAsyncWithTimeout() async throws {
        // Test async project import with timeout
        let sampleData = Data("sample project data timeout".utf8)
        let importResult = await projectManager.importProjectsAsync(data: sampleData, timeout: 2.5)
        XCTAssertTrue(importResult.success)
        XCTAssertNotNil(importResult.importedProjectCount)
    }
    
    // MARK: - Async Project Health Check Tests
    
    func testPerformProjectHealthCheckAsync() async throws {
        // Test async project health check
        let healthCheck = await projectManager.performProjectHealthCheckAsync()
        XCTAssertNotNil(healthCheck)
        XCTAssertNotNil(healthCheck.overallHealth)
        XCTAssertNotNil(healthCheck.projectHealth)
        XCTAssertNotNil(healthCheck.systemHealth)
        XCTAssertNotNil(healthCheck.checkTimestamp)
    }
    
    func testPerformProjectHealthCheckAsyncWithTimeout() async throws {
        // Test async project health check with timeout
        let healthCheck = await projectManager.performProjectHealthCheckAsync(timeout: 3.0)
        XCTAssertNotNil(healthCheck)
        XCTAssertNotNil(healthCheck.overallHealth)
    }
}
