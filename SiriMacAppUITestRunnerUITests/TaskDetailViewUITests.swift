import XCTest

class TaskDetailViewUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    // MARK: - Test Task Detail View Navigation
    
    func testTaskDetailView_ShouldDisplay_WhenTaskIsClicked() throws {
        // Given: A task exists in the task list
        let task = createTaskWithDetails()
        
        // When: Clicking on the task
        task.tap()
        
        // Then: Task detail view should be displayed
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.exists, "Task detail view should be displayed when task is clicked")
    }
    
    func testTaskDetailView_ShouldShowTaskTitle() throws {
        // Given: A task exists in the task list
        let task = createTaskWithDetails()
        
        // When: Clicking on the task to open detail view
        task.tap()
        
        // Then: Task title should be displayed in the detail view
        let taskTitle = app.staticTexts["TaskDetailTitle"]
        XCTAssertTrue(taskTitle.exists, "Task title should be displayed in detail view")
        XCTAssertEqual(taskTitle.label, "Test Task With Details", "Task title should match the original task")
    }
    
    func testTaskDetailView_ShouldShowTaskDescription() throws {
        // Given: A task with description exists in the task list
        let task = createTaskWithDescription()
        
        // When: Clicking on the task to open detail view
        task.tap()
        
        // Then: Task description should be displayed
        let taskDescription = app.staticTexts["TaskDescription"]
        XCTAssertTrue(taskDescription.exists, "Task description should be displayed in detail view")
        XCTAssertEqual(taskDescription.label, "This is a test task description", "Task description should match the original task")
    }
    
    func testTaskDetailView_ShouldShowProjectAssignment() throws {
        // Given: A task assigned to a project exists in the task list
        let task = createTaskWithProject()
        
        // When: Clicking on the task to open detail view
        task.tap()
        
        // Then: Project assignment should be displayed
        let projectSection = app.staticTexts["ProjectSection"]
        let projectName = app.staticTexts["ProjectName"]
        
        XCTAssertTrue(projectSection.exists, "Project section should be displayed in detail view")
        XCTAssertTrue(projectName.exists, "Project name should be displayed in detail view")
        XCTAssertEqual(projectName.label, "Test Project", "Project name should match the assigned project")
    }
    
    func testTaskDetailView_ShouldShowSubtasks() throws {
        // Given: A task with subtasks exists in the task list
        let task = createTaskWithSubtasks()
        
        // When: Clicking on the task to open detail view
        task.tap()
        
        // Then: Subtasks should be displayed
        let subtasksSection = app.staticTexts["SubtasksSection"]
        let subtask1 = app.staticTexts["Subtask1"]
        let subtask2 = app.staticTexts["Subtask2"]
        
        XCTAssertTrue(subtasksSection.exists, "Subtasks section should be displayed in detail view")
        XCTAssertTrue(subtask1.exists, "First subtask should be displayed")
        XCTAssertTrue(subtask2.exists, "Second subtask should be displayed")
        XCTAssertEqual(subtask1.label, "First Subtask", "First subtask title should match")
        XCTAssertEqual(subtask2.label, "Second Subtask", "Second subtask title should match")
    }
    
    func testTaskDetailView_ShouldShowNoProject_WhenTaskNotAssigned() throws {
        // Given: A task without project assignment exists in the task list
        let task = createTaskWithoutProject()
        
        // When: Clicking on the task to open detail view
        task.tap()
        
        // Then: No project section should be displayed
        let projectSection = app.staticTexts["ProjectSection"]
        XCTAssertFalse(projectSection.exists, "Project section should not be displayed for unassigned tasks")
        
        // But should show "No Project Assigned" message
        let noProjectMessage = app.staticTexts["NoProjectMessage"]
        XCTAssertTrue(noProjectMessage.exists, "No project message should be displayed")
        XCTAssertEqual(noProjectMessage.label, "No Project Assigned", "No project message should be correct")
    }
    
    func testTaskDetailView_ShouldShowNoSubtasks_WhenTaskHasNoSubtasks() throws {
        // Given: A task without subtasks exists in the task list
        let task = createTaskWithoutSubtasks()
        
        // When: Clicking on the task to open detail view
        task.tap()
        
        // Then: No subtasks section should be displayed
        let subtasksSection = app.staticTexts["SubtasksSection"]
        XCTAssertFalse(subtasksSection.exists, "Subtasks section should not be displayed for tasks without subtasks")
        
        // But should show "No Subtasks" message
        let noSubtasksMessage = app.staticTexts["NoSubtasksMessage"]
        XCTAssertTrue(noSubtasksMessage.exists, "No subtasks message should be displayed")
        XCTAssertEqual(noSubtasksMessage.label, "No Subtasks", "No subtasks message should be correct")
    }
    
    func testTaskDetailView_ShouldShowBackButton() throws {
        // Given: A task detail view is open
        let task = createTaskWithDetails()
        task.tap()
        
        // When: Viewing the task detail view
        let taskDetailView = app.otherElements["TaskDetailView"]
        
        // Then: Back button should be displayed
        let backButton = app.buttons["BackButton"]
        XCTAssertTrue(backButton.exists, "Back button should be displayed in task detail view")
        XCTAssertEqual(backButton.label, "Back", "Back button should have correct label")
    }
    
    func testTaskDetailView_ShouldNavigateBack_WhenBackButtonIsClicked() throws {
        // Given: A task detail view is open
        let task = createTaskWithDetails()
        task.tap()
        
        // When: Clicking the back button
        let backButton = app.buttons["BackButton"]
        backButton.tap()
        
        // Then: Should return to the main task list
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertFalse(taskDetailView.exists, "Task detail view should be closed after clicking back")
        
        // And the original task should still be visible
        let originalTask = app.staticTexts["Test Task With Details"]
        XCTAssertTrue(originalTask.exists, "Original task should still be visible after returning")
    }
    
    func testTaskDetailView_ShouldShowAllTaskInformation() throws {
        // Given: A comprehensive task with all details exists
        let task = createComprehensiveTask()
        
        // When: Clicking on the task to open detail view
        task.tap()
        
        // Then: All task information should be displayed
        let taskTitle = app.staticTexts["TaskDetailTitle"]
        let taskDescription = app.staticTexts["TaskDescription"]
        let projectSection = app.staticTexts["ProjectSection"]
        let projectName = app.staticTexts["ProjectName"]
        let subtasksSection = app.staticTexts["SubtasksSection"]
        let subtask1 = app.staticTexts["Subtask1"]
        let subtask2 = app.staticTexts["Subtask2"]
        
        XCTAssertTrue(taskTitle.exists, "Task title should be displayed")
        XCTAssertTrue(taskDescription.exists, "Task description should be displayed")
        XCTAssertTrue(projectSection.exists, "Project section should be displayed")
        XCTAssertTrue(projectName.exists, "Project name should be displayed")
        XCTAssertTrue(subtasksSection.exists, "Subtasks section should be displayed")
        XCTAssertTrue(subtask1.exists, "First subtask should be displayed")
        XCTAssertTrue(subtask2.exists, "Second subtask should be displayed")
    }
    
    // MARK: - Helper Methods
    
    private func createTaskWithDetails() -> XCUIElement {
        // Create a basic task
        let newTaskField = app.textFields["NewTaskTitleField"]
        newTaskField.tap()
        newTaskField.typeText("Test Task With Details")
        
        let addTaskButton = app.buttons["AddTaskButton"]
        addTaskButton.tap()
        
        return app.staticTexts["Test Task With Details"]
    }
    
    private func createTaskWithDescription() -> XCUIElement {
        // Create a task with description
        let newTaskField = app.textFields["NewTaskTitleField"]
        newTaskField.tap()
        newTaskField.typeText("Test Task With Description")
        
        let addTaskButton = app.buttons["AddTaskButton"]
        addTaskButton.tap()
        
        let taskRow = app.staticTexts["Test Task With Description"]
        
        // Add description (this would need to be implemented in the UI)
        // For now, we'll assume the task has a description field
        
        return taskRow
    }
    
    private func createTaskWithProject() -> XCUIElement {
        // Create a task
        let newTaskField = app.textFields["NewTaskTitleField"]
        newTaskField.tap()
        newTaskField.typeText("Test Task With Project")
        
        let addTaskButton = app.buttons["AddTaskButton"]
        addTaskButton.tap()
        
        let taskRow = app.staticTexts["Test Task With Project"]
        
        // Assign to a project
        assignProjectToTask(taskRow)
        
        return taskRow
    }
    
    private func createTaskWithSubtasks() -> XCUIElement {
        // Create a task
        let newTaskField = app.textFields["NewTaskTitleField"]
        newTaskField.tap()
        newTaskField.typeText("Test Task With Subtasks")
        
        let addTaskButton = app.buttons["AddTaskButton"]
        addTaskButton.tap()
        
        let taskRow = app.staticTexts["Test Task With Subtasks"]
        
        // Add subtasks
        let newSubtaskField = taskRow.textFields["New subtask title"]
        newSubtaskField.tap()
        newSubtaskField.typeText("First Subtask")
        
        let addSubtaskButton = taskRow.buttons["Add Subtask"]
        addSubtaskButton.tap()
        
        newSubtaskField.tap()
        newSubtaskField.typeText("Second Subtask")
        addSubtaskButton.tap()
        
        return taskRow
    }
    
    private func createTaskWithoutProject() -> XCUIElement {
        // Create a task without project assignment
        let newTaskField = app.textFields["NewTaskTitleField"]
        newTaskField.tap()
        newTaskField.typeText("Test Task Without Project")
        
        let addTaskButton = app.buttons["AddTaskButton"]
        addTaskButton.tap()
        
        return app.staticTexts["Test Task Without Project"]
    }
    
    private func createTaskWithoutSubtasks() -> XCUIElement {
        // Create a task without subtasks
        let newTaskField = app.textFields["NewTaskTitleField"]
        newTaskField.tap()
        newTaskField.typeText("Test Task Without Subtasks")
        
        let addTaskButton = app.buttons["AddTaskButton"]
        addTaskButton.tap()
        
        return app.staticTexts["Test Task Without Subtasks"]
    }
    
    private func createComprehensiveTask() -> XCUIElement {
        // Create a task with all details
        let newTaskField = app.textFields["NewTaskTitleField"]
        newTaskField.tap()
        newTaskField.typeText("Comprehensive Test Task")
        
        let addTaskButton = app.buttons["AddTaskButton"]
        addTaskButton.tap()
        
        let taskRow = app.staticTexts["Comprehensive Test Task"]
        
        // Add description, project, and subtasks
        // This would need to be implemented in the UI
        
        return taskRow
    }
    
    private func assignProjectToTask(_ task: XCUIElement) {
        // Find and tap the "Assign to Project" button
        let assignToProjectButton = task.buttons["AssignToProjectMenu"]
        if assignToProjectButton.exists {
            assignToProjectButton.tap()
            
            // Select the first available project
            let projectOption = app.collectionViews.cells.firstMatch
            projectOption.tap()
        }
    }
}
