import XCTest

class TaskCollapseSubtaskSectionUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    // MARK: - Test Add Subtask Section Visibility Based on Collapse State
    
    func testAddSubtaskSection_ShouldBeHidden_WhenTaskIsCollapsed() throws {
        // Given: A task with subtasks is collapsed
        let task = createTaskWithSubtasks()
        collapseTask(task)
        
        // When: Viewing the task row
        let taskRow = app.collectionViews.cells.firstMatch
        
        // Then: The "Add Subtask" section should not be visible
        let newSubtaskField = taskRow.textFields["New subtask title"]
        let addSubtaskButton = taskRow.buttons["Add Subtask"]
        
        XCTAssertFalse(newSubtaskField.exists, "New subtask text field should be hidden when task is collapsed")
        XCTAssertFalse(addSubtaskButton.exists, "Add subtask button should be hidden when task is collapsed")
    }
    
    func testAddSubtaskSection_ShouldBeVisible_WhenTaskIsExpanded() throws {
        // Given: A task with subtasks is expanded
        let task = createTaskWithSubtasks()
        expandTask(task)
        
        // When: Viewing the task row
        let taskRow = app.collectionViews.cells.firstMatch
        
        // Then: The "Add Subtask" section should be visible
        let newSubtaskField = taskRow.textFields["New subtask title"]
        let addSubtaskButton = taskRow.buttons["Add Subtask"]
        
        XCTAssertTrue(newSubtaskField.exists, "New subtask text field should be visible when task is expanded")
        XCTAssertTrue(addSubtaskButton.exists, "Add subtask button should be visible when task is expanded")
    }
    
    func testAddSubtaskSection_ShouldToggleVisibility_WhenCollapseStateChanges() throws {
        // Given: A task with subtasks that starts expanded
        let task = createTaskWithSubtasks()
        expandTask(task)
        
        // Verify initially visible
        let taskRow = app.collectionViews.cells.firstMatch
        let newSubtaskField = taskRow.textFields["New subtask title"]
        let addSubtaskButton = taskRow.buttons["Add Subtask"]
        
        XCTAssertTrue(newSubtaskField.exists, "Add subtask section should be visible initially")
        
        // When: Task is collapsed
        collapseTask(task)
        
        // Then: Add subtask section should be hidden
        XCTAssertFalse(newSubtaskField.exists, "Add subtask section should be hidden after collapse")
        XCTAssertFalse(addSubtaskButton.exists, "Add subtask button should be hidden after collapse")
        
        // When: Task is expanded again
        expandTask(task)
        
        // Then: Add subtask section should be visible again
        XCTAssertTrue(newSubtaskField.exists, "Add subtask section should be visible after expand")
        XCTAssertTrue(addSubtaskButton.exists, "Add subtask button should be visible after expand")
    }
    
    func testAddSubtaskSection_ShouldBeVisible_WhenTaskHasNoSubtasks() throws {
        // Given: A task with no subtasks (no collapse button)
        let task = createTaskWithoutSubtasks()
        
        // When: Viewing the task row
        let taskRow = app.collectionViews.cells.firstMatch
        
        // Then: The "Add Subtask" section should be visible (no collapse state)
        let newSubtaskField = taskRow.textFields["New subtask title"]
        let addSubtaskButton = taskRow.buttons["Add Subtask"]
        
        XCTAssertTrue(newSubtaskField.exists, "Add subtask section should be visible for tasks without subtasks")
        XCTAssertTrue(addSubtaskButton.exists, "Add subtask button should be visible for tasks without subtasks")
    }
    
    func testSubtasksList_ShouldBeHidden_WhenTaskIsCollapsed() throws {
        // Given: A task with subtasks is collapsed
        let task = createTaskWithSubtasks()
        collapseTask(task)
        
        // When: Viewing the task row
        let taskRow = app.collectionViews.cells.firstMatch
        
        // Then: The subtasks list should not be visible
        let subtasksList = taskRow.tables["SubtasksList"]
        XCTAssertFalse(subtasksList.exists, "Subtasks list should be hidden when task is collapsed")
    }
    
    // MARK: - Helper Methods
    
    private func createTaskWithSubtasks() -> XCUIElement {
        // Create a task
        let newTaskField = app.textFields["NewTaskTitleField"]
        newTaskField.tap()
        newTaskField.typeText("Test Task With Subtasks")
        
        let addTaskButton = app.buttons["AddTaskButton"]
        addTaskButton.tap()
        
        let taskRow = app.collectionViews.cells.firstMatch
        
        // Add a subtask to make collapse functionality available
        let newSubtaskField = taskRow.textFields["New subtask title"]
        newSubtaskField.tap()
        newSubtaskField.typeText("Test Subtask")
        
        let addSubtaskButton = taskRow.buttons["Add Subtask"]
        addSubtaskButton.tap()
        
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
