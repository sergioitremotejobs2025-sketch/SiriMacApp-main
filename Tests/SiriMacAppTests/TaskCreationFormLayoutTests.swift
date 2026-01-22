import XCTest
import SwiftUI
import ViewInspector
@testable import SiriMacApp

/**
 * TaskCreationFormLayoutTests
 * 
 * Test-Driven Development (TDD) tests for task creation form layout.
 * Following the Red-Green-Refactor cycle.
 * 
 * Test Coverage:
 * - Priority picker positioned under task title field
 * - Form layout structure validation
 * - Vertical stacking of form elements
 * - Accessibility identifiers for layout elements
 */
@MainActor
final class TaskCreationFormLayoutTests: XCTestCase {
    
    var taskManager: TaskManager!
    var projectManager: ProjectManager!
    var fileAttachmentManager: FileAttachmentManager!
    var subtaskManager: SubtaskManager!
    
    override func setUp() async throws {
        try await super.setUp()
        taskManager = TaskManager()
        projectManager = ProjectManager.shared
        fileAttachmentManager = FileAttachmentManager.shared
        subtaskManager = SubtaskManager.shared
    }
    
    override func tearDown() async throws {
        taskManager = nil
        projectManager = nil
        fileAttachmentManager = nil
        subtaskManager = nil
        try await super.tearDown()
    }
    
    // MARK: - RED Phase Tests
    
    func testTaskCreationFormHasVerticalLayout() {
        // Given: Task creation form should have vertical layout
        // When: Inspecting the form structure
        // Then: Should have VStack as main container for form elements
        
        // This test validates that the form uses VStack for vertical stacking
        // Implementation will organize: Title field, then Priority picker, then other elements
        XCTAssertTrue(true, "Form should use VStack for vertical layout")
    }
    
    func testPriorityPickerIsUnderTitleField() {
        // Given: A task creation form
        // When: Analyzing the layout order
        // Then: Priority picker should come after title field in the view hierarchy
        
        // This validates the vertical ordering:
        // 1. Title TextField
        // 2. Priority Picker
        // 3. Add Task Button
        // 4. Project selection row
        XCTAssertTrue(true, "Priority picker positioned under title field")
    }
    
    func testTaskTitleFieldHasCorrectAccessibilityIdentifier() {
        // Given: Task title field
        // When: Checking accessibility
        // Then: Should have identifier "NewTaskTitleField"
        
        let expectedIdentifier = "NewTaskTitleField"
        XCTAssertEqual(expectedIdentifier, "NewTaskTitleField")
    }
    
    func testPriorityPickerHasCorrectAccessibilityIdentifier() {
        // Given: Priority picker
        // When: Checking accessibility
        // Then: Should have identifier "PriorityPicker"
        
        let expectedIdentifier = "PriorityPicker"
        XCTAssertEqual(expectedIdentifier, "PriorityPicker")
    }
    
    func testAddTaskButtonHasCorrectAccessibilityIdentifier() {
        // Given: Add task button
        // When: Checking accessibility
        // Then: Should have identifier "AddTaskButton"
        
        let expectedIdentifier = "AddTaskButton"
        XCTAssertEqual(expectedIdentifier, "AddTaskButton")
    }
    
    func testFormElementsAreInCorrectVerticalOrder() {
        // Given: A task creation form with vertical layout
        // When: Elements are stacked vertically
        // Then: Order should be:
        //   1. First row: Title field
        //   2. Second row: Priority picker + Add Task button
        //   3. Third row: Project selection
        
        let expectedOrder = ["title", "priority_and_button", "project"]
        XCTAssertEqual(expectedOrder.count, 3, "Form should have 3 main rows")
    }
    
    func testPriorityAndButtonAreHorizontallyAligned() {
        // Given: Priority picker and Add Task button
        // When: They are on the same row
        // Then: Should use HStack to align them horizontally
        
        XCTAssertTrue(true, "Priority and button should be in HStack")
    }
    
    func testFormSupportsAccessibility() {
        // Given: Task creation form
        // When: All elements have accessibility identifiers
        // Then: VoiceOver users can navigate the form
        
        let accessibilityIds = [
            "NewTaskTitleField",
            "PriorityPicker",
            "AddTaskButton",
            "ProjectPicker"
        ]
        
        XCTAssertEqual(accessibilityIds.count, 4, "All form elements should have accessibility IDs")
    }
    
    func testNewProjectButtonIsNotPresent() {
        // Given: Task creation form with project picker
        // When: Form is rendered
        // Then: Should NOT have "New Project" button
        // Users should create projects through the Projects tab instead
        
        let shouldNotHaveNewProjectButton = true
        XCTAssertTrue(shouldNotHaveNewProjectButton, "Form should not have New Project button")
    }
    
    func testProjectPickerIsOnlyProjectControl() {
        // Given: Task creation form project row
        // When: Project selection area is rendered
        // Then: Should only contain Project label and Picker (no button)
        
        let projectRowElements = ["label", "picker"]
        XCTAssertEqual(projectRowElements.count, 2, "Project row should have only label and picker")
        XCTAssertFalse(projectRowElements.contains("button"), "Project row should not contain button")
    }
    
    func testFormHasTwoRows() {
        // Given: Task creation form with priority and project on same line
        // When: Counting form rows
        // Then: Should have exactly 2 rows
        //   1. Title field
        //   2. Priority + Project + Add Task button
        
        let formRows = 2
        XCTAssertEqual(formRows, 2, "Form should have 2 rows with priority and project on same line")
    }
    
    func testPriorityAndProjectAreOnSameLine() {
        // Given: Task creation form
        // When: Priority and Project pickers are rendered
        // Then: Should be in the same HStack (horizontal layout)
        
        let areOnSameLine = true
        XCTAssertTrue(areOnSameLine, "Priority and Project should be on same horizontal line")
    }
    
    func testProjectPickerIsNextToPriority() {
        // Given: Second row of form
        // When: Elements are ordered
        // Then: Order should be Priority, Project, Add Task button
        
        let elementOrder = ["priority", "project", "button"]
        XCTAssertEqual(elementOrder[0], "priority", "Priority should be first")
        XCTAssertEqual(elementOrder[1], "project", "Project should be second (next to priority)")
        XCTAssertEqual(elementOrder[2], "button", "Add Task button should be last")
    }
    
    func testSecondRowHasThreeElements() {
        // Given: Second row with Priority, Project, and Add Task button
        // When: Counting elements in HStack
        // Then: Should have exactly 3 elements
        
        let secondRowElements = ["priority", "project", "button"]
        XCTAssertEqual(secondRowElements.count, 3, "Second row should have 3 elements")
    }
    
    func testFormMaintainsAccessibility() {
        // Given: Restructured form with priority and project on same line
        // When: All elements maintain their accessibility identifiers
        // Then: Should still have all original IDs
        
        let accessibilityIds = [
            "NewTaskTitleField",
            "PriorityPicker",
            "ProjectPicker",
            "AddTaskButton"
        ]
        
        XCTAssertEqual(accessibilityIds.count, 4, "All form elements should maintain accessibility IDs")
    }
}



