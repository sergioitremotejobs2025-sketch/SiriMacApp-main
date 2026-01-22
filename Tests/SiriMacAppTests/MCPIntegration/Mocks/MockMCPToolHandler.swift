import Foundation
@testable import SiriMacApp

/// Mock MCP Tool Handler for testing
@MainActor
public final class MockMCPToolHandler: MCPToolHandlerProtocol {
    
    public var toolCallResponses: [String: MCPToolCallResponse] = [:]
    public var toolCallErrors: [String: Error] = [:]
    public var toolCallCount: [String: Int] = [:]
    public var toolCallArguments: [String: [MCPAnyCodable?]] = [:]
    
    public init() {}
    
    public func handleToolCall(name: String, arguments: MCPAnyCodable?) async throws -> MCPToolCallResponse {
        // Track call
        toolCallCount[name, default: 0] += 1
        toolCallArguments[name, default: []].append(arguments)
        
        // Check for error
        if let error = toolCallErrors[name] {
            throw error
        }
        
        // Return response if configured
        if let response = toolCallResponses[name] {
            return response
        }
        
        // Default success response
        let content = MCPContent(type: "text", text: "Mock response for \(name)")
        return MCPToolCallResponse(content: [content], isError: nil)
    }
    
    public func setResponse(for toolName: String, response: MCPToolCallResponse) {
        toolCallResponses[toolName] = response
    }
    
    public func setError(for toolName: String, error: Error) {
        toolCallErrors[toolName] = error
    }
    
    public func reset() {
        toolCallResponses.removeAll()
        toolCallErrors.removeAll()
        toolCallCount.removeAll()
        toolCallArguments.removeAll()
    }
}

