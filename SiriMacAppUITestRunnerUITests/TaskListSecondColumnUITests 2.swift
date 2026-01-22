import XCTest

@MainActor
final class TaskListSecondColumnUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDown() async throws {
        app?.terminate()
    }
    
    // MARK: - Second Column Layout Tests
    
    func testTaskList_ShouldHaveTwoColumnLayout() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a test task if needed
        createTestTaskIfNeeded()
        
        // Verify two-column layout exists
        let leftColumn = app.otherElements["TaskListLeftColumn"]
        let rightColumn = app.otherElements["TaskListRightColumn"]
        
        XCTAssertTrue(leftColumn.exists, "Left column should exist in task list")
        XCTAssertTrue(rightColumn.exists, "Right column should exist in task list")
    }
    
    func testTaskList_RightColumn_ShouldShowTaskMetadata() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a test task
        createTestTaskWithPriority()
        
        // Verify right column shows task metadata
        let rightColumn = app.otherElements["TaskListRightColumn"]
        XCTAssertTrue(rightColumn.exists, "Right column should exist")
        
        let priorityLabel = rightColumn.staticTexts["TaskPriorityLabel"]
        XCTAssertTrue(priorityLabel.exists, "Priority should be displayed in right column")
        
        let creationDateLabel = rightColumn.staticTexts["TaskCreationDateLabel"]
        XCTAssertTrue(creationDateLabel.exists, "Creation date should be displayed in right column")
    }
    
    func testTaskList_RightColumn_ShouldShowCompletionStatus() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a test task
        createTestTaskWithPriority()
        
        // Verify completion status in right column
        let rightColumn = app.otherElements["TaskListRightColumn"]
        XCTAssertTrue(rightColumn.exists, "Right column should exist")
        
        let statusLabel = rightColumn.staticTexts["TaskStatusLabel"]
        XCTAssertTrue(statusLabel.exists, "Completion status should be displayed in right column")
    }
    
    func testTaskList_RightColumn_ShouldUpdateWhenTaskCompleted() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a test task
        createTestTaskWithPriority()
        
        // Complete the task
        let completionButton = app.buttons["TaskCompletionButton"]
        XCTAssertTrue(completionButton.exists)
        completionButton.click()
        
        // Verify right column updates to show completed status
        let rightColumn = app.otherElements["TaskListRightColumn"]
        let statusLabel = rightColumn.staticTexts["TaskStatusLabel"]
        XCTAssertTrue(statusLabel.label.contains("Completed"), "Status should show as completed in right column")
    }
    
    func testTaskList_RightColumn_ShouldShowProjectInfo() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a project and task
        createTestProjectAndTask()
        
        // Verify project info in right column
        let rightColumn = app.otherElements["TaskListRightColumn"]
        XCTAssertTrue(rightColumn.exists, "Right column should exist")
        
        let projectLabel = rightColumn.staticTexts["TaskProjectLabel"]
        XCTAssertTrue(projectLabel.exists, "Project information should be displayed in right column")
    }
    
    // MARK: - Column Responsiveness Tests
    
    func testTaskList_ColumnsShouldBeResponsive() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a test task
        createTestTaskWithPriority()
        
        // Verify columns adapt to content
        let leftColumn = app.otherElements["TaskListLeftColumn"]
        let rightColumn = app.otherElements["TaskListRightColumn"]
        
        // Left column should take primary space
        XCTAssertTrue(leftColumn.frame.width > rightColumn.frame.width, "Left column should be wider than right column")
        
        // Both columns should be visible
        XCTAssertTrue(leftColumn.isDisplayed, "Left column should be visible")
        XCTAssertTrue(rightColumn.isDisplayed, "Right column should be visible")
    }
    
    // MARK: - Accessibility Tests
    
    func testTaskList_RightColumn_ShouldBeAccessible() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a test task
        createTestTaskWithPriority()
        
        // Verify right column has proper accessibility
        let rightColumn = app.otherElements["TaskListRightColumn"]
        XCTAssertTrue(rightColumn.exists, "Right column should exist")
        
        // Check accessibility labels exist
        let priorityLabel = rightColumn.staticTexts["TaskPriorityLabel"]
        XCTAssertFalse(priorityLabel.accessibilityLabel?.isEmpty ?? true, "Priority label should have accessibility text")
        
        let statusLabel = rightColumn.staticTexts["TaskStatusLabel"]
        XCTAssertFalse(statusLabel.accessibilityLabel?.isEmpty ?? true, "Status label should have accessibility text")
    }
    
    // MARK: - Helper Methods
    
    private func createTestTaskIfNeeded() {
        let taskTitleField = app.textFields["NewTaskTitleField"]
        if taskTitleField.exists {
            taskTitleField.click()
            taskTitleField.typeText("Test Task for Column Layout")
            
            let addButton = app.buttons["AddTaskButton"]
            if addButton.exists {
                addButton.click()
            } else {
                // Try pressing enter to add task
                taskTitleField.typeText("\r")
            }
        }
    }
    
    private func createTestTaskWithPriority() {
        let taskTitleField = app.textFields["NewTaskTitleField"]
        if taskTitleField.exists {
            taskTitleField.click()
            taskTitleField.typeText("High Priority Test Task")
            
            // Set priority to high
            let priorityPicker = app.popUpButtons["PriorityPicker"]
            if priorityPicker.exists {
                priorityPicker.click()
                let highPriority = app.menuItems["High"]
                if highPriority.exists {
                    highPriority.click()
                }
            }
            
            let addButton = app.buttons["AddTaskButton"]
            if addButton.exists {
                addButton.click()
            } else {
                taskTitleField.typeText("\r")
            }
        }
    }
    
    private func createTestProjectAndTask() {
        // Create project first
        let projectButton = app.buttons["CreateProjectButton"]
        if projectButton.exists {
            projectButton.click()
            
            let projectNameField = app.textFields["ProjectNameField"]
            if projectNameField.exists {
                projectNameField.typeText("Test Project")
                
                let createButton = app.buttons["CreateProject"]
                if createButton.exists {
                    createButton.click()
                }
            }
        }
        
        // Create task with project
        createTestTaskWithPriority()
    }
}

extension XCUIElement {
    var isDisplayed: Bool {
        return exists && isHittable
    }
}