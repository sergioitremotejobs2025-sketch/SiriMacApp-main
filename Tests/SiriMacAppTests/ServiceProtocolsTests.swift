import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class ServiceProtocolsTests: XCTestCase {
    
    var serviceRegistry: ServiceRegistry!
    var dependencyContainer: DependencyContainer!
    
    override func setUp() async throws {
        try await super.setUp()
        serviceRegistry = ServiceRegistry()
        dependencyContainer = DependencyContainer()
    }
    
    override func tearDown() async throws {
        serviceRegistry = nil
        dependencyContainer = nil
        try await super.tearDown()
    }
    
    // MARK: - Service Protocol Registration Tests
    
    func testRegisterTaskManagerService() async throws {
        // Test that TaskManager service can be registered
        let taskManager = TaskManager()
        serviceRegistry.register(TaskManagerService.self, implementation: taskManager)
        
        let registeredService = serviceRegistry.resolve(TaskManagerService.self)
        XCTAssertNotNil(registeredService)
        // Test actual functionality instead of redundant type check
        let task = await registeredService!.createTaskAsync(title: "Test", description: "Description", priority: .medium)
        XCTAssertEqual(task.title, "Test")
    }
    
    func testRegisterNoteManagerService() async throws {
        // Test that NoteManager service can be registered
        let noteManager = NoteManager.shared
        serviceRegistry.register(NoteManagerService.self, implementation: noteManager)
        
        let registeredService = serviceRegistry.resolve(NoteManagerService.self)
        XCTAssertNotNil(registeredService)
        // Test actual functionality instead of redundant type check
        let note = await registeredService!.createNoteAsync(title: "Test Note", content: "Content")
        XCTAssertEqual(note.title, "Test Note")
    }
    
    func testRegisterProjectManagerService() async throws {
        // Test that ProjectManager service can be registered
        let projectManager = ProjectManager.shared
        serviceRegistry.register(ProjectManagerService.self, implementation: projectManager)
        
        let registeredService = serviceRegistry.resolve(ProjectManagerService.self)
        XCTAssertNotNil(registeredService)
        // Test actual functionality instead of redundant type check
        let project = await registeredService!.createProjectAsync(name: "Test Project", description: "Description")
        XCTAssertEqual(project.name, "Test Project")
    }
    
    func testRegisterSubtaskManagerService() async throws {
        // Test that SubtaskManager service can be registered
        let subtaskManager = SubtaskManager.shared
        serviceRegistry.register(SubtaskManagerService.self, implementation: subtaskManager)
        
        let registeredService = serviceRegistry.resolve(SubtaskManagerService.self)
        XCTAssertNotNil(registeredService)
        // Test actual functionality instead of redundant type check
        let parentTask = await TaskManager.shared.createTaskAsync(title: "Parent", description: "", priority: .medium)
        let subtask = await registeredService!.createSubtaskAsync(title: "Subtask", priority: .low, for: parentTask)
        XCTAssertEqual(subtask.title, "Subtask")
    }
    
    func testRegisterFileAttachmentManagerService() async throws {
        // Test that FileAttachmentManager service can be registered
        let fileAttachmentManager = FileAttachmentManager.shared
        serviceRegistry.register(FileAttachmentManagerService.self, implementation: fileAttachmentManager)
        
        let registeredService = serviceRegistry.resolve(FileAttachmentManagerService.self)
        XCTAssertNotNil(registeredService)
        // Test actual functionality instead of redundant type check
        let task = await TaskManager.shared.createTaskAsync(title: "Test Task", description: "", priority: .medium)
        let attachments = await registeredService!.getAttachmentsForTaskAsync(task)
        XCTAssertNotNil(attachments)
    }
    
    func testRegisterTimeTrackingManagerService() async throws {
        // Test that TimeTrackingManager service can be registered
        let timeTrackingManager = TimeTrackingManager()
        serviceRegistry.register(TimeTrackingManagerService.self, implementation: timeTrackingManager)
        
        let registeredService = serviceRegistry.resolve(TimeTrackingManagerService.self)
        XCTAssertNotNil(registeredService)
        // Test actual functionality instead of redundant type check
        let taskId = UUID().uuidString
        let session = await registeredService!.startTimeTrackingAsync(for: taskId)
        XCTAssertEqual(session.taskId, taskId)
    }
    
    // MARK: - Service Protocol Resolution Tests
    
    func testResolveTaskManagerService() async throws {
        // Test that TaskManager service can be resolved
        let taskManager = TaskManager()
        serviceRegistry.register(TaskManagerService.self, implementation: taskManager)
        
        let resolvedService = serviceRegistry.resolve(TaskManagerService.self)
        XCTAssertNotNil(resolvedService)
        XCTAssertEqual(resolvedService?.taskCount, 0)
    }
    
    func testResolveNoteManagerService() async throws {
        // Test that NoteManager service can be resolved
        let noteManager = NoteManager.shared
        serviceRegistry.register(NoteManagerService.self, implementation: noteManager)
        
        let resolvedService = serviceRegistry.resolve(NoteManagerService.self)
        XCTAssertNotNil(resolvedService)
        XCTAssertEqual(resolvedService?.noteCount, 0)
    }
    
    func testResolveProjectManagerService() async throws {
        // Test that ProjectManager service can be resolved
        let projectManager = ProjectManager.shared
        serviceRegistry.register(ProjectManagerService.self, implementation: projectManager)
        
        let resolvedService = serviceRegistry.resolve(ProjectManagerService.self)
        XCTAssertNotNil(resolvedService)
        XCTAssertEqual(resolvedService?.projectCount, 0)
    }
    
    // MARK: - Service Protocol Conformance Tests
    
    func testTaskManagerServiceProtocolConformance() async throws {
        // Test that TaskManager conforms to TaskManagerService protocol
        let taskManager = TaskManager()
        
        // Test protocol methods
        let task = await taskManager.createTaskAsync(title: "Test Task", description: "Test Description", priority: .medium)
        XCTAssertNotNil(task)
        XCTAssertEqual(task.title, "Test Task")
        
        let tasks = await taskManager.getTasksAsync()
        XCTAssertNotNil(tasks)
        XCTAssertEqual(tasks.count, 1)
    }
    
    func testNoteManagerServiceProtocolConformance() async throws {
        // Test that NoteManager conforms to NoteManagerService protocol
        let noteManager = NoteManager.shared
        
        // Test protocol methods
        let note = await noteManager.createNoteAsync(title: "Test Note", content: "Test Content")
        XCTAssertNotNil(note)
        XCTAssertEqual(note.title, "Test Note")
        
        let notes = await noteManager.getNotesAsync()
        XCTAssertNotNil(notes)
        XCTAssertEqual(notes.count, 1)
    }
    
    func testProjectManagerServiceProtocolConformance() async throws {
        // Test that ProjectManager conforms to ProjectManagerService protocol
        let projectManager = ProjectManager.shared
        
        // Test protocol methods
        let project = await projectManager.createProjectAsync(name: "Test Project", description: "Test Description")
        XCTAssertNotNil(project)
        XCTAssertEqual(project.name, "Test Project")
        
        let projects = await projectManager.getProjectsAsync()
        XCTAssertNotNil(projects)
        XCTAssertEqual(projects.count, 1)
    }
    
    // MARK: - Service Protocol Composition Tests
    
    func testTaskManagementServiceComposition() async throws {
        // Test that TaskManagementService can be composed from multiple protocols
        let taskManager = TaskManager()
        let noteManager = NoteManager.shared
        
        serviceRegistry.register(TaskManagerService.self, implementation: taskManager)
        serviceRegistry.register(NoteManagerService.self, implementation: noteManager)
        
        let taskManagementService = TaskManagementServiceImpl(
            taskManager: serviceRegistry.resolve(TaskManagerService.self)!,
            noteManager: serviceRegistry.resolve(NoteManagerService.self)!
        )
        
        XCTAssertNotNil(taskManagementService)
        XCTAssertNotNil(taskManagementService.taskManager)
        XCTAssertNotNil(taskManagementService.noteManager)
    }
    
    func testProjectManagementServiceComposition() async throws {
        // Test that ProjectManagementService can be composed from multiple protocols
        let projectManager = ProjectManager.shared
        let subtaskManager = SubtaskManager.shared
        
        serviceRegistry.register(ProjectManagerService.self, implementation: projectManager)
        serviceRegistry.register(SubtaskManagerService.self, implementation: subtaskManager)
        
        let projectManagementService = ProjectManagementServiceImpl(
            projectManager: serviceRegistry.resolve(ProjectManagerService.self)!,
            subtaskManager: serviceRegistry.resolve(SubtaskManagerService.self)!
        )
        
        XCTAssertNotNil(projectManagementService)
        XCTAssertNotNil(projectManagementService.projectManager)
        XCTAssertNotNil(projectManagementService.subtaskManager)
    }
    
    // MARK: - Service Protocol Lifecycle Tests
    
    func testServiceProtocolLifecycleManagement() async throws {
        // Test service lifecycle management
        let taskManager = TaskManager()
        serviceRegistry.register(TaskManagerService.self, implementation: taskManager)
        
        // Start service
        let startResult = await serviceRegistry.startService(TaskManagerService.self)
        XCTAssertTrue(startResult.success)
        
        // Check service status
        let status = await serviceRegistry.getServiceStatus(TaskManagerService.self)
        XCTAssertEqual(status, .running)
        
        // Stop service
        let stopResult = await serviceRegistry.stopService(TaskManagerService.self)
        XCTAssertTrue(stopResult.success)
        
        // Check service status after stop
        let statusAfterStop = await serviceRegistry.getServiceStatus(TaskManagerService.self)
        XCTAssertEqual(statusAfterStop, .stopped)
    }
    
    func testServiceProtocolDependencyResolution() async throws {
        // Test that service dependencies are properly resolved
        let taskManager = TaskManager()
        let noteManager = NoteManager.shared
        
        serviceRegistry.register(TaskManagerService.self, implementation: taskManager)
        serviceRegistry.register(NoteManagerService.self, implementation: noteManager)
        
        // Create a service that depends on both
        let dependentService = DependentService(
            taskManager: serviceRegistry.resolve(TaskManagerService.self)!,
            noteManager: serviceRegistry.resolve(NoteManagerService.self)!
        )
        
        XCTAssertNotNil(dependentService)
        XCTAssertNotNil(dependentService.taskManager)
        XCTAssertNotNil(dependentService.noteManager)
    }
    
    // MARK: - Service Protocol Mocking Tests
    
    func testServiceProtocolMocking() async throws {
        // Test that service protocols can be mocked for testing
        let mockTaskManager = MockTaskManager()
        serviceRegistry.register(TaskManagerService.self, implementation: mockTaskManager)
        
        let resolvedService = serviceRegistry.resolve(TaskManagerService.self)
        XCTAssertNotNil(resolvedService)
        // MockTaskManager type is guaranteed by registration, test functionality instead
        
        // Test mock behavior
        let mockTask = await resolvedService!.createTaskAsync(title: "Mock Task", description: "Mock Description", priority: .high)
        XCTAssertNotNil(mockTask)
        XCTAssertEqual(mockTask.title, "Mock Task")
        XCTAssertEqual(mockTask.priority, .high)
    }
    
    func testServiceProtocolMockingWithDependencies() async throws {
        // Test that service protocols with dependencies can be mocked
        let mockTaskManager = MockTaskManager()
        let mockNoteManager = MockNoteManager()
        
        serviceRegistry.register(TaskManagerService.self, implementation: mockTaskManager)
        serviceRegistry.register(NoteManagerService.self, implementation: mockNoteManager)
        
        let dependentService = DependentService(
            taskManager: serviceRegistry.resolve(TaskManagerService.self)!,
            noteManager: serviceRegistry.resolve(NoteManagerService.self)!
        )
        
        XCTAssertNotNil(dependentService)
        // Mock types are guaranteed by registration, test functionality instead
        let task = await dependentService.taskManager.createTaskAsync(title: "Test", description: "", priority: .medium)
        XCTAssertNotNil(task)
        let note = await dependentService.noteManager.createNoteAsync(title: "Note", content: "")
        XCTAssertNotNil(note)
    }
    
    // MARK: - Service Protocol Error Handling Tests
    
    func testServiceProtocolErrorHandling() async throws {
        // Test that service protocols handle errors properly
        let errorProneService = ErrorProneService()
        serviceRegistry.register(ErrorProneServiceProtocol.self, implementation: errorProneService)
        
        let resolvedService = serviceRegistry.resolve(ErrorProneServiceProtocol.self)
        XCTAssertNotNil(resolvedService)
        
        // Test error handling
        do {
            let result = try await resolvedService!.performErrorProneOperation()
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(error is ServiceError)
            XCTAssertEqual(error as? ServiceError, .operationFailed)
        }
    }
    
    func testServiceProtocolTimeoutHandling() async throws {
        // Test that service protocols handle timeouts properly
        let slowService = SlowService()
        serviceRegistry.register(SlowServiceProtocol.self, implementation: slowService)
        
        let resolvedService = serviceRegistry.resolve(SlowServiceProtocol.self)
        XCTAssertNotNil(resolvedService)
        
        // Test timeout handling
        let result = await resolvedService!.performSlowOperation(timeout: 0.1)
        XCTAssertFalse(result.success)
        XCTAssertEqual(result.error, .timeout)
    }
    
    // MARK: - Service Protocol Validation Tests
    
    func testServiceProtocolValidation() async throws {
        // Test that service protocols validate inputs properly
        let validationService = ValidationService()
        serviceRegistry.register(ValidationServiceProtocol.self, implementation: validationService)
        
        let resolvedService = serviceRegistry.resolve(ValidationServiceProtocol.self)
        XCTAssertNotNil(resolvedService)
        
        // Test validation
        let validResult = await resolvedService!.validateInput("valid input")
        XCTAssertTrue(validResult.isValid)
        // Note: ServiceValidationResult doesn't have errorMessage field
        
        let invalidResult = await resolvedService!.validateInput("")
        XCTAssertFalse(invalidResult.isValid)
    }
    
    func testServiceProtocolConfiguration() async throws {
        // Test that service protocols can be configured
        let configurableService = ConfigurableService()
        serviceRegistry.register(ConfigurableServiceProtocol.self, implementation: configurableService)
        
        let resolvedService = serviceRegistry.resolve(ConfigurableServiceProtocol.self)
        XCTAssertNotNil(resolvedService)
        
        // Test configuration
        let config = ServiceConfiguration(
            timeout: 5.0,
            retryCount: 3,
            enableLogging: true
        )
        
        let configureResult = await resolvedService!.configure(config)
        XCTAssertTrue(configureResult.success)
        XCTAssertEqual(resolvedService!.currentConfiguration.timeout, 5.0)
        XCTAssertEqual(resolvedService!.currentConfiguration.retryCount, 3)
        XCTAssertTrue(resolvedService!.currentConfiguration.enableLogging)
    }

    // MARK: - New Mock Implementations (TDD Red) -------------------------------------------------

    func testMockSubtaskManagerService() async throws {
        // Given a mock subtask manager registered in the registry
        let mockSubtaskManager = MockSubtaskManager()
        serviceRegistry.register(SubtaskManagerService.self, implementation: mockSubtaskManager)

        // And a parent task
        let parentTask = UserTask(title: "Parent", description: "", priority: .medium)

        // When creating a subtask
        let created = await mockSubtaskManager.createSubtaskAsync(title: "Child 1", priority: .high, for: parentTask)

        // Then the subtask is returned and retrievable for that task
        XCTAssertEqual(created.title, "Child 1")
        let subtasks = await mockSubtaskManager.getSubtasksAsync(for: parentTask)
        XCTAssertEqual(subtasks.count, 1)
        XCTAssertEqual(subtasks.first?.id, created.id)
    }

    func testMockFileAttachmentManagerService() async throws {
        // Given a mock file attachment manager
        let mockFileAttachmentManager = MockFileAttachmentManager()
        serviceRegistry.register(FileAttachmentManagerService.self, implementation: mockFileAttachmentManager)

        // And a task
        let task = UserTask(title: "With File", description: nil, priority: .low)

        // When adding a file
        let attachment = await mockFileAttachmentManager.addFileToTaskAsync(fileName: "a.txt", filePath: "/tmp/a.txt", fileSize: 10, task: task)
        XCTAssertEqual(attachment.fileName, "a.txt")

        // Then it appears in attachments list
        let attachments = await mockFileAttachmentManager.getAttachmentsForTaskAsync(task)
        XCTAssertEqual(attachments.count, 1)
        XCTAssertEqual(attachments.first?.id, attachment.id)

        // And removal reports success
        let deleteResult = await mockFileAttachmentManager.removeFileFromTaskAsync(id: attachment.id, task: task)
        XCTAssertTrue(deleteResult.success)
        let attachmentsAfter = await mockFileAttachmentManager.getAttachmentsForTaskAsync(task)
        XCTAssertTrue(attachmentsAfter.isEmpty)
    }

    func testMockTimeTrackingManagerService() async throws {
        // Given a mock time tracking manager
        let mockTimeTrackingManager = MockTimeTrackingManager()
        serviceRegistry.register(TimeTrackingManagerService.self, implementation: mockTimeTrackingManager)

        let taskId = "task-123"

        // When starting tracking
        let session = await mockTimeTrackingManager.startTimeTrackingAsync(for: taskId)
        XCTAssertEqual(session.taskId, taskId)
        let active = await mockTimeTrackingManager.getActiveSessionAsync(for: taskId)
        XCTAssertNotNil(active)

        // And stopping tracking yields a record
        let stop = await mockTimeTrackingManager.stopTimeTrackingAsync(for: taskId)
        XCTAssertTrue(stop.success)
        XCTAssertEqual(stop.timeRecord?.taskId, taskId)

        // And records can be read back
        let records = await mockTimeTrackingManager.getTimeRecordsAsync(for: taskId)
        XCTAssertEqual(records.count, 1)
        XCTAssertEqual(records.first?.taskId, taskId)
    }
}
