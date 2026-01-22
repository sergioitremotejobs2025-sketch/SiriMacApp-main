import Foundation

/// Stdio-based MCP transport implementation
/// Uses stdin/stdout for bidirectional communication with newline-delimited messages
public final class MCPStdioTransport: MCPBidirectionalTransport {
    
    public let transportType: MCPTransportType = .stdio
    
    public var requestHandler: ((MCPRequest, String) async throws -> MCPResponse)?
    public var notificationHandler: ((MCPNotification) async throws -> Void)?
    
    private let stdin = FileHandle.standardInput
    private let stdout = FileHandle.standardOutput
    private var listeningTask: Task<Void, Never>?
    private var _isConnected = false
    
    public var isConnected: Bool {
        return _isConnected
    }
    
    // MARK: - Connection Management
    
    public func connect() async throws {
        guard !_isConnected else {
            return
        }
        
        _isConnected = true
    }
    
    public func disconnect() async {
        _isConnected = false
        listeningTask?.cancel()
        listeningTask = nil
    }
    
    // MARK: - Message Sending
    
    public func sendRequest(_ request: MCPRequest) async throws -> MCPResponse {
        guard _isConnected else {
            throw MCPTransportError.notConnected
        }
        
        let jsonString = try MCPMessageSerializer.serialize(request)
        let framedMessage = MCPMessageFrame.frameMessage(jsonString)
        
        guard let data = framedMessage.data(using: .utf8) else {
            throw MCPTransportError.sendError("Failed to encode message")
        }
        
        stdout.write(data)
        
        // Note: In stdio transport, responses need to be handled by the listening task
        // This is a simplified implementation - proper implementation would track pending requests
        throw MCPTransportError.sendError("Request sending via stdio requires listening task coordination")
    }
    
    public func sendNotification(_ notification: MCPNotification) async throws {
        guard _isConnected else {
            throw MCPTransportError.notConnected
        }
        
        let jsonString = try MCPMessageSerializer.serialize(notification)
        let framedMessage = MCPMessageFrame.frameMessage(jsonString)
        
        guard let data = framedMessage.data(using: .utf8) else {
            throw MCPTransportError.sendError("Failed to encode message")
        }
        
        stdout.write(data)
    }
    
    // MARK: - Message Listening
    
    public func startListening() async throws {
        guard _isConnected else {
            throw MCPTransportError.notConnected
        }
        
        listeningTask = Task {
            await listenForMessages()
        }
    }
    
    private func listenForMessages() async {
        var buffer = Data()
        
        while _isConnected && !Task.isCancelled {
            do {
                // Read available data
                let newData = stdin.availableData
                
                if newData.isEmpty {
                    try await Task.sleep(nanoseconds: 10_000_000) // 10ms
                    continue
                }
                
                buffer.append(newData)
                
                // Try to parse messages from buffer
                while let message = MCPMessageFrame.parseFramedMessage(buffer) {
                    // Remove parsed message from buffer
                    let frameLength = "Content-Length: \(message.contentLength)\r\n\r\n".utf8.count + message.contentLength
                    
                    guard buffer.count >= frameLength else {
                        break // Not enough data yet
                    }
                    
                    buffer.removeFirst(frameLength)
                    
                    // Process the message
                    await processMessage(message.content)
                }
            } catch {
                // Error reading - continue listening
                continue
            }
        }
    }
    
    private func processMessage(_ content: String) async {
        do {
            // Try to parse as request
            if let request = try? MCPMessageSerializer.deserialize(content, as: MCPRequest.self) {
                guard let handler = requestHandler else {
                    return
                }
                
                // For stdio transport, use a default client identifier
                let response = try await handler(request, "stdio-client")
                try await sendRawResponse(response)
                return
            }
            
            // Try to parse as notification
            if let notification = try? MCPMessageSerializer.deserialize(content, as: MCPNotification.self) {
                guard let handler = notificationHandler else {
                    return
                }
                
                try await handler(notification)
                return
            }
            
        } catch {
            // Failed to process message
        }
    }
    
    private func sendRawResponse(_ response: MCPResponse) async throws {
        let jsonString = try MCPMessageSerializer.serialize(response)
        let framedMessage = MCPMessageFrame.frameMessage(jsonString)
        
        guard let data = framedMessage.data(using: .utf8) else {
            throw MCPTransportError.sendError("Failed to encode response")
        }
        
        stdout.write(data)
    }
    
    // MARK: - Message Formatting Helper
    
    private func appendNewline(_ data: inout Data, to content: Data) {
        data.append(content)
        data.append("\n".data(using: .utf8)!)
    }
}

