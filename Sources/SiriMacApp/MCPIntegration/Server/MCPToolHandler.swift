import Foundation

/// Protocol for MCP tool handlers
public protocol MCPToolHandlerProtocol: AnyObject {
    func handleToolCall(name: String, arguments: MCPAnyCodable?) async throws -> MCPToolCallResponse
}

/// Main tool handler for SiriMacApp
@MainActor
public final class SiriMacAppToolHandler: MCPToolHandlerProtocol {
    
    private let taskManager: TaskManager
    private let projectManager: ProjectManager
    private let noteManager: NoteManager
    private let aiManager: AIManager
    
    internal init(taskManager: TaskManager,
                projectManager: ProjectManager,
                noteManager: NoteManager,
                aiManager: AIManager) {
        self.taskManager = taskManager
        self.projectManager = projectManager
        self.noteManager = noteManager
        self.aiManager = aiManager
    }
    
    public func handleToolCall(name: String, arguments: MCPAnyCodable?) async throws -> MCPToolCallResponse {
        // Parse arguments from MCPAnyCodable
        let params = try parseArguments(arguments)
        
        switch name {
        // Task operations
        case "create_task":
            return try await handleCreateTask(params)
        case "update_task":
            return try await handleUpdateTask(params)
        case "delete_task":
            return try await handleDeleteTask(params)
        case "list_tasks":
            return try await handleListTasks(params)
        case "complete_task":
            return try await handleCompleteTask(params)
            
        // Project operations
        case "create_project":
            return try await handleCreateProject(params)
        case "add_task_to_project":
            return try await handleAddTaskToProject(params)
        case "get_project_stats":
            return try await handleGetProjectStats(params)
        case "list_projects":
            return try await handleListProjects(params)
            
        // Note operations
        case "create_note":
            return try await handleCreateNote(params)
        case "update_note":
            return try await handleUpdateNote(params)
        case "search_notes":
            return try await handleSearchNotes(params)
        case "list_notes":
            return try await handleListNotes(params)
            
        // AI operations
        case "summarize_text":
            return try await handleSummarizeText(params)
            
        default:
            throw MCPError.toolNotFound("Unknown tool: \(name)")
        }
    }
    
    // MARK: - Helper Methods
    
    private func parseArguments(_ arguments: MCPAnyCodable?) throws -> [String: Any] {
        guard let arguments = arguments else {
            return [:]
        }
        
        // Convert MCPAnyCodable to dictionary
        if let dict = arguments.value as? [String: MCPAnyCodable] {
            return dict.mapValues { $0.value }
        }
        
        return [:]
    }
    
    private func getString(_ params: [String: Any], key: String) throws -> String {
        guard let value = params[key] as? String else {
            throw MCPError.invalidParameters("Missing or invalid string parameter: \(key)")
        }
        return value
    }
    
    private func getOptionalString(_ params: [String: Any], key: String) -> String? {
        return params[key] as? String
    }
    
    private func getTaskPriority(_ params: [String: Any], key: String) -> TaskPriority {
        if let priorityString = params[key] as? String {
            return TaskPriority(rawValue: priorityString) ?? .medium
        }
        return .medium
    }
    
    private func getBool(_ params: [String: Any], key: String, defaultValue: Bool = false) -> Bool {
        return params[key] as? Bool ?? defaultValue
    }
    
    // MARK: - Task Handlers
    
    private func handleCreateTask(_ params: [String: Any]) async throws -> MCPToolCallResponse {
        let title = try getString(params, key: "title")
        let description = getOptionalString(params, key: "description")
        let priority = getTaskPriority(params, key: "priority")
        
        let task = taskManager.createTask(title: title, description: description, priority: priority)
        
        let encoder = JSONEncoder()
        let jsonData = try encoder.encode(task)
        let jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"
        
        return MCPToolCallResponse(
            content: [MCPContent(type: "text", text: jsonString)],
            isError: nil
        )
    }
    
    private func handleUpdateTask(_ params: [String: Any]) async throws -> MCPToolCallResponse {
        let id = try getString(params, key: "id")
        
        // Find task
        guard let taskIndex = taskManager.tasks.firstIndex(where: { $0.id == id }) else {
            throw MCPError.resourceNotFound("Task not found: \(id)")
        }
        
        let currentTask = taskManager.tasks[taskIndex]
        
        // Update task
        var updatedTask = currentTask
        
        if let title = params["title"] as? String {
            updatedTask = UserTask(
                id: currentTask.id,
                title: title,
                description: currentTask.description,
                priority: currentTask.priority,
                createdAt: currentTask.createdAt,
                isCompleted: currentTask.isCompleted
            )
        }
        
        if let description = params["description"] as? String {
            updatedTask = UserTask(
                id: updatedTask.id,
                title: updatedTask.title,
                description: description,
                priority: updatedTask.priority,
                createdAt: updatedTask.createdAt,
                isCompleted: updatedTask.isCompleted
            )
        }
        
        if let priorityString = params["priority"] as? String,
           let priority = TaskPriority(rawValue: priorityString) {
            updatedTask = UserTask(
                id: updatedTask.id,
                title: updatedTask.title,
                description: updatedTask.description,
                priority: priority,
                createdAt: updatedTask.createdAt,
                isCompleted: updatedTask.isCompleted
            )
        }
        
        if let isCompleted = params["isCompleted"] as? Bool {
            updatedTask = UserTask(
                id: updatedTask.id,
                title: updatedTask.title,
                description: updatedTask.description,
                priority: updatedTask.priority,
                createdAt: updatedTask.createdAt,
                isCompleted: isCompleted
            )
        }
        
        // Save to manager
        taskManager.tasks[taskIndex] = updatedTask
        taskManager.saveTasks()
        
        let encoder = JSONEncoder()
        let jsonData = try encoder.encode(updatedTask)
        let jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"
        
        return MCPToolCallResponse(
            content: [MCPContent(type: "text", text: jsonString)],
            isError: nil
        )
    }
    
    private func handleDeleteTask(_ params: [String: Any]) async throws -> MCPToolCallResponse {
        let id = try getString(params, key: "id")
        
        guard let task = taskManager.tasks.first(where: { $0.id == id }) else {
            throw MCPError.resourceNotFound("Task not found: \(id)")
        }
        
        taskManager.deleteTask(task)
        
        return MCPToolCallResponse(
            content: [MCPContent(type: "text", text: "{\"success\": true}")],
            isError: nil
        )
    }
    
    private func handleListTasks(_ params: [String: Any]) async throws -> MCPToolCallResponse {
        let includeCompleted = getBool(params, key: "includeCompleted", defaultValue: true)
        
        let tasks = includeCompleted ? taskManager.tasks : taskManager.tasks.filter { !$0.isCompleted }
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        let jsonData = try encoder.encode(tasks)
        let jsonString = String(data: jsonData, encoding: .utf8) ?? "[]"
        
        return MCPToolCallResponse(
            content: [MCPContent(type: "text", text: jsonString)],
            isError: nil
        )
    }
    
    private func handleCompleteTask(_ params: [String: Any]) async throws -> MCPToolCallResponse {
        let id = try getString(params, key: "id")
        
        guard let task = taskManager.completeTask(id: id) else {
            throw MCPError.resourceNotFound("Task not found: \(id)")
        }
        
        let encoder = JSONEncoder()
        let jsonData = try encoder.encode(task)
        let jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"
        
        return MCPToolCallResponse(
            content: [MCPContent(type: "text", text: jsonString)],
            isError: nil
        )
    }
    
    // MARK: - Project Handlers
    
    private func handleCreateProject(_ params: [String: Any]) async throws -> MCPToolCallResponse {
        let name = try getString(params, key: "name")
        let description = getOptionalString(params, key: "description") ?? ""
        
        let project = projectManager.createProject(name: name, description: description)
        
        let encoder = JSONEncoder()
        let jsonData = try encoder.encode(project)
        let jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"
        
        return MCPToolCallResponse(
            content: [MCPContent(type: "text", text: jsonString)],
            isError: nil
        )
    }
    
    private func handleAddTaskToProject(_ params: [String: Any]) async throws -> MCPToolCallResponse {
        let projectId = try getString(params, key: "projectId")
        let taskId = try getString(params, key: "taskId")
        
        guard let project = projectManager.projects.first(where: { $0.id == projectId }) else {
            throw MCPError.resourceNotFound("Project not found: \(projectId)")
        }
        
        guard let task = taskManager.tasks.first(where: { $0.id == taskId }) else {
            throw MCPError.resourceNotFound("Task not found: \(taskId)")
        }
        
        projectManager.addTaskToProject(task, project: project)
        
        return MCPToolCallResponse(
            content: [MCPContent(type: "text", text: "{\"success\": true}")],
            isError: nil
        )
    }
    
    private func handleGetProjectStats(_ params: [String: Any]) async throws -> MCPToolCallResponse {
        let projectId = try getString(params, key: "projectId")
        
        guard let project = projectManager.projects.first(where: { $0.id == projectId }) else {
            throw MCPError.resourceNotFound("Project not found: \(projectId)")
        }
        
        let stats = projectManager.getProjectStatistics(project)
        
        let encoder = JSONEncoder()
        let jsonData = try encoder.encode(stats)
        let jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"
        
        return MCPToolCallResponse(
            content: [MCPContent(type: "text", text: jsonString)],
            isError: nil
        )
    }
    
    private func handleListProjects(_ params: [String: Any]) async throws -> MCPToolCallResponse {
        let includeArchived = getBool(params, key: "includeArchived", defaultValue: false)
        
        let projects = includeArchived ? projectManager.projects : projectManager.getActiveProjects()
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        let jsonData = try encoder.encode(projects)
        let jsonString = String(data: jsonData, encoding: .utf8) ?? "[]"
        
        return MCPToolCallResponse(
            content: [MCPContent(type: "text", text: jsonString)],
            isError: nil
        )
    }
    
    // MARK: - Note Handlers
    
    private func handleCreateNote(_ params: [String: Any]) async throws -> MCPToolCallResponse {
        let title = try getString(params, key: "title")
        let content = try getString(params, key: "content")
        
        noteManager.createNote(title: title, content: content)
        
        // Find the created note
        guard let note = noteManager.notes.last else {
            throw MCPError.serverError("Failed to create note")
        }
        
        let encoder = JSONEncoder()
        let jsonData = try encoder.encode(note)
        let jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"
        
        return MCPToolCallResponse(
            content: [MCPContent(type: "text", text: jsonString)],
            isError: nil
        )
    }
    
    private func handleUpdateNote(_ params: [String: Any]) async throws -> MCPToolCallResponse {
        let id = try getString(params, key: "id")
        let title = getOptionalString(params, key: "title")
        let content = getOptionalString(params, key: "content")
        
        guard let note = await noteManager.getNoteById(id) else {
            throw MCPError.resourceNotFound("Note not found: \(id)")
        }
        
        let updated = await noteManager.updateNote(
            id: id,
            title: title ?? note.title,
            content: content ?? note.content
        )
        
        guard updated else {
            throw MCPError.serverError("Failed to update note")
        }
        
        return MCPToolCallResponse(
            content: [MCPContent(type: "text", text: "{\"success\": true}")],
            isError: nil
        )
    }
    
    private func handleSearchNotes(_ params: [String: Any]) async throws -> MCPToolCallResponse {
        let query = try getString(params, key: "query")
        
        let results = noteManager.searchNotes(query: query)
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        let jsonData = try encoder.encode(results)
        let jsonString = String(data: jsonData, encoding: .utf8) ?? "[]"
        
        return MCPToolCallResponse(
            content: [MCPContent(type: "text", text: jsonString)],
            isError: nil
        )
    }
    
    private func handleListNotes(_ params: [String: Any]) async throws -> MCPToolCallResponse {
        let allNotes = noteManager.notes
        
        let encoder = JSONEncoder()
        encoder.outputFormatting = .prettyPrinted
        let jsonData = try encoder.encode(allNotes)
        let jsonString = String(data: jsonData, encoding: .utf8) ?? "[]"
        
        return MCPToolCallResponse(
            content: [MCPContent(type: "text", text: jsonString)],
            isError: nil
        )
    }
    
    // MARK: - AI Handlers
    
    private func handleSummarizeText(_ params: [String: Any]) async throws -> MCPToolCallResponse {
        let text = try getString(params, key: "text")
        
        let summary = try await aiManager.summarizeText(text)
        
        let result = ["summary": summary]
        let jsonData = try JSONSerialization.data(withJSONObject: result, options: .prettyPrinted)
        let jsonString = String(data: jsonData, encoding: .utf8) ?? "{}"
        
        return MCPToolCallResponse(
            content: [MCPContent(type: "text", text: jsonString)],
            isError: nil
        )
    }
}

