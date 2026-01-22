import XCTest

@MainActor
final class TaskDragAndDropUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDown() async throws {
        app?.terminate()
    }
    
    func testTaskDragAndDropReordersTasks() {
        // Add three tasks
        let newTaskField = app.textFields["New task title"]
        let addTaskButton = app.buttons["Add Task"]
        
        newTaskField.tap()
        newTaskField.typeText("Task A")
        addTaskButton.tap()
        
        newTaskField.tap()
        newTaskField.typeText("Task B")
        addTaskButton.tap()
        
        newTaskField.tap()
        newTaskField.typeText("Task C")
        addTaskButton.tap()
        
        // Wait for tasks to appear
        let taskA = app.staticTexts["Task A"]
        let taskB = app.staticTexts["Task B"]
        let taskC = app.staticTexts["Task C"]
        XCTAssertTrue(taskA.waitForExistence(timeout: 2))
        XCTAssertTrue(taskB.waitForExistence(timeout: 2))
        XCTAssertTrue(taskC.waitForExistence(timeout: 2))
        
        // Drag Task A to below Task C (move from 0 to 2)
        let taskList = app.tables.element(boundBy: 0)
        let taskACell = taskList.cells.containing(.staticText, identifier: "Task A").element
        let taskCCell = taskList.cells.containing(.staticText, identifier: "Task C").element
        
        // Drag Task A to Task C's position
        taskACell.press(forDuration: 1.0, thenDragTo: taskCCell)
        
        // Verify new order: Task B, Task C, Task A
        let cells = taskList.cells.allElementsBoundByIndex
        let titles = cells.compactMap { $0.staticTexts.element.label }
        XCTAssertTrue(titles.contains("Task B"))
        XCTAssertTrue(titles.contains("Task C"))
        XCTAssertTrue(titles.contains("Task A"))
        
        // The order should be: Task B, Task C, Task A
        let expectedOrder = ["Task B", "Task C", "Task A"]
        let actualOrder = titles.filter { expectedOrder.contains($0) }
        XCTAssertEqual(actualOrder, expectedOrder)
    }
} 