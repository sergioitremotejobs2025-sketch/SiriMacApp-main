import XCTest

@MainActor
final class RemoveAttachFileButtonUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDown() async throws {
        app?.terminate()
    }
    
    func testAttachFileButton_ShouldNotBeDisplayedInTaskList() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a new task
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Test task with attachments")
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Verify the task was created
        let taskRow = app.staticTexts["Test task with attachments"]
        XCTAssertTrue(taskRow.exists)
        
        // Verify that the "Attach file" button is NOT displayed in the task list
        let attachFileButton = app.buttons["Attach file"]
        XCTAssertFalse(attachFileButton.exists, "Attach file button should not be displayed in the task list")
        
        // Verify that the plus.circle button (attach file) is NOT displayed
        let plusCircleButton = app.buttons.matching(identifier: "plus.circle").firstMatch
        XCTAssertFalse(plusCircleButton.exists, "Plus circle button should not be displayed in the task list")
    }
    
    func testAttachFileButton_ShouldStillBeAvailableInTaskDetails() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a new task
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Another test task")
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Verify the task was created
        let taskRow = app.staticTexts["Another test task"]
        XCTAssertTrue(taskRow.exists)
        
        // Click on the task to open details
        taskRow.click()
        
        // Verify that the "Attach file" button IS displayed in task details
        let attachFileButton = app.buttons["Attach file"]
        XCTAssertTrue(attachFileButton.exists, "Attach file button should be available in task details")
        
        // Verify that the attachment section is visible in details
        let attachmentSection = app.otherElements["AttachmentSection"]
        XCTAssertTrue(attachmentSection.exists, "Attachment section should be visible in task details")
    }
} 