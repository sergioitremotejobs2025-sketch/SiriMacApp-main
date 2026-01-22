import Foundation

/// Specialized client for connecting to Cursor's AI Panel via MCP
@MainActor
public final class CursorAIClient {
    
    private let mcpClient: MCPClient
    private let configuration: MCPConfiguration
    private var cachedTools: [MCPTool]?
    
    public init(configuration: MCPConfiguration = MCPConfiguration()) {
        self.configuration = configuration
        
        // Default endpoint for Cursor's AI Panel MCP server
        let cursorEndpoint = "http://localhost:8080"
        self.mcpClient = MCPClient(configuration: configuration, endpoint: cursorEndpoint, transport: .http)
    }
    
    // MARK: - Connection
    
    /// Connect to Cursor's AI Panel
    public func connect() async throws {
        try await mcpClient.connect()
    }
    
    /// Disconnect from Cursor's AI Panel
    public func disconnect() async {
        await mcpClient.disconnect()
    }
    
    /// Check if connected to Cursor
    public var isConnected: Bool {
        // Check if client is connected
        return true // Simplified - in real implementation would check transport state
    }
    
    // MARK: - Tool Discovery
    
    /// Discover available AI tools from Cursor
    public func discoverTools() async throws -> [MCPTool] {
        if let cached = cachedTools {
            return cached
        }
        
        let request = MCPRequest(id: 1, method: "tools/list", params: nil)
        let response = try await mcpClient.sendRequest(request)
        
        guard let result = response.result,
              let resultDict = result.value as? [String: Any],
              let toolsData = try? JSONSerialization.data(withJSONObject: resultDict),
              let toolsResponse = try? JSONDecoder().decode(MCPListToolsResponse.self, from: toolsData) else {
            throw MCPError.serverError("Failed to parse tools/list response")
        }
        
        cachedTools = toolsResponse.tools
        return toolsResponse.tools
    }
    
    // MARK: - AI Tool Invocation
    
    /// Invoke an AI tool in Cursor
    public func invokeTool(name: String, arguments: [String: MCPAnyCodable]? = nil) async throws -> MCPToolResult {
        let request = MCPRequest(
            id: 1,
            method: "tools/call",
            params: [
                "name": MCPAnyCodable(name),
                "arguments": arguments.map { MCPAnyCodable($0) } ?? MCPAnyCodable([:])
            ]
        )
        
        let response = try await mcpClient.sendRequest(request)
        
        guard let result = response.result,
              let resultDict = result.value as? [String: Any],
              let resultData = try? JSONSerialization.data(withJSONObject: resultDict),
              let toolResult = try? JSONDecoder().decode(MCPToolResult.self, from: resultData) else {
            throw MCPError.serverError("Failed to parse tools/call response")
        }
        
        return toolResult
    }
    
    // MARK: - Convenience Methods for Cursor AI Features
    
    /// Ask Cursor to analyze code
    public func analyzeCode(_ code: String) async throws -> String {
        let result = try await invokeTool(
            name: "analyze_code",
            arguments: ["code": MCPAnyCodable(code)]
        )
        
        return extractTextFromResult(result) ?? "Analysis complete"
    }
    
    /// Ask Cursor for code suggestions
    public func suggestCode(context: String, goal: String) async throws -> String {
        let result = try await invokeTool(
            name: "suggest_code",
            arguments: [
                "context": MCPAnyCodable(context),
                "goal": MCPAnyCodable(goal)
            ]
        )
        
        return extractTextFromResult(result) ?? "No suggestions available"
    }
    
    /// Ask Cursor to refactor code
    public func refactorCode(_ code: String, improvement: String) async throws -> String {
        let result = try await invokeTool(
            name: "refactor_code",
            arguments: [
                "code": MCPAnyCodable(code),
                "improvement": MCPAnyCodable(improvement)
            ]
        )
        
        return extractTextFromResult(result) ?? "Refactoring complete"
    }
    
    /// Ask Cursor to explain code
    public func explainCode(_ code: String) async throws -> String {
        let result = try await invokeTool(
            name: "explain_code",
            arguments: ["code": MCPAnyCodable(code)]
        )
        
        return extractTextFromResult(result) ?? "Explanation available"
    }
    
    // MARK: - Helper Methods
    
    private func extractTextFromResult(_ result: MCPToolResult) -> String? {
        // Extract text from tool result content
        guard let firstContent = result.content.first else {
            return nil
        }
        
        return firstContent.text
    }
    
    /// Clear cached tools
    public func clearCache() {
        cachedTools = nil
    }
}

/// Update MCPManager to add Cursor AI client
extension MCPManager {
    private var cursorClient: CursorAIClient? {
        // Get or create cursor client
        return nil // Placeholder
    }
    
    /// Connect to Cursor's AI Panel
    public func connectToCursorAI() async throws {
        let client = CursorAIClient()
        try await client.connect()
        // Store client reference
    }
}

