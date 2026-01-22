import Foundation

/// Rate limiter for MCP requests
/// Uses token bucket algorithm with per-client tracking
public final class MCPRateLimiter: @unchecked Sendable {
    
    /// Configuration for rate limiting
    public struct Config {
        /// Maximum requests per time window
        public let maxRequests: Int
        
        /// Time window in seconds
        public let timeWindow: TimeInterval
        
        /// Enable rate limiting (can be disabled)
        public let enabled: Bool
        
        public init(maxRequests: Int = 100, timeWindow: TimeInterval = 60.0, enabled: Bool = true) {
            self.maxRequests = maxRequests
            self.timeWindow = timeWindow
            self.enabled = enabled
        }
    }
    
    private let config: Config
    private var _clientBuckets: [String: ClientBucket] = [:]
    private let queue = DispatchQueue(label: "com.sirimacapp.mcp.ratelimit", attributes: .concurrent)
    
    /// Client bucket tracking
    private struct ClientBucket {
        var tokens: Int
        var lastRefill: Date
        let maxTokens: Int
        let refillRate: Double // tokens per second
        
        init(maxTokens: Int, refillRate: Double) {
            self.maxTokens = maxTokens
            self.refillRate = refillRate
            self.tokens = maxTokens
            self.lastRefill = Date()
        }
        
        mutating func refill(now: Date) {
            let elapsed = now.timeIntervalSince(lastRefill)
            let tokensToAdd = Int(elapsed * refillRate)
            
            if tokensToAdd > 0 {
                tokens = min(maxTokens, tokens + tokensToAdd)
                lastRefill = now
            }
        }
        
        mutating func consume() -> Bool {
            refill(now: Date())
            guard tokens > 0 else {
                return false
            }
            tokens -= 1
            return true
        }
    }
    
    public init(config: Config) {
        self.config = config
    }
    
    /// Check if a request from a client should be allowed
    /// - Parameter clientIdentifier: Unique identifier for the client (IP, client ID, etc.)
    /// - Returns: `true` if request should be allowed, `false` if rate limited
    public func allowRequest(clientIdentifier: String) -> Bool {
        guard config.enabled else {
            return true // Rate limiting disabled
        }
        
        return queue.sync {
            // Clean up old buckets periodically (every 100 checks)
            if _clientBuckets.count > 100 {
                let now = Date()
                _clientBuckets = _clientBuckets.filter { _, bucket in
                    now.timeIntervalSince(bucket.lastRefill) < config.timeWindow * 2
                }
            }
            
            // Get or create bucket for client
            var bucket = _clientBuckets[clientIdentifier] ?? ClientBucket(
                maxTokens: config.maxRequests,
                refillRate: Double(config.maxRequests) / config.timeWindow
            )
            
            // Try to consume a token
            let allowed = bucket.consume()
            
            // Update bucket
            _clientBuckets[clientIdentifier] = bucket
            
            return allowed
        }
    }
    
    /// Get remaining tokens for a client
    public func getRemainingTokens(clientIdentifier: String) -> Int {
        return queue.sync {
            guard var bucket = _clientBuckets[clientIdentifier] else {
                return config.maxRequests
            }
            
            bucket.refill(now: Date())
            _clientBuckets[clientIdentifier] = bucket
            return bucket.tokens
        }
    }
    
    /// Reset rate limiting for a specific client
    public func resetClient(clientIdentifier: String) {
        queue.async(flags: .barrier) { [weak self] in
            self?._clientBuckets.removeValue(forKey: clientIdentifier)
        }
    }
    
    /// Reset all rate limiting
    public func resetAll() {
        queue.async(flags: .barrier) { [weak self] in
            self?._clientBuckets.removeAll()
        }
    }
    
    /// Get rate limit status for a client
    public func getStatus(clientIdentifier: String) -> (allowed: Bool, remaining: Int, resetTime: Date) {
        return queue.sync {
            guard var bucket = _clientBuckets[clientIdentifier] else {
                return (true, config.maxRequests, Date().addingTimeInterval(config.timeWindow))
            }
            
            let now = Date()
            bucket.refill(now: now)
            
            let allowed = bucket.tokens > 0
            let resetTime = bucket.lastRefill.addingTimeInterval(config.timeWindow)
            
            _clientBuckets[clientIdentifier] = bucket
            
            return (allowed, bucket.tokens, resetTime)
        }
    }
}

