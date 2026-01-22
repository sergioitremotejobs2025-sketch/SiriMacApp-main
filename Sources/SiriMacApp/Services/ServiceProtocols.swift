import Foundation
import SwiftUI

// MARK: - Service Protocols

// MARK: Interface Segregation - Focused Task service protocols
/// Provides the current number of tasks available in the system.
@MainActor
protocol TaskCountingService: AnyObject, Sendable {
    var taskCount: Int { get }
}

/// Reads task information with async APIs.
@MainActor
protocol TaskReaderService: AnyObject, Sendable {
    func getTasksAsync() async -> [UserTask]
}

/// Creates, updates, and deletes tasks asynchronously.
@MainActor
protocol TaskWriterService: AnyObject, Sendable {
    func createTaskAsync(title: String, description: String, priority: TaskPriority) async -> UserTask
    func updateTaskAsync(_ task: UserTask) async -> Bool
    func deleteTaskAsync(_ task: UserTask) async -> Bool
}

typealias TaskManagerService = TaskReaderService & TaskWriterService & TaskCountingService

// MARK: Interface Segregation - Focused Note service protocols
/// Reads notes and provides note count.
@MainActor
protocol NoteReaderService: AnyObject, Sendable {
    var noteCount: Int { get }
    func getNotesAsync() async -> [Note]
}

/// Creates and persists notes asynchronously.
@MainActor
protocol NoteWriterService: AnyObject, Sendable {
    func createNoteAsync(title: String, content: String) async -> Note
}

typealias NoteManagerService = NoteReaderService & NoteWriterService

// MARK: Interface Segregation - Focused Project service protocols
/// Reads project information and exposes project count.
@MainActor
protocol ProjectReaderService: AnyObject, Sendable {
    var projectCount: Int { get }
    func getProjectsAsync() async -> [Project]
}

/// Creates projects asynchronously.
@MainActor
protocol ProjectWriterService: AnyObject, Sendable {
    func createProjectAsync(name: String, description: String) async -> Project
}

typealias ProjectManagerService = ProjectReaderService & ProjectWriterService

// MARK: Interface Segregation - Focused Subtask service protocols
/// Reads subtasks for a given task asynchronously.
@MainActor
protocol SubtaskReaderService: AnyObject, Sendable {
    func getSubtasksAsync(for task: UserTask) async -> [Subtask]
}

/// Creates subtasks for a given task asynchronously.
@MainActor
protocol SubtaskWriterService: AnyObject, Sendable {
    func createSubtaskAsync(title: String, priority: TaskPriority, for task: UserTask) async -> Subtask
}

typealias SubtaskManagerService = SubtaskReaderService & SubtaskWriterService

// MARK: Interface Segregation - Focused File Attachment service protocols
/// Retrieves file attachments linked to a task asynchronously.
@MainActor
protocol FileAttachmentReaderService: AnyObject, Sendable {
    func getAttachmentsForTaskAsync(_ task: UserTask) async -> [FileAttachment]
}

/// Adds and removes file attachments for a task asynchronously.
@MainActor
protocol FileAttachmentWriterService: AnyObject, Sendable {
    func addFileToTaskAsync(fileName: String, filePath: String, fileSize: Int, task: UserTask) async -> FileAttachment
    func removeFileFromTaskAsync(id: String, task: UserTask) async -> FileAttachmentDeleteResult
}

typealias FileAttachmentManagerService = FileAttachmentReaderService & FileAttachmentWriterService

// MARK: Interface Segregation - Focused Time Tracking service protocols
/// Controls starting and stopping of time tracking sessions.
@MainActor
protocol TimeTrackingControlService: AnyObject, Sendable {
    func startTimeTrackingAsync(for taskId: String) async -> TimeTrackingSession
    func stopTimeTrackingAsync(for taskId: String) async -> TimeTrackingStopResult
}

/// Reads active sessions and time records for tasks.
@MainActor
protocol TimeTrackingReaderService: AnyObject, Sendable {
    func getActiveSessionAsync(for taskId: String) async -> TimeTrackingSession?
    func getTimeRecordsAsync(for taskId: String) async -> [TimeTrackingRecord]
}

typealias TimeTrackingManagerService = TimeTrackingControlService & TimeTrackingReaderService

// MARK: - Service Protocol Composition

/// Service that combines task and note management
protocol TaskManagementService: AnyObject, Sendable {
    var taskManager: TaskManagerService { get }
    var noteManager: NoteManagerService { get }
    
    func createTaskWithNoteAsync(title: String, description: String, noteContent: String, priority: TaskPriority) async -> (UserTask, Note)
    func getTasksWithNotesAsync() async -> [(UserTask, [Note])]
}

/// Service that combines project and subtask management
protocol ProjectManagementService: AnyObject, Sendable {
    var projectManager: ProjectManagerService { get }
    var subtaskManager: SubtaskManagerService { get }
    
    func createProjectWithSubtasksAsync(name: String, description: String, subtaskTitles: [String]) async -> (Project, [Subtask])
    func getProjectsWithSubtasksAsync() async -> [(Project, [Subtask])]
}

// MARK: - Service Lifecycle Management

/// Service status enumeration
public enum ServiceStatus: String, CaseIterable {
    case stopped = "stopped"
    case starting = "starting"
    case running = "running"
    case stopping = "stopping"
    case error = "error"
    case active = "active"
    case disposed = "disposed"
    case validating = "validating"
}

// Note: ServiceLifecycleManager protocol removed as it's now implemented as a concrete class

// MARK: - Service Configuration

/// Service configuration structure
public struct ServiceConfiguration: Codable, Equatable {
    public let timeout: TimeInterval
    public let retryCount: Int
    public let enableLogging: Bool
    public let maxConcurrentOperations: Int
    public let enableMetrics: Bool
    
    public init(timeout: TimeInterval = 30.0, retryCount: Int = 3, enableLogging: Bool = true, maxConcurrentOperations: Int = 10, enableMetrics: Bool = true) {
        self.timeout = timeout
        self.retryCount = retryCount
        self.enableLogging = enableLogging
        self.maxConcurrentOperations = maxConcurrentOperations
        self.enableMetrics = enableMetrics
    }
}

/// Configurable service protocol
protocol ConfigurableServiceProtocol: AnyObject {
    var currentConfiguration: ServiceConfiguration { get }
    
    func configure(_ configuration: ServiceConfiguration) async -> ServiceConfigurationResult
    func getConfiguration() async -> ServiceConfiguration
    func resetConfiguration() async -> ServiceConfigurationResult
}

// MARK: - Service Error Handling

/// Service error enumeration
public enum ServiceError: Error, LocalizedError, Equatable {
    case serviceNotFound
    case serviceAlreadyRegistered
    case serviceNotRunning
    case operationFailed
    case timeout
    case invalidConfiguration
    case dependencyNotFound
    case circularDependency
    
    public var errorDescription: String? {
        switch self {
        case .serviceNotFound:
            return "Service not found"
        case .serviceAlreadyRegistered:
            return "Service already registered"
        case .serviceNotRunning:
            return "Service is not running"
        case .operationFailed:
            return "Operation failed"
        case .timeout:
            return "Operation timed out"
        case .invalidConfiguration:
            return "Invalid configuration"
        case .dependencyNotFound:
            return "Dependency not found"
        case .circularDependency:
            return "Circular dependency detected"
        }
    }
}

/// Error-prone service protocol
protocol ErrorProneServiceProtocol: AnyObject {
    func performErrorProneOperation() async throws -> String
    func performSafeOperation() async -> String
}

/// Slow service protocol
protocol SlowServiceProtocol: AnyObject {
    func performSlowOperation(timeout: TimeInterval) async -> SlowOperationResult
    func performFastOperation() async -> String
}

// MARK: - Service Validation

/// Service validation result structure
public struct ServiceValidationResult: Equatable {
    public let serviceKey: String
    public let isValid: Bool
    public let status: ServiceStatus
    public let validationTimestamp: Date
    
    public init(serviceKey: String, isValid: Bool, status: ServiceStatus, validationTimestamp: Date = Date()) {
        self.serviceKey = serviceKey
        self.isValid = isValid
        self.status = status
        self.validationTimestamp = validationTimestamp
    }
    
    // Legacy initializer for backward compatibility
    public init(isValid: Bool, errorMessage: String? = nil) {
        self.serviceKey = "unknown"
        self.isValid = isValid
        self.status = isValid ? .active : .error
        self.validationTimestamp = Date()
    }
}

/// Validation service protocol
protocol ValidationServiceProtocol: AnyObject {
    func validateInput(_ input: String) async -> ServiceValidationResult
    func validateConfiguration(_ configuration: ServiceConfiguration) async -> ServiceValidationResult
    func validateDependencies(_ dependencies: [String]) async -> ServiceValidationResult
}

// MARK: - Service Registry

/// Service registry for managing service registration and resolution
class ServiceRegistry: ObservableObject {
    private var services: [String: Any] = [:]
    private var serviceStatuses: [String: ServiceStatus] = [:]
    private var serviceConfigurations: [String: ServiceConfiguration] = [:]
    
    /// Register a service implementation
    func register<T>(_ serviceType: T.Type, implementation: Any) {
        let key = String(describing: serviceType)
        services[key] = implementation
        serviceStatuses[key] = .stopped
        serviceConfigurations[key] = ServiceConfiguration()
    }
    
    /// Resolve a service implementation
    func resolve<T>(_ serviceType: T.Type) -> T? {
        let key = String(describing: serviceType)
        return services[key] as? T
    }
    
    /// Start a service
    func startService<T>(_ serviceType: T.Type) async -> ServiceStartResult {
        let key = String(describing: serviceType)
        guard let _ = services[key] else {
            return ServiceStartResult(success: false, error: .serviceNotFound)
        }
        
        serviceStatuses[key] = .starting
        
        // Simulate service startup
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        
        serviceStatuses[key] = .running
        return ServiceStartResult(success: true, error: nil)
    }
    
    /// Stop a service
    func stopService<T>(_ serviceType: T.Type) async -> ServiceStopResult {
        let key = String(describing: serviceType)
        guard let _ = services[key] else {
            return ServiceStopResult(success: false, error: .serviceNotFound)
        }
        
        serviceStatuses[key] = .stopping
        
        // Simulate service shutdown
        try? await Task.sleep(nanoseconds: 50_000_000) // 0.05 second
        
        serviceStatuses[key] = .stopped
        return ServiceStopResult(success: true, error: nil)
    }
    
    /// Get service status
    func getServiceStatus<T>(_ serviceType: T.Type) async -> ServiceStatus {
        let key = String(describing: serviceType)
        return serviceStatuses[key] ?? .stopped
    }
}

// MARK: - Dependency Container

/// Dependency injection container
class DependencyContainer: ObservableObject {
    private var dependencies: [String: Any] = [:]
    
    /// Register a dependency
    func register<T>(_ type: T.Type, implementation: Any) {
        let key = String(describing: type)
        dependencies[key] = implementation
    }
    
    /// Resolve a dependency
    func resolve<T>(_ type: T.Type) -> T? {
        let key = String(describing: type)
        return dependencies[key] as? T
    }
}

// MARK: - Service Composition Implementations

/// Task management service implementation
final class TaskManagementServiceImpl: TaskManagementService {
    let taskManager: TaskManagerService
    let noteManager: NoteManagerService
    
    init(taskManager: TaskManagerService, noteManager: NoteManagerService) {
        self.taskManager = taskManager
        self.noteManager = noteManager
    }
    
    func createTaskWithNoteAsync(title: String, description: String, noteContent: String, priority: TaskPriority) async -> (UserTask, Note) {
        let task = await taskManager.createTaskAsync(title: title, description: description, priority: priority)
        let note = await noteManager.createNoteAsync(title: "Note for \(title)", content: noteContent)
        return (task, note)
    }
    
    func getTasksWithNotesAsync() async -> [(UserTask, [Note])] {
        let tasks = await taskManager.getTasksAsync()
        let notes = await noteManager.getNotesAsync()
        
        // Simple mapping - in a real implementation, you'd have a relationship between tasks and notes
        return tasks.map { task in
            let taskNotes = notes.filter { $0.title.contains(task.title) }
            return (task, taskNotes)
        }
    }
}

/// Project management service implementation
final class ProjectManagementServiceImpl: ProjectManagementService {
    let projectManager: ProjectManagerService
    let subtaskManager: SubtaskManagerService
    
    init(projectManager: ProjectManagerService, subtaskManager: SubtaskManagerService) {
        self.projectManager = projectManager
        self.subtaskManager = subtaskManager
    }
    
    func createProjectWithSubtasksAsync(name: String, description: String, subtaskTitles: [String]) async -> (Project, [Subtask]) {
        let project = await projectManager.createProjectAsync(name: name, description: description)
        
        // Create a dummy task for subtasks (since subtasks need a parent task)
        let dummyTask = UserTask(
            id: "dummy-\(project.id)", 
            title: "Dummy Task", 
            description: "Temporary task for subtasks", 
            priority: .medium,
            createdAt: Date(),
            isCompleted: false
        )
        
        var subtasks: [Subtask] = []
        for title in subtaskTitles {
            let subtask = await subtaskManager.createSubtaskAsync(title: title, priority: .medium, for: dummyTask)
            subtasks.append(subtask)
        }
        
        return (project, subtasks)
    }
    
    func getProjectsWithSubtasksAsync() async -> [(Project, [Subtask])] {
        let projects = await projectManager.getProjectsAsync()
        
        // Simple mapping - in a real implementation, you'd have a relationship between projects and subtasks
        return projects.map { project in
            // For now, return empty subtasks array
            return (project, [])
        }
    }
}

// MARK: - Dependent Service

/// Service that depends on other services
class DependentService: ObservableObject {
    let taskManager: TaskManagerService
    let noteManager: NoteManagerService
    
    init(taskManager: TaskManagerService, noteManager: NoteManagerService) {
        self.taskManager = taskManager
        self.noteManager = noteManager
    }
}

// MARK: - Mock Implementations for Testing

/// Mock task manager for testing
final class MockTaskManager: TaskManagerService, @unchecked Sendable {
    private var _taskCount: Int = 0
    var taskCount: Int { _taskCount }
    var tasks: [UserTask] = []
    
    func createTaskAsync(title: String, description: String, priority: TaskPriority) async -> UserTask {
        let task = UserTask(
            id: UUID().uuidString, 
            title: title, 
            description: description, 
            priority: priority,
            createdAt: Date(),
            isCompleted: false
        )
        tasks.append(task)
        _taskCount = tasks.count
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
            _taskCount = tasks.count
            return true
        }
        return false
    }
}

/// Mock note manager for testing
final class MockNoteManager: NoteManagerService, @unchecked Sendable {
    private var _noteCount: Int = 0
    var noteCount: Int { _noteCount }
    var notes: [Note] = []
    
    func createNoteAsync(title: String, content: String) async -> Note {
        let note = Note(
            id: UUID().uuidString, 
            title: title, 
            content: content,
            createdAt: Date()
        )
        notes.append(note)
        _noteCount = notes.count
        return note
    }
    
    func getNotesAsync() async -> [Note] {
        return notes
    }
}

/// Mock project manager for testing
final class MockProjectManager: ProjectManagerService, @unchecked Sendable {
    private var _projectCount: Int = 0
    var projectCount: Int { _projectCount }
    var projects: [Project] = []
    
    func createProjectAsync(name: String, description: String) async -> Project {
        let project = Project(
            name: name, 
            description: description
        )
        projects.append(project)
        _projectCount = projects.count
        return project
    }
    
    func getProjectsAsync() async -> [Project] {
        return projects
    }
}

/// Mock subtask manager for testing
final class MockSubtaskManager: SubtaskManagerService, @unchecked Sendable {
    private var subtasksByTaskId: [String: [Subtask]] = [:]

    func createSubtaskAsync(title: String, priority: TaskPriority, for task: UserTask) async -> Subtask {
        let subtask = Subtask(
            id: UUID().uuidString,
            title: title,
            priority: priority,
            createdAt: Date(),
            isCompleted: false
        )
        var list = subtasksByTaskId[task.id] ?? []
        list.append(subtask)
        subtasksByTaskId[task.id] = list
        return subtask
    }

    func getSubtasksAsync(for task: UserTask) async -> [Subtask] {
        return subtasksByTaskId[task.id] ?? []
    }
}

/// Mock file attachment manager for testing
final class MockFileAttachmentManager: FileAttachmentManagerService, @unchecked Sendable {
    private var attachmentsByTaskId: [String: [FileAttachment]] = [:]

    func addFileToTaskAsync(fileName: String, filePath: String, fileSize: Int, task: UserTask) async -> FileAttachment {
        let attachment = FileAttachment(fileName: fileName, filePath: filePath, fileSize: fileSize)
        var list = attachmentsByTaskId[task.id] ?? []
        list.append(attachment)
        attachmentsByTaskId[task.id] = list
        return attachment
    }

    func removeFileFromTaskAsync(id: String, task: UserTask) async -> FileAttachmentDeleteResult {
        guard var list = attachmentsByTaskId[task.id] else {
            return FileAttachmentDeleteResult(
                success: false,
                deletedAttachmentId: nil,
                deletionTimestamp: Date(),
                errorMessage: "Task not found"
            )
        }
        if let idx = list.firstIndex(where: { $0.id == id }) {
            list.remove(at: idx)
            attachmentsByTaskId[task.id] = list
            return FileAttachmentDeleteResult(
                success: true,
                deletedAttachmentId: id,
                deletionTimestamp: Date(),
                errorMessage: nil
            )
        }
        return FileAttachmentDeleteResult(
            success: false,
            deletedAttachmentId: nil,
            deletionTimestamp: Date(),
            errorMessage: "File attachment not found"
        )
    }

    func getAttachmentsForTaskAsync(_ task: UserTask) async -> [FileAttachment] {
        return attachmentsByTaskId[task.id] ?? []
    }
}

/// Mock time tracking manager for testing
final class MockTimeTrackingManager: TimeTrackingManagerService, @unchecked Sendable {
    private var activeSessions: [String: TimeTrackingSession] = [:]
    private var recordsByTaskId: [String: [TimeTrackingRecord]] = [:]

    func startTimeTrackingAsync(for taskId: String) async -> TimeTrackingSession {
        if let existing = activeSessions[taskId] { return existing }
        let session = TimeTrackingSession(taskId: taskId, startTime: Date(), isActive: true)
        activeSessions[taskId] = session
        return session
    }

    func stopTimeTrackingAsync(for taskId: String) async -> TimeTrackingStopResult {
        guard let session = activeSessions[taskId] else {
            return TimeTrackingStopResult(
                success: false,
                stoppedSession: nil,
                timeRecord: nil,
                stopTimestamp: Date(),
                errorMessage: "No active session found"
            )
        }
        let end = Date()
        let record = TimeTrackingRecord(taskId: taskId, startTime: session.startTime, endTime: end, duration: end.timeIntervalSince(session.startTime))
        var list = recordsByTaskId[taskId] ?? []
        list.append(record)
        recordsByTaskId[taskId] = list
        activeSessions[taskId] = nil
        return TimeTrackingStopResult(
            success: true,
            stoppedSession: session,
            timeRecord: record,
            stopTimestamp: Date(),
            errorMessage: nil
        )
    }

    func getActiveSessionAsync(for taskId: String) async -> TimeTrackingSession? {
        return activeSessions[taskId]
    }

    func getTimeRecordsAsync(for taskId: String) async -> [TimeTrackingRecord] {
        return recordsByTaskId[taskId] ?? []
    }
}

// MARK: - Error Handling Services

/// Error-prone service implementation
class ErrorProneService: ErrorProneServiceProtocol {
    func performErrorProneOperation() async throws -> String {
        throw ServiceError.operationFailed
    }
    
    func performSafeOperation() async -> String {
        return "Safe operation completed"
    }
}

/// Slow service implementation
class SlowService: SlowServiceProtocol {
    func performSlowOperation(timeout: TimeInterval) async -> SlowOperationResult {
        do {
            try await Task.sleep(nanoseconds: UInt64(timeout * 1_000_000_000))
            return SlowOperationResult(success: true, result: "Slow operation completed", error: nil)
        } catch {
            return SlowOperationResult(success: false, result: nil, error: .timeout)
        }
    }
    
    func performFastOperation() async -> String {
        return "Fast operation completed"
    }
}

// MARK: - Validation Services

/// Validation service implementation
class ValidationService: ValidationServiceProtocol {
    func validateInput(_ input: String) async -> ServiceValidationResult {
        if input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            return ServiceValidationResult(isValid: false, errorMessage: "Input cannot be empty")
        }
        return ServiceValidationResult(isValid: true)
    }
    
    func validateConfiguration(_ configuration: ServiceConfiguration) async -> ServiceValidationResult {
        if configuration.timeout <= 0 {
            return ServiceValidationResult(isValid: false, errorMessage: "Timeout must be positive")
        }
        return ServiceValidationResult(isValid: true)
    }
    
    func validateDependencies(_ dependencies: [String]) async -> ServiceValidationResult {
        if dependencies.isEmpty {
            return ServiceValidationResult(isValid: false, errorMessage: "At least one dependency is required")
        }
        return ServiceValidationResult(isValid: true)
    }
}

/// Configurable service implementation
class ConfigurableService: ConfigurableServiceProtocol {
    var currentConfiguration: ServiceConfiguration = ServiceConfiguration()
    
    func configure(_ configuration: ServiceConfiguration) async -> ServiceConfigurationResult {
        currentConfiguration = configuration
        return ServiceConfigurationResult(success: true, error: nil)
    }
    
    func getConfiguration() async -> ServiceConfiguration {
        return currentConfiguration
    }
    
    func resetConfiguration() async -> ServiceConfigurationResult {
        currentConfiguration = ServiceConfiguration()
        return ServiceConfigurationResult(success: true, error: nil)
    }
}

// MARK: - Result Types

/// Service start result
public struct ServiceStartResult: Equatable {
    public let success: Bool
    public let error: ServiceError?
    
    public init(success: Bool, error: ServiceError?) {
        self.success = success
        self.error = error
    }
}

/// Service stop result
public struct ServiceStopResult: Equatable {
    public let success: Bool
    public let error: ServiceError?
    
    public init(success: Bool, error: ServiceError?) {
        self.success = success
        self.error = error
    }
}

/// Service restart result
public struct ServiceRestartResult: Equatable {
    public let success: Bool
    public let error: ServiceError?
    
    public init(success: Bool, error: ServiceError?) {
        self.success = success
        self.error = error
    }
}

/// Slow operation result
struct SlowOperationResult: Equatable {
    let success: Bool
    let result: String?
    let error: ServiceError?
}

/// Service configuration result
struct ServiceConfigurationResult: Equatable {
    let success: Bool
    let error: ServiceError?
}

// MARK: - Protocol Extensions

// Note: Protocol extensions for TaskManager will be added in future iterations
// when all required methods are implemented

// Note: Protocol extensions for NoteManager will be added in future iterations
// when all required methods are implemented

// Note: Protocol extensions for ProjectManager will be added in future iterations
// when all required methods are implemented

// Note: Protocol extensions for SubtaskManager, FileAttachmentManager, and TimeTrackingManager
// will be added in future iterations when all required methods are implemented
