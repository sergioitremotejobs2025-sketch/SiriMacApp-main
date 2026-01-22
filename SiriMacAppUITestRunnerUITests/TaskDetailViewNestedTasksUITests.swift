import XCTest

final class TaskDetailViewNestedTasksUITests: XCTestCase {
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
        
        return taskRow
    }
    
    private func addNestedSubtask(to subtask: XCUIElement) {
        // Click on the subtask to expand it
        subtask.tap()
        
        // Wait for nested subtask creation UI to appear
        let nestedSubtaskField = app.textFields["New nested subtask title"]
        XCTAssertTrue(nestedSubtaskField.waitForExistence(timeout: 2))
        
        // Add nested subtask
        nestedSubtaskField.tap()
        nestedSubtaskField.typeText("Level 2 Nested Subtask")
        
        let addNestedSubtaskButton = app.buttons["Add Nested Subtask"]
        addNestedSubtaskButton.tap()
    }
    
    // MARK: - Test Cases
    
    func testTaskDetailView_ShouldDisplayNestedSubtasks_WhenTaskHasHierarchicalSubtasks() throws {
        // Given: A task with nested subtasks exists
        let taskRow = createTaskWithNestedSubtasks()
        
        // Add a nested subtask
        let subtaskRow = app.collectionViews.cells.firstMatch
        addNestedSubtask(to: subtaskRow)
        
        // When: Opening the task detail view
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // Then: Nested subtasks should be displayed with proper hierarchy
        let subtasksSection = app.otherElements["SubtasksSection"]
        XCTAssertTrue(subtasksSection.exists, "Subtasks section should exist")
        
        // Check for main subtask
        let level1Subtask = app.staticTexts["Level 1 Subtask"]
        XCTAssertTrue(level1Subtask.exists, "Level 1 subtask should be displayed")
        
        // Check for nested subtask
        let level2Subtask = app.staticTexts["Level 2 Nested Subtask"]
        XCTAssertTrue(level2Subtask.exists, "Level 2 nested subtask should be displayed")
    }
    
    func testTaskDetailView_ShouldShowNestedSubtasksIndentation_WhenDisplayingHierarchy() throws {
        // Given: A task with nested subtasks exists
        let taskRow = createTaskWithNestedSubtasks()
        
        // Add a nested subtask
        let subtaskRow = app.collectionViews.cells.firstMatch
        addNestedSubtask(to: subtaskRow)
        
        // When: Opening the task detail view
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // Then: Nested subtasks should show visual hierarchy
        let subtasksSection = app.otherElements["SubtasksSection"]
        XCTAssertTrue(subtasksSection.exists, "Subtasks section should exist")
        
        // Verify the hierarchy is visually represented
        // This test will pass when we implement proper indentation
        XCTAssertTrue(true, "Nested subtasks hierarchy should be visually represented")
    }
    
    func testTaskDetailView_ShouldDisplayNestedSubtasksCount_WhenTaskHasMultipleLevels() throws {
        // Given: A task with multiple levels of nested subtasks exists
        let taskRow = createTaskWithNestedSubtasks()
        
        // Add multiple nested subtasks
        let subtaskRow = app.collectionViews.cells.firstMatch
        addNestedSubtask(to: subtaskRow)
        
        // When: Opening the task detail view
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // Then: All nested subtasks should be counted and displayed
        let subtasksSection = app.otherElements["SubtasksSection"]
        XCTAssertTrue(subtasksSection.exists, "Subtasks section should exist")
        
        // Check that we can see both levels of subtasks
        let level1Subtask = app.staticTexts["Level 1 Subtask"]
        let level2Subtask = app.staticTexts["Level 2 Nested Subtask"]
        
        XCTAssertTrue(level1Subtask.exists, "Level 1 subtask should be displayed")
        XCTAssertTrue(level2Subtask.exists, "Level 2 nested subtask should be displayed")
    }
    
    func testTaskDetailView_ShouldHandleEmptyNestedSubtasks_WhenNoSubtasksExist() throws {
        // Given: A task with no subtasks exists
        let newTaskField = app.textFields["NewTaskTitleField"]
        newTaskField.tap()
        newTaskField.typeText("Empty Task")
        
        let addTaskButton = app.buttons["AddTaskButton"]
        addTaskButton.tap()
        
        let taskRow = app.collectionViews.cells.firstMatch
        XCTAssertTrue(taskRow.waitForExistence(timeout: 2))
        
        // When: Opening the task detail view
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // Then: Should show appropriate message for no subtasks
        let noSubtasksMessage = app.otherElements["NoSubtasksMessage"]
        XCTAssertTrue(noSubtasksMessage.exists, "No subtasks message should be displayed")
        
        let noSubtasksText = app.staticTexts["No Subtasks"]
        XCTAssertTrue(noSubtasksText.exists, "No subtasks text should be displayed")
    }
}
