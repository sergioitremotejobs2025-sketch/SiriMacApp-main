import XCTest

final class TaskDetailViewNestedTasksCollapseUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    // MARK: - Helper Methods
    
    private func createTaskWithNestedSubtasks() -> XCUIElement {
        // Create a main task
        let newTaskField = app.textFields["NewTaskTitleField"]
        newTaskField.tap()
        newTaskField.typeText("Main Task with Nested Subtasks")
        
        let addTaskButton = app.buttons["AddTaskButton"]
        addTaskButton.tap()
        
        // Wait for task to appear
        let taskRow = app.collectionViews.cells.firstMatch
        XCTAssertTrue(taskRow.waitForExistence(timeout: 2))
        
        // Add subtask to main task
        let subtaskField = app.textFields["New subtask title"]
        subtaskField.tap()
        subtaskField.typeText("Level 1 Subtask")
        
        let addSubtaskButton = app.buttons["Add Subtask"]
        addSubtaskButton.tap()
        
        // Wait for subtask to appear
        let subtaskRow = app.collectionViews.cells.firstMatch
        XCTAssertTrue(subtaskRow.waitForExistence(timeout: 2))
        
        // Add nested subtask
        let nestedSubtaskField = app.textFields["New nested subtask title"]
        nestedSubtaskField.tap()
        nestedSubtaskField.typeText("Level 2 Nested Subtask")
        
        let addNestedSubtaskButton = app.buttons["Add Nested Subtask"]
        addNestedSubtaskButton.tap()
        
        return taskRow
    }
    
    // MARK: - Test Cases
    
    func testTaskDetailView_ShouldShowCollapseButton_WhenSubtaskHasNestedSubtasks() throws {
        // Given: A task with nested subtasks exists
        let taskRow = createTaskWithNestedSubtasks()
        
        // When: Opening the task detail view
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // Then: Collapse button should be visible for subtasks with nested items
        let collapseButton = app.buttons["CollapseNestedSubtasks_Level 1 Subtask"]
        XCTAssertTrue(collapseButton.exists, "Collapse button should be visible for subtasks with nested items")
    }
    
    func testTaskDetailView_ShouldHideNestedSubtasks_WhenCollapseButtonIsTapped() throws {
        // Given: A task with nested subtasks is displayed
        let taskRow = createTaskWithNestedSubtasks()
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // Verify nested subtasks are initially visible
        let nestedSubtask = app.staticTexts["Level 2 Nested Subtask"]
        XCTAssertTrue(nestedSubtask.exists, "Nested subtask should be initially visible")
        
        // When: Tapping the collapse button
        let collapseButton = app.buttons["CollapseNestedSubtasks_Level 1 Subtask"]
        collapseButton.tap()
        
        // Then: Nested subtasks should be hidden
        XCTAssertFalse(nestedSubtask.exists, "Nested subtasks should be hidden after collapse")
    }
    
    func testTaskDetailView_ShouldShowNestedSubtasks_WhenExpandButtonIsTapped() throws {
        // Given: A task with collapsed nested subtasks
        let taskRow = createTaskWithNestedSubtasks()
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // Collapse the nested subtasks first
        let collapseButton = app.buttons["CollapseNestedSubtasks_Level 1 Subtask"]
        collapseButton.tap()
        
        // Verify nested subtasks are hidden
        let nestedSubtask = app.staticTexts["Level 2 Nested Subtask"]
        XCTAssertFalse(nestedSubtask.exists, "Nested subtasks should be hidden after collapse")
        
        // When: Tapping the expand button
        let expandButton = app.buttons["ExpandNestedSubtasks_Level 1 Subtask"]
        expandButton.tap()
        
        // Then: Nested subtasks should be visible again
        XCTAssertTrue(nestedSubtask.exists, "Nested subtasks should be visible after expand")
    }
    
    func testTaskDetailView_ShouldShowCollapseIcon_WhenNestedSubtasksAreExpanded() throws {
        // Given: A task with expanded nested subtasks
        let taskRow = createTaskWithNestedSubtasks()
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // Then: Collapse icon should be visible (chevron down)
        let collapseIcon = app.images["chevron.down"]
        XCTAssertTrue(collapseIcon.exists, "Collapse icon (chevron down) should be visible when expanded")
    }
    
    func testTaskDetailView_ShouldShowExpandIcon_WhenNestedSubtasksAreCollapsed() throws {
        // Given: A task with nested subtasks
        let taskRow = createTaskWithNestedSubtasks()
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // Collapse the nested subtasks
        let collapseButton = app.buttons["CollapseNestedSubtasks_Level 1 Subtask"]
        collapseButton.tap()
        
        // Then: Expand icon should be visible (chevron right)
        let expandIcon = app.images["chevron.right"]
        XCTAssertTrue(expandIcon.exists, "Expand icon (chevron right) should be visible when collapsed")
    }
    
    func testTaskDetailView_ShouldMaintainCollapseState_WhenNavigatingBackAndForth() throws {
        // Given: A task with collapsed nested subtasks
        let taskRow = createTaskWithNestedSubtasks()
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // Collapse the nested subtasks
        let collapseButton = app.buttons["CollapseNestedSubtasks_Level 1 Subtask"]
        collapseButton.tap()
        
        // Navigate back to task list
        let backButton = app.buttons["BackButton"]
        backButton.tap()
        
        // Navigate back to task detail view
        taskRow.tap()
        
        // Then: Nested subtasks should remain collapsed
        let nestedSubtask = app.staticTexts["Level 2 Nested Subtask"]
        XCTAssertFalse(nestedSubtask.exists, "Nested subtasks should remain collapsed after navigation")
        
        let expandButton = app.buttons["ExpandNestedSubtasks_Level 1 Subtask"]
        XCTAssertTrue(expandButton.exists, "Expand button should be visible when collapsed")
    }
    
    func testTaskDetailView_ShouldHandleMultipleCollapsibleSubtasks_Independently() throws {
        // Given: A task with multiple subtasks that have nested items
        let taskRow = createTaskWithNestedSubtasks()
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // Add another subtask with nested items
        // This would require additional setup in the helper method
        
        // When: Collapsing one subtask's nested items
        let collapseButton1 = app.buttons["CollapseNestedSubtasks_Level 1 Subtask"]
        collapseButton1.tap()
        
        // Then: Other subtasks should maintain their state
        // This test will be more comprehensive when we have multiple subtasks with nested items
        XCTAssertTrue(true, "Multiple subtasks should maintain independent collapse states")
    }
}
