import XCTest
@testable import SiriMacApp

/**
 * FilteredTaskSpeechTests
 * 
 * Test-Driven Development (TDD) tests for speaking filtered tasks only.
 * Following the Red-Green-Refactor cycle.
 * 
 * Test Coverage:
 * - Speak only filtered tasks, not all tasks
 * - Respect search query filter
 * - Respect project filter
 * - Combined filters affect speech
 * - Empty filter shows all tasks
 */
@MainActor
final class FilteredTaskSpeechTests: XCTestCase {
    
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
    
    // MARK: - RED Phase Tests
    
    func testGetVisibleTasksWithNoFilters() {
        // Given: No filters applied
        let searchQuery = ""
        let projectFilter: Project? = nil
        
        // When: Getting visible tasks
        let visibleTasks = getVisibleTasks(
            allTasks: testTasks,
            searchQuery: searchQuery,
            projectFilter: projectFilter,
            projectManager: projectManager
        )
        
        // Then: Should return all tasks with projects
        XCTAssertEqual(visibleTasks.count, 5, "All tasks should be visible with no filters")
    }
    
    func testGetVisibleTasksWithSearchFilter() {
        // Given: Search query "Buy"
        let searchQuery = "Buy"
        let projectFilter: Project? = nil
        
        // When: Getting visible tasks
        let visibleTasks = getVisibleTasks(
            allTasks: testTasks,
            searchQuery: searchQuery,
            projectFilter: projectFilter,
            projectManager: projectManager
        )
        
        // Then: Should return only tasks matching "Buy"
        XCTAssertEqual(visibleTasks.count, 2, "Only 2 tasks contain 'Buy'")
        XCTAssertTrue(visibleTasks.allSatisfy { $0.title.contains("Buy") })
    }
    
    func testGetVisibleTasksWithProjectFilter() {
        // Given: Project filter for "Work"
        let searchQuery = ""
        let workProject = testProjects.first { $0.name == "Work" }!
        
        // When: Getting visible tasks
        let visibleTasks = getVisibleTasks(
            allTasks: testTasks,
            searchQuery: searchQuery,
            projectFilter: workProject,
            projectManager: projectManager
        )
        
        // Then: Should return only Work project tasks
        XCTAssertEqual(visibleTasks.count, 2, "Only 2 tasks in Work project")
        XCTAssertTrue(visibleTasks.allSatisfy { task in
            projectManager.getProjectForTask(task)?.id == workProject.id
        })
    }
    
    func testGetVisibleTasksWithCombinedFilters() {
        // Given: Search "Buy" AND Personal project filter
        let searchQuery = "Buy"
        let personalProject = testProjects.first { $0.name == "Personal" }!
        
        // When: Getting visible tasks
        let visibleTasks = getVisibleTasks(
            allTasks: testTasks,
            searchQuery: searchQuery,
            projectFilter: personalProject,
            projectManager: projectManager
        )
        
        // Then: Should return only tasks matching both filters
        XCTAssertEqual(visibleTasks.count, 2, "2 'Buy' tasks in Personal project")
    }
    
    func testSpeakOnlyVisibleTasks() {
        // Given: Filtered task list
        let visibleTasks = testTasks.filter { $0.title.contains("Buy") }
        
        // When: Preparing speech content
        let speechText = prepareSpeechForTasks(visibleTasks)
        
        // Then: Should only include visible tasks
        XCTAssertTrue(speechText.contains("Buy groceries"))
        XCTAssertTrue(speechText.contains("Buy birthday gift"))
        XCTAssertFalse(speechText.contains("Write report"))
        XCTAssertFalse(speechText.contains("Review code"))
    }
    
    func testSpeechTextFormatting() {
        // Given: A list of tasks
        let tasks = [testTasks[0], testTasks[1]]
        
        // When: Preparing speech content
        let speechText = prepareSpeechForTasks(tasks)
        
        // Then: Should include task count and titles
        XCTAssertTrue(speechText.contains("2 tasks"), "Should mention task count")
        XCTAssertTrue(speechText.contains(tasks[0].title))
        XCTAssertTrue(speechText.contains(tasks[1].title))
    }
    
    func testEmptyFilteredListSpeech() {
        // Given: No visible tasks (all filtered out)
        let visibleTasks: [UserTask] = []
        
        // When: Preparing speech content
        let speechText = prepareSpeechForTasks(visibleTasks)
        
        // Then: Should indicate no tasks
        XCTAssertTrue(speechText.contains("No tasks") || speechText.contains("0 tasks"))
    }
    
    func testSpeechIncludesOnlyVisibleTaskDetails() {
        // Given: Search filter that returns 1 task
        let searchQuery = "dentist"
        let visibleTasks = testTasks.filter { $0.title.lowercased().contains(searchQuery.lowercased()) }
        
        // When: Preparing speech
        let speechText = prepareSpeechForTasks(visibleTasks)
        
        // Then: Should only speak about the dentist task
        XCTAssertEqual(visibleTasks.count, 1)
        XCTAssertTrue(speechText.contains("Call dentist"))
        XCTAssertFalse(speechText.contains("Buy groceries"))
    }
    
    // MARK: - Helper Methods
    
    /// Get visible tasks based on current filters
    private func getVisibleTasks(
        allTasks: [UserTask],
        searchQuery: String,
        projectFilter: Project?,
        projectManager: ProjectManager
    ) -> [UserTask] {
        var result = allTasks.filter { task in
            projectManager.getProjectForTask(task) != nil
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
    
    /// Prepare speech text for given tasks
    private func prepareSpeechForTasks(_ tasks: [UserTask]) -> String {
        guard !tasks.isEmpty else {
            return "No tasks to display"
        }
        
        var speech = "\(tasks.count) task\(tasks.count == 1 ? "" : "s"). "
        
        for task in tasks {
            speech += "\(task.title). "
        }
        
        return speech
    }
}

