import Foundation

/// Represents quality metrics for animation system monitoring
public struct QualityMetrics: Codable, Equatable, Sendable {
    public let responseTime: Double
    public let memoryUsage: Double
    public let cpuUsage: Double
    public let accessibilityScore: Double
    public let errorRate: Double
    public let frameRate: Double
    
    public init(
        responseTime: Double,
        memoryUsage: Double,
        cpuUsage: Double,
        accessibilityScore: Double,
        errorRate: Double,
        frameRate: Double
    ) {
        self.responseTime = responseTime
        self.memoryUsage = memoryUsage
        self.cpuUsage = cpuUsage
        self.accessibilityScore = accessibilityScore
        self.errorRate = errorRate
        self.frameRate = frameRate
    }
    
    /// Create default quality metrics
    public static func defaultMetrics() -> QualityMetrics {
        return QualityMetrics(
            responseTime: 0.1,
            memoryUsage: 50.0,
            cpuUsage: 10.0,
            accessibilityScore: 95.0,
            errorRate: 0.5,
            frameRate: 60.0
        )
    }
    
    /// Calculate overall quality score (0-100)
    public var overallScore: Double {
        let responseScore = max(0, 100 - (responseTime * 1000)) // Lower response time is better
        let memoryScore = max(0, 100 - (memoryUsage / 10)) // Lower memory usage is better
        let cpuScore = max(0, 100 - (cpuUsage * 2)) // Lower CPU usage is better
        let errorScore = max(0, 100 - (errorRate * 100)) // Lower error rate is better
        let frameScore = min(100, frameRate * 1.67) // Higher frame rate is better (60 FPS = 100%)
        
        return (responseScore + memoryScore + cpuScore + accessibilityScore + errorScore + frameScore) / 6.0
    }
    
    /// Check if metrics indicate good quality
    public var isGoodQuality: Bool {
        return overallScore >= 80.0
    }
    
    /// Check if metrics indicate poor quality
    public var isPoorQuality: Bool {
        return overallScore < 60.0
    }
} 