import Foundation
import Network

/// Utility for managing ports in integration tests
final class PortManager {
    
    /// Find an available port in the range 9000-9999
    /// Uses random starting point to avoid conflicts with recently used ports
    /// Includes retry logic to handle transient port unavailability
    static func findAvailablePort(maxRetries: Int = 3) -> Int {
        for attempt in 0..<maxRetries {
            // Start from a random point in the range to avoid conflicts
            let startPort = 9000 + Int.random(in: 0..<900)
            let endPort = startPort + 100
            
            // Check from startPort to endPort (wrapping around if needed)
            for i in 0..<100 {
                let port = startPort + i < 10000 ? (startPort + i) : (9000 + (startPort + i - 10000))
                if isPortAvailable(port) {
                    // Double-check the port is truly available after a brief delay
                    // This handles cases where a port was just released
                    Thread.sleep(forTimeInterval: 0.1)
                    if isPortAvailable(port) {
                        return port
                    }
                }
                
                // Small delay between port checks to avoid hammering the OS
                if i % 10 == 0 {
                    Thread.sleep(forTimeInterval: 0.05)
                }
            }
            
            // If still no port found, try full range sequentially
            for port in 9000...9999 {
                if isPortAvailable(port) {
                    Thread.sleep(forTimeInterval: 0.1)
                    if isPortAvailable(port) {
                        return port
                    }
                }
            }
            
            // If this isn't the last attempt, wait before retrying
            if attempt < maxRetries - 1 {
                // Wait longer between retries to allow ports to be released
                Thread.sleep(forTimeInterval: 0.5)
            }
        }
        
        // Last resort: random port (may fail if all ports busy, but very unlikely)
        let lastResortPort = 9000 + Int.random(in: 0..<900)
        return lastResortPort
    }
    
    /// Check if a port is available for binding
    static func isPortAvailable(_ port: Int) -> Bool {
        let parameters = NWParameters.tcp
        parameters.allowLocalEndpointReuse = true
        
        guard let portValue = NWEndpoint.Port(rawValue: UInt16(port)),
              let listener = try? NWListener(using: parameters, on: portValue) else {
            return false
        }
        
        var isAvailable = false
        var hasResolved = false
        let semaphore = DispatchSemaphore(value: 0)
        
        listener.newConnectionHandler = { _ in }
        listener.stateUpdateHandler = { state in
            guard !hasResolved else { return }
            
            switch state {
            case .ready:
                isAvailable = true
                hasResolved = true
                listener.cancel()
                semaphore.signal()
            case .failed:
                isAvailable = false
                hasResolved = true
                listener.cancel()
                semaphore.signal()
            case .cancelled:
                if !hasResolved {
                    hasResolved = true
                    semaphore.signal()
                }
            default:
                break
            }
        }
        
        listener.start(queue: .global())
        
        // Wait up to 2.0 seconds for the listener to start
        let result = semaphore.wait(timeout: .now() + 2.0)
        
        // If timeout, cancel and check final state
        if result == .timedOut {
            let finalState = listener.state
            if case .ready = finalState {
                isAvailable = true
            }
            listener.cancel()
            // Wait longer for cancellation to ensure port is fully released
            // This prevents false positives where port appears available but isn't
            _ = semaphore.wait(timeout: .now() + 0.5)
            // Give OS additional time to release the port
            Thread.sleep(forTimeInterval: 0.2)
        } else {
            // Listener reached a final state, but still give OS time to clean up
            // before we consider the port available for reuse
            Thread.sleep(forTimeInterval: 0.1)
        }
        
        return isAvailable
    }
    
    /// Wait for a server to be ready on a given port
    static func waitForServer(port: Int, timeout: TimeInterval = 5.0) async -> Bool {
        let startTime = Date()
        
        // Try a few times with increasing delays to give server time to start
        var attempt = 0
        while Date().timeIntervalSince(startTime) < timeout {
            if await checkServerReady(port: port) {
                return true
            }
            attempt += 1
            // Increase delay with each attempt: 100ms, 200ms, 300ms...
            let delay = min(UInt64(attempt) * 100_000_000, 500_000_000) // Max 500ms
            try? await Task.sleep(nanoseconds: delay)
        }
        
        return false
    }
    
    /// Check if a server is ready on a given port
    /// Uses HTTP request instead of raw TCP connection to verify MCP server is actually responding
    private static func checkServerReady(port: Int) async -> Bool {
        // Try to make an actual HTTP request to the MCP endpoint
        // This is more reliable than just checking TCP connectivity
        let url = URL(string: "http://localhost:\(port)/mcp")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.httpBody = "{\"jsonrpc\":\"2.0\",\"method\":\"ping\"}".data(using: .utf8)
        request.timeoutInterval = 2.0
        
        do {
            let (_, response) = try await URLSession.shared.data(for: request)
            
            // If we get any HTTP response (even 400/404), server is running
            if let httpResponse = response as? HTTPURLResponse {
                // Any response code < 500 means server is running
                // 400/404 might mean invalid request, but server is there
                return httpResponse.statusCode < 500
            }
            
            return false
        } catch {
            // Connection refused or timeout means server isn't ready
            return false
        }
    }
}

