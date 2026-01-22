import XCTest
@testable import SiriMacApp

/// Unit tests for MCP Protocol message types and serialization
/// Following TDD Red-Green-Refactor cycle
@MainActor
final class MCPProtocolTests: XCTestCase {
    
    // MARK: - MCPRequest Tests
    
    func testMCPRequest_Encoding_ShouldIncludeRequiredFields() throws {
        // Given
        let request = MCPRequest(id: 1, method: "test_method", params: nil)
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(request)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        
        // Then
        XCTAssertEqual(json["jsonrpc"] as? String, "2.0")
        XCTAssertEqual(json["id"] as? Int, 1)
        XCTAssertEqual(json["method"] as? String, "test_method")
        XCTAssertNil(json["params"])
    }
    
    func testMCPRequest_Decoding_ShouldParseValidJSON() throws {
        // Given
        let json: [String: Any] = [
            "jsonrpc": "2.0",
            "id": 1,
            "method": "test_method",
            "params": ["key": "value"]
        ]
        let jsonData = try JSONSerialization.data(withJSONObject: json)
        
        // When
        let decoder = JSONDecoder()
        let request = try decoder.decode(MCPRequest.self, from: jsonData)
        
        // Then
        XCTAssertEqual(request.id, 1)
        XCTAssertEqual(request.method, "test_method")
        XCTAssertNotNil(request.params)
    }
    
    func testMCPRequest_WithParams_ShouldEncodeParams() throws {
        // Given
        let params: [String: MCPAnyCodable] = [
            "key1": MCPAnyCodable("value1"),
            "key2": MCPAnyCodable(42)
        ]
        let request = MCPRequest(id: 2, method: "test", params: params)
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(request)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        
        // Then
        XCTAssertNotNil(json["params"])
        let paramsDict = json["params"] as! [String: Any]
        XCTAssertEqual(paramsDict["key1"] as? String, "value1")
        XCTAssertEqual(paramsDict["key2"] as? Int, 42)
    }
    
    // MARK: - MCPResponse Tests
    
    func testMCPResponse_Encoding_ShouldIncludeResult() throws {
        // Given
        let result = MCPAnyCodable(["result": "success"])
        let response = MCPResponse(id: 1, result: result, error: nil)
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(response)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        
        // Then
        XCTAssertEqual(json["jsonrpc"] as? String, "2.0")
        XCTAssertEqual(json["id"] as? Int, 1)
        XCTAssertNotNil(json["result"])
        XCTAssertNil(json["error"])
    }
    
    func testMCPResponse_WithError_ShouldIncludeError() throws {
        // Given
        let error = MCPErrorResponse(code: -32600, message: "Invalid Request")
        let response = MCPResponse(id: 1, result: nil, error: error)
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(response)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        
        // Then
        XCTAssertEqual(json["jsonrpc"] as? String, "2.0")
        XCTAssertEqual(json["id"] as? Int, 1)
        XCTAssertNil(json["result"])
        XCTAssertNotNil(json["error"])
        
        let errorDict = json["error"] as! [String: Any]
        XCTAssertEqual(errorDict["code"] as? Int, -32600)
        XCTAssertEqual(errorDict["message"] as? String, "Invalid Request")
    }
    
    // MARK: - MCPAnyCodable Tests
    
    func testMCPAnyCodable_ShouldEncodeBool() throws {
        // Given
        let codable = MCPAnyCodable(true)
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(codable)
        
        // Then
        let value = try JSONSerialization.jsonObject(with: data)
        XCTAssertEqual(value as? Bool, true)
    }
    
    func testMCPAnyCodable_ShouldEncodeInt() throws {
        // Given
        let codable = MCPAnyCodable(42)
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(codable)
        
        // Then
        let value = try JSONSerialization.jsonObject(with: data)
        XCTAssertEqual(value as? Int, 42)
    }
    
    func testMCPAnyCodable_ShouldEncodeString() throws {
        // Given
        let codable = MCPAnyCodable("test")
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(codable)
        
        // Then
        let value = try JSONSerialization.jsonObject(with: data)
        XCTAssertEqual(value as? String, "test")
    }
    
    func testMCPAnyCodable_ShouldEncodeArray() throws {
        // Given
        let array = [MCPAnyCodable("item1"), MCPAnyCodable("item2")]
        let codable = MCPAnyCodable(array)
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(codable)
        
        // Then
        let value = try JSONSerialization.jsonObject(with: data) as! [Any]
        XCTAssertEqual(value.count, 2)
        XCTAssertEqual(value[0] as? String, "item1")
        XCTAssertEqual(value[1] as? String, "item2")
    }
    
    func testMCPAnyCodable_ShouldEncodeDictionary() throws {
        // Given
        let dict: [String: MCPAnyCodable] = [
            "key1": MCPAnyCodable("value1"),
            "key2": MCPAnyCodable(42)
        ]
        let codable = MCPAnyCodable(dict)
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(codable)
        
        // Then
        let value = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        XCTAssertEqual(value["key1"] as? String, "value1")
        XCTAssertEqual(value["key2"] as? Int, 42)
    }
    
    func testMCPAnyCodable_ShouldDecodeAllTypes() throws {
        // Test Bool
        let boolJSON = "true"
        let boolData = boolJSON.data(using: .utf8)!
        let boolCodable = try JSONDecoder().decode(MCPAnyCodable.self, from: boolData)
        XCTAssertEqual(boolCodable.value as? Bool, true)
        
        // Test Int
        let intJSON = "42"
        let intData = intJSON.data(using: .utf8)!
        let intCodable = try JSONDecoder().decode(MCPAnyCodable.self, from: intData)
        XCTAssertEqual(intCodable.value as? Int, 42)
        
        // Test String
        let stringJSON = "\"test\""
        let stringData = stringJSON.data(using: .utf8)!
        let stringCodable = try JSONDecoder().decode(MCPAnyCodable.self, from: stringData)
        XCTAssertEqual(stringCodable.value as? String, "test")
        
        // Test Array
        let arrayJSON = "[\"item1\", \"item2\"]"
        let arrayData = arrayJSON.data(using: .utf8)!
        let arrayCodable = try JSONDecoder().decode(MCPAnyCodable.self, from: arrayData)
        let decodedArray = arrayCodable.value as! [MCPAnyCodable]
        XCTAssertEqual(decodedArray.count, 2)
    }
    
    // MARK: - MCPNotification Tests
    
    func testMCPNotification_Encoding_ShouldNotIncludeId() throws {
        // Given
        let notification = MCPNotification(method: "test_notification", params: nil)
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(notification)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        
        // Then
        XCTAssertEqual(json["jsonrpc"] as? String, "2.0")
        XCTAssertEqual(json["method"] as? String, "test_notification")
        XCTAssertNil(json["id"], "Notification should not have id field")
    }
    
    func testMCPNotification_WithParams_ShouldEncodeParams() throws {
        // Given
        let params: [String: MCPAnyCodable] = ["param1": MCPAnyCodable("value1")]
        let notification = MCPNotification(method: "test", params: params)
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(notification)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        
        // Then
        XCTAssertNotNil(json["params"])
        let paramsDict = json["params"] as! [String: Any]
        XCTAssertEqual(paramsDict["param1"] as? String, "value1")
    }
    
    // MARK: - MCPInitializeParams Tests
    
    func testMCPInitializeParams_ShouldParseCorrectly() throws {
        // Given
        let clientInfo = MCPClientInfo(name: "TestClient", version: "1.0.0")
        let capabilities = MCPClientCapabilities()
        let params = MCPInitializeParams(
            protocolVersion: "2024-11-05",
            capabilities: capabilities,
            clientInfo: clientInfo
        )
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(params)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        
        // Then
        XCTAssertEqual(json["protocolVersion"] as? String, "2024-11-05")
        XCTAssertNotNil(json["clientInfo"])
        XCTAssertNotNil(json["capabilities"])
        
        let clientInfoDict = json["clientInfo"] as! [String: Any]
        XCTAssertEqual(clientInfoDict["name"] as? String, "TestClient")
        XCTAssertEqual(clientInfoDict["version"] as? String, "1.0.0")
    }
    
    // MARK: - MCPInitializeResult Tests
    
    func testMCPInitializeResult_ShouldIncludeProtocolVersion() throws {
        // Given
        let serverInfo = MCPServerInfo(name: "TestServer", version: "1.0.0")
        let capabilities = MCPServerCapabilities()
        let result = MCPInitializeResult(
            protocolVersion: "2024-11-05",
            capabilities: capabilities,
            serverInfo: serverInfo
        )
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(result)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        
        // Then
        XCTAssertEqual(json["protocolVersion"] as? String, "2024-11-05")
        XCTAssertNotNil(json["serverInfo"])
        XCTAssertNotNil(json["capabilities"])
        
        let serverInfoDict = json["serverInfo"] as! [String: Any]
        XCTAssertEqual(serverInfoDict["name"] as? String, "TestServer")
        XCTAssertEqual(serverInfoDict["version"] as? String, "1.0.0")
    }
    
    func testMCPInitializeResult_WithDefaultProtocolVersion_ShouldUseDefault() throws {
        // Given
        let serverInfo = MCPServerInfo(name: "TestServer", version: "1.0.0")
        let capabilities = MCPServerCapabilities()
        let result = MCPInitializeResult(
            capabilities: capabilities,
            serverInfo: serverInfo
        )
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(result)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        
        // Then
        XCTAssertEqual(json["protocolVersion"] as? String, "2024-11-05")
    }
    
    // MARK: - MCPClientInfo Tests
    
    func testMCPClientInfo_ShouldEncodeCorrectly() throws {
        // Given
        let clientInfo = MCPClientInfo(name: "TestClient", version: "2.0.0")
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(clientInfo)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        
        // Then
        XCTAssertEqual(json["name"] as? String, "TestClient")
        XCTAssertEqual(json["version"] as? String, "2.0.0")
    }
    
    // MARK: - MCPServerInfo Tests
    
    func testMCPServerInfo_ShouldEncodeCorrectly() throws {
        // Given
        let serverInfo = MCPServerInfo(name: "TestServer", version: "2.0.0")
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(serverInfo)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        
        // Then
        XCTAssertEqual(json["name"] as? String, "TestServer")
        XCTAssertEqual(json["version"] as? String, "2.0.0")
    }
    
    // MARK: - MCPErrorResponse Tests
    
    func testMCPErrorResponse_ShouldIncludeCodeAndMessage() throws {
        // Given
        let error = MCPErrorResponse(code: -32601, message: "Method not found")
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(error)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        
        // Then
        XCTAssertEqual(json["code"] as? Int, -32601)
        XCTAssertEqual(json["message"] as? String, "Method not found")
    }
    
    func testMCPErrorResponse_WithData_ShouldIncludeData() throws {
        // Given
        let errorData = MCPAnyCodable(["detail": "Additional error info"])
        let error = MCPErrorResponse(code: -32602, message: "Invalid params", data: errorData)
        
        // When
        let encoder = JSONEncoder()
        let data = try encoder.encode(error)
        let json = try JSONSerialization.jsonObject(with: data) as! [String: Any]
        
        // Then
        XCTAssertEqual(json["code"] as? Int, -32602)
        XCTAssertEqual(json["message"] as? String, "Invalid params")
        XCTAssertNotNil(json["data"])
    }
    
    // MARK: - Edge Case Tests
    
    func testProtocol_WithEdgeCases_ShouldHandle() throws {
        // Test edge cases in protocol structures
        
        // Edge Case 1: Empty params
        let requestWithEmptyParams = MCPRequest(id: 999, method: "test", params: [:])
        let encoder = JSONEncoder()
        let data1 = try encoder.encode(requestWithEmptyParams)
        let decoded1 = try JSONDecoder().decode(MCPRequest.self, from: data1)
        XCTAssertEqual(decoded1.params?.count, 0, "Empty params should be handled")
        
        // Edge Case 2: Nil params
        let requestWithNilParams = MCPRequest(id: 1000, method: "test", params: nil)
        let data2 = try encoder.encode(requestWithNilParams)
        let decoded2 = try JSONDecoder().decode(MCPRequest.self, from: data2)
        XCTAssertNil(decoded2.params, "Nil params should be handled")
        
        // Edge Case 3: Very large ID
        let requestWithLargeID = MCPRequest(id: Int.max, method: "test", params: nil)
        let data3 = try encoder.encode(requestWithLargeID)
        let decoded3 = try JSONDecoder().decode(MCPRequest.self, from: data3)
        XCTAssertEqual(decoded3.id, Int.max, "Large ID should be handled")
        
        // Edge Case 4: Special characters in method name
        let requestWithSpecialMethod = MCPRequest(id: 1001, method: "test_method-name_v1.0", params: nil)
        let data4 = try encoder.encode(requestWithSpecialMethod)
        let decoded4 = try JSONDecoder().decode(MCPRequest.self, from: data4)
        XCTAssertEqual(decoded4.method, "test_method-name_v1.0", "Special characters in method should be handled")
        
        // Edge Case 5: MCPAnyCodable with nested structures
        let nestedParams: [String: MCPAnyCodable] = [
            "level1": MCPAnyCodable([
                "level2": [
                    "level3": "deep value"
                ]
            ])
        ]
        let requestWithNested = MCPRequest(id: 1002, method: "test", params: nestedParams)
        let data5 = try encoder.encode(requestWithNested)
        let decoded5 = try JSONDecoder().decode(MCPRequest.self, from: data5)
        XCTAssertNotNil(decoded5.params?["level1"], "Nested structures should be handled")
    }
}

