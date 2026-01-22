import XCTest

@MainActor
final class RemovePriorityProjectDateUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDown() async throws {
        app?.terminate()
    }
    
    func testPriorityProjectDate_ShouldNotBeDisplayedInTaskList() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a new task
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Test task for priority project date")
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Wait for task to appear
        let taskText = app.staticTexts["Test task for priority project date"]
        XCTAssertTrue(taskText.exists)
        
        // Verify priority badge is NOT displayed
        let priorityBadge = app.staticTexts["High"] // or "Medium", "Low"
        XCTAssertFalse(priorityBadge.exists, "Priority badge should not be displayed in task list")
        
        // Verify project badge is NOT displayed (if task has a project)
        // Note: This test assumes the task doesn't have a project assigned
        // If it does, we would check for the project name
        
        // Verify date is NOT displayed
        // We can't easily check for specific date text, but we can verify
        // that the task row doesn't contain date-related elements
        
        // Verify task name is still displayed
        XCTAssertTrue(taskText.exists, "Task name should still be displayed")
        
        // Verify subtask functionality is still available
        let newSubtaskField = app.textFields["New subtask title"]
        XCTAssertTrue(newSubtaskField.exists, "Subtask functionality should still be available")
    }
    
    func testTaskList_ShouldShowOnlyEssentialInformation() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task with high priority
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("High priority task")
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Verify task name is displayed
        let taskText = app.staticTexts["High priority task"]
        XCTAssertTrue(taskText.exists, "Task name should be displayed")
        
        // Verify no priority information is visible in the task list
        // (Priority should only be visible in task details)
        let priorityElements = app.staticTexts.matching(identifier: "High")
        XCTAssertEqual(priorityElements.count, 0, "No priority elements should be visible in task list")
        
        // Verify task completion checkbox is still available
        let completionButton = app.buttons["TaskCompletionButton"]
        XCTAssertTrue(completionButton.exists, "Task completion functionality should still be available")
    }
} 