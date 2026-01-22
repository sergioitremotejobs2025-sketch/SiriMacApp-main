import Foundation
@testable import SiriMacApp

/// Helpers for creating Cursor-like test configurations and validating responses
public struct CursorTestConfiguration {
    
    /// Create default Cursor client info
    public static func makeCursorClientInfo(version: String = "1.0.0-test") -> MCPClientInfo {
        return MCPClientInfo(name: "Cursor", version: version)
    }
    
    /// Create default Cursor capabilities
    public static func makeCursorCapabilities() -> MCPClientCapabilities {
        return MCPClientCapabilities()
    }
    
    /// Create Cursor-style initialize request
    public static func makeCursorInitializeRequest(
        id: Int = 1,
        protocolVersion: String = "2024-11-05",
        clientVersion: String = "1.0.0-test"
    ) -> MCPRequest {
        let clientInfo = makeCursorClientInfo(version: clientVersion)
        let capabilities = makeCursorCapabilities()
        let initParams = MCPInitializeParams(
            protocolVersion: protocolVersion,
            capabilities: capabilities,
            clientInfo: clientInfo
        )
        
        let encoder = JSONEncoder()
        let paramsData = try! encoder.encode(initParams)
        let paramsDict = try! JSONSerialization.jsonObject(with: paramsData) as! [String: Any]
        let paramsCodable = paramsDict.mapValues { MCPAnyCodable($0) }
        
        return MCPRequest(id: id, method: "initialize", params: paramsCodable)
    }
    
    /// Validate that a response matches what Cursor expects
    public static func validateInitializeResponse(_ response: MCPResponse) throws -> MCPInitializeResult {
        guard response.error == nil else {
            throw MCPError.serverError("Initialize response has error: \(response.error?.message ?? "unknown")")
        }
        
        guard let result = response.result else {
            throw MCPError.serverError("Initialize response missing result")
        }
        
        guard let resultDict = result.value as? [String: Any] else {
            throw MCPError.serverError("Initialize response result is not a dictionary")
        }
        
        // Validate required fields
        guard resultDict["protocolVersion"] != nil else {
            throw MCPError.serverError("Initialize response missing protocolVersion")
        }
        
        guard resultDict["serverInfo"] != nil else {
            throw MCPError.serverError("Initialize response missing serverInfo")
        }
        
        guard resultDict["capabilities"] != nil else {
            throw MCPError.serverError("Initialize response missing capabilities")
        }
        
        // Decode to typed structure
        let resultData = try JSONSerialization.data(withJSONObject: resultDict)
        return try JSONDecoder().decode(MCPInitializeResult.self, from: resultData)
    }
    
    /// Validate tools/list response format
    public static func validateToolsListResponse(_ response: MCPResponse) throws -> [MCPTool] {
        guard response.error == nil else {
            throw MCPError.serverError("Tools/list response has error: \(response.error?.message ?? "unknown")")
        }
        
        guard let result = response.result else {
            throw MCPError.serverError("Tools/list response missing result")
        }
        
        guard let resultDict = result.value as? [String: Any],
              let toolsArray = resultDict["tools"] as? [[String: Any]] else {
            throw MCPError.serverError("Tools/list response missing tools array")
        }
        
        // Decode tools
        var tools: [MCPTool] = []
        for toolDict in toolsArray {
            let toolData = try JSONSerialization.data(withJSONObject: toolDict)
            let tool = try JSONDecoder().decode(MCPTool.self, from: toolData)
            tools.append(tool)
        }
        
        return tools
    }
    
    /// Validate tool call response format
    public static func validateToolCallResponse(_ response: MCPResponse) throws -> MCPToolResult {
        guard response.error == nil else {
            throw MCPError.serverError("Tool call response has error: \(response.error?.message ?? "unknown")")
        }
        
        guard let result = response.result else {
            throw MCPError.serverError("Tool call response missing result")
        }
        
        guard let resultDict = result.value as? [String: Any] else {
            throw MCPError.serverError("Tool call response result is not a dictionary")
        }
        
        guard resultDict["content"] != nil else {
            throw MCPError.serverError("Tool call response missing content")
        }
        
        let resultData = try JSONSerialization.data(withJSONObject: resultDict)
        return try JSONDecoder().decode(MCPToolResult.self, from: resultData)
    }
    
    /// Expected tool names that Cursor should discover
    public static let expectedToolNames: [String] = [
        "create_task",
        "update_task",
        "delete_task",
        "list_tasks",
        "complete_task",
        "create_project",
        "add_task_to_project",
        "get_project_stats",
        "list_projects",
        "create_note",
        "update_note",
        "search_notes",
        "list_notes",
        "summarize_text"
    ]
    
    /// Verify all expected tools are present
    public static func verifyAllToolsPresent(_ tools: [MCPTool]) -> (allPresent: Bool, missing: [String]) {
        let toolNames = Set(tools.map { $0.name })
        let expectedSet = Set(expectedToolNames)
        
        let missing = Array(expectedSet.subtracting(toolNames))
        return (missing.isEmpty, missing)
    }
    
    /// Create Cursor-style tool call request
    public static func makeCursorToolCallRequest(
        id: Int,
        toolName: String,
        arguments: [String: Any]? = nil
    ) -> MCPRequest {
        var params: [String: MCPAnyCodable] = ["name": MCPAnyCodable(toolName)]
        
        if let arguments = arguments {
            let argsCodable = arguments.mapValues { MCPAnyCodable($0) }
            params["arguments"] = MCPAnyCodable(argsCodable)
        }
        
        return MCPRequest(id: id, method: "tools/call", params: params)
    }
}

