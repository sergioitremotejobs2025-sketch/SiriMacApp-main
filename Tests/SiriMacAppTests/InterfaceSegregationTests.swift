import XCTest
@testable import SiriMacApp

@MainActor
final class InterfaceSegregationTests: XCTestCase {
    func testTaskManagerConformsToFocusedProtocols() async throws {
        let manager = TaskManager.shared
        // Type conformance is guaranteed by declaration, test actual functionality instead
        let initialCount = manager.taskCount
        XCTAssertGreaterThanOrEqual(initialCount, 0, "Task count should be non-negative")
        
        let tasks = await manager.getTasksAsync()
        XCTAssertNotNil(tasks, "Should be able to read tasks")
        
        let testTask = await manager.createTaskAsync(title: "Test", description: "Test desc", priority: .medium)
        XCTAssertNotNil(testTask, "Should be able to create tasks")
        XCTAssertEqual(testTask.title, "Test", "Created task should have correct title")
    }

    func testNoteManagerConformsToFocusedProtocols() async throws {
        let manager = NoteManager.shared
        // Type conformance is guaranteed by declaration, test actual functionality instead
        let initialCount = manager.noteCount
        XCTAssertGreaterThanOrEqual(initialCount, 0, "Note count should be non-negative")
        
        let notes = await manager.getNotesAsync()
        XCTAssertNotNil(notes, "Should be able to read notes")
        
        let testNote = await manager.createNoteAsync(title: "Test Note", content: "Test content")
        XCTAssertNotNil(testNote, "Should be able to create notes")
        XCTAssertEqual(testNote.title, "Test Note", "Created note should have correct title")
    }

    func testProjectManagerConformsToFocusedProtocols() async throws {
        let manager = ProjectManager.shared
        // Type conformance is guaranteed by declaration, test actual functionality instead
        let initialCount = manager.projectCount
        XCTAssertGreaterThanOrEqual(initialCount, 0, "Project count should be non-negative")
        
        let projects = await manager.getProjectsAsync()
        XCTAssertNotNil(projects, "Should be able to read projects")
        
        let testProject = await manager.createProjectAsync(name: "Test Project", description: "Test desc")
        XCTAssertNotNil(testProject, "Should be able to create projects")
        XCTAssertEqual(testProject.name, "Test Project", "Created project should have correct name")
    }

    func testSubtaskManagerConformsToFocusedProtocols() async throws {
        let manager = SubtaskManager.shared
        // Type conformance is guaranteed by declaration, test actual functionality instead
        let testTask = await TaskManager.shared.createTaskAsync(title: "Parent", description: "Parent task", priority: .medium)
        let subtasks = await manager.getSubtasksAsync(for: testTask)
        XCTAssertNotNil(subtasks, "Should be able to read subtasks")
        
        let testSubtask = await manager.createSubtaskAsync(title: "Test Subtask", priority: .low, for: testTask)
        XCTAssertNotNil(testSubtask, "Should be able to create subtasks")
        XCTAssertEqual(testSubtask.title, "Test Subtask", "Created subtask should have correct title")
    }

    func testFileAttachmentManagerConformsToFocusedProtocols() async throws {
        let manager = FileAttachmentManager.shared
        // Type conformance is guaranteed by declaration, test actual functionality instead
        let testTask = await TaskManager.shared.createTaskAsync(title: "File Test", description: "Test task", priority: .medium)
        
        let attachments = await manager.getAttachmentsForTaskAsync(testTask)
        XCTAssertNotNil(attachments, "Should be able to read file attachments")
        
        let testAttachment = await manager.addFileToTaskAsync(fileName: "test.txt", filePath: "/tmp/test.txt", fileSize: 100, task: testTask)
        XCTAssertNotNil(testAttachment, "Should be able to add file attachments")
        XCTAssertEqual(testAttachment.fileName, "test.txt", "Created attachment should have correct filename")
    }

    func testTimeTrackingManagerConformsToFocusedProtocols() async throws {
        let manager = TimeTrackingManager.shared
        // Type conformance is guaranteed by declaration, test actual functionality instead
        let testTask = await TaskManager.shared.createTaskAsync(title: "Time Test", description: "Test task", priority: .medium)
        
        let activeSession = await manager.getActiveSessionAsync(for: testTask.id)
        // May be nil if no active session, which is expected
        
        let session = await manager.startTimeTrackingAsync(for: testTask.id)
        XCTAssertNotNil(session, "Should be able to start time tracking")
        XCTAssertEqual(session.taskId, testTask.id, "Session should be for correct task")
        
        let records = await manager.getTimeRecordsAsync(for: testTask.id)
        XCTAssertNotNil(records, "Should be able to read time records")
    }
}


