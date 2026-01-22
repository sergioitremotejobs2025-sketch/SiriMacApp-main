import Foundation
@testable import SiriMacApp

/// Sample data factories for MCP tests
public struct MCPTestData {
    
    /// Create sample task data
    public static func makeSampleTask(
        id: String = "task-1",
        title: String = "Test Task",
        description: String? = "Test description"
    ) -> (id: String, title: String, description: String?) {
        return (id: id, title: title, description: description)
    }
    
    /// Create sample project data
    public static func makeSampleProject(
        id: String = "project-1",
        name: String = "Test Project",
        description: String? = "Test project description"
    ) -> (id: String, name: String, description: String?) {
        return (id: id, name: name, description: description)
    }
    
    /// Create sample note data
    public static func makeSampleNote(
        id: String = "note-1",
        title: String = "Test Note",
        content: String = "Test note content"
    ) -> (id: String, title: String, content: String) {
        return (id: id, title: title, content: content)
    }
    
    /// Create sample tool result
    public static func makeToolResult(
        content: [MCPContent],
        isError: Bool? = nil
    ) -> MCPToolResult {
        return MCPToolResult(content: content, isError: isError)
    }
    
    /// Create sample MCPContent
    public static func makeContent(
        type: String = "text",
        text: String? = "Sample content"
    ) -> MCPContent {
        return MCPContent(type: type, text: text)
    }
    
    /// Create sample MCPResource
    public static func makeResource(
        uri: String,
        name: String,
        description: String? = nil,
        mimeType: String? = "application/json"
    ) -> MCPResource {
        return MCPResource(
            uri: uri,
            name: name,
            description: description,
            mimeType: mimeType
        )
    }
    
    /// Create sample MCPResourceContents
    public static func makeResourceContents(
        uri: String,
        mimeType: String = "application/json",
        text: String? = nil,
        blob: String? = nil
    ) -> MCPResourceContents {
        return MCPResourceContents(
            uri: uri,
            mimeType: mimeType,
            text: text,
            blob: blob
        )
    }
    
    /// Create sample tool call response
    public static func makeToolCallResponse(
        content: [MCPContent],
        isError: Bool? = nil
    ) -> MCPToolCallResponse {
        return MCPToolCallResponse(content: content, isError: isError)
    }
}

