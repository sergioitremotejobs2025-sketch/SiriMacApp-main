import XCTest

@MainActor
final class TaskNameEditingUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
        
        // Wait for the app to load
        XCTAssertTrue(app.waitForExistence(timeout: 5))
    }
    
    override func tearDown() async throws {
        app?.terminate()
    }
    
    // MARK: - Test Edit Button Visibility and Accessibility
    
    func testEditButton_IsVisibleForTasks() throws {
        // Given: Create a task
        createTestTask(title: "Test Task")
        
        // Then: Edit button should be visible
        let editButton = app.buttons["EditTaskNameButton"]
        XCTAssertTrue(editButton.exists, "Edit button should be visible for tasks")
        XCTAssertTrue(editButton.isEnabled, "Edit button should be enabled")
    }
    
    func testEditButton_IsAccessible() throws {
        // Given: Create a task
        createTestTask(title: "Test Task")
        
        // Then: Edit button should have proper accessibility
        let editButton = app.buttons["EditTaskNameButton"]
        XCTAssertTrue(editButton.exists)
        XCTAssertNotEqual(editButton.label, "", "Edit button should have accessibility label")
    }
    
    // MARK: - Test Edit Mode Entry and Exit
    
    func testEditMode_EntersWhenEditButtonTapped() throws {
        // Given: Create a task
        createTestTask(title: "Original Task")
        
        // When: Tap the edit button
        let editButton = app.buttons["EditTaskNameButton"]
        editButton.tap()
        
        // Then: Should enter edit mode with text field visible
        let textField = app.textFields["EditTaskNameField"]
        XCTAssertTrue(textField.exists, "Text field should be visible in edit mode")
        XCTAssertTrue(textField.isEnabled, "Text field should be enabled")
        XCTAssertEqual(textField.value as? String, "Original Task", "Text field should contain original task name")
        
        // And: Save and cancel buttons should be visible
        let saveButton = app.buttons["SaveTaskNameButton"]
        let cancelButton = app.buttons["CancelTaskNameEditButton"]
        XCTAssertTrue(saveButton.exists, "Save button should be visible in edit mode")
        XCTAssertTrue(cancelButton.exists, "Cancel button should be visible in edit mode")
    }
    
    func testEditMode_ExitsWhenCancelButtonTapped() throws {
        // Given: Create a task and enter edit mode
        createTestTask(title: "Original Task")
        let editButton = app.buttons["EditTaskNameButton"]
        editButton.tap()
        
        // When: Tap the cancel button
        let cancelButton = app.buttons["CancelTaskNameEditButton"]
        cancelButton.tap()
        
        // Then: Should exit edit mode
        let textField = app.textFields["EditTaskNameField"]
        XCTAssertFalse(textField.exists, "Text field should not be visible after cancel")
        
        // And: Task name should remain unchanged
        let taskText = app.staticTexts["Original Task"]
        XCTAssertTrue(taskText.exists, "Original task name should still be visible")
    }
    
    // MARK: - Test Successful Name Editing
    
    func testEditTaskName_SuccessfulUpdate() throws {
        // Given: Create a task and enter edit mode
        createTestTask(title: "Original Task")
        let editButton = app.buttons["EditTaskNameButton"]
        editButton.tap()
        
        // When: Enter new name and save
        let textField = app.textFields["EditTaskNameField"]
        textField.tap()
        textField.typeText("Updated Task")
        
        let saveButton = app.buttons["SaveTaskNameButton"]
        saveButton.tap()
        
        // Then: Should exit edit mode
        XCTAssertFalse(textField.exists, "Text field should not be visible after save")
        
        // And: Task name should be updated
        let updatedTaskText = app.staticTexts["Updated Task"]
        XCTAssertTrue(updatedTaskText.exists, "Updated task name should be visible")
        
        // And: Original name should not be visible
        let originalTaskText = app.staticTexts["Original Task"]
        XCTAssertFalse(originalTaskText.exists, "Original task name should not be visible")
    }
    
    func testEditTaskName_WithEnterKey() throws {
        // Given: Create a task and enter edit mode
        createTestTask(title: "Original Task")
        let editButton = app.buttons["EditTaskNameButton"]
        editButton.tap()
        
        // When: Enter new name and press Enter
        let textField = app.textFields["EditTaskNameField"]
        textField.tap()
        textField.typeText("Updated Task")
        textField.typeKey(.return, modifierFlags: [])
        
        // Then: Should save and exit edit mode
        XCTAssertFalse(textField.exists, "Text field should not be visible after Enter key")
        
        // And: Task name should be updated
        let updatedTaskText = app.staticTexts["Updated Task"]
        XCTAssertTrue(updatedTaskText.exists, "Updated task name should be visible after Enter key")
    }
    
    // MARK: - Test Validation
    
    func testEditTaskName_EmptyNameShowsError() throws {
        // Given: Create a task and enter edit mode
        createTestTask(title: "Original Task")
        let editButton = app.buttons["EditTaskNameButton"]
        editButton.tap()
        
        // When: Clear the name and try to save
        let textField = app.textFields["EditTaskNameField"]
        textField.tap()
        textField.doubleTap() // Select all text
        textField.typeText("") // Clear the text
        
        let saveButton = app.buttons["SaveTaskNameButton"]
        saveButton.tap()
        
        // Then: Should show error message
        let errorText = app.staticTexts["Task name cannot be empty."]
        XCTAssertTrue(errorText.exists, "Error message should be displayed for empty name")
        
        // And: Should remain in edit mode
        XCTAssertTrue(textField.exists, "Should remain in edit mode when validation fails")
    }
    
    func testEditTaskName_WhitespaceNameShowsError() throws {
        // Given: Create a task and enter edit mode
        createTestTask(title: "Original Task")
        let editButton = app.buttons["EditTaskNameButton"]
        editButton.tap()
        
        // When: Enter only whitespace and try to save
        let textField = app.textFields["EditTaskNameField"]
        textField.tap()
        textField.doubleTap() // Select all text
        textField.typeText("   ") // Only whitespace
        
        let saveButton = app.buttons["SaveTaskNameButton"]
        saveButton.tap()
        
        // Then: Should show error message
        let errorText = app.staticTexts["Task name cannot be empty."]
        XCTAssertTrue(errorText.exists, "Error message should be displayed for whitespace-only name")
        
        // And: Should remain in edit mode
        XCTAssertTrue(textField.exists, "Should remain in edit mode when validation fails")
    }
    
    func testEditTaskName_TrimsWhitespace() throws {
        // Given: Create a task and enter edit mode
        createTestTask(title: "Original Task")
        let editButton = app.buttons["EditTaskNameButton"]
        editButton.tap()
        
        // When: Enter name with leading/trailing whitespace and save
        let textField = app.textFields["EditTaskNameField"]
        textField.tap()
        textField.doubleTap() // Select all text
        textField.typeText("  Updated Task  ") // With whitespace
        
        let saveButton = app.buttons["SaveTaskNameButton"]
        saveButton.tap()
        
        // Then: Should save trimmed name
        let updatedTaskText = app.staticTexts["Updated Task"]
        XCTAssertTrue(updatedTaskText.exists, "Trimmed task name should be visible")
        
        // And: Whitespace should be removed
        let whitespaceTaskText = app.staticTexts["  Updated Task  "]
        XCTAssertFalse(whitespaceTaskText.exists, "Task name with whitespace should not be visible")
    }
    
    // MARK: - Test Keyboard Interactions
    
    func testEditTaskName_EscapeKeyCancels() throws {
        // Given: Create a task and enter edit mode
        createTestTask(title: "Original Task")
        let editButton = app.buttons["EditTaskNameButton"]
        editButton.tap()
        
        // When: Press Escape key
        let textField = app.textFields["EditTaskNameField"]
        textField.tap()
        textField.typeKey(.escape, modifierFlags: [])
        
        // Then: Should exit edit mode
        XCTAssertFalse(textField.exists, "Text field should not be visible after Escape key")
        
        // And: Original name should still be visible
        let originalTaskText = app.staticTexts["Original Task"]
        XCTAssertTrue(originalTaskText.exists, "Original task name should still be visible after Escape")
    }
    
    // MARK: - Test Multiple Tasks
    
    func testEditTaskName_MultipleTasksIndependent() throws {
        // Given: Create multiple tasks
        createTestTask(title: "Task 1")
        createTestTask(title: "Task 2")
        
        // When: Edit the first task
        let editButton1 = app.buttons["EditTaskNameButton"].firstMatch
        editButton1.tap()
        
        let textField = app.textFields["EditTaskNameField"]
        textField.tap()
        textField.doubleTap()
        textField.typeText("Updated Task 1")
        
        let saveButton = app.buttons["SaveTaskNameButton"]
        saveButton.tap()
        
        // Then: Only the first task should be updated
        let updatedTask1 = app.staticTexts["Updated Task 1"]
        let task2 = app.staticTexts["Task 2"]
        XCTAssertTrue(updatedTask1.exists, "First task should be updated")
        XCTAssertTrue(task2.exists, "Second task should remain unchanged")
    }
    
    // MARK: - Helper Methods
    
    private func createTestTask(title: String) {
        // Find the task creation text field
        let taskTextField = app.textFields["New task title"]
        XCTAssertTrue(taskTextField.exists, "Task creation text field should exist")
        
        // Enter task title
        taskTextField.tap()
        taskTextField.typeText(title)
        
        // Press Enter to create the task
        taskTextField.typeKey(.return, modifierFlags: [])
        
        // Wait for the task to appear
        let taskText = app.staticTexts[title]
        XCTAssertTrue(taskText.waitForExistence(timeout: 3), "Task should be created and visible")
    }
} 