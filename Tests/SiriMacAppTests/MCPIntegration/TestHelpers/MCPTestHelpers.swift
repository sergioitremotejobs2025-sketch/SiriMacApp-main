import Foundation
import XCTest
@testable import SiriMacApp

/// Helper functions for MCP tests
public struct MCPTestHelpers {
    
    /// Create a test MCPRequest
    public static func makeRequest(
        id: Int = 1,
        method: String = "initialize",
        params: [String: MCPAnyCodable]? = nil
    ) -> MCPRequest {
        return MCPRequest(id: id, method: method, params: params)
    }
    
    /// Create an initialize request
    public static func makeInitializeRequest(
        id: Int = 1,
        protocolVersion: String = "2024-11-05",
        clientName: String = "TestClient",
        clientVersion: String = "1.0.0"
    ) -> MCPRequest {
        let clientInfo = MCPClientInfo(name: clientName, version: clientVersion)
        let capabilities = MCPClientCapabilities()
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
    
    /// Create a test MCPResponse
    public static func makeResponse(
        id: Int = 1,
        result: MCPAnyCodable? = nil,
        error: MCPErrorResponse? = nil
    ) -> MCPResponse {
        return MCPResponse(id: id, result: result, error: error)
    }
    
    /// Create an initialize response
    public static func makeInitializeResponse(
        id: Int = 1,
        protocolVersion: String = "2024-11-05"
    ) -> MCPResponse {
        let serverInfo = MCPServerInfo(name: "TestServer", version: "1.0")
        let capabilities = MCPServerCapabilities()
        let initResult = MCPInitializeResult(
            protocolVersion: protocolVersion,
            capabilities: capabilities,
            serverInfo: serverInfo
        )
        
        let encoder = JSONEncoder()
        let resultData = try! encoder.encode(initResult)
        let resultDict = try! JSONSerialization.jsonObject(with: resultData) as! [String: Any]
        let resultCodable = MCPAnyCodable(resultDict)
        
        return MCPResponse(id: id, result: resultCodable)
    }
    
    /// Create a test MCPNotification
    public static func makeNotification(
        method: String = "initialized",
        params: [String: MCPAnyCodable]? = nil
    ) -> MCPNotification {
        return MCPNotification(method: method, params: params)
    }
    
    /// Create a tools/list request
    public static func makeListToolsRequest(id: Int = 2) -> MCPRequest {
        return MCPRequest(id: id, method: "tools/list", params: nil)
    }
    
    /// Create a resources/list request
    public static func makeListResourcesRequest(id: Int = 3) -> MCPRequest {
        return MCPRequest(id: id, method: "resources/list", params: nil)
    }
    
    /// Create a tools/call request
    public static func makeCallToolRequest(
        id: Int = 4,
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
    
    /// Create a resources/read request
    public static func makeReadResourceRequest(
        id: Int = 5,
        uri: String
    ) -> MCPRequest {
        let params: [String: MCPAnyCodable] = ["uri": MCPAnyCodable(uri)]
        return MCPRequest(id: id, method: "resources/read", params: params)
    }
    
    /// Assert that two MCPAnyCodable values are equal
    public static func assertMCPAnyCodableEqual(
        _ lhs: MCPAnyCodable?,
        _ rhs: MCPAnyCodable?,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        guard let lhs = lhs, let rhs = rhs else {
            XCTAssertNil(lhs, "Expected nil", file: file, line: line)
            XCTAssertNil(rhs, "Expected nil", file: file, line: line)
            return
        }
        
        XCTAssertEqual(lhs, rhs, file: file, line: line)
    }
    
    /// Create a simple test configuration
    public static func makeTestConfiguration(
        port: Int = 3000,
        transport: MCPTransportType = .http
    ) -> MCPConfiguration {
        return MCPConfiguration(
            serverPort: port,
            serverTransport: transport
        )
    }
}

