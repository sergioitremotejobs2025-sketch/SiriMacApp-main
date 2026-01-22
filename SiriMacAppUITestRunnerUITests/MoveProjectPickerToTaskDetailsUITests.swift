import XCTest

@MainActor
final class MoveProjectPickerToTaskDetailsUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDown() async throws {
        app?.terminate()
    }
    
    func testProjectPicker_ShouldNotBeDisplayedInTaskList() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a new task
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Test task for project picker")
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Wait for task to appear
        let taskText = app.staticTexts["Test task for project picker"]
        XCTAssertTrue(taskText.exists)
        
        // Verify project picker is NOT displayed in task list
        let projectPicker = app.pickers["Project"]
        XCTAssertFalse(projectPicker.exists, "Project picker should not be displayed in task list")
        
        // Verify "Project:" label is NOT displayed in task list
        let projectLabel = app.staticTexts["Project:"]
        XCTAssertFalse(projectLabel.exists, "Project label should not be displayed in task list")
        
        // Verify task name is still displayed
        XCTAssertTrue(taskText.exists, "Task name should still be displayed")
        
        // Verify subtask functionality is still available
        let newSubtaskField = app.textFields["New subtask title"]
        XCTAssertTrue(newSubtaskField.exists, "Subtask functionality should still be available")
    }
    
    func testProjectPicker_ShouldBeAvailableInTaskDetails() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a new task
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Test task for details view")
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Wait for task to appear and click on it to open details
        let taskText = app.staticTexts["Test task for details view"]
        XCTAssertTrue(taskText.exists)
        taskText.click()
        
        // Verify task details view is displayed
        let taskDetailsTitle = app.staticTexts["Task Details"]
        XCTAssertTrue(taskDetailsTitle.exists, "Task details view should be displayed")
        
        // Verify project information is displayed in task details
        let projectLabel = app.staticTexts["Project:"]
        XCTAssertTrue(projectLabel.exists, "Project label should be displayed in task details")
        
        // Verify project value is displayed (should show "None" for unassigned tasks)
        let projectValue = app.staticTexts["None"]
        XCTAssertTrue(projectValue.exists, "Project value should be displayed in task details")
    }
    
    func testTaskList_ShouldShowOnlyEssentialInformation() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Essential task")
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Verify task name is displayed
        let taskText = app.staticTexts["Essential task"]
        XCTAssertTrue(taskText.exists, "Task name should be displayed")
        
        // Verify no project picker elements are visible in the task list
        let projectElements = app.pickers.matching(identifier: "Project")
        XCTAssertEqual(projectElements.count, 0, "No project picker elements should be visible in task list")
        
        // Verify task completion checkbox is still available
        let completionButton = app.buttons["TaskCompletionButton"]
        XCTAssertTrue(completionButton.exists, "Task completion functionality should still be available")
    }
} 