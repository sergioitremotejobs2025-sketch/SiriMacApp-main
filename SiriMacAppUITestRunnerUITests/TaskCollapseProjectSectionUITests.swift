import XCTest

class TaskCollapseProjectSectionUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    // MARK: - Test Project Assignment Section Visibility Based on Collapse State
    
    func testProjectAssignmentSection_ShouldBeHidden_WhenTaskIsCollapsed() throws {
        // Given: A task with project assignment is collapsed
        let task = createTaskWithProjectAssignment()
        collapseTask(task)
        
        // When: Viewing the task row
        let taskRow = app.collectionViews.cells.firstMatch
        
        // Then: The project assignment section should not be visible
        let projectAssignmentText = taskRow.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Project:'")).firstMatch
        let removeProjectButton = taskRow.buttons["Remove from Project"]
        
        XCTAssertFalse(projectAssignmentText.exists, "Project assignment text should be hidden when task is collapsed")
        XCTAssertFalse(removeProjectButton.exists, "Remove from project button should be hidden when task is collapsed")
    }
    
    func testProjectAssignmentSection_ShouldBeVisible_WhenTaskIsExpanded() throws {
        // Given: A task with project assignment is expanded
        let task = createTaskWithProjectAssignment()
        expandTask(task)
        
        // When: Viewing the task row
        let taskRow = app.collectionViews.cells.firstMatch
        
        // Then: The project assignment section should be visible
        let projectAssignmentText = taskRow.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Project:'")).firstMatch
        let removeProjectButton = taskRow.buttons["Remove from Project"]
        
        XCTAssertTrue(projectAssignmentText.exists, "Project assignment text should be visible when task is expanded")
        XCTAssertTrue(removeProjectButton.exists, "Remove from project button should be visible when task is expanded")
    }
    
    func testProjectAssignmentSection_ShouldToggleVisibility_WhenCollapseStateChanges() throws {
        // Given: A task with project assignment is initially expanded
        let task = createTaskWithProjectAssignment()
        expandTask(task)
        
        // When: Initially viewing the task row
        let taskRow = app.collectionViews.cells.firstMatch
        let projectAssignmentText = taskRow.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Project:'")).firstMatch
        let removeProjectButton = taskRow.buttons["Remove from Project"]
        
        // Then: Project assignment section should be visible initially
        XCTAssertTrue(projectAssignmentText.exists, "Project assignment section should be visible initially")
        XCTAssertTrue(removeProjectButton.exists, "Remove from project button should be visible initially")
        
        // When: Collapsing the task
        collapseTask(task)
        
        // Then: Project assignment section should be hidden
        XCTAssertFalse(projectAssignmentText.exists, "Project assignment section should be hidden after collapse")
        XCTAssertFalse(removeProjectButton.exists, "Remove from project button should be hidden after collapse")
        
        // When: Expanding the task again
        expandTask(task)
        
        // Then: Project assignment section should be visible again
        XCTAssertTrue(projectAssignmentText.exists, "Project assignment section should be visible after expand")
        XCTAssertTrue(removeProjectButton.exists, "Remove from project button should be visible after expand")
    }
    
    func testProjectAssignmentSection_ShouldBeVisible_WhenTaskHasNoSubtasks() throws {
        // Given: A task without subtasks (no collapse functionality)
        let task = createTaskWithoutSubtasks()
        assignProjectToTask(task)
        
        // When: Viewing the task row
        let taskRow = app.collectionViews.cells.firstMatch
        
        // Then: The project assignment section should be visible (no collapse state)
        let projectAssignmentText = taskRow.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Project:'")).firstMatch
        let removeProjectButton = taskRow.buttons["Remove from Project"]
        
        XCTAssertTrue(projectAssignmentText.exists, "Project assignment section should be visible for tasks without subtasks")
        XCTAssertTrue(removeProjectButton.exists, "Remove from project button should be visible for tasks without subtasks")
    }
    
    func testProjectAssignmentSection_ShouldBeHidden_WhenTaskIsCollapsedAndHasSubtasks() throws {
        // Given: A task with both subtasks and project assignment is collapsed
        let task = createTaskWithSubtasksAndProject()
        collapseTask(task)
        
        // When: Viewing the task row
        let taskRow = app.collectionViews.cells.firstMatch
        
        // Then: Both subtasks and project assignment sections should be hidden
        let newSubtaskField = taskRow.textFields["New subtask title"]
        let addSubtaskButton = taskRow.buttons["Add Subtask"]
        let projectAssignmentText = taskRow.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Project:'")).firstMatch
        let removeProjectButton = taskRow.buttons["Remove from Project"]
        
        XCTAssertFalse(newSubtaskField.exists, "New subtask text field should be hidden when task is collapsed")
        XCTAssertFalse(addSubtaskButton.exists, "Add subtask button should be hidden when task is collapsed")
        XCTAssertFalse(projectAssignmentText.exists, "Project assignment text should be hidden when task is collapsed")
        XCTAssertFalse(removeProjectButton.exists, "Remove from project button should be hidden when task is collapsed")
    }
    
    // MARK: - Helper Methods
    
    private func createTaskWithProjectAssignment() -> XCUIElement {
        // Create a task
        let newTaskField = app.textFields["NewTaskTitleField"]
        newTaskField.tap()
        newTaskField.typeText("Test Task With Project")
        
        let addTaskButton = app.buttons["AddTaskButton"]
        addTaskButton.tap()
        
        let taskRow = app.collectionViews.cells.firstMatch
        
        // Assign to a project
        assignProjectToTask(taskRow)
        
        return taskRow
    }
    
    private func createTaskWithoutSubtasks() -> XCUIElement {
        // Create a task without subtasks
        let newTaskField = app.textFields["NewTaskTitleField"]
        newTaskField.tap()
        newTaskField.typeText("Test Task Without Subtasks")
        
        let addTaskButton = app.buttons["AddTaskButton"]
        addTaskButton.tap()
        
        return app.collectionViews.cells.firstMatch
    }
    
    private func createTaskWithSubtasksAndProject() -> XCUIElement {
        // Create a task
        let newTaskField = app.textFields["NewTaskTitleField"]
        newTaskField.tap()
        newTaskField.typeText("Test Task With Subtasks And Project")
        
        let addTaskButton = app.buttons["AddTaskButton"]
        addTaskButton.tap()
        
        let taskRow = app.collectionViews.cells.firstMatch
        
        // Add a subtask to make collapse functionality available
        let newSubtaskField = taskRow.textFields["New subtask title"]
        newSubtaskField.tap()
        newSubtaskField.typeText("Test Subtask")
        
        let addSubtaskButton = taskRow.buttons["Add Subtask"]
        addSubtaskButton.tap()
        
        // Assign to a project
        assignProjectToTask(taskRow)
        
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
    
    private func collapseTask(_ task: XCUIElement) {
        // Find and tap the collapse button
        let collapseButton = task.buttons["TaskCollapseButton"]
        if collapseButton.exists {
            collapseButton.tap()
        }
    }
    
    private func expandTask(_ task: XCUIElement) {
        // Find and tap the collapse button (same button toggles)
        let collapseButton = task.buttons["TaskCollapseButton"]
        if collapseButton.exists {
            collapseButton.tap()
        }
    }
}
