import XCTest

class TaskCollapseSpaceRemovalUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    // MARK: - Test Space Removal When Task Is Collapsed
    
    func testTaskRow_ShouldHaveMinimalHeight_WhenTaskIsCollapsed() throws {
        // Given: A task with subtasks is collapsed
        let task = createTaskWithSubtasks()
        collapseTask(task)
        
        // When: Viewing the task row
        let taskRow = app.collectionViews.cells.firstMatch
        
        // Then: The task row should have minimal height (no extra space)
        let rowHeight = taskRow.frame.height
        XCTAssertLessThan(rowHeight, 100, "Task row should have minimal height when collapsed")
    }
    
    func testTaskRow_ShouldHaveNormalHeight_WhenTaskIsExpanded() throws {
        // Given: A task with subtasks is expanded
        let task = createTaskWithSubtasks()
        expandTask(task)
        
        // When: Viewing the task row
        let taskRow = app.collectionViews.cells.firstMatch
        
        // Then: The task row should have normal height for expanded content
        let rowHeight = taskRow.frame.height
        XCTAssertGreaterThan(rowHeight, 100, "Task row should have normal height when expanded")
    }
    
    func testTaskRow_ShouldToggleHeight_WhenCollapseStateChanges() throws {
        // Given: A task with subtasks is initially expanded
        let task = createTaskWithSubtasks()
        expandTask(task)
        
        // When: Initially viewing the task row
        let taskRow = app.collectionViews.cells.firstMatch
        let expandedHeight = taskRow.frame.height
        
        // Then: Task row should have expanded height initially
        XCTAssertGreaterThan(expandedHeight, 100, "Task row should have expanded height initially")
        
        // When: Collapsing the task
        collapseTask(task)
        
        // Then: Task row should have minimal height
        let collapsedHeight = taskRow.frame.height
        XCTAssertLessThan(collapsedHeight, 100, "Task row should have minimal height after collapse")
        XCTAssertLessThan(collapsedHeight, expandedHeight, "Collapsed height should be less than expanded height")
        
        // When: Expanding the task again
        expandTask(task)
        
        // Then: Task row should have expanded height again
        let reExpandedHeight = taskRow.frame.height
        XCTAssertGreaterThan(reExpandedHeight, 100, "Task row should have expanded height after expand")
        XCTAssertGreaterThan(reExpandedHeight, collapsedHeight, "Re-expanded height should be greater than collapsed height")
    }
    
    func testTaskRow_ShouldMaintainMinimalHeight_WhenTaskHasNoSubtasks() throws {
        // Given: A task without subtasks (no collapse functionality)
        let task = createTaskWithoutSubtasks()
        
        // When: Viewing the task row
        let taskRow = app.collectionViews.cells.firstMatch
        
        // Then: The task row should maintain minimal height (no extra space)
        let rowHeight = taskRow.frame.height
        XCTAssertLessThan(rowHeight, 100, "Task row should maintain minimal height for tasks without subtasks")
    }
    
    func testTaskRow_ShouldRemovePadding_WhenTaskIsCollapsed() throws {
        // Given: A task with subtasks is collapsed
        let task = createTaskWithSubtasks()
        collapseTask(task)
        
        // When: Viewing the task row
        let taskRow = app.collectionViews.cells.firstMatch
        
        // Then: The task row should have minimal internal spacing
        // This test verifies that the visual spacing is reduced when collapsed
        let rowHeight = taskRow.frame.height
        let expectedMinimalHeight: CGFloat = 60 // Expected minimal height for collapsed task
        
        XCTAssertLessThanOrEqual(rowHeight, expectedMinimalHeight, "Task row should have minimal height with reduced padding when collapsed")
    }
    
    func testTaskRow_ShouldMaintainEssentialElements_WhenTaskIsCollapsed() throws {
        // Given: A task with subtasks is collapsed
        let task = createTaskWithSubtasks()
        collapseTask(task)
        
        // When: Viewing the task row
        let taskRow = app.collectionViews.cells.firstMatch
        
        // Then: Essential elements should still be visible
        let taskCompletionButton = taskRow.buttons["TaskCompletionButton"]
        let taskCollapseButton = taskRow.buttons["TaskCollapseButton"]
        let editTaskButton = taskRow.buttons["EditTaskNameButton"]
        
        XCTAssertTrue(taskCompletionButton.exists, "Task completion button should be visible when collapsed")
        XCTAssertTrue(taskCollapseButton.exists, "Task collapse button should be visible when collapsed")
        XCTAssertTrue(editTaskButton.exists, "Edit task button should be visible when collapsed")
        
        // But detail sections should be hidden
        let newSubtaskField = taskRow.textFields["New subtask title"]
        let addSubtaskButton = taskRow.buttons["Add Subtask"]
        let projectAssignmentText = taskRow.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Project:'")).firstMatch
        
        XCTAssertFalse(newSubtaskField.exists, "New subtask text field should be hidden when collapsed")
        XCTAssertFalse(addSubtaskButton.exists, "Add subtask button should be hidden when collapsed")
        XCTAssertFalse(projectAssignmentText.exists, "Project assignment text should be hidden when collapsed")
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
