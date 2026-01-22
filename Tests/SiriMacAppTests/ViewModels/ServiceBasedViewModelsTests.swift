import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class ServiceBasedViewModelsTests: XCTestCase {
    
    var serviceFactory: ServiceFactory!
    var mockTaskManager: MockTaskManager!
    var mockNoteManager: MockNoteManager!
    var mockProjectManager: MockProjectManager!
    
    override func setUp() async throws {
        try await super.setUp()
        
        // Create dependency injection container
        let container = DependencyInjectionContainer()
        
        // Create service factory with test configuration
        let config = ServiceFactoryConfiguration(
            enableServiceCaching: false,
            enableServiceValidation: false,
            maxServiceInstances: 10,
            enablePerformanceMonitoring: false
        )
        serviceFactory = ServiceFactory(container: container, configuration: config)
        
        // Create mock managers
        mockTaskManager = MockTaskManager()
        mockNoteManager = MockNoteManager()
        mockProjectManager = MockProjectManager()
    }
    
    override func tearDown() async throws {
        serviceFactory = nil
        mockTaskManager = nil
        mockNoteManager = nil
        mockProjectManager = nil
        try await super.tearDown()
    }
    
    // MARK: - TaskListViewModel Tests
    
    func testTaskListViewModelInitialization() async throws {
        // Given
        let viewModel = TaskListViewModel(serviceFactory: serviceFactory)
        
        // Then
        XCTAssertNotNil(viewModel)
        XCTAssertEqual(viewModel.tasks.count, 0)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertFalse(viewModel.showingError)
    }
    
    func testTaskListViewModelLoadTasks() async throws {
        // Given
        let viewModel = TaskListViewModel(serviceFactory: serviceFactory)
        
        // When
        await viewModel.loadTasks()
        
        // Then
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertFalse(viewModel.showingError)
    }
    
    func testTaskListViewModelCreateTask() async throws {
        // Given
        let viewModel = TaskListViewModel(serviceFactory: serviceFactory)
        
        // When
        let result = await viewModel.createTask(title: "New Task", description: "New Description", priority: .high)
        
        // Then
        XCTAssertTrue(result)
        XCTAssertEqual(viewModel.tasks.count, 1)
        XCTAssertEqual(viewModel.tasks.first?.title, "New Task")
    }
    
    func testTaskListViewModelUpdateTask() async throws {
        // Given
        let viewModel = TaskListViewModel(serviceFactory: serviceFactory)
        let task = UserTask(id: "test-1", title: "Original Title", description: "Original Description", priority: .medium, createdAt: Date(), isCompleted: false)
        viewModel.tasks = [task]
        
        // When
        let updatedTask = UserTask(id: "test-1", title: "Updated Title", description: "Updated Description", priority: .high, createdAt: task.createdAt, isCompleted: false)
        let result = await viewModel.updateTask(updatedTask)
        
        // Then
        XCTAssertTrue(result)
        XCTAssertEqual(viewModel.tasks.first?.title, "Updated Title")
        XCTAssertEqual(viewModel.tasks.first?.priority, .high)
    }
    
    func testTaskListViewModelDeleteTask() async throws {
        // Given
        let viewModel = TaskListViewModel(serviceFactory: serviceFactory)
        let task = UserTask(id: "test-1", title: "Test Task", description: "Test Description", priority: .medium, createdAt: Date(), isCompleted: false)
        viewModel.tasks = [task]
        
        // When
        let result = await viewModel.deleteTask(task)
        
        // Then
        XCTAssertTrue(result)
        XCTAssertEqual(viewModel.tasks.count, 0)
    }
    
    // MARK: - NoteListViewModel Tests
    
    func testNoteListViewModelInitialization() async throws {
        // Given
        let viewModel = NoteListViewModel(serviceFactory: serviceFactory)
        
        // Then
        XCTAssertNotNil(viewModel)
        XCTAssertEqual(viewModel.notes.count, 0)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertFalse(viewModel.showingError)
    }
    
    func testNoteListViewModelLoadNotes() async throws {
        // Given
        let viewModel = NoteListViewModel(serviceFactory: serviceFactory)
        
        // When
        await viewModel.loadNotes()
        
        // Then
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertFalse(viewModel.showingError)
    }
    
    func testNoteListViewModelCreateNote() async throws {
        // Given
        let viewModel = NoteListViewModel(serviceFactory: serviceFactory)
        
        // When
        let result = await viewModel.createNote(title: "New Note", content: "New Content")
        
        // Then
        XCTAssertTrue(result)
        XCTAssertEqual(viewModel.notes.count, 1)
        XCTAssertEqual(viewModel.notes.first?.title, "New Note")
    }
    
    // MARK: - ProjectListViewModel Tests
    
    func testProjectListViewModelInitialization() async throws {
        // Given
        let viewModel = ProjectListViewModel(serviceFactory: serviceFactory)
        
        // Then
        XCTAssertNotNil(viewModel)
        XCTAssertEqual(viewModel.projects.count, 0)
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertFalse(viewModel.showingError)
    }
    
    func testProjectListViewModelLoadProjects() async throws {
        // Given
        let viewModel = ProjectListViewModel(serviceFactory: serviceFactory)
        
        // When
        await viewModel.loadProjects()
        
        // Then
        XCTAssertFalse(viewModel.isLoading)
        XCTAssertFalse(viewModel.showingError)
    }
    
    func testProjectListViewModelCreateProject() async throws {
        // Given
        let viewModel = ProjectListViewModel(serviceFactory: serviceFactory)
        
        // When
        let result = await viewModel.createProject(name: "New Project", description: "New Description")
        
        // Then
        XCTAssertTrue(result)
        XCTAssertEqual(viewModel.projects.count, 1)
        XCTAssertEqual(viewModel.projects.first?.name, "New Project")
    }
    
    // MARK: - Service Integration Tests
    
    func testViewModelsUseServiceFactory() async throws {
        // Given
        let taskViewModel = TaskListViewModel(serviceFactory: serviceFactory)
        let noteViewModel = NoteListViewModel(serviceFactory: serviceFactory)
        let projectViewModel = ProjectListViewModel(serviceFactory: serviceFactory)
        
        // When
        await taskViewModel.loadTasks()
        await noteViewModel.loadNotes()
        await projectViewModel.loadProjects()
        
        // Then
        XCTAssertNotNil(taskViewModel.serviceFactory)
        XCTAssertNotNil(noteViewModel.serviceFactory)
        XCTAssertNotNil(projectViewModel.serviceFactory)
    }
    
    func testViewModelsHandleServiceErrors() async throws {
        // Given
        let viewModel = TaskListViewModel(serviceFactory: serviceFactory)
        
        // When
        await viewModel.loadTasks()
        
        // Then
        XCTAssertFalse(viewModel.showingError)
    }
    
    func testViewModelsUpdateUIOnDataChange() async throws {
        // Given
        let viewModel = TaskListViewModel(serviceFactory: serviceFactory)
        
        // When
        await viewModel.createTask(title: "Test Task", description: "Test Description", priority: .medium)
        
        // Then
        XCTAssertEqual(viewModel.tasks.count, 1)
        XCTAssertEqual(viewModel.tasks.first?.title, "Test Task")
    }
}

// MARK: - Mock Managers

@MainActor
class MockTaskManager: TaskManagerService {
    var taskCount: Int = 0
    var tasks: [UserTask] = []
    
    func createTaskAsync(title: String, description: String, priority: TaskPriority) async -> UserTask {
        let task = UserTask(title: title, description: description, priority: priority)
        tasks.append(task)
        taskCount = tasks.count
        return task
    }
    
    func getTasksAsync() async -> [UserTask] {
        return tasks
    }
    
    func updateTaskAsync(_ task: UserTask) async -> Bool {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks[index] = task
            return true
        }
        return false
    }
    
    func deleteTaskAsync(_ task: UserTask) async -> Bool {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            tasks.remove(at: index)
            taskCount = tasks.count
            return true
        }
        return false
    }
}

@MainActor
class MockNoteManager: NoteManagerService {
    var noteCount: Int = 0
    var notes: [Note] = []
    
    func createNoteAsync(title: String, content: String) async -> Note {
        let note = Note(title: title, content: content)
        notes.append(note)
        noteCount = notes.count
        return note
    }
    
    func getNotesAsync() async -> [Note] {
        return notes
    }
}

@MainActor
class MockProjectManager: ProjectManagerService {
    var projectCount: Int = 0
    var projects: [Project] = []
    
    func createProjectAsync(name: String, description: String) async -> Project {
        let project = Project(name: name, description: description)
        projects.append(project)
        projectCount = projects.count
        return project
    }
    
    func getProjectsAsync() async -> [Project] {
        return projects
    }
}
