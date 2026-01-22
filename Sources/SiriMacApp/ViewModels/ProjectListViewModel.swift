import Foundation
import SwiftUI

/// ViewModel for managing project list operations using ServiceFactory
@MainActor
final class ProjectListViewModel: NSObject, ObservableObject {
    
    // MARK: - Published Properties
    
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
    
    /// Load all projects from the service
    func loadProjects() async {
        isLoading = true
        showingError = false
        
        if let projectService = await serviceFactory.createService(ProjectManagerService.self) {
            let loadedProjects = await projectService.getProjectsAsync()
            self.projects = loadedProjects
            self.isLoading = false
        } else {
            self.errorMessage = "Failed to create project service"
            self.showingError = true
            self.isLoading = false
        }
    }
    
    /// Create a new project
    func createProject(name: String, description: String) async -> Bool {
        if let projectService = await serviceFactory.createService(ProjectManagerService.self) {
            let newProject = await projectService.createProjectAsync(name: name, description: description)
            self.projects.append(newProject)
            return true
        } else {
            self.errorMessage = "Failed to create project service"
            self.showingError = true
            return false
        }
    }
    
    /// Clear error state
    func clearError() {
        showingError = false
        errorMessage = ""
    }
    
    /// Refresh projects
    func refresh() async {
        await loadProjects()
    }
    
    /// Get project count
    var projectCount: Int {
        return projects.count
    }
    
    /// Search projects by name
    func searchProjects(by name: String) -> [Project] {
        if name.isEmpty {
            return projects
        }
        return projects.filter { $0.name.localizedCaseInsensitiveContains(name) }
    }
    
    /// Search projects by description
    func searchProjectsByDescription(_ description: String) -> [Project] {
        if description.isEmpty {
            return projects
        }
        return projects.filter { $0.description.localizedCaseInsensitiveContains(description) }
    }
    
    /// Get projects sorted by creation date
    var projectsSortedByDate: [Project] {
        return projects.sorted { $0.createdAt > $1.createdAt }
    }
    
    /// Get projects sorted by name
    var projectsSortedByName: [Project] {
        return projects.sorted { $0.name.localizedCaseInsensitiveCompare($1.name) == .orderedAscending }
    }
    
    /// Get recent projects (last 10)
    var recentProjects: [Project] {
        return Array(projectsSortedByDate.prefix(10))
    }
    
    /// Get active projects
    var activeProjects: [Project] {
        return projects.filter { !$0.isArchived }
    }
    
    /// Get archived projects
    var archivedProjects: [Project] {
        return projects.filter { $0.isArchived }
    }
}
