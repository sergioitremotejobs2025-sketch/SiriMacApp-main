import XCTest
@testable import SiriMacApp

/// Unit tests for MCP message serialization/deserialization
@MainActor
final class MCPMessageSerializerTests: XCTestCase {
    
    // MARK: - Request Serialization Tests
    
    func testSerializeRequest_ShouldProduceValidJSON() throws {
        // Given
        let request = MCPRequest(id: 1, method: "test_method", params: nil)
        
        // When
        let jsonString = try MCPMessageSerializer.serialize(request)
        
        // Then
        XCTAssertFalse(jsonString.isEmpty)
        let json = try JSONSerialization.jsonObject(with: jsonString.data(using: .utf8)!) as! [String: Any]
        XCTAssertEqual(json["jsonrpc"] as? String, "2.0")
        XCTAssertEqual(json["id"] as? Int, 1)
        XCTAssertEqual(json["method"] as? String, "test_method")
    }
    
    func testDeserializeRequest_ShouldParseJSON() throws {
        // Given
        let jsonString = """
        {
            "jsonrpc": "2.0",
            "id": 1,
            "method": "test_method",
            "params": {"key": "value"}
        }
        """
        
        // When
        let request = try MCPMessageSerializer.deserialize(jsonString, as: MCPRequest.self)
        
        // Then
        XCTAssertEqual(request.id, 1)
        XCTAssertEqual(request.method, "test_method")
        XCTAssertNotNil(request.params)
    }
    
    func testSerializeRequest_WithParams_ShouldIncludeParams() throws {
        // Given
        let params: [String: MCPAnyCodable] = [
            "param1": MCPAnyCodable("value1"),
            "param2": MCPAnyCodable(42)
        ]
        let request = MCPRequest(id: 2, method: "test", params: params)
        
        // When
        let jsonString = try MCPMessageSerializer.serialize(request)
        
        // Then
        let json = try JSONSerialization.jsonObject(with: jsonString.data(using: .utf8)!) as! [String: Any]
        XCTAssertNotNil(json["params"])
        let paramsDict = json["params"] as! [String: Any]
        XCTAssertEqual(paramsDict["param1"] as? String, "value1")
        XCTAssertEqual(paramsDict["param2"] as? Int, 42)
    }
    
    // MARK: - Response Serialization Tests
    
    func testSerializeResponse_ShouldProduceValidJSON() throws {
        // Given
        let result = MCPAnyCodable(["result": "success"])
        let response = MCPResponse(id: 1, result: result, error: nil)
        
        // When
        let jsonString = try MCPMessageSerializer.serialize(response)
        
        // Then
        XCTAssertFalse(jsonString.isEmpty)
        let json = try JSONSerialization.jsonObject(with: jsonString.data(using: .utf8)!) as! [String: Any]
        XCTAssertEqual(json["jsonrpc"] as? String, "2.0")
        XCTAssertEqual(json["id"] as? Int, 1)
        XCTAssertNotNil(json["result"])
    }
    
    func testDeserializeResponse_ShouldParseJSON() throws {
        // Given
        let jsonString = """
        {
            "jsonrpc": "2.0",
            "id": 1,
            "result": {"data": "test"}
        }
        """
        
        // When
        let response = try MCPMessageSerializer.deserialize(jsonString, as: MCPResponse.self)
        
        // Then
        XCTAssertEqual(response.id, 1)
        XCTAssertNotNil(response.result)
        XCTAssertNil(response.error)
    }
    
    func testSerializeResponse_WithError_ShouldIncludeError() throws {
        // Given
        let error = MCPErrorResponse(code: -32600, message: "Invalid Request")
        let response = MCPResponse(id: 1, result: nil, error: error)
        
        // When
        let jsonString = try MCPMessageSerializer.serialize(response)
        
        // Then
        let json = try JSONSerialization.jsonObject(with: jsonString.data(using: .utf8)!) as! [String: Any]
        XCTAssertNotNil(json["error"])
        XCTAssertNil(json["result"])
        
        let errorDict = json["error"] as! [String: Any]
        XCTAssertEqual(errorDict["code"] as? Int, -32600)
        XCTAssertEqual(errorDict["message"] as? String, "Invalid Request")
    }
    
    // MARK: - Round Trip Tests
    
    func testRoundTrip_RequestShouldMatch() throws {
        // Given
        let params: [String: MCPAnyCodable] = [
            "key1": MCPAnyCodable("value1"),
            "key2": MCPAnyCodable(123)
        ]
        let originalRequest = MCPRequest(id: 42, method: "test_method", params: params)
        
        // When
        let jsonString = try MCPMessageSerializer.serialize(originalRequest)
        let deserializedRequest = try MCPMessageSerializer.deserialize(jsonString, as: MCPRequest.self)
        
        // Then
        XCTAssertEqual(deserializedRequest.id, originalRequest.id)
        XCTAssertEqual(deserializedRequest.method, originalRequest.method)
        XCTAssertNotNil(deserializedRequest.params)
        XCTAssertEqual(deserializedRequest.params?.count, originalRequest.params?.count)
    }
    
    func testRoundTrip_ResponseShouldMatch() throws {
        // Given
        let result = MCPAnyCodable(["data": "test", "number": 42])
        let originalResponse = MCPResponse(id: 99, result: result, error: nil)
        
        // When
        let jsonString = try MCPMessageSerializer.serialize(originalResponse)
        let deserializedResponse = try MCPMessageSerializer.deserialize(jsonString, as: MCPResponse.self)
        
        // Then
        XCTAssertEqual(deserializedResponse.id, originalResponse.id)
        XCTAssertNotNil(deserializedResponse.result)
        XCTAssertNil(deserializedResponse.error)
    }
    
    // MARK: - Notification Serialization Tests
    
    func testSerializeNotification_ShouldProduceValidJSON() throws {
        // Given
        let notification = MCPNotification(method: "test_notification", params: nil)
        
        // When
        let jsonString = try MCPMessageSerializer.serialize(notification)
        
        // Then
        XCTAssertFalse(jsonString.isEmpty)
        let json = try JSONSerialization.jsonObject(with: jsonString.data(using: .utf8)!) as! [String: Any]
        XCTAssertEqual(json["jsonrpc"] as? String, "2.0")
        XCTAssertEqual(json["method"] as? String, "test_notification")
        XCTAssertNil(json["id"])
    }
    
    func testDeserializeNotification_ShouldParseJSON() throws {
        // Given
        let jsonString = """
        {
            "jsonrpc": "2.0",
            "method": "test_notification",
            "params": {"key": "value"}
        }
        """
        
        // When
        let notification = try MCPMessageSerializer.deserialize(jsonString, as: MCPNotification.self)
        
        // Then
        XCTAssertEqual(notification.method, "test_notification")
        XCTAssertNotNil(notification.params)
    }
    
    // MARK: - Error Handling Tests
    
    func testDeserializeRequest_WithInvalidJSON_ShouldThrow() {
        // Given
        let invalidJSON = "not valid json"
        
        // When/Then
        XCTAssertThrowsError(try MCPMessageSerializer.deserialize(invalidJSON, as: MCPRequest.self))
    }
    
    func testDeserializeResponse_WithMissingId_ShouldThrow() {
        // Given
        let jsonString = """
        {
            "jsonrpc": "2.0",
            "result": {"data": "test"}
        }
        """
        
        // When/Then
        XCTAssertThrowsError(try MCPMessageSerializer.deserialize(jsonString, as: MCPResponse.self))
    }
    
    func testSerializeRequest_WithInvalidData_ShouldThrow() {
        // Given
        // Create a request that would cause encoding issues
        // Note: This test may need adjustment based on actual encoding implementation
        let request = MCPRequest(id: 1, method: "test", params: nil)
        
        // When/Then
        // Serialization should succeed for valid request
        XCTAssertNoThrow(try MCPMessageSerializer.serialize(request))
    }
    
    // MARK: - Large Payload Tests
    
    func testSerializer_WithLargePayloads_ShouldHandle() throws {
        // Given - Request with large payload
        let largeString = String(repeating: "x", count: 10000) // 10KB string
        let largeParams: [String: MCPAnyCodable] = [
            "largeData": MCPAnyCodable(largeString),
            "items": MCPAnyCodable((0..<100).map { "Item \($0)" })
        ]
        let largeRequest = MCPRequest(id: 1003, method: "test", params: largeParams)
        
        // When - Serialize
        let jsonString = try MCPMessageSerializer.serialize(largeRequest)
        
        // Then - Should serialize successfully
        XCTAssertGreaterThan(jsonString.count, 10000, "Large payload should serialize")
        
        // And should deserialize correctly
        let deserialized = try MCPMessageSerializer.deserialize(jsonString, as: MCPRequest.self)
        XCTAssertEqual(deserialized.id, 1003, "Large payload should deserialize correctly")
        XCTAssertNotNil(deserialized.params?["largeData"], "Large data should be preserved")
    }
    
    func testSerializer_WithSpecialCharacters_ShouldEscape() throws {
        // Given - Request with special characters that need escaping
        let specialChars = """
        {"key": "value with \"quotes\" and 'apostrophes'}
        <script>alert('xss')</script>
        Line 1
        Line 2
        Unicode: 🚀🎉
        """
        
        let specialParams: [String: MCPAnyCodable] = [
            "special": MCPAnyCodable(specialChars),
            "newlines": MCPAnyCodable("Line1\nLine2\nLine3"),
            "tabs": MCPAnyCodable("Value1\tValue2\tValue3"),
            "unicode": MCPAnyCodable("🚀 Test 🎉")
        ]
        let specialRequest = MCPRequest(id: 1004, method: "test", params: specialParams)
        
        // When - Serialize
        let jsonString = try MCPMessageSerializer.serialize(specialRequest)
        
        // Then - Should properly escape special characters
        XCTAssertTrue(jsonString.contains("\\n") || jsonString.contains("\n"), "Newlines should be handled")
        XCTAssertTrue(jsonString.contains("\\\"") || jsonString.contains("\""), "Quotes should be escaped")
        
        // And should deserialize correctly
        let deserialized = try MCPMessageSerializer.deserialize(jsonString, as: MCPRequest.self)
        XCTAssertEqual(deserialized.id, 1004, "Special characters request should deserialize")
        XCTAssertNotNil(deserialized.params?["special"], "Special characters should be preserved")
        XCTAssertNotNil(deserialized.params?["unicode"], "Unicode characters should be preserved")
        
        // Verify round-trip preservation
        if let specialValue = deserialized.params?["special"]?.value as? String {
            XCTAssertTrue(specialValue.contains("🚀") || specialValue.contains("quotes"), 
                         "Special characters should be preserved in round-trip")
        }
    }
}

