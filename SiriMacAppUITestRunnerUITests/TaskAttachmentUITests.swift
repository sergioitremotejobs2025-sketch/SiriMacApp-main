import XCTest

@MainActor
final class TaskAttachmentUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDown() async throws {
        app?.terminate()
    }
    
    func testAttachmentSectionAppearsOnlyInTaskDetails() {
        // Add a task
        let newTaskField = app.textFields["New task title"]
        let addTaskButton = app.buttons["Add Task"]
        newTaskField.tap()
        newTaskField.typeText("Attachment Test Task")
        addTaskButton.tap()
        
        // Open the task details view
        let taskCell = app.staticTexts["Attachment Test Task"]
        XCTAssertTrue(taskCell.waitForExistence(timeout: 2))
        taskCell.tap()
        
        // Attach a file (simulate by checking for the attach button in details)
        let attachButton = app.buttons["Attach file"]
        XCTAssertTrue(attachButton.waitForExistence(timeout: 2), "Attach file button should be visible in task details")
        
        // The attachment section should be visible in the details view
        let attachmentSection = app.otherElements["AttachmentSection"]
        XCTAssertTrue(attachmentSection.waitForExistence(timeout: 2), "Attachment section should be visible in task details")
        
        // Go back to the main list (simulate closing details)
        app.typeKey("w", modifierFlags: .command) // Cmd+W to close sheet
        
        // The attachment section should NOT be visible in the main list
        XCTAssertFalse(app.otherElements["AttachmentSection"].exists, "Attachment section should not be visible in main list")
    }
} 