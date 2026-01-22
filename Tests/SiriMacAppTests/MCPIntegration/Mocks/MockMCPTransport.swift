import Foundation
@testable import SiriMacApp

/// Mock MCP Transport for testing
public final class MockMCPTransport: MCPTransport {
    
    public let transportType: MCPTransportType
    
    public var isConnected: Bool = false
    public var connectCallCount = 0
    public var disconnectCallCount = 0
    public var sendRequestCallCount = 0
    public var sendNotificationCallCount = 0
    
    public var connectError: Error?
    public var sendRequestResponses: [Int: MCPResponse] = [:]
    public var sendRequestError: Error?
    public var sendNotificationError: Error?
    
    public var receivedRequests: [MCPRequest] = []
    public var receivedNotifications: [MCPNotification] = []
    
    public init(transportType: MCPTransportType = .http) {
        self.transportType = transportType
    }
    
    public func connect() async throws {
        connectCallCount += 1
        if let error = connectError {
            throw error
        }
        isConnected = true
    }
    
    public func disconnect() async {
        disconnectCallCount += 1
        isConnected = false
    }
    
    public func sendRequest(_ request: MCPRequest) async throws -> MCPResponse {
        sendRequestCallCount += 1
        receivedRequests.append(request)
        
        if let error = sendRequestError {
            throw error
        }
        
        if let response = sendRequestResponses[request.id] {
            return response
        }
        
        // Default response
        return MCPResponse(id: request.id, result: MCPAnyCodable(["result": "mock"]))
    }
    
    public func sendNotification(_ notification: MCPNotification) async throws {
        sendNotificationCallCount += 1
        receivedNotifications.append(notification)
        
        if let error = sendNotificationError {
            throw error
        }
    }
    
    public func reset() {
        isConnected = false
        connectCallCount = 0
        disconnectCallCount = 0
        sendRequestCallCount = 0
        sendNotificationCallCount = 0
        connectError = nil
        sendRequestResponses.removeAll()
        sendRequestError = nil
        sendNotificationError = nil
        receivedRequests.removeAll()
        receivedNotifications.removeAll()
    }
}

