import XCTest

@MainActor
final class TaskCollapseUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    // MARK: - Basic Collapse Functionality Tests
    
    func testTaskCollapseButton_ShouldAppear_WhenTaskHasSubtasks() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a new task
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Task with subtasks")
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Add a subtask to make collapse button appear
        let newSubtaskField = app.textFields["New subtask title"]
        XCTAssertTrue(newSubtaskField.exists)
        newSubtaskField.click()
        newSubtaskField.typeText("My subtask")
        let addSubtaskButton = app.buttons["Add Subtask"]
        XCTAssertTrue(addSubtaskButton.exists)
        addSubtaskButton.click()
        
        // Check for collapse button
        let collapseButton = app.buttons["TaskCollapseButton"]
        XCTAssertTrue(collapseButton.exists, "Collapse button should appear when task has subtasks")
    }
    
    func testTaskCollapseButton_ShouldNotAppear_WhenTaskHasNoSubtasks() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a new task without subtasks
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Task without subtasks")
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Check that collapse button does not appear
        let collapseButton = app.buttons["TaskCollapseButton"]
        XCTAssertFalse(collapseButton.exists, "Collapse button should not appear when task has no subtasks")
    }
    
    func testTaskCollapseButton_ShouldToggleSubtasksVisibility() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task with subtasks
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Collapsible task")
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Add subtasks
        let newSubtaskField = app.textFields["New subtask title"]
        XCTAssertTrue(newSubtaskField.exists)
        newSubtaskField.click()
        newSubtaskField.typeText("Subtask 1")
        let addSubtaskButton = app.buttons["Add Subtask"]
        XCTAssertTrue(addSubtaskButton.exists)
        addSubtaskButton.click()
        
        newSubtaskField.click()
        newSubtaskField.typeText("Subtask 2")
        addSubtaskButton.click()
        
        // Verify subtasks are visible initially
        let subtasksList = app.tables["SubtasksList"]
        XCTAssertTrue(subtasksList.exists)
        XCTAssertEqual(subtasksList.cells.count, 2)
        
        // Click collapse button
        let collapseButton = app.buttons["TaskCollapseButton"]
        XCTAssertTrue(collapseButton.exists)
        collapseButton.click()
        
        // Verify subtasks are now hidden
        XCTAssertEqual(subtasksList.cells.count, 0, "Subtasks should be hidden when task is collapsed")
        
        // Click collapse button again to expand
        collapseButton.click()
        
        // Verify subtasks are visible again
        XCTAssertEqual(subtasksList.cells.count, 2, "Subtasks should be visible when task is expanded")
    }
    
    func testTaskCollapseButton_ShouldUpdateIcon_WhenToggled() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task with subtasks
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Icon test task")
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Add a subtask
        let newSubtaskField = app.textFields["New subtask title"]
        XCTAssertTrue(newSubtaskField.exists)
        newSubtaskField.click()
        newSubtaskField.typeText("Test subtask")
        let addSubtaskButton = app.buttons["Add Subtask"]
        XCTAssertTrue(addSubtaskButton.exists)
        addSubtaskButton.click()
        
        // Check initial icon (should be collapse icon)
        let collapseButton = app.buttons["TaskCollapseButton"]
        XCTAssertTrue(collapseButton.exists)
        
        // The button should have a collapse icon initially (chevron down)
        let initialIcon = collapseButton.images["chevron.down"]
        XCTAssertTrue(initialIcon.exists, "Initial state should show collapse icon")
        
        // Click to collapse
        collapseButton.click()
        
        // Should now show expand icon (chevron right)
        let expandedIcon = collapseButton.images["chevron.right"]
        XCTAssertTrue(expandedIcon.exists, "Collapsed state should show expand icon")
        
        // Click to expand again
        collapseButton.click()
        
        // Should show collapse icon again
        XCTAssertTrue(initialIcon.exists, "Expanded state should show collapse icon again")
    }
    
    // MARK: - Accessibility Tests
    
    func testTaskCollapseButton_ShouldHaveAccessibilityLabel() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task with subtasks
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Accessibility test task")
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Add a subtask
        let newSubtaskField = app.textFields["New subtask title"]
        XCTAssertTrue(newSubtaskField.exists)
        newSubtaskField.click()
        newSubtaskField.typeText("Test subtask")
        let addSubtaskButton = app.buttons["Add Subtask"]
        XCTAssertTrue(addSubtaskButton.exists)
        addSubtaskButton.click()
        
        // Check accessibility label
        let collapseButton = app.buttons["TaskCollapseButton"]
        XCTAssertTrue(collapseButton.exists)
        
        let accessibilityLabel = collapseButton.label
        XCTAssertTrue(accessibilityLabel.contains("Collapse"), "Accessibility label should indicate collapse action")
        
        // Click to collapse and check updated label
        collapseButton.click()
        let updatedLabel = collapseButton.label
        XCTAssertTrue(updatedLabel.contains("Expand"), "Accessibility label should indicate expand action")
    }
    
    func testTaskCollapseButton_ShouldHaveAccessibilityHint() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task with subtasks
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Hint test task")
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Add a subtask
        let newSubtaskField = app.textFields["New subtask title"]
        XCTAssertTrue(newSubtaskField.exists)
        newSubtaskField.click()
        newSubtaskField.typeText("Test subtask")
        let addSubtaskButton = app.buttons["Add Subtask"]
        XCTAssertTrue(addSubtaskButton.exists)
        addSubtaskButton.click()
        
        // Check accessibility hint
        let collapseButton = app.buttons["TaskCollapseButton"]
        XCTAssertTrue(collapseButton.exists)
        
        let accessibilityHint = collapseButton.value(forKey: "accessibilityHint") as? String ?? ""
        XCTAssertTrue(accessibilityHint.contains("subtask"), "Accessibility hint should mention subtasks")
    }
    
    // MARK: - Multiple Tasks Tests
    
    func testMultipleTasks_ShouldHaveIndependentCollapseStates() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create first task with subtasks
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Task 1")
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Add subtask to first task
        let newSubtaskField = app.textFields["New subtask title"]
        XCTAssertTrue(newSubtaskField.exists)
        newSubtaskField.click()
        newSubtaskField.typeText("Subtask 1")
        let addSubtaskButton = app.buttons["Add Subtask"]
        XCTAssertTrue(addSubtaskButton.exists)
        addSubtaskButton.click()
        
        // Create second task with subtasks
        newTaskField.click()
        newTaskField.typeText("Task 2")
        addTaskButton.click()
        
        // Add subtask to second task
        newSubtaskField.click()
        newSubtaskField.typeText("Subtask 2")
        addSubtaskButton.click()
        
        // Get both collapse buttons
        let collapseButtons = app.buttons.matching(identifier: "TaskCollapseButton")
        XCTAssertEqual(collapseButtons.count, 2, "Should have 2 collapse buttons")
        
        // Collapse only the first task
        let firstCollapseButton = collapseButtons.element(boundBy: 0)
        firstCollapseButton.click()
        
        // Check that only first task's subtasks are hidden
        let subtasksLists = app.tables.matching(identifier: "SubtasksList")
        XCTAssertEqual(subtasksLists.count, 2, "Should have 2 subtask lists")
        
        let firstSubtasksList = subtasksLists.element(boundBy: 0)
        let secondSubtasksList = subtasksLists.element(boundBy: 1)
        
        XCTAssertEqual(firstSubtasksList.cells.count, 0, "First task's subtasks should be hidden")
        XCTAssertEqual(secondSubtasksList.cells.count, 1, "Second task's subtasks should still be visible")
    }
    
    // MARK: - Edge Cases
    
    func testTaskCollapse_ShouldHandleEmptySubtasksList() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task with subtasks
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Empty subtasks test")
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Add a subtask
        let newSubtaskField = app.textFields["New subtask title"]
        XCTAssertTrue(newSubtaskField.exists)
        newSubtaskField.click()
        newSubtaskField.typeText("Test subtask")
        let addSubtaskButton = app.buttons["Add Subtask"]
        XCTAssertTrue(addSubtaskButton.exists)
        addSubtaskButton.click()
        
        // Verify subtask is visible
        let subtasksList = app.tables["SubtasksList"]
        XCTAssertTrue(subtasksList.exists)
        XCTAssertEqual(subtasksList.cells.count, 1)
        
        // Delete the subtask
        let deleteButton = app.buttons["DeleteSubtask"]
        XCTAssertTrue(deleteButton.exists)
        deleteButton.click()
        
        // Collapse button should disappear
        let collapseButton = app.buttons["TaskCollapseButton"]
        XCTAssertFalse(collapseButton.exists, "Collapse button should disappear when no subtasks remain")
    }
    
    func testTaskCollapse_ShouldPersistState_AfterAppRestart() throws {
        // Navigate to Tasks tab
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        
        // Create a task with subtasks
        let newTaskField = app.textFields["New task title"]
        XCTAssertTrue(newTaskField.exists)
        newTaskField.click()
        newTaskField.typeText("Persistence test task")
        let addTaskButton = app.buttons["Add Task"]
        XCTAssertTrue(addTaskButton.exists)
        addTaskButton.click()
        
        // Add a subtask
        let newSubtaskField = app.textFields["New subtask title"]
        XCTAssertTrue(newSubtaskField.exists)
        newSubtaskField.click()
        newSubtaskField.typeText("Test subtask")
        let addSubtaskButton = app.buttons["Add Subtask"]
        XCTAssertTrue(addSubtaskButton.exists)
        addSubtaskButton.click()
        
        // Collapse the task
        let collapseButton = app.buttons["TaskCollapseButton"]
        XCTAssertTrue(collapseButton.exists)
        collapseButton.click()
        
        // Verify subtasks are hidden
        let subtasksList = app.tables["SubtasksList"]
        XCTAssertEqual(subtasksList.cells.count, 0, "Subtasks should be hidden")
        
        // Restart the app
        app.terminate()
        app.launch()
        
        // Navigate back to Tasks tab
        let tasksTabAfterRestart = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTabAfterRestart.exists)
        tasksTabAfterRestart.click()
        
        // Check that the task is still collapsed
        let subtasksListAfterRestart = app.tables["SubtasksList"]
        XCTAssertEqual(subtasksListAfterRestart.cells.count, 0, "Task should remain collapsed after app restart")
        
        // Check that collapse button shows expand icon
        let collapseButtonAfterRestart = app.buttons["TaskCollapseButton"]
        XCTAssertTrue(collapseButtonAfterRestart.exists)
        let expandedIcon = collapseButtonAfterRestart.images["chevron.right"]
        XCTAssertTrue(expandedIcon.exists, "Should show expand icon after restart")
    }
} 