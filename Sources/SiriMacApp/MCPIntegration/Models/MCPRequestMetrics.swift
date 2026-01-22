import Foundation

/// Metrics for MCP request tracking
public struct MCPRequestMetrics: Codable {
    /// Total number of requests processed
    public var totalRequests: Int
    
    /// Number of successful requests
    public var successfulRequests: Int
    
    /// Number of failed requests
    public var failedRequests: Int
    
    /// Total processing time in seconds
    public var totalProcessingTime: TimeInterval
    
    /// Average processing time in seconds
    public var averageProcessingTime: TimeInterval {
        guard totalRequests > 0 else { return 0 }
        return totalProcessingTime / Double(totalRequests)
    }
    
    /// Request counts by method
    public var requestsByMethod: [String: Int]
    
    /// Error counts by error type
    public var errorsByType: [String: Int]
    
    /// Timestamp of last request
    public var lastRequestTime: Date?
    
    /// Start time of metrics collection
    public var startTime: Date
    
    public init() {
        self.totalRequests = 0
        self.successfulRequests = 0
        self.failedRequests = 0
        self.totalProcessingTime = 0
        self.requestsByMethod = [:]
        self.errorsByType = [:]
        self.lastRequestTime = nil
        self.startTime = Date()
    }
    
    /// Record a successful request
    public mutating func recordSuccess(method: String, duration: TimeInterval) {
        totalRequests += 1
        successfulRequests += 1
        totalProcessingTime += duration
        requestsByMethod[method, default: 0] += 1
        lastRequestTime = Date()
    }
    
    /// Record a failed request
    public mutating func recordFailure(method: String, errorType: String, duration: TimeInterval) {
        totalRequests += 1
        failedRequests += 1
        totalProcessingTime += duration
        requestsByMethod[method, default: 0] += 1
        errorsByType[errorType, default: 0] += 1
        lastRequestTime = Date()
    }
    
    /// Get uptime in seconds
    public var uptime: TimeInterval {
        return Date().timeIntervalSince(startTime)
    }
    
    /// Get requests per second rate
    public var requestsPerSecond: Double {
        let uptime = self.uptime
        guard uptime > 0 else { return 0 }
        return Double(totalRequests) / uptime
    }
    
    /// Reset all metrics
    public mutating func reset() {
        totalRequests = 0
        successfulRequests = 0
        failedRequests = 0
        totalProcessingTime = 0
        requestsByMethod.removeAll()
        errorsByType.removeAll()
        lastRequestTime = nil
        startTime = Date()
    }
}

/// Thread-safe metrics collector using DispatchQueue
public final class MCPMetricsCollector: @unchecked Sendable {
    private var _metrics = MCPRequestMetrics()
    private let queue = DispatchQueue(label: "com.sirimacapp.mcp.metrics", attributes: .concurrent)
    
    public init() {}
    
    /// Record a successful request
    public func recordSuccess(method: String, duration: TimeInterval) {
        queue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            self._metrics.recordSuccess(method: method, duration: duration)
        }
    }
    
    /// Record a failed request
    public func recordFailure(method: String, errorType: String, duration: TimeInterval) {
        queue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            self._metrics.recordFailure(method: method, errorType: errorType, duration: duration)
        }
    }
    
    /// Get current metrics snapshot (thread-safe read)
    public func getMetrics() -> MCPRequestMetrics {
        return queue.sync {
            return _metrics
        }
    }
    
    /// Reset all metrics
    public func reset() {
        queue.async(flags: .barrier) { [weak self] in
            guard let self = self else { return }
            self._metrics.reset()
        }
    }
}

