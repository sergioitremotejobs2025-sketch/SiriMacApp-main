import Foundation

/// MCP Tool definition
public struct MCPTool: Codable, Identifiable, Equatable {
    public let name: String
    public let description: String?
    public let inputSchema: MCPToolInputSchema
    
    public var id: String { name }
    
    public init(name: String, description: String? = nil, inputSchema: MCPToolInputSchema) {
        self.name = name
        self.description = description
        self.inputSchema = inputSchema
    }
}

/// Tool input schema following JSON Schema format
public struct MCPToolInputSchema: Codable, Equatable {
    public let type: String
    public let properties: [String: MCPToolProperty]?
    public let required: [String]?
    
    public init(type: String, properties: [String: MCPToolProperty]? = nil, required: [String]? = nil) {
        self.type = type
        self.properties = properties
        self.required = required
    }
}

/// Tool property definition
public struct MCPToolProperty: Codable, Equatable {
    public let type: String
    public let description: String?
    public let enumValues: [String]?
    
    enum CodingKeys: String, CodingKey {
        case type
        case description
        case enumValues = "enum"
    }
    
    public init(type: String, description: String? = nil, enumValues: [String]? = nil) {
        self.type = type
        self.description = description
        self.enumValues = enumValues
    }
}

/// Tool call request parameters
public struct MCPToolCallParams: Codable {
    public let name: String
    public let arguments: MCPAnyCodable?
    
    public init(name: String, arguments: MCPAnyCodable? = nil) {
        self.name = name
        self.arguments = arguments
    }
}

/// Tool call response
public struct MCPToolCallResponse: Codable {
    public let content: [MCPContent]
    public let isError: Bool?
    
    public init(content: [MCPContent], isError: Bool? = nil) {
        self.content = content
        self.isError = isError
    }
}

/// List tools request parameters
public struct MCPListToolsParams: Codable {
    public init() {}
}

/// List tools response
public struct MCPListToolsResponse: Codable {
    public let tools: [MCPTool]
    
    public init(tools: [MCPTool]) {
        self.tools = tools
    }
}

/// Tool definitions for SiriMacApp features
public struct MCPToolDefinitions {
    
    // MARK: - Task Tools
    
    static func createTaskTool() -> MCPTool {
        return MCPTool(
            name: "create_task",
            description: "Create a new task in SiriMacApp",
            inputSchema: MCPToolInputSchema(
                type: "object",
                properties: [
                    "title": MCPToolProperty(type: "string", description: "Task title"),
                    "description": MCPToolProperty(type: "string", description: "Task description (optional)"),
                    "priority": MCPToolProperty(
                        type: "string",
                        description: "Task priority",
                        enumValues: ["low", "medium", "high"]
                    )
                ],
                required: ["title"]
            )
        )
    }
    
    static func updateTaskTool() -> MCPTool {
        return MCPTool(
            name: "update_task",
            description: "Update an existing task",
            inputSchema: MCPToolInputSchema(
                type: "object",
                properties: [
                    "id": MCPToolProperty(type: "string", description: "Task ID"),
                    "title": MCPToolProperty(type: "string", description: "Updated title"),
                    "description": MCPToolProperty(type: "string", description: "Updated description"),
                    "priority": MCPToolProperty(
                        type: "string",
                        description: "Updated priority",
                        enumValues: ["low", "medium", "high"]
                    ),
                    "isCompleted": MCPToolProperty(type: "boolean", description: "Completion status")
                ],
                required: ["id"]
            )
        )
    }
    
    static func deleteTaskTool() -> MCPTool {
        return MCPTool(
            name: "delete_task",
            description: "Delete a task by ID",
            inputSchema: MCPToolInputSchema(
                type: "object",
                properties: [
                    "id": MCPToolProperty(type: "string", description: "Task ID to delete")
                ],
                required: ["id"]
            )
        )
    }
    
    static func listTasksTool() -> MCPTool {
        return MCPTool(
            name: "list_tasks",
            description: "List all tasks",
            inputSchema: MCPToolInputSchema(
                type: "object",
                properties: [
                    "includeCompleted": MCPToolProperty(type: "boolean", description: "Include completed tasks")
                ],
                required: []
            )
        )
    }
    
    static func completeTaskTool() -> MCPTool {
        return MCPTool(
            name: "complete_task",
            description: "Mark a task as completed",
            inputSchema: MCPToolInputSchema(
                type: "object",
                properties: [
                    "id": MCPToolProperty(type: "string", description: "Task ID to complete")
                ],
                required: ["id"]
            )
        )
    }
    
    // MARK: - Project Tools
    
    static func createProjectTool() -> MCPTool {
        return MCPTool(
            name: "create_project",
            description: "Create a new project",
            inputSchema: MCPToolInputSchema(
                type: "object",
                properties: [
                    "name": MCPToolProperty(type: "string", description: "Project name"),
                    "description": MCPToolProperty(type: "string", description: "Project description")
                ],
                required: ["name"]
            )
        )
    }
    
    static func addTaskToProjectTool() -> MCPTool {
        return MCPTool(
            name: "add_task_to_project",
            description: "Add a task to a project",
            inputSchema: MCPToolInputSchema(
                type: "object",
                properties: [
                    "projectId": MCPToolProperty(type: "string", description: "Project ID"),
                    "taskId": MCPToolProperty(type: "string", description: "Task ID")
                ],
                required: ["projectId", "taskId"]
            )
        )
    }
    
    static func getProjectStatsTool() -> MCPTool {
        return MCPTool(
            name: "get_project_stats",
            description: "Get statistics for a project",
            inputSchema: MCPToolInputSchema(
                type: "object",
                properties: [
                    "projectId": MCPToolProperty(type: "string", description: "Project ID")
                ],
                required: ["projectId"]
            )
        )
    }
    
    static func listProjectsTool() -> MCPTool {
        return MCPTool(
            name: "list_projects",
            description: "List all projects",
            inputSchema: MCPToolInputSchema(
                type: "object",
                properties: [
                    "includeArchived": MCPToolProperty(type: "boolean", description: "Include archived projects")
                ],
                required: []
            )
        )
    }
    
    // MARK: - Note Tools
    
    static func createNoteTool() -> MCPTool {
        return MCPTool(
            name: "create_note",
            description: "Create a new note",
            inputSchema: MCPToolInputSchema(
                type: "object",
                properties: [
                    "title": MCPToolProperty(type: "string", description: "Note title"),
                    "content": MCPToolProperty(type: "string", description: "Note content")
                ],
                required: ["title", "content"]
            )
        )
    }
    
    static func updateNoteTool() -> MCPTool {
        return MCPTool(
            name: "update_note",
            description: "Update an existing note",
            inputSchema: MCPToolInputSchema(
                type: "object",
                properties: [
                    "id": MCPToolProperty(type: "string", description: "Note ID"),
                    "title": MCPToolProperty(type: "string", description: "Updated title"),
                    "content": MCPToolProperty(type: "string", description: "Updated content")
                ],
                required: ["id"]
            )
        )
    }
    
    static func searchNotesTool() -> MCPTool {
        return MCPTool(
            name: "search_notes",
            description: "Search notes by keyword",
            inputSchema: MCPToolInputSchema(
                type: "object",
                properties: [
                    "query": MCPToolProperty(type: "string", description: "Search query")
                ],
                required: ["query"]
            )
        )
    }
    
    static func listNotesTool() -> MCPTool {
        return MCPTool(
            name: "list_notes",
            description: "List all notes",
            inputSchema: MCPToolInputSchema(
                type: "object",
                properties: [:],
                required: []
            )
        )
    }
    
    // MARK: - AI Tools
    
    static func summarizeTextTool() -> MCPTool {
        return MCPTool(
            name: "summarize_text",
            description: "Summarize text using AI",
            inputSchema: MCPToolInputSchema(
                type: "object",
                properties: [
                    "text": MCPToolProperty(type: "string", description: "Text to summarize")
                ],
                required: ["text"]
            )
        )
    }
    
    /// Get all available tool definitions
    public static func allTools() -> [MCPTool] {
        return [
            // Task tools
            createTaskTool(),
            updateTaskTool(),
            deleteTaskTool(),
            listTasksTool(),
            completeTaskTool(),
            
            // Project tools
            createProjectTool(),
            addTaskToProjectTool(),
            getProjectStatsTool(),
            listProjectsTool(),
            
            // Note tools
            createNoteTool(),
            updateNoteTool(),
            searchNotesTool(),
            listNotesTool(),
            
            // AI tools
            summarizeTextTool()
        ]
    }
}

