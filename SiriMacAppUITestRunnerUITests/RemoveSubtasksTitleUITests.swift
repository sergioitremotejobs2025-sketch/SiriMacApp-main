import XCTest

@MainActor
final class RemoveSubtasksTitleUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDown() async throws {
        app?.terminate()
    }
    
    func testSubtasksTitle_ShouldNotBeDisplayed() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a new task to ensure subtasks section is visible
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Test task")
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Verify the task was created
        let taskRow = app.staticTexts["Test task"]
        XCTAssertTrue(taskRow.exists)
        
        // Verify that the "Subtasks" title is NOT displayed
        let subtasksTitle = app.staticTexts["Subtasks"]
        XCTAssertFalse(subtasksTitle.exists, "Subtasks title should not be displayed in the task list")
        
        // Verify that subtask functionality is still available
        let newSubtaskField = app.textFields["New subtask title"]
        XCTAssertTrue(newSubtaskField.exists, "Subtask functionality should still be available")
    }
} 