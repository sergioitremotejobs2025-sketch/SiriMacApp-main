import Foundation

// MARK: - Performance Types for PerformanceOptimizer

/// Result of concurrent animation performance measurement
public struct ConcurrentAnimationResult {
    public let animations: [AnimationSystem.AnimationType]
    public let averageResponseTime: TimeInterval
    public let peakMemoryUsage: Double
    public let averageCPUUsage: Double
    public let isOptimized: Bool
    
    public init(animations: [AnimationSystem.AnimationType], 
                averageResponseTime: TimeInterval, 
                peakMemoryUsage: Double, 
                averageCPUUsage: Double, 
                isOptimized: Bool) {
        self.animations = animations
        self.averageResponseTime = averageResponseTime
        self.peakMemoryUsage = peakMemoryUsage
        self.averageCPUUsage = averageCPUUsage
        self.isOptimized = isOptimized
    }
}

/// Report from benchmark stability testing
public struct BenchmarkStabilityReport {
    public let totalRuns: Int
    public let successfulRuns: Int
    public let averageResponseTime: TimeInterval
    public let responseTimeVariance: Double
    public let averageMemoryUsage: Double
    public let memoryUsageVariance: Double
    public let stabilityScore: Double
    public let isStable: Bool
    
    public init(totalRuns: Int, 
                successfulRuns: Int, 
                averageResponseTime: TimeInterval, 
                responseTimeVariance: Double, 
                averageMemoryUsage: Double, 
                memoryUsageVariance: Double, 
                stabilityScore: Double, 
                isStable: Bool) {
        self.totalRuns = totalRuns
        self.successfulRuns = successfulRuns
        self.averageResponseTime = averageResponseTime
        self.responseTimeVariance = responseTimeVariance
        self.averageMemoryUsage = averageMemoryUsage
        self.memoryUsageVariance = memoryUsageVariance
        self.stabilityScore = stabilityScore
        self.isStable = isStable
    }
}

/// Statistics from memory pool management
public struct MemoryPoolStats {
    public let totalAllocations: Int
    public let successfulAllocations: Int
    public let failedAllocations: Int
    public let averageAllocationTime: TimeInterval
    public let peakMemoryUsage: Double
    public let currentMemoryUsage: Double
    public let poolEfficiency: Double
    
    public init(totalAllocations: Int, 
                successfulAllocations: Int, 
                failedAllocations: Int, 
                averageAllocationTime: TimeInterval, 
                peakMemoryUsage: Double, 
                currentMemoryUsage: Double, 
                poolEfficiency: Double) {
        self.totalAllocations = totalAllocations
        self.successfulAllocations = successfulAllocations
        self.failedAllocations = failedAllocations
        self.averageAllocationTime = averageAllocationTime
        self.peakMemoryUsage = peakMemoryUsage
        self.currentMemoryUsage = currentMemoryUsage
        self.poolEfficiency = poolEfficiency
    }
}

/// Garbage collection metrics
public struct GCMetrics {
    public let gcCycles: Int
    public let totalGCTime: TimeInterval
    public let averageGCTime: TimeInterval
    public let memoryFreed: Double
    public let gcEfficiency: Double
    public let lastGCTime: Date?
    
    public init(gcCycles: Int, 
                totalGCTime: TimeInterval, 
                averageGCTime: TimeInterval, 
                memoryFreed: Double, 
                gcEfficiency: Double, 
                lastGCTime: Date?) {
        self.gcCycles = gcCycles
        self.totalGCTime = totalGCTime
        self.averageGCTime = averageGCTime
        self.memoryFreed = memoryFreed
        self.gcEfficiency = gcEfficiency
        self.lastGCTime = lastGCTime
    }
}

/// Thread performance metrics
public struct ThreadMetrics {
    public let activeThreads: Int
    public let totalThreads: Int
    public let averageThreadUtilization: Double
    public let threadSwitchCount: Int
    public let averageSwitchTime: TimeInterval
    public let threadEfficiency: Double
    
    public init(activeThreads: Int, 
                totalThreads: Int, 
                averageThreadUtilization: Double, 
                threadSwitchCount: Int, 
                averageSwitchTime: TimeInterval, 
                threadEfficiency: Double) {
        self.activeThreads = activeThreads
        self.totalThreads = totalThreads
        self.averageThreadUtilization = averageThreadUtilization
        self.threadSwitchCount = threadSwitchCount
        self.averageSwitchTime = averageSwitchTime
        self.threadEfficiency = threadEfficiency
    }
}

/// Result of async operation execution
public struct AsyncOperationResult {
    public let operationsExecuted: Int
    public let successfulOperations: Int
    public let failedOperations: Int
    public let averageExecutionTime: TimeInterval
    public let totalExecutionTime: TimeInterval
    public let concurrencyLevel: Int
    public let efficiency: Double
    
    public init(operationsExecuted: Int, 
                successfulOperations: Int, 
                failedOperations: Int, 
                averageExecutionTime: TimeInterval, 
                totalExecutionTime: TimeInterval, 
                concurrencyLevel: Int, 
                efficiency: Double) {
        self.operationsExecuted = operationsExecuted
        self.successfulOperations = successfulOperations
        self.failedOperations = failedOperations
        self.averageExecutionTime = averageExecutionTime
        self.totalExecutionTime = totalExecutionTime
        self.concurrencyLevel = concurrencyLevel
        self.efficiency = efficiency
    }
}

/// Result of comprehensive optimization
public struct OptimizationResult {
    public let responseTimeOptimized: Bool
    public let memoryOptimized: Bool
    public let cpuOptimized: Bool
    public let regressionPrevented: Bool
    public let finalResponseTime: TimeInterval
    public let finalFrameRate: Double
    public let finalMemoryUsage: Double
    
    public init(responseTimeOptimized: Bool, 
                memoryOptimized: Bool, 
                cpuOptimized: Bool, 
                regressionPrevented: Bool, 
                finalResponseTime: TimeInterval, 
                finalFrameRate: Double, 
                finalMemoryUsage: Double) {
        self.responseTimeOptimized = responseTimeOptimized
        self.memoryOptimized = memoryOptimized
        self.cpuOptimized = cpuOptimized
        self.regressionPrevented = regressionPrevented
        self.finalResponseTime = finalResponseTime
        self.finalFrameRate = finalFrameRate
        self.finalMemoryUsage = finalMemoryUsage
    }
} 