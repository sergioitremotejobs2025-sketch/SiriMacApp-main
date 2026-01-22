import Foundation

/// Hotkey Analytics and Performance Monitoring - REFACTOR PHASE Enhancement
/// Comprehensive tracking and analytics for hotkey system performance and usage
/// Provides telemetry, performance monitoring, and usage analytics capabilities
@MainActor
public class HotkeyAnalytics {
    
    // MARK: - Singleton Instance
    
    public static let shared = HotkeyAnalytics()
    
    private init() {
        setupPerformanceMonitoring()
    }
    
    // MARK: - Performance Tracking
    
    private var operationMetrics: [String: OperationMetrics] = [:]
    private var performanceHistory: [PerformanceDataPoint] = []
    private let metricsLock = NSLock()
    
    // MARK: - Usage Statistics
    
    private var usageStatistics: UsageStatistics = UsageStatistics()
    private var errorFrequency: [HotkeyError: Int] = [:]
    
    // MARK: - Performance Monitoring
    
    public func trackOperationStart(_ operation: String) -> String {
        let operationId = UUID().uuidString
        let startTime = CFAbsoluteTimeGetCurrent()
        
        metricsLock.lock()
        operationMetrics[operationId] = OperationMetrics(
            operation: operation,
            startTime: startTime,
            operationId: operationId
        )
        metricsLock.unlock()
        
        return operationId
    }
    
    public func trackOperationEnd(_ operationId: String, success: Bool, error: HotkeyError? = nil) {
        let endTime = CFAbsoluteTimeGetCurrent()
        
        metricsLock.lock()
        defer { metricsLock.unlock() }
        
        guard let metrics = operationMetrics[operationId] else { return }
        
        let duration = endTime - metrics.startTime
        let dataPoint = PerformanceDataPoint(
            operation: metrics.operation,
            duration: duration,
            success: success,
            error: error,
            timestamp: Date()
        )
        
        performanceHistory.append(dataPoint)
        operationMetrics.removeValue(forKey: operationId)
        
        // Update usage statistics
        updateUsageStatistics(operation: metrics.operation, duration: duration, success: success)
        
        // Track errors
        if let error = error {
            errorFrequency[error, default: 0] += 1
        }
        
        // Check performance thresholds
        checkPerformanceThresholds(dataPoint)
        
        // Maintain history size (keep last 1000 operations)
        if performanceHistory.count > 1000 {
            performanceHistory.removeFirst(performanceHistory.count - 1000)
        }
    }
    
    // MARK: - Analytics Events
    
    public func trackHotkeyConfigured(_ configuration: HotkeyConfiguration, duration: TimeInterval) {
        trackAnalyticsEvent(
            "hotkey_configured",
            parameters: [
                "action": configuration.action.rawValue,
                "key_code": configuration.hotkey.keyCode,
                "modifier_count": configuration.hotkey.modifiers.count,
                "duration_ms": duration * 1000
            ]
        )
        
        usageStatistics.totalConfigurations += 1
        usageStatistics.lastConfigurationDate = Date()
    }
    
    public func trackConflictDetected(_ conflictType: ConflictType, conflictingEntity: String?) {
        trackAnalyticsEvent(
            "hotkey_conflict_detected",
            parameters: [
                "conflict_type": conflictType.rawValue,
                "conflicting_entity": conflictingEntity ?? "unknown"
            ]
        )
        
        usageStatistics.conflictsDetected += 1
    }
    
    public func trackValidationFailure(_ error: HotkeyError, configuration: HotkeyConfiguration) {
        trackAnalyticsEvent(
            "hotkey_validation_failed",
            parameters: [
                "error_type": error.localizedDescription,
                "action": configuration.action.rawValue,
                "key_code": configuration.hotkey.keyCode
            ]
        )
        
        usageStatistics.validationFailures += 1
    }
    
    public func trackPerformanceWarning(_ operation: String, duration: TimeInterval, threshold: TimeInterval) {
        trackAnalyticsEvent(
            "hotkey_performance_warning",
            parameters: [
                "operation": operation,
                "duration_ms": duration * 1000,
                "threshold_ms": threshold * 1000,
                "percentage_over": ((duration - threshold) / threshold) * 100
            ]
        )
    }
    
    // MARK: - Performance Analysis
    
    public func getOperationPerformanceReport(_ operation: String? = nil) -> PerformanceReport {
        metricsLock.lock()
        defer { metricsLock.unlock() }
        
        let filteredHistory = operation != nil ? 
            performanceHistory.filter { $0.operation == operation } : 
            performanceHistory
        
        guard !filteredHistory.isEmpty else {
            return PerformanceReport(
                operation: operation ?? "all",
                averageDuration: 0,
                medianDuration: 0,
                successRate: 0,
                totalOperations: 0,
                performanceIssues: []
            )
        }
        
        let durations = filteredHistory.map { $0.duration }
        let successfulOperations = filteredHistory.filter { $0.success }.count
        
        let averageDuration = durations.reduce(0, +) / Double(durations.count)
        let sortedDurations = durations.sorted()
        let medianDuration = sortedDurations[sortedDurations.count / 2]
        let successRate = Double(successfulOperations) / Double(filteredHistory.count)
        
        let performanceIssues = identifyPerformanceIssues(filteredHistory)
        
        return PerformanceReport(
            operation: operation ?? "all",
            averageDuration: averageDuration,
            medianDuration: medianDuration,
            successRate: successRate,
            totalOperations: filteredHistory.count,
            performanceIssues: performanceIssues
        )
    }
    
    public func getUsageStatistics() -> UsageStatistics {
        return usageStatistics
    }
    
    public func getErrorFrequency() -> [HotkeyError: Int] {
        return errorFrequency
    }
    
    // MARK: - System Health Monitoring
    
    public func getSystemHealthReport() -> SystemHealthReport {
        let performanceReport = getOperationPerformanceReport()
        let memoryUsage = getMemoryUsage()
        let errorRate = calculateErrorRate()
        
        let healthScore = calculateHealthScore(
            performanceReport: performanceReport,
            memoryUsage: memoryUsage,
            errorRate: errorRate
        )
        
        return SystemHealthReport(
            healthScore: healthScore,
            performanceReport: performanceReport,
            memoryUsage: memoryUsage,
            errorRate: errorRate,
            recommendations: generateHealthRecommendations(healthScore)
        )
    }
    
    // MARK: - Private Implementation
    
    private func setupPerformanceMonitoring() {
        // Initialize performance monitoring
        usageStatistics = UsageStatistics()
        
        // Setup periodic cleanup
        Timer.scheduledTimer(withTimeInterval: 300, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            Task { await self.performPeriodicCleanup() }
        }
    }
    
    private func updateUsageStatistics(operation: String, duration: TimeInterval, success: Bool) {
        usageStatistics.totalOperations += 1
        usageStatistics.totalDuration += duration
        
        if success {
            usageStatistics.successfulOperations += 1
        }
        
        usageStatistics.lastOperationDate = Date()
    }
    
    private func checkPerformanceThresholds(_ dataPoint: PerformanceDataPoint) {
        if dataPoint.duration > HotkeyPerformanceThresholds.warningThreshold {
            trackPerformanceWarning(
                dataPoint.operation,
                duration: dataPoint.duration,
                threshold: HotkeyPerformanceThresholds.warningThreshold
            )
        }
    }
    
    public func trackAnalyticsEvent(_ event: String, parameters: [String: Any]) {
        // In a real implementation, this would send data to analytics service
        print("Analytics Event: \(event), Parameters: \(parameters)")
    }
    
    private func identifyPerformanceIssues(_ history: [PerformanceDataPoint]) -> [String] {
        var issues: [String] = []
        
        let recentHistory = history.suffix(100) // Last 100 operations
        let slowOperations = recentHistory.filter { $0.duration > HotkeyPerformanceThresholds.criticalThreshold }
        
        if slowOperations.count > 5 {
            issues.append("Multiple slow operations detected in recent history")
        }
        
        let failureRate = Double(recentHistory.filter { !$0.success }.count) / Double(recentHistory.count)
        if failureRate > 0.1 {
            issues.append("High failure rate detected: \(Int(failureRate * 100))%")
        }
        
        return issues
    }
    
    private func getMemoryUsage() -> Double {
        // Simplified memory usage calculation
        let processInfo = ProcessInfo.processInfo
        return Double(processInfo.physicalMemory) / (1024 * 1024) // MB
    }
    
    private func calculateErrorRate() -> Double {
        let totalErrors = errorFrequency.values.reduce(0, +)
        guard usageStatistics.totalOperations > 0 else { return 0 }
        return Double(totalErrors) / Double(usageStatistics.totalOperations)
    }
    
    private func calculateHealthScore(performanceReport: PerformanceReport, memoryUsage: Double, errorRate: Double) -> Double {
        var score: Double = 100
        
        // Performance score impact
        if performanceReport.averageDuration > HotkeyPerformanceThresholds.criticalThreshold {
            score -= 30
        } else if performanceReport.averageDuration > HotkeyPerformanceThresholds.warningThreshold {
            score -= 15
        }
        
        // Success rate impact
        if performanceReport.successRate < 0.9 {
            score -= 25
        } else if performanceReport.successRate < 0.95 {
            score -= 10
        }
        
        // Error rate impact
        if errorRate > 0.1 {
            score -= 20
        } else if errorRate > 0.05 {
            score -= 10
        }
        
        return max(0, score)
    }
    
    private func generateHealthRecommendations(_ healthScore: Double) -> [String] {
        var recommendations: [String] = []
        
        if healthScore < 50 {
            recommendations.append("System performance is degraded. Consider restarting the application.")
        } else if healthScore < 75 {
            recommendations.append("Minor performance issues detected. Monitor system closely.")
        }
        
        if errorFrequency.count > 3 {
            recommendations.append("Multiple error types detected. Review error logs for patterns.")
        }
        
        return recommendations
    }
    
    private func performPeriodicCleanup() {
        metricsLock.lock()
        defer { metricsLock.unlock() }
        
        // Clean up old performance history
        let cutoffDate = Date().addingTimeInterval(-3600) // 1 hour ago
        performanceHistory.removeAll { $0.timestamp < cutoffDate }
        
        // Reset error frequency if it gets too large
        if errorFrequency.count > 100 {
            errorFrequency.removeAll()
        }
    }
}

// MARK: - Supporting Types

public struct OperationMetrics {
    let operation: String
    let startTime: CFAbsoluteTime
    let operationId: String
}

public struct PerformanceDataPoint {
    let operation: String
    let duration: TimeInterval
    let success: Bool
    let error: HotkeyError?
    let timestamp: Date
}

public struct PerformanceReport {
    let operation: String
    let averageDuration: TimeInterval
    let medianDuration: TimeInterval
    let successRate: Double
    let totalOperations: Int
    let performanceIssues: [String]
}

public struct UsageStatistics {
    var totalOperations: Int = 0
    var successfulOperations: Int = 0
    var totalDuration: TimeInterval = 0
    var totalConfigurations: Int = 0
    var conflictsDetected: Int = 0
    var validationFailures: Int = 0
    var lastOperationDate: Date?
    var lastConfigurationDate: Date?
}

public struct SystemHealthReport {
    let healthScore: Double
    let performanceReport: PerformanceReport
    let memoryUsage: Double
    let errorRate: Double
    let recommendations: [String]
}