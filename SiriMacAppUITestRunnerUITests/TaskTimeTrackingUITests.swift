import XCTest

final class TaskTimeTrackingUITests: XCTestCase {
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
    
    private func createTaskWithTimeTracking() -> XCUIElement {
        // Create a new task
        let newTaskField = app.textFields["NewTaskTitleField"]
        newTaskField.tap()
        newTaskField.typeText("Task with Time Tracking")
        
        let addTaskButton = app.buttons["AddTaskButton"]
        addTaskButton.tap()
        
        // Wait for task to appear
        let taskRow = app.collectionViews.cells.firstMatch
        XCTAssertTrue(taskRow.waitForExistence(timeout: 2))
        
        return taskRow
    }
    
    // MARK: - Test Cases
    
    func testTaskDetailView_ShouldDisplayTimeTrackingSection_WhenTaskExists() throws {
        // Given: A task exists
        let taskRow = createTaskWithTimeTracking()
        
        // When: Opening the task detail view
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // Then: Time tracking section should be displayed
        let timeTrackingSection = app.otherElements["TimeTrackingSection"]
        XCTAssertTrue(timeTrackingSection.exists, "Time tracking section should be displayed")
        
        let timeTrackingTitle = app.staticTexts["Time Tracking"]
        XCTAssertTrue(timeTrackingTitle.exists, "Time tracking title should be displayed")
    }
    
    func testTaskDetailView_ShouldShowStartStopButton_WhenTimeTrackingIsAvailable() throws {
        // Given: A task detail view is open
        let taskRow = createTaskWithTimeTracking()
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // Then: Start/Stop button should be visible
        let startStopButton = app.buttons["StartStopTimeTracking"]
        XCTAssertTrue(startStopButton.exists, "Start/Stop button should be visible")
    }
    
    func testTaskDetailView_ShouldStartTimeTracking_WhenStartButtonIsTapped() throws {
        // Given: A task detail view is open
        let taskRow = createTaskWithTimeTracking()
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // When: Tapping the start button
        let startStopButton = app.buttons["StartStopTimeTracking"]
        startStopButton.tap()
        
        // Then: Button should change to stop state
        let stopButton = app.buttons["StopTimeTracking"]
        XCTAssertTrue(stopButton.exists, "Button should change to stop state after starting")
        
        // And: Timer should be running
        let timerDisplay = app.staticTexts["TimerDisplay"]
        XCTAssertTrue(timerDisplay.exists, "Timer display should be visible when running")
    }
    
    func testTaskDetailView_ShouldStopTimeTracking_WhenStopButtonIsTapped() throws {
        // Given: Time tracking is running
        let taskRow = createTaskWithTimeTracking()
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        let startStopButton = app.buttons["StartStopTimeTracking"]
        startStopButton.tap()
        
        // When: Tapping the stop button
        let stopButton = app.buttons["StopTimeTracking"]
        stopButton.tap()
        
        // Then: Button should change back to start state
        let startButton = app.buttons["StartStopTimeTracking"]
        XCTAssertTrue(startButton.exists, "Button should change back to start state after stopping")
        
        // And: Total time should be displayed
        let totalTimeDisplay = app.staticTexts["TotalTimeDisplay"]
        XCTAssertTrue(totalTimeDisplay.exists, "Total time should be displayed after stopping")
    }
    
    func testTaskDetailView_ShouldDisplayTotalTime_WhenTimeTrackingIsStopped() throws {
        // Given: Time tracking has been used
        let taskRow = createTaskWithTimeTracking()
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // Start and stop time tracking
        let startStopButton = app.buttons["StartStopTimeTracking"]
        startStopButton.tap()
        
        let stopButton = app.buttons["StopTimeTracking"]
        stopButton.tap()
        
        // Then: Total time should be displayed
        let totalTimeDisplay = app.staticTexts["TotalTimeDisplay"]
        XCTAssertTrue(totalTimeDisplay.exists, "Total time should be displayed")
        
        let totalTimeLabel = app.staticTexts["Total Time:"]
        XCTAssertTrue(totalTimeLabel.exists, "Total time label should be displayed")
    }
    
    func testTaskDetailView_ShouldShowTimeHistory_WhenMultipleSessionsExist() throws {
        // Given: A task has been tracked multiple times
        let taskRow = createTaskWithTimeTracking()
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // Start and stop time tracking multiple times
        let startStopButton = app.buttons["StartStopTimeTracking"]
        
        // First session
        startStopButton.tap()
        let stopButton1 = app.buttons["StopTimeTracking"]
        stopButton1.tap()
        
        // Second session
        startStopButton.tap()
        let stopButton2 = app.buttons["StopTimeTracking"]
        stopButton2.tap()
        
        // Then: Time history should be displayed
        let timeHistorySection = app.otherElements["TimeHistorySection"]
        XCTAssertTrue(timeHistorySection.exists, "Time history section should be displayed")
        
        let timeHistoryTitle = app.staticTexts["Time History"]
        XCTAssertTrue(timeHistoryTitle.exists, "Time history title should be displayed")
    }
    
    func testTaskDetailView_ShouldDisplayCurrentSessionTime_WhenTimerIsRunning() throws {
        // Given: Time tracking is running
        let taskRow = createTaskWithTimeTracking()
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        let startStopButton = app.buttons["StartStopTimeTracking"]
        startStopButton.tap()
        
        // Then: Current session time should be displayed
        let currentSessionTime = app.staticTexts["CurrentSessionTime"]
        XCTAssertTrue(currentSessionTime.exists, "Current session time should be displayed")
        
        let currentSessionLabel = app.staticTexts["Current Session:"]
        XCTAssertTrue(currentSessionLabel.exists, "Current session label should be displayed")
    }
    
    func testTaskDetailView_ShouldResetTimer_WhenResetButtonIsTapped() throws {
        // Given: Time tracking has been used
        let taskRow = createTaskWithTimeTracking()
        taskRow.tap()
        
        let taskDetailView = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView.waitForExistence(timeout: 2))
        
        // Start and stop time tracking
        let startStopButton = app.buttons["StartStopTimeTracking"]
        startStopButton.tap()
        
        let stopButton = app.buttons["StopTimeTracking"]
        stopButton.tap()
        
        // When: Tapping the reset button
        let resetButton = app.buttons["ResetTimeTracking"]
        resetButton.tap()
        
        // Then: Total time should be reset
        let totalTimeDisplay = app.staticTexts["TotalTimeDisplay"]
        XCTAssertFalse(totalTimeDisplay.exists, "Total time should not be displayed after reset")
        
        // And: Start button should be available
        let startButton = app.buttons["StartStopTimeTracking"]
        XCTAssertTrue(startButton.exists, "Start button should be available after reset")
    }
    
    func testTaskDetailView_ShouldHandleMultipleTasks_WithIndependentTimeTracking() throws {
        // Given: Multiple tasks exist
        let task1 = createTaskWithTimeTracking()
        
        // Create second task
        let newTaskField = app.textFields["NewTaskTitleField"]
        newTaskField.tap()
        newTaskField.typeText("Second Task")
        
        let addTaskButton = app.buttons["AddTaskButton"]
        addTaskButton.tap()
        
        let task2 = app.collectionViews.cells.firstMatch
        XCTAssertTrue(task2.waitForExistence(timeout: 2))
        
        // When: Starting time tracking on first task
        task1.tap()
        let taskDetailView1 = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView1.waitForExistence(timeout: 2))
        
        let startStopButton1 = app.buttons["StartStopTimeTracking"]
        startStopButton1.tap()
        
        // Navigate back and start time tracking on second task
        let backButton = app.buttons["BackButton"]
        backButton.tap()
        
        task2.tap()
        let taskDetailView2 = app.otherElements["TaskDetailView"]
        XCTAssertTrue(taskDetailView2.waitForExistence(timeout: 2))
        
        let startStopButton2 = app.buttons["StartStopTimeTracking"]
        startStopButton2.tap()
        
        // Then: Both tasks should have independent time tracking
        let stopButton1 = app.buttons["StopTimeTracking"]
        let stopButton2 = app.buttons["StopTimeTracking"]
        
        XCTAssertTrue(stopButton1.exists, "First task should have stop button")
        XCTAssertTrue(stopButton2.exists, "Second task should have stop button")
    }
}
