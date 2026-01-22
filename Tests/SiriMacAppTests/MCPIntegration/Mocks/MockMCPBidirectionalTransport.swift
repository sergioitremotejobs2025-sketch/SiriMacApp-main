import Foundation
@testable import SiriMacApp

/// Mock MCP Bidirectional Transport for testing
public final class MockMCPBidirectionalTransport: MCPBidirectionalTransport {
    
    public let transportType: MCPTransportType
    
    public var isConnected: Bool = false
    public var requestHandler: ((MCPRequest, String) async throws -> MCPResponse)?
    public var notificationHandler: ((MCPNotification) async throws -> Void)?
    
    public var connectCallCount = 0
    public var disconnectCallCount = 0
    public var startListeningCallCount = 0
    public var connectError: Error?
    public var startListeningError: Error?
    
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
        // Simulate sending a request (not typically used for bidirectional transport)
        receivedRequests.append(request)
        throw MCPTransportError.sendError("Bidirectional transport doesn't support sending requests")
    }
    
    public func sendNotification(_ notification: MCPNotification) async throws {
        // Simulate sending a notification (not typically used for bidirectional transport)
        receivedNotifications.append(notification)
        throw MCPTransportError.sendError("Bidirectional transport doesn't support sending notifications")
    }
    
    public func startListening() async throws {
        startListeningCallCount += 1
        if let error = startListeningError {
            throw error
        }
    }
    
    /// Simulate receiving a request (for testing)
    public func simulateIncomingRequest(_ request: MCPRequest, clientIdentifier: String = "test-client") async throws -> MCPResponse? {
        guard let handler = requestHandler else {
            return nil
        }
        return try await handler(request, clientIdentifier)
    }
    
    /// Simulate receiving a notification (for testing)
    public func simulateIncomingNotification(_ notification: MCPNotification) async throws {
        try await notificationHandler?(notification)
    }
    
    public func reset() {
        isConnected = false
        requestHandler = nil
        notificationHandler = nil
        connectCallCount = 0
        disconnectCallCount = 0
        startListeningCallCount = 0
        connectError = nil
        startListeningError = nil
        receivedRequests.removeAll()
        receivedNotifications.removeAll()
    }
}

