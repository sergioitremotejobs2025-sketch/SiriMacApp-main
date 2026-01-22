import Foundation
import SwiftUI

/// ViewModel for managing task list operations using ServiceFactory
@MainActor
final class TaskListViewModel: NSObject, ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var tasks: [UserTask] = []
    @Published var isLoading: Bool = false
    @Published var showingError: Bool = false
    @Published var errorMessage: String = ""
    @Published private(set) var isInitialized: Bool = false
    @Published private(set) var isVisible: Bool = false
    
    // MARK: - Dependencies
    
    let serviceFactory: ServiceFactory
    
    // MARK: - Initialization
    
    init(serviceFactory: ServiceFactory) {
        self.serviceFactory = serviceFactory
    }
    
    // MARK: - Public Methods
    
    /// Initialize lifecycle state (idempotent)
    @objc dynamic func initialize() {
        guard !isInitialized else { return }
        isInitialized = true
    }
    
    /// Mark as visible (idempotent)
    @objc dynamic func onAppear() {
        isVisible = true
    }
    
    /// Mark as not visible (idempotent)
    @objc dynamic func onDisappear() {
        isVisible = false
    }
    
    /// Dispose lifecycle state and transient data (idempotent)
    @objc dynamic func dispose() {
        isVisible = false
        isInitialized = false
    }

    // Note: Avoid mutating @MainActor state from deinit
    
    /// Load all tasks from the service
    func loadTasks() async {
        isLoading = true
        showingError = false
        
        if let taskService = await serviceFactory.createService(TaskManagerService.self) {
            let loadedTasks = await taskService.getTasksAsync()
            self.tasks = loadedTasks
            self.isLoading = false
        } else {
            self.errorMessage = "Failed to create task service"
            self.showingError = true
            self.isLoading = false
        }
    }
    
    /// Create a new task
    func createTask(title: String, description: String, priority: TaskPriority) async -> Bool {
        if let taskService = await serviceFactory.createService(TaskManagerService.self) {
            let newTask = await taskService.createTaskAsync(title: title, description: description, priority: priority)
            self.tasks.append(newTask)
            return true
        } else {
            self.errorMessage = "Failed to create task service"
            self.showingError = true
            return false
        }
    }
    
    /// Update an existing task
    func updateTask(_ task: UserTask) async -> Bool {
        if let taskService = await serviceFactory.createService(TaskManagerService.self) {
            let success = await taskService.updateTaskAsync(task)
            if success {
                if let index = self.tasks.firstIndex(where: { $0.id == task.id }) {
                    self.tasks[index] = task
                }
            }
            return success
        } else {
            self.errorMessage = "Failed to create task service"
            self.showingError = true
            return false
        }
    }
    
    /// Delete a task
    func deleteTask(_ task: UserTask) async -> Bool {
        if let taskService = await serviceFactory.createService(TaskManagerService.self) {
            let success = await taskService.deleteTaskAsync(task)
            if success {
                self.tasks.removeAll { $0.id == task.id }
            }
            return success
        } else {
            self.errorMessage = "Failed to create task service"
            self.showingError = true
            return false
        }
    }
    
    /// Clear error state
    func clearError() {
        showingError = false
        errorMessage = ""
    }
    
    /// Refresh tasks
    func refresh() async {
        await loadTasks()
    }
    
    /// Get task count
    var taskCount: Int {
        return tasks.count
    }
    
    /// Get tasks by priority
    func tasksByPriority(_ priority: TaskPriority) -> [UserTask] {
        return tasks.filter { $0.priority == priority }
    }
    
    /// Get high priority tasks
    var highPriorityTasks: [UserTask] {
        return tasksByPriority(.high)
    }
    
    /// Get medium priority tasks
    var mediumPriorityTasks: [UserTask] {
        return tasksByPriority(.medium)
    }
    
    /// Get low priority tasks
    var lowPriorityTasks: [UserTask] {
        return tasksByPriority(.low)
    }
}
