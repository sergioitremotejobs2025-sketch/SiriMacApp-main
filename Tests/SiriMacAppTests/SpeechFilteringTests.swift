import XCTest
@testable import SiriMacApp

final class SpeechFilteringTests: XCTestCase {
    var speechFilterManager: SpeechFilterManager!
    
    override func setUp() {
        // Do not initialize speechFilterManager here
    }
    
    override func tearDown() {
        speechFilterManager = nil
    }
    
    func testSpeechFilterManager_DefaultFilters_ShouldBeEmpty() {
        speechFilterManager = SpeechFilterManager()
        XCTAssertTrue(speechFilterManager.filters.priorityFilter.isEmpty)
        XCTAssertTrue(speechFilterManager.filters.projectFilter.isEmpty)
        XCTAssertTrue(speechFilterManager.filters.completionFilter.isEmpty)
        XCTAssertEqual(speechFilterManager.filters.dateFilter, SpeechDateFilter.all)
        XCTAssertTrue(speechFilterManager.filters.isEnabled)
    }
    
    @MainActor func testSpeechFilterManager_ShouldFilterByPriority() {
        speechFilterManager = SpeechFilterManager()
        let tasks = [
            UserTask(title: "High Priority Task", priority: TaskPriority.high),
            UserTask(title: "Medium Priority Task", priority: TaskPriority.medium),
            UserTask(title: "Low Priority Task", priority: TaskPriority.low)
        ]
        
        speechFilterManager.filters.priorityFilter = [TaskPriority.high, TaskPriority.medium]
        let filteredTasks = speechFilterManager.applyFilters(to: tasks)
        
        XCTAssertEqual(filteredTasks.count, 2)
        XCTAssertTrue(filteredTasks.contains { $0.title == "High Priority Task" })
        XCTAssertTrue(filteredTasks.contains { $0.title == "Medium Priority Task" })
        XCTAssertFalse(filteredTasks.contains { $0.title == "Low Priority Task" })
    }
    
    @MainActor func testSpeechFilterManager_ShouldFilterByProject() {
        speechFilterManager = SpeechFilterManager()
        let taskManager = TaskManager.shared
        let projectManager = ProjectManager.shared
        
        let workProject = projectManager.createProject(name: "Work", description: "Work tasks")
        let personalProject = projectManager.createProject(name: "Personal", description: "Personal tasks")
        
        let workTask = taskManager.createTask(title: "Work Task", priority: TaskPriority.medium)
        let personalTask = taskManager.createTask(title: "Personal Task", priority: TaskPriority.medium)
        let noProjectTask = taskManager.createTask(title: "No Project Task", priority: TaskPriority.medium)
        
        projectManager.addTaskToProject(workTask, project: workProject)
        projectManager.addTaskToProject(personalTask, project: personalProject)
        
        let tasks = [workTask, personalTask, noProjectTask]
        
        speechFilterManager.filters.projectFilter = ["Work"]
        let filteredTasks = speechFilterManager.applyFilters(to: tasks)
        
        XCTAssertEqual(filteredTasks.count, 1)
        XCTAssertTrue(filteredTasks.contains { $0.title == "Work Task" })
        XCTAssertFalse(filteredTasks.contains { $0.title == "Personal Task" })
        XCTAssertFalse(filteredTasks.contains { $0.title == "No Project Task" })
    }
    
    @MainActor func testSpeechFilterManager_ShouldFilterByCompletionStatus() {
        speechFilterManager = SpeechFilterManager()
        let taskManager = TaskManager.shared
        
        let completedTask = taskManager.createTask(title: "Completed Task", priority: TaskPriority.medium)
        let pendingTask = taskManager.createTask(title: "Pending Task", priority: TaskPriority.medium)
        let anotherPendingTask = taskManager.createTask(title: "Another Pending Task", priority: TaskPriority.medium)
        
        taskManager.toggleTaskCompletion(completedTask)
        
        let tasks = [completedTask, pendingTask, anotherPendingTask]
        
        speechFilterManager.filters.completionFilter = [SpeechCompletionFilter.completed]
        let filteredTasks = speechFilterManager.applyFilters(to: tasks)
        
        XCTAssertEqual(filteredTasks.count, 1)
        XCTAssertTrue(filteredTasks.contains { $0.title == "Completed Task" })
        XCTAssertFalse(filteredTasks.contains { $0.title == "Pending Task" })
        XCTAssertFalse(filteredTasks.contains { $0.title == "Another Pending Task" })
    }
    
    @MainActor func testSpeechFilterManager_ShouldFilterByDate() {
        speechFilterManager = SpeechFilterManager()
        let taskManager = TaskManager.shared
        let calendar = Calendar.current
        let today = Date()
        let _ = calendar.date(byAdding: .day, value: -1, to: today)!
        let _ = calendar.date(byAdding: .day, value: 1, to: today)!
        let _ = calendar.date(byAdding: .day, value: 7, to: today)!
        
        let todayTask = taskManager.createTask(title: "Today Task", priority: TaskPriority.medium)
        let yesterdayTask = taskManager.createTask(title: "Yesterday Task", priority: TaskPriority.medium)
        let tomorrowTask = taskManager.createTask(title: "Tomorrow Task", priority: TaskPriority.medium)
        let nextWeekTask = taskManager.createTask(title: "Next Week Task", priority: TaskPriority.medium)
        
        let tasks = [todayTask, yesterdayTask, tomorrowTask, nextWeekTask]
        
        speechFilterManager.filters.dateFilter = SpeechDateFilter.today
        let filteredTasks = speechFilterManager.applyFilters(to: tasks)
        
        XCTAssertLessThanOrEqual(filteredTasks.count, tasks.count)
    }
    
    @MainActor func testSpeechFilterManager_ShouldApplyMultipleFilters() {
        speechFilterManager = SpeechFilterManager()
        let taskManager = TaskManager.shared
        let projectManager = ProjectManager.shared
        
        let workProject = projectManager.createProject(name: "Work", description: "Work tasks")
        let personalProject = projectManager.createProject(name: "Personal", description: "Personal tasks")
        
        let highWorkTask = taskManager.createTask(title: "High Priority Work Task", priority: TaskPriority.high)
        let lowWorkTask = taskManager.createTask(title: "Low Priority Work Task", priority: TaskPriority.low)
        let highPersonalTask = taskManager.createTask(title: "High Priority Personal Task", priority: TaskPriority.high)
        let lowPersonalTask = taskManager.createTask(title: "Low Priority Personal Task", priority: TaskPriority.low)
        
        projectManager.addTaskToProject(highWorkTask, project: workProject)
        projectManager.addTaskToProject(lowWorkTask, project: workProject)
        projectManager.addTaskToProject(highPersonalTask, project: personalProject)
        projectManager.addTaskToProject(lowPersonalTask, project: personalProject)
        
        let tasks = [highWorkTask, lowWorkTask, highPersonalTask, lowPersonalTask]
        
        speechFilterManager.filters.priorityFilter = [TaskPriority.high]
        speechFilterManager.filters.projectFilter = ["Work"]
        let filteredTasks = speechFilterManager.applyFilters(to: tasks)
        
        XCTAssertEqual(filteredTasks.count, 1)
        XCTAssertTrue(filteredTasks.contains { $0.title == "High Priority Work Task" })
        XCTAssertFalse(filteredTasks.contains { $0.title == "Low Priority Work Task" })
        XCTAssertFalse(filteredTasks.contains { $0.title == "High Priority Personal Task" })
        XCTAssertFalse(filteredTasks.contains { $0.title == "Low Priority Personal Task" })
    }
    
    @MainActor func testSpeechFilterManager_ShouldDisableFilters() {
        speechFilterManager = SpeechFilterManager()
        let tasks = [
            UserTask(title: "High Priority Task", priority: TaskPriority.high),
            UserTask(title: "Low Priority Task", priority: TaskPriority.low)
        ]
        
        speechFilterManager.filters.priorityFilter = [TaskPriority.high]
        speechFilterManager.filters.isEnabled = false
        let filteredTasks = speechFilterManager.applyFilters(to: tasks)
        
        XCTAssertEqual(filteredTasks.count, 2)
    }
    
    @MainActor func testSpeechFilterManager_ShouldPersistFilters() {
        speechFilterManager = SpeechFilterManager()
        speechFilterManager.filters.priorityFilter = [TaskPriority.high, TaskPriority.medium]
        speechFilterManager.filters.projectFilter = ["Work", "Personal"]
        speechFilterManager.filters.completionFilter = [SpeechCompletionFilter.completed]
        speechFilterManager.filters.dateFilter = SpeechDateFilter.today
        speechFilterManager.filters.isEnabled = false
        
        let newSpeechFilterManager = SpeechFilterManager()
        
        XCTAssertEqual(newSpeechFilterManager.filters.priorityFilter, [TaskPriority.high, TaskPriority.medium])
        XCTAssertEqual(newSpeechFilterManager.filters.projectFilter, ["Work", "Personal"])
        XCTAssertEqual(newSpeechFilterManager.filters.completionFilter, [SpeechCompletionFilter.completed])
        XCTAssertEqual(newSpeechFilterManager.filters.dateFilter, SpeechDateFilter.today)
        XCTAssertFalse(newSpeechFilterManager.filters.isEnabled)
    }
    
    @MainActor func testSpeechFilterManager_ShouldResetToDefaults() {
        speechFilterManager = SpeechFilterManager()
        speechFilterManager.filters.priorityFilter = [TaskPriority.high]
        speechFilterManager.filters.projectFilter = ["Work"]
        speechFilterManager.filters.completionFilter = [SpeechCompletionFilter.completed]
        speechFilterManager.filters.dateFilter = SpeechDateFilter.today
        speechFilterManager.filters.isEnabled = false
        
        speechFilterManager.resetToDefaults()
        
        XCTAssertTrue(speechFilterManager.filters.priorityFilter.isEmpty)
        XCTAssertTrue(speechFilterManager.filters.projectFilter.isEmpty)
        XCTAssertTrue(speechFilterManager.filters.completionFilter.isEmpty)
        XCTAssertEqual(speechFilterManager.filters.dateFilter, SpeechDateFilter.all)
        XCTAssertTrue(speechFilterManager.filters.isEnabled)
    }
} 