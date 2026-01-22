import Foundation

/// Protocol for MCP resource providers
public protocol MCPResourceProvider: AnyObject {
    /// List available resources
    func listResources() async -> [MCPResource]
    
    /// Read resource contents
    func readResource(uri: String) async -> MCPResourceContents?
}

/// Main resource provider for SiriMacApp
@MainActor
public final class SiriMacAppResourceProvider: MCPResourceProvider {
    
    private let taskManager: any MCPTaskCountingService & TaskReaderService
    private let projectManager: (any MCPProjectCountingService)?
    private let noteManager: (any MCPNoteCountingService)?
    
    // Reusable encoder for better performance
    private let jsonEncoder: JSONEncoder = {
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        return encoder
    }()
    
    internal init(taskManager: any MCPTaskCountingService & TaskReaderService,
                projectManager: (any MCPProjectCountingService)? = nil,
                noteManager: (any MCPNoteCountingService)? = nil) {
        self.taskManager = taskManager
        self.projectManager = projectManager
        self.noteManager = noteManager
    }
    
    public func listResources() async -> [MCPResource] {
        var resources: [MCPResource] = []
        
        // Add task resources
        let tasks = await taskManager.getTasksAsync()
        for task in tasks {
            resources.append(MCPResource(
                uri: MCPResourceBuilder.taskURI(id: task.id),
                name: task.title,
                description: task.description,
                mimeType: "application/json"
            ))
        }
        
        // Add project resources if available
        if let projectManager = projectManager {
            let projects = await projectManager.getProjectsAsync()
            for project in projects {
                resources.append(MCPResource(
                    uri: MCPResourceBuilder.projectURI(id: project.id),
                    name: project.name,
                    description: project.description,
                    mimeType: "application/json"
                ))
            }
        }
        
        // Add note resources if available
        if let noteManager = noteManager {
            let notes = await noteManager.getNotesAsync()
            for note in notes {
                resources.append(MCPResource(
                    uri: MCPResourceBuilder.noteURI(id: note.id),
                    name: note.title,
                    description: String(note.content.prefix(100)),
                    mimeType: "text/plain"
                ))
            }
        }
        
        return resources
    }
    
    public func readResource(uri: String) async -> MCPResourceContents? {
        // Validate URI is not empty
        guard !uri.isEmpty else {
            print("[MCPResourceProvider] Empty URI provided")
            return nil
        }
        
        guard let (type, id) = MCPResourceBuilder.parseURI(uri) else {
            print("[MCPResourceProvider] Invalid URI format: \(uri)")
            return nil
        }
        
        // Validate ID is not empty
        guard !id.isEmpty else {
            print("[MCPResourceProvider] Empty resource ID in URI: \(uri)")
            return nil
        }
        
        switch type {
        case .task:
            return await readTaskResource(id: id)
        case .project:
            return await readProjectResource(id: id)
        case .note:
            return await readNoteResource(id: id)
        }
    }
    
    private func readTaskResource(id: String) async -> MCPResourceContents? {
        let tasks = await taskManager.getTasksAsync()
        guard let task = tasks.first(where: { $0.id == id }) else {
            print("[MCPResourceProvider] Task not found: \(id)")
            return nil
        }
        
        guard let jsonData = try? jsonEncoder.encode(task),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            print("[MCPResourceProvider] Failed to encode task: \(id)")
            return nil
        }
        
        return MCPResourceContents(
            uri: MCPResourceBuilder.taskURI(id: id),
            mimeType: "application/json",
            text: jsonString
        )
    }
    
    private func readProjectResource(id: String) async -> MCPResourceContents? {
        guard let projectManager = projectManager else {
            print("[MCPResourceProvider] Project manager not available")
            return nil
        }
        
        let projects = await projectManager.getProjectsAsync()
        guard let project = projects.first(where: { $0.id == id }) else {
            print("[MCPResourceProvider] Project not found: \(id)")
            return nil
        }
        
        guard let jsonData = try? jsonEncoder.encode(project),
              let jsonString = String(data: jsonData, encoding: .utf8) else {
            print("[MCPResourceProvider] Failed to encode project: \(id)")
            return nil
        }
        
        return MCPResourceContents(
            uri: MCPResourceBuilder.projectURI(id: id),
            mimeType: "application/json",
            text: jsonString
        )
    }
    
    private func readNoteResource(id: String) async -> MCPResourceContents? {
        guard let noteManager = noteManager else {
            print("[MCPResourceProvider] Note manager not available")
            return nil
        }
        
        let notes = await noteManager.getNotesAsync()
        guard let note = notes.first(where: { $0.id == id }) else {
            print("[MCPResourceProvider] Note not found: \(id)")
            return nil
        }
        
        return MCPResourceContents(
            uri: MCPResourceBuilder.noteURI(id: id),
            mimeType: "text/plain",
            text: note.content
        )
    }
}

/// Protocol extensions for managers to support resource provider
internal protocol MCPTaskCountingService {
    func getTasksAsync() async -> [UserTask]
}

internal protocol MCPProjectCountingService {
    func getProjectsAsync() async -> [Project]
}

internal protocol MCPNoteCountingService {
    func getNotesAsync() async -> [Note]
}

