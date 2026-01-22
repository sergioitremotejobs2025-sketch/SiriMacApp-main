import XCTest
@testable import SiriMacApp

/**
 * TaskSearchFilterTests
 * 
 * Test-Driven Development (TDD) tests for task search and filter functionality.
 * Following the Red-Green-Refactor cycle.
 * 
 * Test Coverage:
 * - Search by task title
 * - Case-insensitive search
 * - Empty search returns all tasks
 * - Search with no results returns empty array
 * - Search by partial matches
 * - Filter by project
 * - Combined search and project filtering
 */
@MainActor
final class TaskSearchFilterTests: XCTestCase {
    
    var taskManager: TaskManager!
    var projectManager: ProjectManager!
    var testTasks: [UserTask] = []
    var testProjects: [Project] = []
    
    override func setUp() async throws {
        try await super.setUp()
        taskManager = TaskManager()
        projectManager = ProjectManager.shared
        
        // Create test projects
        let workProject = projectManager.createProject(name: "Work", description: "Work tasks")
        let personalProject = projectManager.createProject(name: "Personal", description: "Personal tasks")
        testProjects = [workProject, personalProject]
        
        // Create test tasks
        let task1 = taskManager.createTask(title: "Buy groceries", description: "Milk and bread", priority: .high)
        let task2 = taskManager.createTask(title: "Write report", description: "Q4 financial report", priority: .medium)
        let task3 = taskManager.createTask(title: "Call dentist", description: "Schedule appointment", priority: .low)
        let task4 = taskManager.createTask(title: "Buy birthday gift", description: "For Sarah", priority: .medium)
        let task5 = taskManager.createTask(title: "Review code", description: "PR #123", priority: .high)
        
        // Assign tasks to projects
        projectManager.addTaskToProject(task2, project: workProject)
        projectManager.addTaskToProject(task5, project: workProject)
        projectManager.addTaskToProject(task1, project: personalProject)
        projectManager.addTaskToProject(task3, project: personalProject)
        projectManager.addTaskToProject(task4, project: personalProject)
        
        testTasks = [task1, task2, task3, task4, task5]
    }
    
    override func tearDown() async throws {
        taskManager = nil
        projectManager = nil
        testTasks = []
        testProjects = []
        try await super.tearDown()
    }
    
    // MARK: - Red Phase Tests (Write failing tests first)
    
    func testSearchTasksByTitle_ExactMatch() {
        // Given: A search query matching a task title exactly
        let searchQuery = "Buy groceries"
        
        // When: Filtering tasks by the search query
        let filteredTasks = filterTasks(tasks: testTasks, searchQuery: searchQuery)
        
        // Then: Should return only the matching task
        XCTAssertEqual(filteredTasks.count, 1)
        XCTAssertEqual(filteredTasks.first?.title, "Buy groceries")
    }
    
    func testSearchTasksByTitle_PartialMatch() {
        // Given: A search query with partial text
        let searchQuery = "Buy"
        
        // When: Filtering tasks by the search query
        let filteredTasks = filterTasks(tasks: testTasks, searchQuery: searchQuery)
        
        // Then: Should return all tasks containing "Buy"
        XCTAssertEqual(filteredTasks.count, 2)
        XCTAssertTrue(filteredTasks.contains { $0.title.contains("Buy") })
    }
    
    func testSearchTasksByTitle_CaseInsensitive() {
        // Given: A search query with different case
        let searchQuery = "buy"
        
        // When: Filtering tasks by the search query
        let filteredTasks = filterTasks(tasks: testTasks, searchQuery: searchQuery)
        
        // Then: Should return matching tasks regardless of case
        XCTAssertEqual(filteredTasks.count, 2)
        XCTAssertTrue(filteredTasks.allSatisfy { $0.title.lowercased().contains("buy") })
    }
    
    func testSearchTasksByTitle_EmptyQuery() {
        // Given: An empty search query
        let searchQuery = ""
        
        // When: Filtering tasks with empty query
        let filteredTasks = filterTasks(tasks: testTasks, searchQuery: searchQuery)
        
        // Then: Should return all tasks
        XCTAssertEqual(filteredTasks.count, testTasks.count)
    }
    
    func testSearchTasksByTitle_NoResults() {
        // Given: A search query that matches no tasks
        let searchQuery = "NonexistentTask"
        
        // When: Filtering tasks by the search query
        let filteredTasks = filterTasks(tasks: testTasks, searchQuery: searchQuery)
        
        // Then: Should return empty array
        XCTAssertEqual(filteredTasks.count, 0)
    }
    
    func testSearchTasksByTitle_WhitespaceHandling() {
        // Given: A search query with leading/trailing whitespace
        let searchQuery = "  Buy  "
        
        // When: Filtering tasks by the search query
        let filteredTasks = filterTasks(tasks: testTasks, searchQuery: searchQuery)
        
        // Then: Should trim whitespace and return matching tasks
        XCTAssertEqual(filteredTasks.count, 2)
    }
    
    func testSearchTasksByDescription() {
        // Given: A search query matching task description
        let searchQuery = "appointment"
        
        // When: Filtering tasks by the search query
        let filteredTasks = filterTasks(tasks: testTasks, searchQuery: searchQuery)
        
        // Then: Should return tasks with matching description
        XCTAssertEqual(filteredTasks.count, 1)
        XCTAssertEqual(filteredTasks.first?.title, "Call dentist")
    }
    
    // MARK: - Project Filter Tests
    
    func testFilterTasksByProject_SpecificProject() {
        // Given: A specific project filter
        let workProject = testProjects.first { $0.name == "Work" }!
        
        // When: Filtering tasks by the work project
        let filteredTasks = filterTasksByProject(tasks: testTasks, projectManager: projectManager, selectedProject: workProject)
        
        // Then: Should return only tasks in the Work project
        XCTAssertEqual(filteredTasks.count, 2)
        XCTAssertTrue(filteredTasks.allSatisfy { task in
            projectManager.getProjectForTask(task)?.id == workProject.id
        })
    }
    
    func testFilterTasksByProject_NoProjectFilter() {
        // Given: No project filter (nil)
        
        // When: Filtering tasks with no project filter
        let filteredTasks = filterTasksByProject(tasks: testTasks, projectManager: projectManager, selectedProject: nil)
        
        // Then: Should return all tasks
        XCTAssertEqual(filteredTasks.count, testTasks.count)
    }
    
    func testFilterTasksByProject_OnlyTasksWithProject() {
        // Given: Filter to show only tasks with a project
        let workProject = testProjects.first { $0.name == "Work" }!
        
        // When: Filtering tasks by project
        let filteredTasks = filterTasksByProject(tasks: testTasks, projectManager: projectManager, selectedProject: workProject)
        
        // Then: All returned tasks should have the selected project
        XCTAssertTrue(filteredTasks.allSatisfy { task in
            projectManager.getProjectForTask(task) != nil
        })
    }
    
    func testCombinedSearchAndProjectFilter() {
        // Given: A search query AND a project filter
        let searchQuery = "Buy"
        let personalProject = testProjects.first { $0.name == "Personal" }!
        
        // When: Applying both filters
        let filteredTasks = filterTasksCombined(
            tasks: testTasks,
            searchQuery: searchQuery,
            projectManager: projectManager,
            selectedProject: personalProject
        )
        
        // Then: Should return only tasks matching both criteria
        XCTAssertEqual(filteredTasks.count, 2) // "Buy groceries" and "Buy birthday gift"
        XCTAssertTrue(filteredTasks.allSatisfy { task in
            task.title.contains("Buy") && projectManager.getProjectForTask(task)?.id == personalProject.id
        })
    }
    
    func testCombinedSearchAndProjectFilter_NoMatches() {
        // Given: A search query that doesn't match tasks in selected project
        let searchQuery = "Review"
        let personalProject = testProjects.first { $0.name == "Personal" }!
        
        // When: Applying both filters
        let filteredTasks = filterTasksCombined(
            tasks: testTasks,
            searchQuery: searchQuery,
            projectManager: projectManager,
            selectedProject: personalProject
        )
        
        // Then: Should return empty array (Review code is in Work project)
        XCTAssertEqual(filteredTasks.count, 0)
    }
    
    // MARK: - Helper Methods (To be implemented in Green phase)
    
    /// Filter tasks based on search query
    /// - Parameters:
    ///   - tasks: Array of tasks to filter
    ///   - searchQuery: Search query string
    /// - Returns: Filtered array of tasks
    private func filterTasks(tasks: [UserTask], searchQuery: String) -> [UserTask] {
        let trimmedQuery = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // If search query is empty, return all tasks
        guard !trimmedQuery.isEmpty else {
            return tasks
        }
        
        // Filter tasks by title or description (case-insensitive)
        return tasks.filter { task in
            let titleMatch = task.title.lowercased().contains(trimmedQuery.lowercased())
            let descriptionMatch = task.description?.lowercased().contains(trimmedQuery.lowercased()) ?? false
            return titleMatch || descriptionMatch
        }
    }
    
    /// Filter tasks by project
    /// - Parameters:
    ///   - tasks: Array of tasks to filter
    ///   - projectManager: Project manager instance
    ///   - selectedProject: Project to filter by (nil means all projects)
    /// - Returns: Filtered array of tasks
    private func filterTasksByProject(tasks: [UserTask], projectManager: ProjectManager, selectedProject: Project?) -> [UserTask] {
        // If no project filter, return all tasks
        guard let selectedProject = selectedProject else {
            return tasks
        }
        
        // Filter tasks by project
        return tasks.filter { task in
            projectManager.getProjectForTask(task)?.id == selectedProject.id
        }
    }
    
    /// Filter tasks by both search query and project
    /// - Parameters:
    ///   - tasks: Array of tasks to filter
    ///   - searchQuery: Search query string
    ///   - projectManager: Project manager instance
    ///   - selectedProject: Project to filter by
    /// - Returns: Filtered array of tasks
    private func filterTasksCombined(tasks: [UserTask], searchQuery: String, projectManager: ProjectManager, selectedProject: Project?) -> [UserTask] {
        // First apply project filter
        let projectFiltered = filterTasksByProject(tasks: tasks, projectManager: projectManager, selectedProject: selectedProject)
        
        // Then apply search filter
        return filterTasks(tasks: projectFiltered, searchQuery: searchQuery)
    }
}

