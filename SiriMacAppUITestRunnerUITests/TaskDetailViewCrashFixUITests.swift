import XCTest

final class TaskDetailViewCrashFixUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    func testTaskDetailView_ShouldNotCrash_WhenOpeningTaskDetail() throws {
        // Given: A task exists in the app
        let newTaskField = app.textFields["NewTaskTitleField"]
        newTaskField.tap()
        newTaskField.typeText("Test Task for Crash Fix")
        
        let addTaskButton = app.buttons["AddTaskButton"]
        addTaskButton.tap()
        
        // Wait for task to appear
        let taskRow = app.collectionViews.cells.firstMatch
        XCTAssertTrue(taskRow.waitForExistence(timeout: 2))
        
        // When: Clicking on the task to open detail view
        taskRow.tap()
        
        // Then: The app should not crash and the detail view should be displayed
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2), "Task detail view should open without crashing")
        
        // And: The time tracking section should be visible
        let timeTrackingSection = app.otherElements["TimeTrackingSection"]
        XCTAssertTrue(timeTrackingSection.exists, "Time tracking section should be displayed")
        
        // And: The back button should work
        let backButton = app.buttons["BackButton"]
        XCTAssertTrue(backButton.exists, "Back button should be visible")
        
        // When: Navigating back
        backButton.tap()
        
        // Then: Should return to task list without crashing
        XCTAssertFalse(taskDetailView.exists, "Task detail view should be closed")
        XCTAssertTrue(taskRow.exists, "Should return to task list")
    }
    
    func testTaskDetailView_ShouldDisplayTimeTrackingControls_WhenOpened() throws {
        // Given: A task exists
        let newTaskField = app.textFields["NewTaskTitleField"]
        newTaskField.tap()
        newTaskField.typeText("Task with Time Tracking Controls")
        
        let addTaskButton = app.buttons["AddTaskButton"]
        addTaskButton.tap()
        
        let taskRow = app.collectionViews.cells.firstMatch
        XCTAssertTrue(taskRow.waitForExistence(timeout: 2))
        
        // When: Opening the task detail view
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // Then: Time tracking controls should be visible and functional
        let startStopButton = app.buttons["StartStopTimeTracking"]
        XCTAssertTrue(startStopButton.exists, "Start/Stop button should be visible")
        
        // And: Clicking the button should not cause a crash
        startStopButton.tap()
        
        // Verify the button state changed
        let stopButton = app.buttons["StopTimeTracking"]
        XCTAssertTrue(stopButton.exists, "Button should change to stop state without crashing")
    }
}
