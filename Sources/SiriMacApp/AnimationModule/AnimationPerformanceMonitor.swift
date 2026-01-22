import Foundation
import SwiftUI
import Combine

// MARK: - Performance Metrics

public struct AnimationPerformanceMetrics: Codable, Sendable {
    let frameRate: Double
    let animationDuration: TimeInterval
    let cpuUsage: Double
    let memoryUsage: Double
    let timestamp: Date
    let animationType: AnimationSystem.AnimationType
    
    var isOptimal: Bool {
        return frameRate >= 55.0 && cpuUsage < 80.0 && memoryUsage < 85.0
    }
    
    var performanceScore: Double {
        let frameRateScore = min(frameRate / 60.0, 1.0) * 40.0
        let cpuScore = max(0, (100.0 - cpuUsage) / 100.0) * 30.0
        let memoryScore = max(0, (100.0 - memoryUsage) / 100.0) * 30.0
        return frameRateScore + cpuScore + memoryScore
    }
}

// MARK: - Performance Quality Levels

enum AnimationQualityLevel: String, CaseIterable, Sendable {
    case high = "High"
    case medium = "Medium"
    case low = "Low"
    
    var frameRateTarget: Double {
        switch self {
        case .high: return 60.0
        case .medium: return 45.0
        case .low: return 30.0
        }
    }
    
    var durationMultiplier: Double {
        switch self {
        case .high: return 1.0
        case .medium: return 1.2
        case .low: return 1.5
        }
    }
    
    var complexityReduction: Double {
        switch self {
        case .high: return 1.0
        case .medium: return 0.8
        case .low: return 0.6
        }
    }
}

// MARK: - Performance Optimization Strategy

enum PerformanceOptimizationStrategy: Sendable {
    case maintainQuality
    case reduceQuality
    case skipAnimation
    case useFallback
    
    var description: String {
        switch self {
        case .maintainQuality: return "Maintain current animation quality"
        case .reduceQuality: return "Reduce animation quality for better performance"
        case .skipAnimation: return "Skip animation to maintain system performance"
        case .useFallback: return "Use simplified fallback animation"
        }
    }
}

// MARK: - Performance Report

public struct DetailedAnimationPerformanceReport: Codable, Sendable {
    let averageFrameRate: Double
    let averageCPUUsage: Double
    let averageMemoryUsage: Double
    let totalAnimations: Int
    let failedAnimations: Int
    let optimizationEvents: Int
    let timeRange: ClosedRange<Date>
    let recommendations: [String]
    
    var successRate: Double {
        guard totalAnimations > 0 else { return 0.0 }
        return Double(totalAnimations - failedAnimations) / Double(totalAnimations) * 100.0
    }
    
    var overallPerformanceScore: Double {
        let frameRateScore = min(averageFrameRate / 60.0, 1.0) * 40.0
        let cpuScore = max(0, (100.0 - averageCPUUsage) / 100.0) * 30.0
        let memoryScore = max(0, (100.0 - averageMemoryUsage) / 100.0) * 30.0
        return frameRateScore + cpuScore + memoryScore
    }
}

// MARK: - Animation Performance Monitor

@MainActor
public final class AnimationPerformanceMonitor: ObservableObject {
    
    // MARK: - Properties
    
    private let voiceOverManager: any VoiceOverManagerProtocol
    private var metricsHistory: [AnimationPerformanceMetrics] = []
    private var performanceAlerts: [String] = []
    private var optimizationEvents: [String] = []
    
    // Performance thresholds
    private let frameRateThreshold: Double = 45.0
    private let cpuUsageThreshold: Double = 80.0
    private let memoryUsageThreshold: Double = 85.0
    
    // Current state
    @Published var currentQualityLevel: AnimationQualityLevel = .high
    @Published var isMonitoring: Bool = false
    @Published var lastMetrics: AnimationPerformanceMetrics?
    @Published var performanceScore: Double = 100.0
    
    // Performance tracking
    private var animationStartTimes: [AnimationSystem.AnimationType: Date] = [:]
    private var frameCount: Int = 0
    private var lastFrameTime: Date = Date()
    
    // Enhanced monitoring properties
    @Published var isRealTimeMonitoringEnabled: Bool = false
    @Published var isSystemAvailable: Bool = true
    
    // Peak resource tracking
    private var peakMemoryUsage: UInt64 = 0
    private var peakCPUUsage: Double = 0.0
    
    // Performance baseline
    private var performanceBaseline: PerformanceBaseline?
    
    // Real-time monitoring timer
    private var realTimeMonitoringTimer: Timer?
    private var frameRateTimer: Timer?
    private var resourceTimer: Timer?
    
    // Monitoring task for async operations
    private var monitoringTask: Task<Void, Never>?
    
    // MARK: - Initialization
    
    init(voiceOverManager: any VoiceOverManagerProtocol) {
        self.voiceOverManager = voiceOverManager
        startMonitoring()
    }
    
    // MARK: - Performance Monitoring
    
    public func startMonitoring() {
        isMonitoring = true
        lastFrameTime = Date()
        frameCount = 0
        
        // Start frame rate monitoring
        startFrameRateMonitoring()
        
        // Start resource monitoring
        startResourceMonitoring()
        
        // Initialize performance baseline
        initializePerformanceBaseline()
    }
    
    public func stopMonitoring() {
        isMonitoring = false
        
        // Stop per-second timers
        frameRateTimer?.invalidate()
        frameRateTimer = nil
        resourceTimer?.invalidate()
        resourceTimer = nil
        
        // Stop real-time monitoring
        stopRealTimeMonitoring()
        
        // Cancel any advanced monitoring task
        monitoringTask?.cancel()
        monitoringTask = nil
    }
    
    private func startFrameRateMonitoring() {
        // In a real implementation, this would use CADisplayLink or similar
        // For now, we'll simulate frame rate monitoring
        frameRateTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateFrameRate()
            }
        }
    }
    
    private func startResourceMonitoring() {
        // In a real implementation, this would monitor actual CPU and memory usage
        // For now, we'll simulate resource monitoring
        resourceTimer = Timer.scheduledTimer(withTimeInterval: 0.5, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateResourceUsage()
            }
        }
    }
    
    private func initializePerformanceBaseline() {
        // Create initial baseline from system capabilities
        performanceBaseline = PerformanceBaseline(
            averageDuration: 0.2,
            averageMemoryUsage: 100_000_000, // 100MB
            averageCPUUsage: 30.0
        )
    }
    
    // MARK: - Enhanced Performance Monitoring
    
    func enableRealTimeMonitoring() {
        isRealTimeMonitoringEnabled = true
        startRealTimeMonitoring()
    }
    
    func disableRealTimeMonitoring() {
        isRealTimeMonitoringEnabled = false
        stopRealTimeMonitoring()
    }
    
    private func startRealTimeMonitoring() {
        guard isRealTimeMonitoringEnabled else { return }
        
        realTimeMonitoringTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateRealTimeMetrics()
            }
        }
    }
    
    private func stopRealTimeMonitoring() {
        realTimeMonitoringTimer?.invalidate()
        realTimeMonitoringTimer = nil
    }
    
    private func updateRealTimeMetrics() {
        // Update real-time performance metrics
        let currentMemory = getCurrentMemoryUsage()
        let currentCPU = getCurrentCPUUsage()
        
        // Update peak values
        let memoryBytes = UInt64(currentMemory * 1_000_000) // Convert percentage to bytes
        if memoryBytes > peakMemoryUsage {
            peakMemoryUsage = memoryBytes
        }
        
        if currentCPU > peakCPUUsage {
            peakCPUUsage = currentCPU
        }
        
        // Check for performance issues in real-time
        checkRealTimePerformanceIssues(memory: currentMemory, cpu: currentCPU)
    }
    
    private func checkRealTimePerformanceIssues(memory: Double, cpu: Double) {
        var issues: [String] = []
        
        if memory > memoryUsageThreshold {
            issues.append("High memory usage: \(String(format: "%.1f", memory))%")
        }
        
        if cpu > cpuUsageThreshold {
            issues.append("High CPU usage: \(String(format: "%.1f", cpu))%")
        }
        
        if !issues.isEmpty {
            let alert = "Real-time performance issues: \(issues.joined(separator: ", "))"
            if !performanceAlerts.contains(alert) {
                performanceAlerts.append(alert)
            }
        }
    }
    
    // MARK: - Metrics Collection
    
    public func recordAnimationStart(_ type: AnimationSystem.AnimationType) {
        animationStartTimes[type] = Date()
    }
    
    public func recordAnimationEnd(_ type: AnimationSystem.AnimationType) {
        guard let startTime = animationStartTimes[type] else { return }
        
        let duration = Date().timeIntervalSince(startTime)
        let metrics = AnimationPerformanceMetrics(
            frameRate: calculateCurrentFrameRate(),
            animationDuration: duration,
            cpuUsage: getCurrentCPUUsage(),
            memoryUsage: getCurrentMemoryUsage(),
            timestamp: Date(),
            animationType: type
        )
        
        recordMetrics(metrics)
        animationStartTimes.removeValue(forKey: type)
    }
    
    private func recordMetrics(_ metrics: AnimationPerformanceMetrics) {
        metricsHistory.append(metrics)
        lastMetrics = metrics
        performanceScore = metrics.performanceScore
        
        // Update peak values
        let memoryBytes = UInt64(metrics.memoryUsage * 1_000_000) // Convert percentage to bytes
        if memoryBytes > peakMemoryUsage {
            peakMemoryUsage = memoryBytes
        }
        
        if metrics.cpuUsage > peakCPUUsage {
            peakCPUUsage = metrics.cpuUsage
        }
        
        // Limit history to prevent memory issues
        if metricsHistory.count > 1000 {
            metricsHistory.removeFirst(500)
        }
        
        // Check for performance issues
        Task {
            await checkPerformanceIssues(metrics)
        }
        
        // Update quality level if needed
        Task {
            await updateQualityLevelIfNeeded(metrics)
        }
        
        // Update performance baseline
        updatePerformanceBaseline()
    }
    
    private func updatePerformanceBaseline() {
        guard metricsHistory.count >= 10 else { return }
        
        let recentMetrics = Array(metricsHistory.suffix(10))
        let avgDuration = recentMetrics.map { $0.animationDuration }.reduce(0, +) / Double(recentMetrics.count)
        let avgMemory = recentMetrics.map { $0.memoryUsage }.reduce(0, +) / Double(recentMetrics.count)
        let avgCPU = recentMetrics.map { $0.cpuUsage }.reduce(0, +) / Double(recentMetrics.count)
        
        performanceBaseline = PerformanceBaseline(
            averageDuration: avgDuration,
            averageMemoryUsage: Int(avgMemory), // Keep in MB as expected by PerformanceBaseline
            averageCPUUsage: avgCPU
        )
    }
    
    // MARK: - Performance Analysis
    
    private func checkPerformanceIssues(_ metrics: AnimationPerformanceMetrics) async {
        var issues: [String] = []
        
        if metrics.frameRate < frameRateThreshold {
            issues.append("Low frame rate: \(String(format: "%.1f", metrics.frameRate)) FPS")
        }
        
        if metrics.cpuUsage > cpuUsageThreshold {
            issues.append("High CPU usage: \(String(format: "%.1f", metrics.cpuUsage))%")
        }
        
        if metrics.memoryUsage > memoryUsageThreshold {
            issues.append("High memory usage: \(String(format: "%.1f", metrics.memoryUsage))%")
        }
        
        if !issues.isEmpty {
            let alert = "Performance issues detected: \(issues.joined(separator: ", "))"
            performanceAlerts.append(alert)
            Task {
                await voiceOverManager.announceError(alert)
            }
        }
    }
    
    private func updateQualityLevelIfNeeded(_ metrics: AnimationPerformanceMetrics) async {
        let newQualityLevel = determineOptimalQualityLevel(for: metrics)
        
        if newQualityLevel != currentQualityLevel {
            let oldLevel = currentQualityLevel
            currentQualityLevel = newQualityLevel
            
            let optimizationEvent = "Quality level changed from \(oldLevel.rawValue) to \(newQualityLevel.rawValue)"
            optimizationEvents.append(optimizationEvent)
            
            voiceOverManager.announce("Animation quality adjusted to \(newQualityLevel.rawValue)")
        }
    }
    
    private func determineOptimalQualityLevel(for metrics: AnimationPerformanceMetrics) -> AnimationQualityLevel {
        if metrics.performanceScore >= 80.0 {
            return .high
        } else if metrics.performanceScore >= 60.0 {
            return .medium
        } else {
            return .low
        }
    }
    
    // MARK: - Performance Optimization
    
    func getOptimizationStrategy(for animationType: AnimationSystem.AnimationType) -> PerformanceOptimizationStrategy {
        guard let metrics = lastMetrics else { return .maintainQuality }
        
        if metrics.performanceScore < 30.0 {
            return .skipAnimation
        } else if metrics.performanceScore < 50.0 {
            return .useFallback
        } else if metrics.performanceScore < 70.0 {
            return .reduceQuality
        } else {
            return .maintainQuality
        }
    }
    
    func getOptimizedDuration(for baseDuration: TimeInterval, animationType: AnimationSystem.AnimationType) -> TimeInterval {
        return baseDuration * currentQualityLevel.durationMultiplier
    }
    
    func getOptimizedIntensity(for baseIntensity: Double, animationType: AnimationSystem.AnimationType) -> Double {
        return baseIntensity * currentQualityLevel.complexityReduction
    }
    
    // MARK: - Enhanced Performance Analysis
    
    func getPerformanceBaseline() -> PerformanceBaseline? {
        return performanceBaseline
    }
    
    func detectPerformanceRegression() -> PerformanceRegression? {
        guard let baseline = performanceBaseline,
              let recentMetrics = lastMetrics else { return nil }
        
        let durationIncrease = recentMetrics.animationDuration - baseline.averageDuration
        let memoryIncrease = Int(recentMetrics.memoryUsage) - baseline.averageMemoryUsage
        let cpuIncrease = recentMetrics.cpuUsage - baseline.averageCPUUsage
        
        // Detect regression if performance is significantly worse
        if durationIncrease > baseline.averageDuration * 0.5 ||
           memoryIncrease > baseline.averageMemoryUsage / 3 ||
           cpuIncrease > baseline.averageCPUUsage * 0.5 {
            
            return PerformanceRegression(
                isRegression: true,
                durationIncrease: durationIncrease,
                memoryIncrease: UInt64(memoryIncrease),
                cpuIncrease: cpuIncrease
            )
        }
        
        return nil
    }
    
    func detectPerformanceOptimization() -> PerformanceOptimization? {
        guard let baseline = performanceBaseline,
              let recentMetrics = lastMetrics else { return nil }
        
        let durationDecrease = baseline.averageDuration - recentMetrics.animationDuration
        let memoryDecrease = baseline.averageMemoryUsage - Int(recentMetrics.memoryUsage)
        let cpuDecrease = baseline.averageCPUUsage - recentMetrics.cpuUsage
        
        // Detect optimization if performance is significantly better
        if durationDecrease > baseline.averageDuration * 0.3 ||
           memoryDecrease > baseline.averageMemoryUsage / 5 ||
           cpuDecrease > baseline.averageCPUUsage * 0.3 {
            
            return PerformanceOptimization(
                id: "performance_optimization_\(Date().timeIntervalSince1970)",
                type: .simplifyRendering,
                isApplied: true
            )
        }
        
        return nil
    }
    
    // MARK: - Resource Usage Tracking
    
    func getPeakMemoryUsage() -> UInt64 {
        return peakMemoryUsage
    }
    
    func getPeakCPUUsage() -> Double {
        return peakCPUUsage
    }
    
    // MARK: - Performance Reporting
    
    public func generatePerformanceReport(for timeRange: ClosedRange<Date>? = nil) -> DetailedAnimationPerformanceReport {
        let range = timeRange ?? (Date().addingTimeInterval(-3600)...Date())
        let relevantMetrics = metricsHistory.filter { range.contains($0.timestamp) }
        
        guard !relevantMetrics.isEmpty else {
            return DetailedAnimationPerformanceReport(
                averageFrameRate: 0.0,
                averageCPUUsage: 0.0,
                averageMemoryUsage: 0.0,
                totalAnimations: 0,
                failedAnimations: 0,
                optimizationEvents: optimizationEvents.count,
                timeRange: range,
                recommendations: ["No performance data available for the specified time range"]
            )
        }
        
        let averageFrameRate = relevantMetrics.map { $0.frameRate }.reduce(0, +) / Double(relevantMetrics.count)
        let averageCPUUsage = relevantMetrics.map { $0.cpuUsage }.reduce(0, +) / Double(relevantMetrics.count)
        let averageMemoryUsage = relevantMetrics.map { $0.memoryUsage }.reduce(0, +) / Double(relevantMetrics.count)
        
        let totalAnimations = relevantMetrics.count
        let failedAnimations = relevantMetrics.filter { !$0.isOptimal }.count
        
        let recommendations = generateRecommendations(
            averageFrameRate: averageFrameRate,
            averageCPUUsage: averageCPUUsage,
            averageMemoryUsage: averageMemoryUsage
        )
        
        return DetailedAnimationPerformanceReport(
            averageFrameRate: averageFrameRate,
            averageCPUUsage: averageCPUUsage,
            averageMemoryUsage: averageMemoryUsage,
            totalAnimations: totalAnimations,
            failedAnimations: failedAnimations,
            optimizationEvents: optimizationEvents.count,
            timeRange: range,
            recommendations: recommendations
        )
    }
    
    private func generateRecommendations(averageFrameRate: Double, averageCPUUsage: Double, averageMemoryUsage: Double) -> [String] {
        var recommendations: [String] = []
        
        if averageFrameRate < 45.0 {
            recommendations.append("Consider reducing animation complexity to improve frame rate")
        }
        
        if averageCPUUsage > 80.0 {
            recommendations.append("High CPU usage detected - consider optimizing animation algorithms")
        }
        
        if averageMemoryUsage > 85.0 {
            recommendations.append("High memory usage detected - consider reducing animation cache size")
        }
        
        if recommendations.isEmpty {
            recommendations.append("Performance is optimal - no recommendations needed")
        }
        
        return recommendations
    }
    
    // MARK: - Utility Methods
    
    private func updateFrameRate() {
        frameCount += 1
        let currentTime = Date()
        let timeInterval = currentTime.timeIntervalSince(lastFrameTime)
        
        if timeInterval >= 1.0 {
            // Calculate frame rate for the last second
            _ = Double(frameCount) / timeInterval
            frameCount = 0
            lastFrameTime = currentTime
        }
    }
    
    private func updateResourceUsage() {
        // In a real implementation, this would get actual system resource usage
        // For now, we'll simulate resource monitoring
    }
    
    private func calculateCurrentFrameRate() -> Double {
        // In a real implementation, this would calculate actual frame rate
        // For now, we'll return a simulated value
        return Double.random(in: 45.0...60.0)
    }
    
    private func getCurrentCPUUsage() -> Double {
        // In a real implementation, this would get actual CPU usage
        // For now, we'll return a simulated value
        return Double.random(in: 20.0...90.0)
    }
    
    private func getCurrentMemoryUsage() -> Double {
        // In a real implementation, this would get actual memory usage
        // For now, we'll return a simulated value
        return Double.random(in: 30.0...95.0)
    }
    
    private func getCurrentFrameRate() -> Double {
        // Calculate current frame rate based on recent metrics
        guard let metrics = lastMetrics else { return 60.0 } // Default to 60 FPS
        return metrics.frameRate
    }
    
    private func isPerformanceOptimal() -> Bool {
        guard let metrics = lastMetrics else { return true }
        return metrics.performanceScore >= 70.0
    }
    
    // MARK: - Enhanced Public API
    
    public func getCurrentMetrics() -> AnimationPerformanceMetrics? {
        return lastMetrics
    }
    
    func getPerformanceHistory() -> [AnimationPerformanceMetrics] {
        return metricsHistory
    }
    
    func getPerformanceAlerts() -> [String] {
        return performanceAlerts
    }
    
    func getOptimizationEvents() -> [String] {
        return optimizationEvents
    }
    
    func clearHistory() {
        metricsHistory.removeAll()
        performanceAlerts.removeAll()
        optimizationEvents.removeAll()
        
        // Reset peak values
        peakMemoryUsage = 0
        peakCPUUsage = 0.0
        
        // Reset performance baseline
        performanceBaseline = nil
        initializePerformanceBaseline()
    }
    
    func setQualityLevel(_ level: AnimationQualityLevel) {
        currentQualityLevel = level
    }
    
    // MARK: - New Enhanced Methods
    
    func currentMetrics() async -> [AnimationPerformanceMetric] {
        // Convert current metrics to the expected format
        guard let metrics = lastMetrics else { return [] }
        
        let metric = AnimationPerformanceMetric(
            id: UUID().uuidString,
            type: metrics.animationType.rawValue,
            startTime: CFAbsoluteTime(metrics.timestamp.timeIntervalSince1970),
            endTime: CFAbsoluteTime(metrics.timestamp.timeIntervalSince1970 + metrics.animationDuration),
            duration: metrics.animationDuration,
            frameRate: metrics.frameRate,
            memoryUsage: Int64(metrics.memoryUsage)
        )
        
        return [metric]
    }
    
    func startMetricsCollection() async throws {
        startMonitoring()
    }
    
    func stopMetricsCollection() async {
        stopMonitoring()
    }
    
    func exportPerformanceReport() async -> Data {
        let report = generatePerformanceReport()
        return try! JSONEncoder().encode(report)
    }
    
    func getRealTimeMonitoringData() -> RealTimeMonitoringData {
        return RealTimeMonitoringData(
            timestamp: Date(),
            frameRate: getCurrentFrameRate(),
            cpuUsage: getCurrentCPUUsage(),
            memoryUsage: Double(getCurrentMemoryUsage()),
            isOptimal: isPerformanceOptimal()
        )
    }
    
    func recordAnimationCancellation(_ animationType: AnimationSystem.AnimationType) {
        let cancellationMetrics = AnimationCancellationMetrics(
            animationType: animationType,
            timestamp: Date(),
            wasInProgress: true,
            cancellationReason: "User initiated"
        )
        
        cancellationHistory.append(cancellationMetrics)
        
        // Limit history to prevent memory issues
        if cancellationHistory.count > 50 {
            cancellationHistory.removeFirst(25)
        }
        
        // Update cancellation statistics
        updateCancellationStatistics(for: animationType)
    }
    
    func resetAfterCancellation() {
        // Reset performance monitoring state after cancellation
        isMonitoring = false
        
        // Clear any pending performance data
        // Note: currentMetrics is a computed property, so we don't need to reset it
        
        // Reset monitoring state if monitoring task exists
        if let task = monitoringTask { task.cancel() }
        monitoringTask = nil
        
        // Invalidate timers
        frameRateTimer?.invalidate(); frameRateTimer = nil
        resourceTimer?.invalidate(); resourceTimer = nil
        stopRealTimeMonitoring()
    }

    // MARK: - Disposal
    public func dispose() {
        stopMonitoring()
        clearHistory()
    }
    
    // MARK: - Cancellation Metrics
    
    struct AnimationCancellationMetrics: Codable, Sendable {
        let animationType: AnimationSystem.AnimationType
        let timestamp: Date
        let wasInProgress: Bool
        let cancellationReason: String
    }
    
    private var cancellationHistory: [AnimationCancellationMetrics] = []
    
    private func updateCancellationStatistics(for animationType: AnimationSystem.AnimationType) {
        // Update cancellation statistics for the specific animation type
        _ = cancellationHistory.filter { $0.animationType == animationType }
        
        // Store cancellation statistics
        cancellationStats[animationType, default: CancellationStats()].totalCancellations += 1
        cancellationStats[animationType, default: CancellationStats()].lastCancellation = Date()
    }
    
    private struct CancellationStats {
        var totalCancellations: Int = 0
        var lastCancellation: Date?
    }
    
    private var cancellationStats: [AnimationSystem.AnimationType: CancellationStats] = [:]
    
    func getCancellationStatistics(for animationType: AnimationSystem.AnimationType) -> (total: Int, lastCancellation: Date?) {
        let stats = cancellationStats[animationType, default: CancellationStats()]
        return (total: stats.totalCancellations, lastCancellation: stats.lastCancellation)
    }
    
    // MARK: - Enhanced Performance Monitoring Methods
    
    func getCancellationHistory() -> [AnimationCancellationMetrics] {
        return cancellationHistory
    }
    
    // MARK: - Advanced Performance Monitoring with Swift Concurrency
    
    func startAdvancedMonitoring() async throws {
        guard !isMonitoring else { return }
        
        isMonitoring = true
        
        // Start monitoring task with proper cancellation support
        monitoringTask = Task { [weak self] in
            await self?.runAdvancedMonitoring()
        }
        
        // Start real-time monitoring if enabled
        if isRealTimeMonitoringEnabled {
            startRealTimeMonitoring()
        }
    }
    
    func stopAdvancedMonitoring() async {
        isMonitoring = false
        
        // Cancel monitoring task
        monitoringTask?.cancel()
        monitoringTask = nil
        
        // Stop real-time monitoring
        stopRealTimeMonitoring()
    }
    
    private func runAdvancedMonitoring() async {
        while isMonitoring && !Task.isCancelled {
            do {
                // Collect real-time metrics
                await collectRealTimeMetrics()
                
                // Analyze performance trends
                await analyzePerformanceTrends()
                
                // Check for performance issues
                await checkAdvancedPerformanceIssues()
                
                // Wait before next iteration
                try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
            } catch {
                // Handle cancellation
                if error is CancellationError {
                    break
                }
                
                // Log other errors
                print("Performance monitoring error: \(error)")
            }
        }
    }
    
    private func collectRealTimeMetrics() async {
        let currentMemory = getCurrentMemoryUsage()
        let currentCPU = getCurrentCPUUsage()
        let currentFrameRate = calculateCurrentFrameRate()
        
        // Update peak values atomically
        await updatePeakValues(memory: currentMemory, cpu: currentCPU)
        
        // Check for immediate performance issues
        await checkImmediatePerformanceIssues(
            memory: currentMemory,
            cpu: currentCPU,
            frameRate: currentFrameRate
        )
    }
    
    private func updatePeakValues(memory: Double, cpu: Double) async {
        let memoryBytes = UInt64(memory * 1_000_000)
        if memoryBytes > peakMemoryUsage {
            peakMemoryUsage = memoryBytes
        }
        
        if cpu > peakCPUUsage {
            peakCPUUsage = cpu
        }
    }
    
    private func checkImmediatePerformanceIssues(memory: Double, cpu: Double, frameRate: Double) async {
        var issues: [String] = []
        
        if memory > memoryUsageThreshold {
            issues.append("Critical memory usage: \(String(format: "%.1f", memory))%")
        }
        
        if cpu > cpuUsageThreshold {
            issues.append("Critical CPU usage: \(String(format: "%.1f", cpu))%")
        }
        
        if frameRate < frameRateThreshold {
            issues.append("Critical frame rate: \(String(format: "%.1f", frameRate)) FPS")
        }
        
        if !issues.isEmpty {
            let alert = "Critical performance issues: \(issues.joined(separator: ", "))"
            if !performanceAlerts.contains(alert) {
                performanceAlerts.append(alert)
                
                // Announce critical issues via VoiceOver
                await voiceOverManager.announceError(alert)
            }
        }
    }
    
    private func analyzePerformanceTrends() async {
        guard metricsHistory.count >= 5 else { return }
        
        let recentMetrics = Array(metricsHistory.suffix(5))
        let olderMetrics = Array(metricsHistory.prefix(max(0, metricsHistory.count - 5)))
        
        guard !olderMetrics.isEmpty else { return }
        
        // Calculate trend indicators
        let recentAvgDuration = recentMetrics.map { $0.animationDuration }.reduce(0, +) / Double(recentMetrics.count)
        let olderAvgDuration = olderMetrics.map { $0.animationDuration }.reduce(0, +) / Double(olderMetrics.count)
        
        let recentAvgMemory = recentMetrics.map { $0.memoryUsage }.reduce(0, +) / Double(recentMetrics.count)
        let olderAvgMemory = olderMetrics.map { $0.memoryUsage }.reduce(0, +) / Double(olderMetrics.count)
        
        let recentAvgCPU = recentMetrics.map { $0.cpuUsage }.reduce(0, +) / Double(recentMetrics.count)
        let olderAvgCPU = olderMetrics.map { $0.cpuUsage }.reduce(0, +) / Double(olderMetrics.count)
        
        // Detect trends
        let durationTrend = recentAvgDuration - olderAvgDuration
        let memoryTrend = recentAvgMemory - olderAvgMemory
        let cpuTrend = recentAvgCPU - olderAvgCPU
        
        // Generate trend-based recommendations
        await generateTrendBasedRecommendations(
            durationTrend: durationTrend,
            memoryTrend: memoryTrend,
            cpuTrend: cpuTrend
        )
    }
    
    private func generateTrendBasedRecommendations(durationTrend: TimeInterval, memoryTrend: Double, cpuTrend: Double) async {
        var recommendations: [String] = []
        
        if durationTrend > 0.1 {
            recommendations.append("Animation duration is increasing - consider optimization")
        }
        
        if memoryTrend > 10.0 {
            recommendations.append("Memory usage is trending upward - check for memory leaks")
        }
        
        if cpuTrend > 15.0 {
            recommendations.append("CPU usage is increasing - consider reducing animation complexity")
        }
        
        if !recommendations.isEmpty {
            let recommendation = "Performance trends: \(recommendations.joined(separator: ", "))"
            optimizationEvents.append(recommendation)
        }
    }
    
    private func checkAdvancedPerformanceIssues() async {
        guard let metrics = lastMetrics else { return }
        
        // Check for performance degradation patterns
        let degradationPattern = await detectPerformanceDegradationPattern(metrics)
        
        if degradationPattern.isDegrading {
            let alert = "Performance degradation detected: \(degradationPattern.reason)"
            if !performanceAlerts.contains(alert) {
                performanceAlerts.append(alert)
                
                // Suggest optimization strategy
                let strategy = getOptimizationStrategy(for: metrics.animationType)
                let suggestion = "Suggested action: \(strategy.description)"
                optimizationEvents.append(suggestion)
                
                // Announce via VoiceOver
                voiceOverManager.announce("Performance degradation detected. \(suggestion)")
            }
        }
    }
    
    private func detectPerformanceDegradationPattern(_ metrics: AnimationPerformanceMetrics) async -> PerformanceDegradationPattern {
        guard let baseline = performanceBaseline else {
            return PerformanceDegradationPattern(isDegrading: false, reason: "No baseline available")
        }
        
        let durationIncrease = metrics.animationDuration - baseline.averageDuration
        let memoryIncrease = metrics.memoryUsage - (Double(baseline.averageMemoryUsage) / 1_000_000)
        let cpuIncrease = metrics.cpuUsage - baseline.averageCPUUsage
        
        let isDegrading = durationIncrease > baseline.averageDuration * 0.3 ||
                          memoryIncrease > Double(baseline.averageMemoryUsage) / 1_000_000 * 0.2 ||
                          cpuIncrease > baseline.averageCPUUsage * 0.3
        
        var reasons: [String] = []
        if durationIncrease > baseline.averageDuration * 0.3 {
            reasons.append("Duration increased by \(String(format: "%.2f", durationIncrease))s")
        }
        if memoryIncrease > Double(baseline.averageMemoryUsage) / 1_000_000 * 0.2 {
            reasons.append("Memory usage increased by \(String(format: "%.1f", memoryIncrease))%")
        }
        if cpuIncrease > baseline.averageCPUUsage * 0.3 {
            reasons.append("CPU usage increased by \(String(format: "%.1f", cpuIncrease))%")
        }
        
        return PerformanceDegradationPattern(
            isDegrading: isDegrading,
            reason: reasons.isEmpty ? "No degradation detected" : reasons.joined(separator: ", ")
        )
    }
    
    // MARK: - Performance Degradation Pattern
    
    struct PerformanceDegradationPattern: Sendable {
        let isDegrading: Bool
        let reason: String
    }
    
    // MARK: - Enhanced Public API with Swift Concurrency
    
    func getPerformanceMetricsAsync() async -> [AnimationPerformanceMetrics] {
        return metricsHistory
    }
    
    func getPerformanceAlertsAsync() async -> [String] {
        return performanceAlerts
    }
    
    func getOptimizationEventsAsync() async -> [String] {
        return optimizationEvents
    }
    
    func clearPerformanceDataAsync() async {
        clearHistory()
    }
    
    func exportPerformanceDataAsync() async throws -> Data {
        let report = generatePerformanceReport()
        return try JSONEncoder().encode(report)
    }
    
    func importPerformanceDataAsync(_ data: Data) async throws {
        let decoder = JSONDecoder()
        let importedReport = try decoder.decode(DetailedAnimationPerformanceReport.self, from: data)
        
        // Process imported data
        // This is a simplified implementation - in a real app, you might want to merge or replace data
        print("Imported performance report for time range: \(importedReport.timeRange)")
    }
    
    func getPerformanceHealthStatusAsync() async -> PerformanceHealthStatus {
        let metrics = await getPerformanceMetricsAsync()
        let alerts = await getPerformanceAlertsAsync()
        let events = await getOptimizationEventsAsync()
        
        let healthScore = calculateHealthScore(metrics: metrics, alerts: alerts, events: events)
        let status = determineHealthStatus(score: healthScore)
        
        return PerformanceHealthStatus(
            score: healthScore,
            status: status,
            recommendations: generateHealthRecommendations(score: healthScore, alerts: alerts)
        )
    }
    
    private func calculateHealthScore(metrics: [AnimationPerformanceMetrics], alerts: [String], events: [String]) -> Double {
        guard !metrics.isEmpty else { return 100.0 }
        
        let avgPerformanceScore = metrics.map { $0.performanceScore }.reduce(0, +) / Double(metrics.count)
        let alertPenalty = Double(alerts.count) * 5.0
        let eventBonus = Double(events.count) * 2.0
        
        return max(0.0, min(100.0, avgPerformanceScore - alertPenalty + eventBonus))
    }
    
    private func determineHealthStatus(score: Double) -> String {
        switch score {
        case 80...100:
            return "Excellent"
        case 60..<80:
            return "Good"
        case 40..<60:
            return "Fair"
        case 20..<40:
            return "Poor"
        default:
            return "Critical"
        }
    }
    
    private func generateHealthRecommendations(score: Double, alerts: [String]) -> [String] {
        var recommendations: [String] = []
        
        if score < 60 {
            recommendations.append("Consider reducing animation complexity")
            recommendations.append("Monitor system resource usage")
            recommendations.append("Review performance alerts for specific issues")
        }
        
        if alerts.count > 5 {
            recommendations.append("High number of performance alerts - investigate root causes")
        }
        
        if recommendations.isEmpty {
            recommendations.append("Performance is healthy - continue monitoring")
        }
        
        return recommendations
    }
    
    // MARK: - Performance Health Status
    
    struct PerformanceHealthStatus: Sendable {
        let score: Double
        let status: String
        let recommendations: [String]
    }
} 