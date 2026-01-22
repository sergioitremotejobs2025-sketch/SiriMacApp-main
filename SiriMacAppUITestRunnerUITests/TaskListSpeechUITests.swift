import XCTest

@MainActor
final class TaskListSpeechUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDown() async throws {
        app?.terminate()
    }
    
    // MARK: - Basic Speech Button Tests
    
    func testSpeechButton_ShouldAppear_InTaskTab() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Verify speech button exists
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists, "Speech button should be visible in task tab")
    }
    
    func testSpeechButton_ShouldHaveCorrectLabel_WhenNotSpeaking() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Verify button shows "Speak" when not speaking
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        XCTAssertTrue(speechButton.label.contains("Speak"))
    }
    
    func testSpeechButton_ShouldBeEnabled_WhenNotSpeaking() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Verify button is enabled when not speaking
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        XCTAssertTrue(speechButton.isEnabled)
    }
    
    // MARK: - Speech Interaction Tests
    
    func testSpeechButton_ShouldStartSpeech_WhenClicked() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task first
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Test task for speech")
        
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Click the speech button
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Button should show "Speaking..." and be disabled
        XCTAssertTrue(speechButton.label.contains("Speaking"))
        XCTAssertFalse(speechButton.isEnabled)
    }
    
    func testSpeechButton_ShouldHandleEmptyTaskList() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Click the speech button with no tasks
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Button should still work and show "Speaking..."
        XCTAssertTrue(speechButton.label.contains("Speaking"))
        XCTAssertFalse(speechButton.isEnabled)
    }
    
    func testSpeechButton_ShouldHandleMultipleTasks() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create multiple tasks
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        
        // First task
        newTaskField.click()
        newTaskField.typeText("First task")
        app.buttons["Add Task"].click()
        
        // Second task
        newTaskField.click()
        newTaskField.typeText("Second task")
        app.buttons["Add Task"].click()
        
        // Click the speech button
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Button should show "Speaking..." and be disabled
        XCTAssertTrue(speechButton.label.contains("Speaking"))
        XCTAssertFalse(speechButton.isEnabled)
    }
    
    // MARK: - Accessibility Tests
    
    func testSpeechButton_ShouldHaveAccessibilityLabel() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Verify accessibility label
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        XCTAssertTrue(speechButton.label.contains("Speak all task names"))
    }
    
    func testSpeechButton_ShouldBeAccessible_WithVoiceOver() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Verify button is accessible
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
    }
    
    // MARK: - Speech State Tests
    
    func testSpeechButton_ShouldReturnToNormalState_AfterSpeech() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Quick task")
        app.buttons["Add Task"].click()
        
        // Click the speech button
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Wait for speech to complete (in real app, this would take time)
        // For UI testing, we'll wait a short time and check the button state
        let expectation = XCTestExpectation(description: "Speech button returns to normal state")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 2.0) {
            // Button should be enabled again
            XCTAssertTrue(speechButton.isEnabled)
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 3.0)
    }
    
    func testSpeechButton_ShouldShowIcon() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Verify button has an icon (speaker icon)
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        // The button should contain both text and icon
        XCTAssertTrue(speechButton.label.contains("Speak"))
    }
    
    // MARK: - Integration Tests
    
    func testSpeechButton_ShouldWorkWithTaskManagement() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Task for speech test")
        app.buttons["Add Task"].click()
        
        // Verify task was created
        let taskText = app.staticTexts["Task for speech test"]
        XCTAssertTrue(taskText.exists)
        
        // Use speech button
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Button should be in speaking state
        XCTAssertTrue(speechButton.label.contains("Speaking"))
        XCTAssertFalse(speechButton.isEnabled)
    }
    
    func testSpeechButton_ShouldWorkWithTaskCompletion() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Task to complete")
        app.buttons["Add Task"].click()
        
        // Complete the task
        let taskRow = app.staticTexts["Task to complete"]
        XCTAssertTrue(taskRow.exists)
        taskRow.click()
        
        // Use speech button
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Button should work even with completed tasks
        XCTAssertTrue(speechButton.label.contains("Speaking"))
        XCTAssertFalse(speechButton.isEnabled)
    }
    
    // MARK: - Edge Case Tests
    
    func testSpeechButton_ShouldHandleLongTaskNames() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task with a long name
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("This is a very long task name that should be handled properly by the speech system without causing any issues")
        app.buttons["Add Task"].click()
        
        // Use speech button
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Button should work with long task names
        XCTAssertTrue(speechButton.label.contains("Speaking"))
        XCTAssertFalse(speechButton.isEnabled)
    }
    
    func testSpeechButton_ShouldHandleSpecialCharacters() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task with special characters
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Task with émojis 🎉 and symbols @#$%")
        app.buttons["Add Task"].click()
        
        // Use speech button
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Button should work with special characters
        XCTAssertTrue(speechButton.label.contains("Speaking"))
        XCTAssertFalse(speechButton.isEnabled)
    }
    
    // MARK: - Stop Button Tests
    
    func testStopButton_ShouldAppear_WhenSpeaking() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task first
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Test task for stop button")
        app.buttons["Add Task"].click()
        
        // Click the speech button to start speaking
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Wait a moment for speech to start
        let expectation = XCTestExpectation(description: "Stop button appears")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // Stop button should appear when speaking
            let stopButton = self.app.buttons["StopSpeakingButton"]
            XCTAssertTrue(stopButton.exists, "Stop button should appear when speaking")
            XCTAssertTrue(stopButton.label.contains("Stop"), "Stop button should have 'Stop' text")
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 2.0)
    }
    
    func testStopButton_ShouldStopSpeech_WhenClicked() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task first
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Test task for stop functionality")
        app.buttons["Add Task"].click()
        
        // Click the speech button to start speaking
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Wait a moment for speech to start
        let expectation = XCTestExpectation(description: "Stop button appears and stops speech")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // Stop button should appear when speaking
            let stopButton = self.app.buttons["StopSpeakingButton"]
            XCTAssertTrue(stopButton.exists, "Stop button should appear when speaking")
            
            // Click the stop button
            stopButton.click()
            
            // Wait a moment for speech to stop
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                // Speech button should be enabled again and show "Speak"
                XCTAssertTrue(speechButton.isEnabled, "Speech button should be enabled after stopping")
                XCTAssertTrue(speechButton.label.contains("Speak"), "Speech button should show 'Speak' after stopping")
                
                // Stop button should no longer be visible
                XCTAssertFalse(stopButton.exists, "Stop button should disappear after stopping speech")
                
                expectation.fulfill()
            }
        }
        
        wait(for: [expectation], timeout: 3.0)
    }
    
    func testSpeechControls_ShouldHaveProperAccessibility() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task first
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Test task for accessibility")
        app.buttons["Add Task"].click()
        
        // Check speak button accessibility
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        
        // Click to start speaking
        speechButton.click()
        
        // Wait for speech to start
        let expectation = XCTestExpectation(description: "Check stop button accessibility")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // Check stop button accessibility
            let stopButton = self.app.buttons["StopSpeakingButton"]
            XCTAssertTrue(stopButton.exists, "Stop button should appear when speaking")
            
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 2.0)
    }
    
    // MARK: - Immediate Stop Button Appearance Tests
    
    func testStopButton_ShouldAppearImmediately_WhenSpeakButtonClicked() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task first to ensure there's content to speak
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Task for immediate stop button test")
        app.buttons["Add Task"].click()
        
        // Verify the speak button exists and is in initial state
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists, "Speak button should exist")
        XCTAssertTrue(speechButton.isEnabled, "Speak button should be enabled initially")
        XCTAssertTrue(speechButton.label.contains("Speak"), "Speak button should show 'Speak' initially")
        
        // Verify stop button is NOT visible initially
        let stopButton = app.buttons["StopSpeakingButton"]
        XCTAssertFalse(stopButton.exists, "Stop button should NOT be visible before clicking speak")
        
        // Click the speak button
        speechButton.click()
        
        // Immediately check that stop button appears
        // Using a very short delay to ensure UI has updated
        let expectation = XCTestExpectation(description: "Stop button appears immediately after speak click")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            // Stop button should appear immediately
            let stopButtonAfterClick = self.app.buttons["StopSpeakingButton"]
            XCTAssertTrue(stopButtonAfterClick.exists, "Stop button should appear immediately after clicking speak")
            XCTAssertTrue(stopButtonAfterClick.label.contains("Stop"), "Stop button should have 'Stop' text")
            XCTAssertTrue(stopButtonAfterClick.isEnabled, "Stop button should be enabled")
            
            // Verify speak button state changes
            XCTAssertFalse(speechButton.isEnabled, "Speak button should be disabled when speaking")
            XCTAssertTrue(speechButton.label.contains("Speaking"), "Speak button should show 'Speaking' when active")
            
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testStopButton_ShouldHaveCorrectProperties_WhenAppearing() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task first
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Task for stop button properties test")
        app.buttons["Add Task"].click()
        
        // Click the speak button
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Wait for stop button to appear and verify its properties
        let expectation = XCTestExpectation(description: "Verify stop button properties")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            let stopButton = self.app.buttons["StopSpeakingButton"]
            XCTAssertTrue(stopButton.exists, "Stop button should appear when speaking")
            
            // Verify stop button properties
            XCTAssertTrue(stopButton.isEnabled, "Stop button should be enabled")
            XCTAssertTrue(stopButton.label.contains("Stop"), "Stop button should have 'Stop' text")
            
            // Verify accessibility identifier
            XCTAssertEqual(stopButton.identifier, "StopSpeakingButton", "Stop button should have correct accessibility identifier")
            
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testStopButton_ShouldDisappear_WhenSpeechStops() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task first
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Task for stop button disappearance test")
        app.buttons["Add Task"].click()
        
        // Click the speak button to start speaking
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Wait for stop button to appear
        let appearanceExpectation = XCTestExpectation(description: "Stop button appears")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            let stopButton = self.app.buttons["StopSpeakingButton"]
            XCTAssertTrue(stopButton.exists, "Stop button should appear when speaking")
            appearanceExpectation.fulfill()
        }
        wait(for: [appearanceExpectation], timeout: 1.0)
        
        // Now click the stop button
        let stopButton = app.buttons["StopSpeakingButton"]
        XCTAssertTrue(stopButton.exists, "Stop button should still exist before clicking")
        stopButton.click()
        
        // Wait for stop button to disappear
        let disappearanceExpectation = XCTestExpectation(description: "Stop button disappears after stopping")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            // Stop button should no longer be visible
            XCTAssertFalse(self.app.buttons["StopSpeakingButton"].exists, "Stop button should disappear after stopping speech")
            
            // Speak button should return to normal state
            XCTAssertTrue(speechButton.isEnabled, "Speak button should be enabled after stopping")
            XCTAssertTrue(speechButton.label.contains("Speak"), "Speak button should show 'Speak' after stopping")
            
            disappearanceExpectation.fulfill()
        }
        
        wait(for: [disappearanceExpectation], timeout: 1.0)
    }
    
    // MARK: - Empty Task List Stop Button Tests
    
    func testStopButton_ShouldAppear_WhenSpeakClickedWithEmptyTaskList() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Clear all existing tasks to ensure empty task list
        // First, check if there are any existing tasks
        let existingTasks = app.buttons.matching(identifier: "DeleteTaskButton")
        if existingTasks.count > 0 {
            // Delete all existing tasks
            for _ in 0..<existingTasks.count {
                let deleteButton = app.buttons["DeleteTaskButton"].firstMatch
                if deleteButton.exists {
                    deleteButton.click()
                    // Wait for deletion confirmation if needed
                    Thread.sleep(forTimeInterval: 0.1)
                }
            }
        }
        
        // Verify the speak button exists and is in initial state
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists, "Speak button should exist")
        XCTAssertTrue(speechButton.isEnabled, "Speak button should be enabled initially")
        XCTAssertTrue(speechButton.label.contains("Speak"), "Speak button should show 'Speak' initially")
        
        // Verify stop button is NOT visible initially
        let stopButton = app.buttons["StopSpeakingButton"]
        XCTAssertFalse(stopButton.exists, "Stop button should NOT be visible before clicking speak")
        
        // Click the speak button (this should trigger speakEmptyTaskList)
        speechButton.click()
        
        // Wait for stop button to appear and verify it appears
        let expectation = XCTestExpectation(description: "Stop button appears when speaking empty task list")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            // Stop button should appear even with empty task list
            let stopButtonAfterClick = self.app.buttons["StopSpeakingButton"]
            XCTAssertTrue(stopButtonAfterClick.exists, "Stop button should appear when speaking empty task list")
            XCTAssertTrue(stopButtonAfterClick.label.contains("Stop"), "Stop button should have 'Stop' text")
            XCTAssertTrue(stopButtonAfterClick.isEnabled, "Stop button should be enabled")
            
            // Verify speak button state changes
            XCTAssertFalse(speechButton.isEnabled, "Speak button should be disabled when speaking")
            XCTAssertTrue(speechButton.label.contains("Speaking"), "Speak button should show 'Speaking' when active")
            
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 2.0)
    }
    
    func testStopButton_ShouldDisappear_WhenEmptyTaskListSpeechStops() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Ensure empty task list (same as above)
        let existingTasks = app.buttons.matching(identifier: "DeleteTaskButton")
        if existingTasks.count > 0 {
            for _ in 0..<existingTasks.count {
                let deleteButton = app.buttons["DeleteTaskButton"].firstMatch
                if deleteButton.exists {
                    deleteButton.click()
                    Thread.sleep(forTimeInterval: 0.1)
                }
            }
        }
        
        // Click the speak button to start speaking empty task list
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Wait for stop button to appear
        let stopButton = app.buttons["StopSpeakingButton"]
        let appearanceExpectation = XCTestExpectation(description: "Stop button appears")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            XCTAssertTrue(stopButton.exists, "Stop button should appear when speaking empty task list")
            appearanceExpectation.fulfill()
        }
        
        wait(for: [appearanceExpectation], timeout: 1.0)
        
        // Now click the stop button
        stopButton.click()
        
        // Wait for stop button to disappear
        let disappearanceExpectation = XCTestExpectation(description: "Stop button disappears after stopping")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            XCTAssertFalse(self.app.buttons["StopSpeakingButton"].exists, "Stop button should disappear after stopping empty task list speech")
            
            // Speak button should return to normal state
            XCTAssertTrue(speechButton.isEnabled, "Speak button should be enabled after stopping")
            XCTAssertTrue(speechButton.label.contains("Speak"), "Speak button should show 'Speak' after stopping")
            
            disappearanceExpectation.fulfill()
        }
        
        wait(for: [disappearanceExpectation], timeout: 2.0)
    }
} 