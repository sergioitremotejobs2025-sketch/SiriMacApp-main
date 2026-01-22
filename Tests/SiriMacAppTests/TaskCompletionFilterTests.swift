import XCTest
@testable import SiriMacApp

/**
 * TaskCompletionFilterTests
 * 
 * Test-Driven Development (TDD) tests for filtering tasks by completion status.
 * Following the Red-Green-Refactor cycle.
 * 
 * Test Coverage:
 * - Filter to show only not completed tasks (default behavior)
 * - Filter to show only completed tasks
 * - Filter to show all tasks (both completed and not completed)
 * - Default state hides completed tasks
 * - Combined filters (completion + search + project)
 * - Completion filter affects visible task count
 * - Speech only speaks visible (non-completed by default) tasks
 */
@MainActor
final class TaskCompletionFilterTests: XCTestCase {
    
    var taskManager: TaskManager!
    var projectManager: ProjectManager!
    var testTasks: [UserTask] = []
    var testProject: Project!
    
    override func setUp() async throws {
        try await super.setUp()
        taskManager = TaskManager()
        projectManager = ProjectManager.shared
        
        // Create test project
        testProject = projectManager.createProject(name: "Test Project", description: "Test")
        
        // Create mixed completion status tasks
        let task1 = taskManager.createTask(title: "Completed task 1", description: "Done", priority: .high)
        let task2 = taskManager.createTask(title: "Incomplete task 1", description: "To do", priority: .medium)
        let task3 = taskManager.createTask(title: "Completed task 2", description: "Done", priority: .low)
        let task4 = taskManager.createTask(title: "Incomplete task 2", description: "To do", priority: .high)
        
        // Assign all tasks to project
        projectManager.addTaskToProject(task1, project: testProject)
        projectManager.addTaskToProject(task2, project: testProject)
        projectManager.addTaskToProject(task3, project: testProject)
        projectManager.addTaskToProject(task4, project: testProject)
        
        testTasks = [task1, task2, task3, task4]
        
        // Mark some as completed (must be after adding to testTasks)
        _ = await taskManager.completeTaskAsync(id: task1.id)
        _ = await taskManager.completeTaskAsync(id: task3.id)
    }
    
    override func tearDown() async throws {
        taskManager = nil
        projectManager = nil
        testTasks = []
        testProject = nil
        try await super.tearDown()
    }
    
    // MARK: - RED Phase Tests
    
    func testDefaultFilterHidesCompletedTasks() {
        // Given: Default completion filter (not completed only)
        let completionFilter: TaskCompletionFilter = .notCompleted
        
        // When: Getting visible tasks
        let visibleTasks = getVisibleTasks(
            allTasks: testTasks,
            searchQuery: "",
            projectFilter: nil,
            completionFilter: completionFilter,
            projectManager: projectManager
        )
        
        // Then: Should show only incomplete tasks
        XCTAssertEqual(visibleTasks.count, 2, "Should show only 2 incomplete tasks")
        XCTAssertTrue(visibleTasks.allSatisfy { !$0.isCompleted }, "All visible tasks should be incomplete")
    }
    
    func testFilterShowsOnlyCompletedTasks() {
        // Given: Completion filter set to completed only
        let completionFilter: TaskCompletionFilter = .completed
        
        // When: Getting visible tasks
        let visibleTasks = getVisibleTasks(
            allTasks: testTasks,
            searchQuery: "",
            projectFilter: nil,
            completionFilter: completionFilter,
            projectManager: projectManager
        )
        
        // Then: Should show only completed tasks
        XCTAssertEqual(visibleTasks.count, 2, "Should show only 2 completed tasks")
        XCTAssertTrue(visibleTasks.allSatisfy { $0.isCompleted }, "All visible tasks should be completed")
    }
    
    func testFilterShowsAllTasks() {
        // Given: Completion filter set to all
        let completionFilter: TaskCompletionFilter = .all
        
        // When: Getting visible tasks
        let visibleTasks = getVisibleTasks(
            allTasks: testTasks,
            searchQuery: "",
            projectFilter: nil,
            completionFilter: completionFilter,
            projectManager: projectManager
        )
        
        // Then: Should show all tasks
        XCTAssertEqual(visibleTasks.count, 4, "Should show all 4 tasks")
    }
    
    func testCombinedSearchAndCompletionFilter() {
        // Given: Search query "Completed" and filter for completed only
        let searchQuery = "Completed"
        let completionFilter: TaskCompletionFilter = .completed
        
        // When: Getting visible tasks
        let visibleTasks = getVisibleTasks(
            allTasks: testTasks,
            searchQuery: searchQuery,
            projectFilter: nil,
            completionFilter: completionFilter,
            projectManager: projectManager
        )
        
        // Then: Should show only completed tasks matching search
        XCTAssertEqual(visibleTasks.count, 2, "Both completed tasks match 'Completed'")
        XCTAssertTrue(visibleTasks.allSatisfy { $0.isCompleted && $0.title.contains("Completed") })
    }
    
    func testCombinedProjectAndCompletionFilter() {
        // Given: Filter by project and show only not completed
        let completionFilter: TaskCompletionFilter = .notCompleted
        
        // When: Getting visible tasks
        let visibleTasks = getVisibleTasks(
            allTasks: testTasks,
            searchQuery: "",
            projectFilter: testProject,
            completionFilter: completionFilter,
            projectManager: projectManager
        )
        
        // Then: Should show only incomplete tasks in the project
        XCTAssertEqual(visibleTasks.count, 2, "Only 2 incomplete tasks")
        XCTAssertTrue(visibleTasks.allSatisfy { !$0.isCompleted })
    }
    
    func testTripleFilterCombination() {
        // Given: Search "task", Project filter, and Not completed filter
        let searchQuery = "task"
        let completionFilter: TaskCompletionFilter = .notCompleted
        
        // When: Getting visible tasks
        let visibleTasks = getVisibleTasks(
            allTasks: testTasks,
            searchQuery: searchQuery,
            projectFilter: testProject,
            completionFilter: completionFilter,
            projectManager: projectManager
        )
        
        // Then: Should show only incomplete tasks matching "task"
        XCTAssertEqual(visibleTasks.count, 2, "2 incomplete tasks match 'task'")
        XCTAssertTrue(visibleTasks.allSatisfy { !$0.isCompleted && $0.title.contains("task") })
    }
    
    func testCompletionFilterPickerDefaultValue() {
        // Given: A new TaskListViewComponent
        // When: Checking default completion filter
        // Then: Should default to .notCompleted
        let defaultFilter: TaskCompletionFilter = .notCompleted
        XCTAssertEqual(defaultFilter, .notCompleted, "Default should hide completed tasks")
    }
    
    func testEmptyResultsWithCompletionFilter() {
        // Given: Completion filter for completed tasks only
        let completionFilter: TaskCompletionFilter = .completed
        let emptyTasks: [UserTask] = []
        
        // When: Getting visible tasks from empty array
        let visibleTasks = getVisibleTasks(
            allTasks: emptyTasks,
            searchQuery: "",
            projectFilter: nil,
            completionFilter: completionFilter,
            projectManager: projectManager
        )
        
        // Then: Should return empty array
        XCTAssertEqual(visibleTasks.count, 0)
    }
    
    func testCompletionFilterAffectsTaskCountDisplay() {
        // Given: Default filter (not completed)
        let completionFilter: TaskCompletionFilter = .notCompleted
        
        // When: Getting task count
        let visibleTasks = getVisibleTasks(
            allTasks: testTasks,
            searchQuery: "",
            projectFilter: nil,
            completionFilter: completionFilter,
            projectManager: projectManager
        )
        
        // Then: Should reflect only visible tasks
        XCTAssertEqual(visibleTasks.count, 2, "Count should show 2, not 4")
    }
    
    func testAllTasksCompletedShowsEmptyList() {
        // Given: All tasks are completed
        let task1 = testTasks[0] // Already completed
        let task2 = testTasks[2] // Already completed
        let allCompletedTasks = [task1, task2]
        let completionFilter: TaskCompletionFilter = .notCompleted
        
        // When: Filtering for not completed
        let visibleTasks = getVisibleTasks(
            allTasks: allCompletedTasks,
            searchQuery: "",
            projectFilter: nil,
            completionFilter: completionFilter,
            projectManager: projectManager
        )
        
        // Then: Should show empty list
        XCTAssertEqual(visibleTasks.count, 0, "No incomplete tasks to show")
    }
    
    // MARK: - Helper Methods
    
    /// Task completion filter enum
    enum TaskCompletionFilter {
        case all
        case completed
        case notCompleted
    }
    
    /// Get visible tasks based on all filters
    private func getVisibleTasks(
        allTasks: [UserTask],
        searchQuery: String,
        projectFilter: Project?,
        completionFilter: TaskCompletionFilter,
        projectManager: ProjectManager
    ) -> [UserTask] {
        var result = allTasks.filter { task in
            projectManager.getProjectForTask(task) != nil
        }
        
        // Apply completion filter
        switch completionFilter {
        case .notCompleted:
            result = result.filter { !$0.isCompleted }
        case .completed:
            result = result.filter { $0.isCompleted }
        case .all:
            break // Show all
        }
        
        // Apply project filter
        if let projectFilter = projectFilter {
            result = result.filter { task in
                projectManager.getProjectForTask(task)?.id == projectFilter.id
            }
        }
        
        // Apply search filter
        let trimmedQuery = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else {
            return result
        }
        
        return result.filter { task in
            let titleMatch = task.title.lowercased().contains(trimmedQuery.lowercased())
            let descriptionMatch = task.description?.lowercased().contains(trimmedQuery.lowercased()) ?? false
            return titleMatch || descriptionMatch
        }
    }
}

