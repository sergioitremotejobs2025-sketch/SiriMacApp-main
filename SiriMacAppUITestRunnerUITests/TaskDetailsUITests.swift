import XCTest

@MainActor
final class TaskDetailsUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDown() async throws {
        app?.terminate()
    }
    
    func testClickingTaskShowsDetailsPage() {
        // Add a task
        let newTaskField = app.textFields["New task title"]
        let addTaskButton = app.buttons["Add Task"]
        
        newTaskField.tap()
        newTaskField.typeText("Task Details Test")
        addTaskButton.tap()
        
        // Tap the task in the list
        let taskCell = app.staticTexts["Task Details Test"]
        XCTAssertTrue(taskCell.waitForExistence(timeout: 2))
        taskCell.tap()
        
        // Verify the details page appears
        let detailsTitle = app.staticTexts["Task Details"]
        XCTAssertTrue(detailsTitle.waitForExistence(timeout: 2))
        
        // Verify the task's information is shown
        XCTAssertTrue(app.staticTexts["Task Details Test"].exists)
        // Add more assertions as you add more fields (e.g., description, project, status)
    }
} 