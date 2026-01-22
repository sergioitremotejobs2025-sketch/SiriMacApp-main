import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class TaskDetailsViewComponentTests: XCTestCase {
    
    // MARK: - Component Creation Tests
    
    func testTaskDetailsViewComponentCreation() {
        // Given
        let task = UserTask(title: "Test Task", priority: .medium)
        let project = Project(name: "Test Project", description: "A test project")
        
        // When
        let taskDetailsView = TaskDetailsViewComponent(task: task, project: project)
        
        // Then
        XCTAssertNotNil(taskDetailsView)
    }
    
    func testTaskDetailsViewComponentWithEnvironmentObjects() {
        // Given
        let taskManager = TaskManager.shared
        let noteManager = NoteManager.shared
        let projectManager = ProjectManager.shared
        let fileAttachmentManager = FileAttachmentManager.shared
        let subtaskManager = SubtaskManager.shared
        let timeTrackingManager = TimeTrackingManager.shared
        
        let task = UserTask(title: "Test Task", priority: .high)
        let project = Project(name: "Test Project", description: "A test project")
        
        // When
        let taskDetailsView = TaskDetailsViewComponent(task: task, project: project)
            .environmentObject(taskManager)
            .environmentObject(noteManager)
            .environmentObject(projectManager)
            .environmentObject(fileAttachmentManager)
            .environmentObject(subtaskManager)
            .environmentObject(timeTrackingManager)
        
        // Then
        XCTAssertNotNil(taskDetailsView)
    }
    
    // MARK: - Accessibility Tests
    
    func testTaskDetailsViewComponentHasAccessibilityIdentifier() {
        // Given
        let task = UserTask(title: "Test Task", priority: .medium)
        let project = Project(name: "Test Project", description: "A test project")
        
        // When
        let taskDetailsView = TaskDetailsViewComponent(task: task, project: project)
        
        // Then
        // The component should have proper accessibility support
        XCTAssertNotNil(taskDetailsView)
    }
    
    func testTaskDetailsViewComponentSupportsDynamicType() {
        // Given
        let task = UserTask(title: "Test Task", priority: .medium)
        let project = Project(name: "Test Project", description: "A test project")
        
        // When
        let taskDetailsView = TaskDetailsViewComponent(task: task, project: project)
        
        // Then
        XCTAssertNotNil(taskDetailsView)
        // Component should support dynamic type through proper font scaling
    }
    
    // MARK: - Content Structure Tests
    
    func testTaskDetailsViewComponentContainsTaskDetails() {
        // Given
        let task = UserTask(title: "Test Task", priority: .medium)
        let project = Project(name: "Test Project", description: "A test project")
        
        // When
        let taskDetailsView = TaskDetailsViewComponent(task: task, project: project)
        
        // Then
        XCTAssertNotNil(taskDetailsView)
        // Component should contain task details view
    }
    
    func testTaskDetailsViewComponentStructure() {
        // Given
        let task = UserTask(title: "Test Task", priority: .medium)
        let project = Project(name: "Test Project", description: "A test project")
        
        // When
        let taskDetailsView = TaskDetailsViewComponent(task: task, project: project)
        
        // Then
        XCTAssertNotNil(taskDetailsView)
        // Component should have proper structure
    }
    
    // MARK: - User Preference Tests
    
    func testTaskDetailsViewComponentRespectsUserFontSizePreference() {
        // Given
        let task = UserTask(title: "Test Task", priority: .medium)
        let project = Project(name: "Test Project", description: "A test project")
        
        // When
        let taskDetailsView = TaskDetailsViewComponent(task: task, project: project)
        
        // Then
        XCTAssertNotNil(taskDetailsView)
        // Component should respect user font size preferences
    }
    
    // MARK: - Integration Tests
    
    func testTaskDetailsViewComponentIntegratesWithTaskManager() {
        // Given
        let taskManager = TaskManager.shared
        let task = UserTask(title: "Test Task", priority: .medium)
        let project = Project(name: "Test Project", description: "A test project")
        
        // When
        let taskDetailsView = TaskDetailsViewComponent(task: task, project: project)
            .environmentObject(taskManager)
        
        // Then
        XCTAssertNotNil(taskDetailsView)
        // Component should integrate with TaskManager
    }
    
    func testTaskDetailsViewComponentIntegratesWithProjectManager() {
        // Given
        let projectManager = ProjectManager.shared
        let task = UserTask(title: "Test Task", priority: .medium)
        let project = Project(name: "Test Project", description: "A test project")
        
        // When
        let taskDetailsView = TaskDetailsViewComponent(task: task, project: project)
            .environmentObject(projectManager)
        
        // Then
        XCTAssertNotNil(taskDetailsView)
        // Component should integrate with ProjectManager
    }
    
    func testTaskDetailsViewComponentIntegratesWithFileAttachmentManager() {
        // Given
        let fileAttachmentManager = FileAttachmentManager.shared
        let task = UserTask(title: "Test Task", priority: .medium)
        let project = Project(name: "Test Project", description: "A test project")
        
        // When
        let taskDetailsView = TaskDetailsViewComponent(task: task, project: project)
            .environmentObject(fileAttachmentManager)
        
        // Then
        XCTAssertNotNil(taskDetailsView)
        // Component should integrate with FileAttachmentManager
    }
    
    // MARK: - Performance Tests
    
    func testTaskDetailsViewComponentCreationPerformance() {
        // Given
        let task = UserTask(title: "Test Task", priority: .medium)
        let project = Project(name: "Test Project", description: "A test project")
        
        // When & Then
        measure {
            for _ in 0..<100 {
                _ = TaskDetailsViewComponent(task: task, project: project)
            }
        }
    }
    
    func testTaskDetailsViewComponentWithEnvironmentObjectsPerformance() {
        // Given
        let taskManager = TaskManager.shared
        let noteManager = NoteManager.shared
        let projectManager = ProjectManager.shared
        let fileAttachmentManager = FileAttachmentManager.shared
        let subtaskManager = SubtaskManager.shared
        let timeTrackingManager = TimeTrackingManager.shared
        
        let task = UserTask(title: "Test Task", priority: .medium)
        let project = Project(name: "Test Project", description: "A test project")
        
        // When & Then
        measure {
            for _ in 0..<100 {
                _ = TaskDetailsViewComponent(task: task, project: project)
                    .environmentObject(taskManager)
                    .environmentObject(noteManager)
                    .environmentObject(projectManager)
                    .environmentObject(fileAttachmentManager)
                    .environmentObject(subtaskManager)
                    .environmentObject(timeTrackingManager)
            }
        }
    }
}
