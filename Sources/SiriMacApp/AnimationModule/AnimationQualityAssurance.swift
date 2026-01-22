// Subtask 3.8: Animation Quality Assurance Framework
import Foundation
import SwiftUI
import Combine

// MARK: - Quality Metrics

struct AnimationQualityMetrics: Codable {
    let performanceScore: Double
    let accessibilityScore: Double
    let errorRate: Double
    let userSatisfactionScore: Double
    let timestamp: Date
    
    var overallScore: Double {
        return (performanceScore + accessibilityScore + (100 - errorRate) + userSatisfactionScore) / 4.0
    }
    
    var qualityLevel: QualityLevel {
        if overallScore >= 90 { return .excellent }
        else if overallScore >= 80 { return .good }
        else if overallScore >= 70 { return .fair }
        else { return .poor }
    }
}

enum QualityLevel: String, CaseIterable {
    case excellent = "Excellent"
    case good = "Good"
    case fair = "Fair"
    case poor = "Poor"
    
    var color: Color {
        switch self {
        case .excellent: return .green
        case .good: return .blue
        case .fair: return .orange
        case .poor: return .red
        }
    }
}

// MARK: - Performance Benchmarks

struct PerformanceBenchmark {
    let animationType: AnimationSystem.AnimationType
    let targetFrameRate: Double
    let maxDuration: TimeInterval
    let maxCPUUsage: Double
    let maxMemoryUsage: Double
    
    static let menuAppearance = PerformanceBenchmark(
        animationType: .menuAppearance,
        targetFrameRate: 60.0,
        maxDuration: 0.3,
        maxCPUUsage: 80.0,
        maxMemoryUsage: 85.0
    )
    
    static let menuDisappearance = PerformanceBenchmark(
        animationType: .menuDisappearance,
        targetFrameRate: 60.0,
        maxDuration: 0.2,
        maxCPUUsage: 80.0,
        maxMemoryUsage: 85.0
    )
    
    static let menuItemHover = PerformanceBenchmark(
        animationType: .menuItemHover,
        targetFrameRate: 60.0,
        maxDuration: 0.15,
        maxCPUUsage: 80.0,
        maxMemoryUsage: 85.0
    )
}

// MARK: - Quality Assurance Report

struct QualityAssuranceReport {
    let metrics: AnimationQualityMetrics
    let performanceBenchmarks: [AnimationSystem.AnimationType: Bool]
    let accessibilityIssues: [String]
    let errorSummary: ErrorSummary
    let recommendations: [String]
    let timestamp: Date
    
    struct ErrorSummary {
        let totalErrors: Int
        let criticalErrors: Int
        let warningErrors: Int
        let errorRate: Double
    }
}

// MARK: - Animation Quality Assurance

@MainActor
final class AnimationQualityAssurance: ObservableObject {
    
    // MARK: - Properties
    
    private let animationSystem: AnimationSystem
    private let performanceMonitor: AnimationPerformanceMonitor
    private let errorHandler: AnimationErrorHandler
    private let feedbackCollector: AnimationFeedbackCollector
    private let voiceOverManager: any VoiceOverManagerProtocol
    
    // Quality tracking
    @Published var currentQualityMetrics: AnimationQualityMetrics?
    @Published var qualityHistory: [AnimationQualityMetrics] = []
    @Published var isMonitoring: Bool = false
    @Published var lastReport: QualityAssuranceReport?
    
    // Performance benchmarks
    private let benchmarks: [PerformanceBenchmark] = [
        .menuAppearance, .menuDisappearance, .menuItemHover
    ]
    
    // Monitoring
    private var monitoringTimer: Timer?
    private var qualityAlerts: [String] = []
    
    // MARK: - Initialization
    
    init(
        animationSystem: AnimationSystem,
        performanceMonitor: AnimationPerformanceMonitor,
        errorHandler: AnimationErrorHandler,
        feedbackCollector: AnimationFeedbackCollector,
        voiceOverManager: any VoiceOverManagerProtocol
    ) {
        self.animationSystem = animationSystem
        self.performanceMonitor = performanceMonitor
        self.errorHandler = errorHandler
        self.feedbackCollector = feedbackCollector
        self.voiceOverManager = voiceOverManager
    }
    
    // MARK: - Quality Monitoring
    
    func startQualityMonitoring(interval: TimeInterval = 30.0) {
        isMonitoring = true
        
        monitoringTimer = Timer.scheduledTimer(withTimeInterval: interval, repeats: true) { [weak self] _ in
            Task { @MainActor in
                await self?.performQualityCheck()
            }
        }
        
        // Perform initial quality check
        Task { @MainActor in
            await performQualityCheck()
        }
    }
    
    func stopQualityMonitoring() {
        isMonitoring = false
        monitoringTimer?.invalidate()
        monitoringTimer = nil
    }
    
    private func performQualityCheck() async {
        let metrics = calculateQualityMetrics()
        currentQualityMetrics = metrics
        qualityHistory.append(metrics)
        
        // Limit history to prevent memory issues
        if qualityHistory.count > 1000 {
            qualityHistory.removeFirst(500)
        }
        
        // Check for quality issues
        checkQualityIssues(metrics)
        
        // Generate report
        lastReport = await generateQualityReport(metrics)
    }
    
    // MARK: - Quality Metrics Calculation
    
    private func calculateQualityMetrics() -> AnimationQualityMetrics {
        let performanceScore = calculatePerformanceScore()
        let accessibilityScore = calculateAccessibilityScore()
        let errorRate = calculateErrorRate()
        let userSatisfactionScore = calculateUserSatisfactionScore()
        
        return AnimationQualityMetrics(
            performanceScore: performanceScore,
            accessibilityScore: accessibilityScore,
            errorRate: errorRate,
            userSatisfactionScore: userSatisfactionScore,
            timestamp: Date()
        )
    }
    
    private func calculatePerformanceScore() -> Double {
        guard let metrics = performanceMonitor.getCurrentMetrics() else { return 0.0 }
        
        let frameRateScore = min(metrics.frameRate / 60.0, 1.0) * 40.0
        let cpuScore = max(0, (100.0 - metrics.cpuUsage) / 100.0) * 30.0
        let memoryScore = max(0, (100.0 - metrics.memoryUsage) / 100.0) * 30.0
        
        return frameRateScore + cpuScore + memoryScore
    }
    
    private func calculateAccessibilityScore() -> Double {
        var score = 100.0
        
        // Check VoiceOver integration
        if !voiceOverManager.isVoiceOverRunning {
            score -= 10.0
        }
        
        // Check reduced motion compliance
        if voiceOverManager.isReducedMotionEnabled && animationSystem.enableAnimations {
            score -= 20.0
        }
        
        // Check accessibility compliance
        let complianceScore = animationSystem.getAccessibilityComplianceScore()
        score = Double(complianceScore)
        
        return max(0, score)
    }
    
    private func calculateErrorRate() -> Double {
        let totalErrors = errorHandler.getTotalErrorCount()
        let totalAnimations = performanceMonitor.getPerformanceHistory().count
        
        guard totalAnimations > 0 else { return 0.0 }
        
        return Double(totalErrors) / Double(totalAnimations) * 100.0
    }
    
    private func calculateUserSatisfactionScore() -> Double {
        let feedbackCount = feedbackCollector.getFeedbackCount()
        
        if feedbackCount == 0 {
            return 85.0 // Default score when no feedback
        }
        
        let recentFeedback = feedbackCollector.getRecentFeedback(limit: 10)
        let positiveFeedback = recentFeedback.filter { $0.severity == .low || $0.severity == .medium }
        _ = recentFeedback.filter { $0.severity == .high || $0.severity == .critical }
        
        let positiveRatio = Double(positiveFeedback.count) / Double(recentFeedback.count)
        return positiveRatio * 100.0
    }
    
    // MARK: - Performance Benchmarking
    
    func runPerformanceBenchmarks() async -> [AnimationSystem.AnimationType: Bool] {
        var results: [AnimationSystem.AnimationType: Bool] = [:]
        
        for benchmark in benchmarks {
            let passed = await testPerformanceBenchmark(benchmark)
            results[benchmark.animationType] = passed
        }
        
        return results
    }
    
    private func testPerformanceBenchmark(_ benchmark: PerformanceBenchmark) async -> Bool {
        // Record performance before animation
        _ = performanceMonitor.getCurrentMetrics()
        
        // Perform animation
        switch benchmark.animationType {
        case .menuAppearance:
            await animationSystem.startMenuAppearanceAnimation()
        case .menuDisappearance:
            await animationSystem.startMenuDisappearanceAnimation()
        case .menuItemHover:
            await animationSystem.startMenuItemHoverAnimation()
        default:
            break
        }
        
        // Get performance after animation
        let endMetrics = performanceMonitor.getCurrentMetrics()
        
        // Check if performance meets benchmarks
        guard let metrics = endMetrics else { return false }
        
        let frameRatePassed = metrics.frameRate >= benchmark.targetFrameRate
        let cpuPassed = metrics.cpuUsage <= benchmark.maxCPUUsage
        let memoryPassed = metrics.memoryUsage <= benchmark.maxMemoryUsage
        
        return frameRatePassed && cpuPassed && memoryPassed
    }
    
    // MARK: - Quality Issue Detection
    
    private func checkQualityIssues(_ metrics: AnimationQualityMetrics) {
        var issues: [String] = []
        
        if metrics.performanceScore < 70.0 {
            issues.append("Performance score is below threshold: \(String(format: "%.1f", metrics.performanceScore))")
        }
        
        if metrics.accessibilityScore < 80.0 {
            issues.append("Accessibility score is below threshold: \(String(format: "%.1f", metrics.accessibilityScore))")
        }
        
        if metrics.errorRate > 10.0 {
            issues.append("Error rate is too high: \(String(format: "%.1f", metrics.errorRate))%")
        }
        
        if metrics.userSatisfactionScore < 70.0 {
            issues.append("User satisfaction score is low: \(String(format: "%.1f", metrics.userSatisfactionScore))")
        }
        
        if !issues.isEmpty {
            let alert = "Quality issues detected: \(issues.joined(separator: "; "))"
            qualityAlerts.append(alert)
            Task {
                await voiceOverManager.announceError(alert)
            }
        }
    }
    
    // MARK: - Quality Report Generation
    
    func generateQualityReport(_ metrics: AnimationQualityMetrics? = nil) async -> QualityAssuranceReport {
        let currentMetrics = metrics ?? calculateQualityMetrics()
        let benchmarks = await runPerformanceBenchmarks()
        let accessibilityIssues = await getAccessibilityIssues()
        let errorSummary = await getErrorSummary()
        let recommendations = generateRecommendations(currentMetrics)
        
        return QualityAssuranceReport(
            metrics: currentMetrics,
            performanceBenchmarks: benchmarks,
            accessibilityIssues: accessibilityIssues,
            errorSummary: errorSummary,
            recommendations: recommendations,
            timestamp: Date()
        )
    }
    
    private func getAccessibilityIssues() async -> [String] {
        var issues: [String] = []
        
        if !voiceOverManager.isVoiceOverRunning {
            issues.append("VoiceOver is not running")
        }
        
        if voiceOverManager.isReducedMotionEnabled && animationSystem.enableAnimations {
            issues.append("Animations enabled while reduced motion is active")
        }
        
        let complianceScore = animationSystem.getAccessibilityComplianceScore()
        if complianceScore < 80 {
            issues.append("Accessibility compliance score is low: \(complianceScore)")
        }
        
        return issues
    }
    
    private func getErrorSummary() async -> QualityAssuranceReport.ErrorSummary {
        let totalErrors = errorHandler.getTotalErrorCount()
        let errorHistory = await errorHandler.getErrorHistory()
        
        let criticalErrors = errorHistory.filter { error in
            if case .timingFailure = error { return true }
            if case .systemResourceFailure = error { return true }
            return false
        }.count
        
        let warningErrors = errorHistory.filter { error in
            if case .voiceOverAnnouncementFailure = error { return true }
            if case .delegateCallbackFailure = error { return true }
            return false
        }.count
        
        let totalAnimations = performanceMonitor.getPerformanceHistory().count
        let errorRate = totalAnimations > 0 ? Double(totalErrors) / Double(totalAnimations) * 100.0 : 0.0
        
        return QualityAssuranceReport.ErrorSummary(
            totalErrors: totalErrors,
            criticalErrors: criticalErrors,
            warningErrors: warningErrors,
            errorRate: errorRate
        )
    }
    
    private func generateRecommendations(_ metrics: AnimationQualityMetrics) -> [String] {
        var recommendations: [String] = []
        
        if metrics.performanceScore < 80.0 {
            recommendations.append("Optimize animation performance to improve frame rate and reduce resource usage")
        }
        
        if metrics.accessibilityScore < 90.0 {
            recommendations.append("Improve accessibility compliance and VoiceOver integration")
        }
        
        if metrics.errorRate > 5.0 {
            recommendations.append("Investigate and fix animation errors to reduce error rate")
        }
        
        if metrics.userSatisfactionScore < 80.0 {
            recommendations.append("Address user feedback and improve animation user experience")
        }
        
        if recommendations.isEmpty {
            recommendations.append("Animation system quality is excellent - no immediate improvements needed")
        }
        
        return recommendations
    }
    
    // MARK: - Public API
    
    func getCurrentQualityLevel() -> QualityLevel {
        return currentQualityMetrics?.qualityLevel ?? .fair
    }
    
    func getQualityTrend() -> [AnimationQualityMetrics] {
        return Array(qualityHistory.suffix(10))
    }
    
    func getQualityAlerts() -> [String] {
        return qualityAlerts
    }
    
    func clearQualityAlerts() {
        qualityAlerts.removeAll()
    }
    
    func exportQualityData() -> String {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted
        
        do {
            let data = try encoder.encode(qualityHistory)
            return String(data: data, encoding: .utf8) ?? "Export failed"
        } catch {
            return "Export failed: \(error.localizedDescription)"
        }
    }
    
    func getQualityScore() -> Double {
        return currentQualityMetrics?.overallScore ?? 0.0
    }
    
    func isQualityAcceptable() -> Bool {
        guard let metrics = currentQualityMetrics else { return false }
        return metrics.overallScore >= 80.0
    }
} 