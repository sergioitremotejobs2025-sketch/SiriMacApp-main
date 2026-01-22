import XCTest

@MainActor
final class TaskCompletionReorderingUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDown() async throws {
        app?.terminate()
    }
    
    func testTaskCompletionMovesToBottomAndUncompletionToTop() {
        // Add three tasks
        let newTaskField = app.textFields["New task title"]
        let addTaskButton = app.buttons["Add Task"]
        
        newTaskField.tap()
        newTaskField.typeText("Task 1")
        addTaskButton.tap()
        
        newTaskField.tap()
        newTaskField.typeText("Task 2")
        addTaskButton.tap()
        
        newTaskField.tap()
        newTaskField.typeText("Task 3")
        addTaskButton.tap()
        
        // Verify initial order
        let taskCells = app.tables.cells.matching(identifier: "TaskRow")
        XCTAssertEqual(taskCells.count, 3)
        XCTAssertTrue(taskCells.element(boundBy: 0).staticTexts["Task 1"].exists)
        XCTAssertTrue(taskCells.element(boundBy: 1).staticTexts["Task 2"].exists)
        XCTAssertTrue(taskCells.element(boundBy: 2).staticTexts["Task 3"].exists)
        
        // Mark Task 1 as complete (should move to bottom)
        let task1CompletionButton = taskCells.element(boundBy: 0).buttons["TaskCompletionButton"]
        task1CompletionButton.tap()
        
        // Wait for UI to update
        sleep(1)
        
        // Verify new order: Task 2, Task 3, Task 1
        let reorderedCells = app.tables.cells.matching(identifier: "TaskRow")
        XCTAssertTrue(reorderedCells.element(boundBy: 0).staticTexts["Task 2"].exists)
        XCTAssertTrue(reorderedCells.element(boundBy: 1).staticTexts["Task 3"].exists)
        XCTAssertTrue(reorderedCells.element(boundBy: 2).staticTexts["Task 1"].exists)
        
        // Uncomplete Task 1 (should move to top)
        let task1CompletionButtonAtBottom = reorderedCells.element(boundBy: 2).buttons["TaskCompletionButton"]
        task1CompletionButtonAtBottom.tap()
        
        // Wait for UI to update
        sleep(1)
        
        // Verify order: Task 1, Task 2, Task 3
        let finalCells = app.tables.cells.matching(identifier: "TaskRow")
        XCTAssertTrue(finalCells.element(boundBy: 0).staticTexts["Task 1"].exists)
        XCTAssertTrue(finalCells.element(boundBy: 1).staticTexts["Task 2"].exists)
        XCTAssertTrue(finalCells.element(boundBy: 2).staticTexts["Task 3"].exists)
    }
} 