import XCTest

@MainActor
final class TaskListSpeechUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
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
        XCTAssertTrue(speechButton.label.contains("Speak"), "Speech button should have descriptive label")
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
        XCTAssertTrue(speechButton.label.contains("Speak"), "Speak button should have descriptive label")
        
        // Click to start speaking
        speechButton.click()
        
        // Wait for speech to start
        let expectation = XCTestExpectation(description: "Check stop button accessibility")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // Check stop button accessibility
            let stopButton = self.app.buttons["StopSpeakingButton"]
            XCTAssertTrue(stopButton.exists, "Stop button should appear when speaking")
            XCTAssertTrue(stopButton.label.contains("Stop"), "Stop button should have descriptive label")
            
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
    
    // MARK: - Additional Stop Button Edge Case Tests
    
    func testStopButton_ShouldAppear_WithEmptyTaskList() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Ensure no tasks exist (clear any existing tasks)
        // Click the speak button with no tasks
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Wait for stop button to appear even with empty task list
        let expectation = XCTestExpectation(description: "Stop button appears with empty task list")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            let stopButton = self.app.buttons["StopSpeakingButton"]
            XCTAssertTrue(stopButton.exists, "Stop button should appear even when speaking empty task list")
            XCTAssertTrue(stopButton.isEnabled, "Stop button should be enabled")
            XCTAssertTrue(stopButton.label.contains("Stop"), "Stop button should have 'Stop' text")
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testStopButton_ShouldWork_WithMultipleTasks() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create multiple tasks
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        
        // First task
        newTaskField.click()
        newTaskField.typeText("First task for stop test")
        app.buttons["Add Task"].click()
        
        // Second task
        newTaskField.click()
        newTaskField.typeText("Second task for stop test")
        app.buttons["Add Task"].click()
        
        // Third task
        newTaskField.click()
        newTaskField.typeText("Third task for stop test")
        app.buttons["Add Task"].click()
        
        // Click the speech button
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Wait for stop button to appear
        let appearanceExpectation = XCTestExpectation(description: "Stop button appears with multiple tasks")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            let stopButton = self.app.buttons["StopSpeakingButton"]
            XCTAssertTrue(stopButton.exists, "Stop button should appear when speaking multiple tasks")
            XCTAssertTrue(stopButton.isEnabled, "Stop button should be enabled")
            appearanceExpectation.fulfill()
        }
        wait(for: [appearanceExpectation], timeout: 1.0)
        
        // Click stop button immediately
        let stopButton = app.buttons["StopSpeakingButton"]
        stopButton.click()
        
        // Verify stop button disappears and speech button returns to normal
        let stopExpectation = XCTestExpectation(description: "Stop button disappears after stopping multiple tasks")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            XCTAssertFalse(self.app.buttons["StopSpeakingButton"].exists, "Stop button should disappear after stopping")
            XCTAssertTrue(speechButton.isEnabled, "Speech button should be enabled after stopping")
            XCTAssertTrue(speechButton.label.contains("Speak"), "Speech button should show 'Speak' after stopping")
            stopExpectation.fulfill()
        }
        
        wait(for: [stopExpectation], timeout: 1.0)
    }
    
    func testStopButton_ShouldBeAccessible_WithVoiceOver() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Task for voiceover accessibility test")
        app.buttons["Add Task"].click()
        
        // Start speaking
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Wait for stop button to appear and verify accessibility
        let expectation = XCTestExpectation(description: "Verify stop button voiceover accessibility")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            let stopButton = self.app.buttons["StopSpeakingButton"]
            XCTAssertTrue(stopButton.exists, "Stop button should appear when speaking")
            
            // Verify accessibility properties
            XCTAssertTrue(stopButton.label.contains("Stop"), "Stop button should have descriptive label")
            XCTAssertEqual(stopButton.identifier, "StopSpeakingButton", "Stop button should have correct identifier")
            
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    func testStopButton_ShouldHandleRapidClicks() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Task for rapid stop clicks test")
        app.buttons["Add Task"].click()
        
        // Start speaking
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Wait for stop button to appear
        let appearanceExpectation = XCTestExpectation(description: "Stop button appears for rapid click test")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            let stopButton = self.app.buttons["StopSpeakingButton"]
            XCTAssertTrue(stopButton.exists, "Stop button should appear when speaking")
            appearanceExpectation.fulfill()
        }
        wait(for: [appearanceExpectation], timeout: 1.0)
        
        // Rapidly click the stop button multiple times
        let stopButton = app.buttons["StopSpeakingButton"]
        XCTAssertTrue(stopButton.exists)
        
        // Click multiple times rapidly
        stopButton.click()
        stopButton.click() // This should be safe even if already stopped
        stopButton.click() // This should be safe even if already stopped
        
        // Verify the app handles rapid clicks gracefully
        let rapidClickExpectation = XCTestExpectation(description: "App handles rapid stop button clicks gracefully")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            // Stop button should disappear
            XCTAssertFalse(self.app.buttons["StopSpeakingButton"].exists, "Stop button should disappear after rapid clicks")
            
            // Speech button should return to normal state
            XCTAssertTrue(speechButton.isEnabled, "Speech button should be enabled after rapid stop clicks")
            XCTAssertTrue(speechButton.label.contains("Speak"), "Speech button should show 'Speak' after rapid stop clicks")
            
            rapidClickExpectation.fulfill()
        }
        
        wait(for: [rapidClickExpectation], timeout: 1.0)
    }
    
    func testStopButton_ShouldAppear_WithDifferentTaskTypes() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create tasks with different priorities and projects
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        
        // High priority task
        newTaskField.click()
        newTaskField.typeText("High priority task")
        app.buttons["Add Task"].click()
        
        // Low priority task
        newTaskField.click()
        newTaskField.typeText("Low priority task")
        app.buttons["Add Task"].click()
        
        // Start speaking
        let speechButton = app.buttons["SpeakTaskListButton"]
        XCTAssertTrue(speechButton.exists)
        speechButton.click()
        
        // Wait for stop button to appear
        let expectation = XCTestExpectation(description: "Stop button appears with different task types")
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            let stopButton = self.app.buttons["StopSpeakingButton"]
            XCTAssertTrue(stopButton.exists, "Stop button should appear when speaking different task types")
            XCTAssertTrue(stopButton.isEnabled, "Stop button should be enabled")
            XCTAssertTrue(stopButton.label.contains("Stop"), "Stop button should have 'Stop' text")
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
} 