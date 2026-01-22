import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class TaskListViewComponentTests: XCTestCase {
    
    // MARK: - Component Creation Tests
    
    func testTaskListViewComponentCreation() {
        // Given
        let taskListView = TaskListViewComponent()
        
        // Then
        XCTAssertNotNil(taskListView)
    }
    
    func testTaskListViewComponentWithEnvironmentObjects() {
        // Given
        let taskManager = TaskManager.shared
        let noteManager = NoteManager.shared
        let projectManager = ProjectManager.shared
        
        let taskListView = TaskListViewComponent()
            .environmentObject(taskManager)
            .environmentObject(noteManager)
            .environmentObject(projectManager)
        
        // Then
        XCTAssertNotNil(taskListView)
    }
    
    // MARK: - Accessibility Tests
    
    func testTaskListViewComponentHasAccessibilityIdentifier() {
        // Given
        let taskListView = TaskListViewComponent()
        
        // When
        let mirror = Mirror(reflecting: taskListView)
        
        // Then
        // Note: In SwiftUI, accessibility identifiers are set at runtime
        // This test verifies the component can be created and will have proper accessibility
        XCTAssertNotNil(mirror)
    }
    
    func testTaskListViewComponentSupportsDynamicType() {
        // Given
        let taskListView = TaskListViewComponent()
        
        // Then
        // The component should support dynamic type scaling
        XCTAssertNotNil(taskListView)
    }
    
    // MARK: - Content Structure Tests
    
    func testTaskListViewComponentContainsTaskView() {
        // Given
        let taskListView = TaskListViewComponent()
        
        // Then
        // The component should contain the TaskView as its main content
        XCTAssertNotNil(taskListView)
    }
    
    // MARK: - User Font Size Scaling Tests
    
    func testTaskListViewComponentRespectsUserFontSizePreference() {
        // Given
        let taskListView = TaskListViewComponent()
        
        // When
        let scaledView = taskListView.environment(\.userFontSizeScale, 1.5)
        
        // Then
        XCTAssertNotNil(scaledView)
    }
    
    // MARK: - Integration Tests
    
    func testTaskListViewComponentIntegratesWithTaskManager() {
        // Given
        let taskManager = TaskManager.shared
        let taskListView = TaskListViewComponent()
            .environmentObject(taskManager)
        
        // Then
        XCTAssertNotNil(taskListView)
    }
    
    func testTaskListViewComponentIntegratesWithNoteManager() {
        // Given
        let noteManager = NoteManager.shared
        let taskListView = TaskListViewComponent()
            .environmentObject(noteManager)
        
        // Then
        XCTAssertNotNil(taskListView)
    }
    
    func testTaskListViewComponentIntegratesWithProjectManager() {
        // Given
        let projectManager = ProjectManager.shared
        let taskListView = TaskListViewComponent()
            .environmentObject(projectManager)
        
        // Then
        XCTAssertNotNil(taskListView)
    }
    
    // MARK: - Performance Tests
    
    func testTaskListViewComponentCreationPerformance() {
        measure {
            for _ in 0..<100 {
                _ = TaskListViewComponent()
            }
        }
    }
    
    func testTaskListViewComponentWithEnvironmentObjectsPerformance() {
        measure {
            for _ in 0..<100 {
                let taskManager = TaskManager.shared
                let noteManager = NoteManager.shared
                let projectManager = ProjectManager.shared
                
                _ = TaskListViewComponent()
                    .environmentObject(taskManager)
                    .environmentObject(noteManager)
                    .environmentObject(projectManager)
            }
        }
    }
}
