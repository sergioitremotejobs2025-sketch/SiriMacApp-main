import Foundation
import SwiftUI

// MARK: - Animation Performance Manager

/// Manages animation performance monitoring and metrics
@MainActor
public class AnimationPerformanceManager: AnimationPerformanceManagerProtocol, ObservableObject {

    // MARK: - Properties

    @Published public private(set) var isInitialized: Bool = false
    @Published public private(set) var isMonitoring: Bool = false
    
    private var performanceMetrics: [AnimationPerformanceMetric] = []
    private var monitoringStartTime: CFAbsoluteTime?

    // MARK: - Initialization

    public init() {
        // Initialize the manager
        Task {
            try? await initialize()
        }
    }

    // MARK: - Initialization

    public func initialize() async throws {
        // Set up any necessary initialization
        isInitialized = true
    }
    
    public func shutdown() async {
        // Clean up resources and stop monitoring
        isInitialized = false
        isMonitoring = false
        monitoringStartTime = nil
        performanceMetrics.removeAll()
    }

    // MARK: - Performance Monitoring

    public func startPerformanceMonitoring() async throws {
        guard isInitialized else {
            throw AnimationPerformanceError.notInitialized
        }

        guard !isMonitoring else {
            throw AnimationPerformanceError.monitoringAlreadyActive
        }

        // Start monitoring
        isMonitoring = true
        monitoringStartTime = CFAbsoluteTimeGetCurrent()
    }

    public func stopPerformanceMonitoring() async {
        guard isInitialized else { return }

        // Stop monitoring
        isMonitoring = false
        monitoringStartTime = nil
    }

    public func getPerformanceMetrics() async -> [AnimationPerformanceMetric] {
        return performanceMetrics
    }

    public func getPerformanceReport() async -> AnimationPerformanceReport {
        guard !performanceMetrics.isEmpty else {
            return AnimationPerformanceReport(
                totalAnimations: 0,
                averageDuration: 0.0,
                averageFrameRate: 60.0, // Default frame rate
                peakMemoryUsage: 0,
                metrics: [],
                timestamp: Date()
            )
        }

        let totalAnimations = performanceMetrics.count
        let averageDuration = performanceMetrics.map { $0.duration }.reduce(0, +) / Double(totalAnimations)
        let averageMemoryUsage = performanceMetrics.map { $0.memoryUsage }.reduce(0, +) / Int64(totalAnimations)
        // Note: AnimationPerformanceMetric doesn't have cpuUsage, using default value

        _ = analyzePerformanceTrends()
        _ = generateRecommendations()

        return AnimationPerformanceReport(
            totalAnimations: totalAnimations,
            averageDuration: averageDuration,
            averageFrameRate: 60.0, // Default frame rate
            peakMemoryUsage: averageMemoryUsage,
            metrics: performanceMetrics,
            timestamp: Date()
        )
    }

    public func getPerformanceScore() async -> Double {
        guard !performanceMetrics.isEmpty else {
            return 0.0
        }

        let totalDuration = performanceMetrics.map { $0.duration }.reduce(0, +)
        let averageDuration = totalDuration / Double(performanceMetrics.count)

        // Simple scoring: lower duration is better
        return 1.0 - (averageDuration / 0.1) // Assuming a target duration of 0.1s
    }

    // MARK: - Helper Methods

    /// Records a performance metric
    public func recordMetric(_ metric: AnimationPerformanceMetric) {
        performanceMetrics.append(metric)
    }

    /// Clears all performance metrics
    public func clearMetrics() {
        performanceMetrics.removeAll()
    }

    /// Analyzes performance trends
    private func analyzePerformanceTrends() -> String {
        guard performanceMetrics.count >= 2 else {
            return "Insufficient data for trend analysis"
        }

        let recentMetrics = Array(performanceMetrics.suffix(5))
        let averageDuration = recentMetrics.map { $0.duration }.reduce(0, +) / Double(recentMetrics.count)
        
        if averageDuration < 0.1 {
            return "Performance is excellent"
        } else if averageDuration < 0.3 {
            return "Performance is good"
        } else if averageDuration < 0.5 {
            return "Performance is acceptable"
        } else {
            return "Performance needs improvement"
        }
    }

    /// Generates performance recommendations
    private func generateRecommendations() -> String {
        var recommendations: [String] = []

        if performanceMetrics.isEmpty {
            recommendations.append("Start collecting performance data")
            return recommendations.joined(separator: "; ")
        }

        let averageDuration = performanceMetrics.map { $0.duration }.reduce(0, +) / Double(performanceMetrics.count)
        let averageMemoryUsage = performanceMetrics.map { $0.memoryUsage }.reduce(0, +) / Int64(performanceMetrics.count)

        if averageDuration > 0.5 {
            recommendations.append("Consider optimizing animation duration")
        }

        if averageMemoryUsage > 100_000_000 { // 100MB
            recommendations.append("Monitor memory usage for potential leaks")
        }

        if recommendations.isEmpty {
            recommendations.append("Performance is within acceptable ranges")
        }

        return recommendations.joined(separator: "; ")
    }
}

// MARK: - Animation Performance Error

public enum AnimationPerformanceError: LocalizedError, Sendable {
    case notInitialized
    case monitoringAlreadyActive
    case monitoringNotActive
    
    public var errorDescription: String? {
        switch self {
        case .notInitialized:
            return "Animation performance manager is not initialized"
        case .monitoringAlreadyActive:
            return "Performance monitoring is already active"
        case .monitoringNotActive:
            return "Performance monitoring is not active"
        }
    }
}
