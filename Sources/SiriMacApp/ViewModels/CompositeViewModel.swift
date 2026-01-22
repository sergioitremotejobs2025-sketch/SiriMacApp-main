import Foundation
import SwiftUI

/// Composite ViewModel that manages multiple services through ServiceFactory
@MainActor
final class CompositeViewModel: NSObject, ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var tasks: [UserTask] = []
    @Published var notes: [Note] = []
    @Published var projects: [Project] = []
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
    
    /// Load all data from all services
    func loadAllData() async {
        isLoading = true
        showingError = false
        
        // Load all data concurrently
        await withTaskGroup(of: Void.self) { group in
            group.addTask { await self.loadTasks() }
            group.addTask { await self.loadNotes() }
            group.addTask { await self.loadProjects() }
        }
        
        self.isLoading = false
    }
    
    /// Load tasks from the service
    func loadTasks() async {
        if let taskService = await serviceFactory.createService(TaskManagerService.self) {
            let loadedTasks = await taskService.getTasksAsync()
            self.tasks = loadedTasks
        } else {
            self.errorMessage = "Failed to create task service"
            self.showingError = true
        }
    }
    
    /// Load notes from the service
    func loadNotes() async {
        if let noteService = await serviceFactory.createService(NoteManagerService.self) {
            let loadedNotes = await noteService.getNotesAsync()
            self.notes = loadedNotes
        } else {
            self.errorMessage = "Failed to create note service"
            self.showingError = true
        }
    }
    
    /// Load projects from the service
    func loadProjects() async {
        if let projectService = await serviceFactory.createService(ProjectManagerService.self) {
            let loadedProjects = await projectService.getProjectsAsync()
            self.projects = loadedProjects
        } else {
            self.errorMessage = "Failed to create project service"
            self.showingError = true
        }
    }
    
    /// Create a task with note using composite service
    func createTaskWithNote(title: String, description: String, noteContent: String, priority: TaskPriority) async -> Bool {
        if let compositeService = await serviceFactory.createCompositeService(TaskManagementService.self) {
            let (task, note) = await compositeService.createTaskWithNoteAsync(title: title, description: description, noteContent: noteContent, priority: priority)
            self.tasks.append(task)
            self.notes.append(note)
            return true
        } else {
            self.errorMessage = "Failed to create composite service"
            self.showingError = true
            return false
        }
    }
    
    /// Create a project with subtasks using composite service
    func createProjectWithSubtasks(name: String, description: String, subtaskTitles: [String]) async -> Bool {
        if let compositeService = await serviceFactory.createCompositeService(ProjectManagementService.self) {
            let (project, _) = await compositeService.createProjectWithSubtasksAsync(name: name, description: description, subtaskTitles: subtaskTitles)
            self.projects.append(project)
            return true
        } else {
            self.errorMessage = "Failed to create composite service"
            self.showingError = true
            return false
        }
    }
    
    /// Clear error state
    func clearError() {
        showingError = false
        errorMessage = ""
    }
    
    /// Refresh all data
    func refresh() async {
        await loadAllData()
    }
    
    /// Get combined statistics
    var statistics: (taskCount: Int, noteCount: Int, projectCount: Int) {
        return (tasks.count, notes.count, projects.count)
    }
    
    /// Get total item count
    var totalItemCount: Int {
        return tasks.count + notes.count + projects.count
    }
    
    /// Search across all data types
    func searchAll(query: String) -> (tasks: [UserTask], notes: [Note], projects: [Project]) {
        let matchingTasks = tasks.filter { 
            $0.title.localizedCaseInsensitiveContains(query) || 
            ($0.description?.localizedCaseInsensitiveContains(query) ?? false)
        }
        let matchingNotes = notes.filter { 
            $0.title.localizedCaseInsensitiveContains(query) || 
            $0.content.localizedCaseInsensitiveContains(query)
        }
        let matchingProjects = projects.filter { 
            $0.name.localizedCaseInsensitiveContains(query) || 
            $0.description.localizedCaseInsensitiveContains(query)
        }
        
        return (matchingTasks, matchingNotes, matchingProjects)
    }
    
    /// Get recent items across all types
    var recentItems: [(type: String, count: Int)] {
        let recentTasks = Array(tasks.sorted { $0.createdAt > $1.createdAt }.prefix(5))
        let recentNotes = Array(notes.sorted { $0.createdAt > $1.createdAt }.prefix(5))
        let recentProjects = Array(projects.sorted { $0.createdAt > $1.createdAt }.prefix(5))
        
        return [
            ("Tasks", recentTasks.count),
            ("Notes", recentNotes.count),
            ("Projects", recentProjects.count)
        ]
    }
}
