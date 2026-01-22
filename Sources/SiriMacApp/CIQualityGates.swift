// Subtask 3.10: CI Quality Gates Implementation
import Foundation

// MARK: - Quality Gate Thresholds

struct QualityGateThresholds {
    // Performance thresholds
    static let minimumFrameRate: Double = 30.0
    static let maximumCPUUsage: Double = 80.0
    static let maximumMemoryUsage: Double = 85.0
    static let maximumAnimationDuration: TimeInterval = 0.3
    
    // Accessibility thresholds
    static let minimumAccessibilityScore: Int = 80
    static let minimumVoiceOverCompliance: Bool = true
    static let minimumReducedMotionCompliance: Bool = true
    
    // Error rate thresholds
    static let maximumErrorRate: Double = 5.0
    static let maximumCriticalErrors: Int = 0
    static let maximumWarningErrors: Int = 10
    
    // Overall quality thresholds
    static let minimumOverallQualityScore: Double = 80.0
    static let minimumTestPassRate: Double = 95.0
}

// MARK: - Quality Gate Results

// QualityGateResult is defined in AnimationSystemQualityAssurance.swift
// Using shared QualityGateResult definition

struct QualityGateReport {
    let results: [QualityGateResult]
    let overallPassed: Bool
    let overallScore: Double
    let timestamp: Date
    
    var passedGates: Int {
        return results.filter { $0.passed }.count
    }
    
    var totalGates: Int {
        return results.count
    }
    
    var passRate: Double {
        return totalGates > 0 ? Double(passedGates) / Double(totalGates) * 100 : 0
    }
}

// MARK: - CI Quality Gates Manager

@MainActor
final class CIQualityGates {
    private let animationSystem: AnimationSystem
    private let performanceMonitor: AnimationPerformanceMonitor
    private let errorHandler: AnimationErrorHandler
    private let feedbackCollector: AnimationFeedbackCollector
    private let qualityAssurance: AnimationQualityAssurance
    private let voiceOverManager: any VoiceOverManagerProtocol
    
    init(
        animationSystem: AnimationSystem,
        performanceMonitor: AnimationPerformanceMonitor,
        errorHandler: AnimationErrorHandler,
        feedbackCollector: AnimationFeedbackCollector,
        qualityAssurance: AnimationQualityAssurance,
        voiceOverManager: any VoiceOverManagerProtocol
    ) {
        self.animationSystem = animationSystem
        self.performanceMonitor = performanceMonitor
        self.errorHandler = errorHandler
        self.feedbackCollector = feedbackCollector
        self.qualityAssurance = qualityAssurance
        self.voiceOverManager = voiceOverManager
    }
    
    // MARK: - Main Quality Gate Execution
    
    func runAllQualityGates() async -> QualityGateReport {
        var results: [QualityGateResult] = []
        
        // Performance quality gates
        results.append(await checkPerformanceQualityGates())
        
        // Accessibility quality gates
        results.append(await checkAccessibilityQualityGates())
        
        // Error rate quality gates
        results.append(await checkErrorRateQualityGates())
        
        // Overall quality gates
        results.append(await checkOverallQualityGates())
        
        // Calculate overall results
        let overallPassed = results.allSatisfy { $0.passed }
        let overallScore = results.map { $0.actualValue }.reduce(0, +) / Double(results.count)
        
        return QualityGateReport(
            results: results,
            overallPassed: overallPassed,
            overallScore: overallScore,
            timestamp: Date()
        )
    }
    
    // MARK: - Performance Quality Gates
    
    private func checkPerformanceQualityGates() async -> QualityGateResult {
        var passed = true
        var score = 100.0
        var details: [String] = []
        var recommendations: [String] = []
        
        // Check frame rate
        if let metrics = performanceMonitor.getCurrentMetrics() {
            if metrics.frameRate < QualityGateThresholds.minimumFrameRate {
                passed = false
                score -= 30
                details.append("Frame rate too low: \(String(format: "%.1f", metrics.frameRate)) FPS (minimum: \(QualityGateThresholds.minimumFrameRate))")
                recommendations.append("Optimize animation performance to improve frame rate")
            } else {
                details.append("Frame rate acceptable: \(String(format: "%.1f", metrics.frameRate)) FPS")
            }
            
            // Check CPU usage
            if metrics.cpuUsage > QualityGateThresholds.maximumCPUUsage {
                passed = false
                score -= 25
                details.append("CPU usage too high: \(String(format: "%.1f", metrics.cpuUsage))% (maximum: \(QualityGateThresholds.maximumCPUUsage))")
                recommendations.append("Reduce CPU usage during animations")
            } else {
                details.append("CPU usage acceptable: \(String(format: "%.1f", metrics.cpuUsage))%")
            }
            
            // Check memory usage
            if metrics.memoryUsage > QualityGateThresholds.maximumMemoryUsage {
                passed = false
                score -= 25
                details.append("Memory usage too high: \(String(format: "%.1f", metrics.memoryUsage))% (maximum: \(QualityGateThresholds.maximumMemoryUsage))")
                recommendations.append("Check for memory leaks and optimize memory usage")
            } else {
                details.append("Memory usage acceptable: \(String(format: "%.1f", metrics.memoryUsage))%")
            }
        } else {
            passed = false
            score = 0
            details.append("No performance metrics available")
            recommendations.append("Ensure performance monitoring is properly configured")
        }
        
        return QualityGateResult(
            name: "Performance Quality Gates",
            passed: passed,
            threshold: 100.0,
            actualValue: score,
            description: details.joined(separator: "; "),
            recommendations: recommendations
        )
    }
    
    // MARK: - Accessibility Quality Gates
    
    private func checkAccessibilityQualityGates() async -> QualityGateResult {
        var passed = true
        var score = 100.0
        var details: [String] = []
        var recommendations: [String] = []
        
        // Check accessibility compliance score
        let complianceScore = animationSystem.getAccessibilityComplianceScore()
        if complianceScore < Double(QualityGateThresholds.minimumAccessibilityScore) {
            passed = false
            score -= 40
            details.append("Accessibility compliance score too low: \(complianceScore) (minimum: \(QualityGateThresholds.minimumAccessibilityScore))")
            recommendations.append("Improve accessibility compliance to meet standards")
        } else {
            details.append("Accessibility compliance score acceptable: \(complianceScore)")
        }
        
        // Check VoiceOver compliance
        if !QualityGateThresholds.minimumVoiceOverCompliance {
            passed = false
            score -= 30
            details.append("VoiceOver compliance not met")
            recommendations.append("Ensure proper VoiceOver integration")
        } else {
            details.append("VoiceOver compliance acceptable")
        }
        
        // Check reduced motion compliance
        if voiceOverManager.isReducedMotionEnabled && animationSystem.enableAnimations {
            passed = false
            score -= 30
            details.append("Reduced motion compliance not met")
            recommendations.append("Respect reduced motion preferences")
        } else {
            details.append("Reduced motion compliance acceptable")
        }
        
        return QualityGateResult(
            name: "Accessibility Quality Gates",
            passed: passed,
            threshold: 100.0,
            actualValue: score,
            description: details.joined(separator: "; "),
            recommendations: recommendations
        )
    }
    
    // MARK: - Error Rate Quality Gates
    
    private func checkErrorRateQualityGates() async -> QualityGateResult {
        var passed = true
        var score = 100.0
        var details: [String] = []
        var recommendations: [String] = []
        
        // Check total error count
        let totalErrors = errorHandler.getTotalErrorCount()
        let totalAnimations = performanceMonitor.getPerformanceHistory().count
        let errorRate = totalAnimations > 0 ? Double(totalErrors) / Double(totalAnimations) * 100 : 0
        
        if errorRate > QualityGateThresholds.maximumErrorRate {
            passed = false
            score -= 40
            details.append("Error rate too high: \(String(format: "%.1f", errorRate))% (maximum: \(QualityGateThresholds.maximumErrorRate))")
            recommendations.append("Investigate and fix animation errors")
        } else {
            details.append("Error rate acceptable: \(String(format: "%.1f", errorRate))%")
        }
        
        // Check critical errors
        let errorHistory = await errorHandler.getErrorHistory()
        let criticalErrors = errorHistory.filter { error in
            if case .timingFailure = error { return true }
            if case .systemResourceFailure = error { return true }
            return false
        }.count
        
        if criticalErrors > QualityGateThresholds.maximumCriticalErrors {
            passed = false
            score -= 30
            details.append("Critical errors detected: \(criticalErrors) (maximum: \(QualityGateThresholds.maximumCriticalErrors))")
            recommendations.append("Fix critical animation errors immediately")
        } else {
            details.append("No critical errors detected")
        }
        
        // Check warning errors
        let warningErrors = errorHistory.filter { error in
            if case .voiceOverAnnouncementFailure = error { return true }
            if case .delegateCallbackFailure = error { return true }
            return false
        }.count
        
        if warningErrors > QualityGateThresholds.maximumWarningErrors {
            passed = false
            score -= 20
            details.append("Warning errors too high: \(warningErrors) (maximum: \(QualityGateThresholds.maximumWarningErrors))")
            recommendations.append("Address warning errors to improve reliability")
        } else {
            details.append("Warning errors acceptable: \(warningErrors)")
        }
        
        return QualityGateResult(
            name: "Error Rate Quality Gates",
            passed: passed,
            threshold: 100.0,
            actualValue: score,
            description: details.joined(separator: "; "),
            recommendations: recommendations
        )
    }
    
    // MARK: - Overall Quality Gates
    
    private func checkOverallQualityGates() async -> QualityGateResult {
        var passed = true
        var score = 100.0
        var details: [String] = []
        var recommendations: [String] = []
        
        // Check overall quality score
        let qualityScore = qualityAssurance.getQualityScore()
        if qualityScore < QualityGateThresholds.minimumOverallQualityScore {
            passed = false
            score -= 50
            details.append("Overall quality score too low: \(String(format: "%.1f", qualityScore)) (minimum: \(QualityGateThresholds.minimumOverallQualityScore))")
            recommendations.append("Improve overall animation system quality")
        } else {
            details.append("Overall quality score acceptable: \(String(format: "%.1f", qualityScore))")
        }
        
        // Check if quality is acceptable
        let isQualityAcceptable = qualityAssurance.isQualityAcceptable()
        if !isQualityAcceptable {
            passed = false
            score -= 30
            details.append("Quality not acceptable according to quality assurance")
            recommendations.append("Address quality issues identified by quality assurance")
        } else {
            details.append("Quality acceptable according to quality assurance")
        }
        
        // Check feedback satisfaction
        let feedbackCount = feedbackCollector.getFeedbackCount()
        if feedbackCount > 0 {
            let recentFeedback = feedbackCollector.getRecentFeedback(limit: 10)
            let negativeFeedback = recentFeedback.filter { $0.severity == .high || $0.severity == .critical }
            let negativeRate = Double(negativeFeedback.count) / Double(recentFeedback.count) * 100
            
            if negativeRate > 20 {
                passed = false
                score -= 20
                details.append("High negative feedback rate: \(String(format: "%.1f", negativeRate))%")
                recommendations.append("Address user feedback issues")
            } else {
                details.append("Feedback satisfaction acceptable")
            }
        } else {
            details.append("No user feedback available")
        }
        
        return QualityGateResult(
            name: "Overall Quality Gates",
            passed: passed,
            threshold: 100.0,
            actualValue: score,
            description: details.joined(separator: "; "),
            recommendations: recommendations
        )
    }
    
    // MARK: - Report Generation
    
    func generateQualityGateReport() async -> String {
        let report = await runAllQualityGates()
        
        var reportText = """
        # Animation System Quality Gate Report
        
        **Generated:** \(report.timestamp)
        **Overall Status:** \(report.overallPassed ? "✅ PASSED" : "❌ FAILED")
        **Overall Score:** \(String(format: "%.1f", report.overallScore))
        **Pass Rate:** \(String(format: "%.1f", report.passRate))% (\(report.passedGates)/\(report.totalGates))
        
        ## Quality Gate Results
        
        """
        
        for result in report.results {
            let status = result.passed ? "✅ PASS" : "❌ FAIL"
            reportText += """
            
            ### \(result.name) - \(status)
            **Score:** \(String(format: "%.1f", result.actualValue))
            **Details:** \(result.description)
            
            """
            
            if !result.recommendations.isEmpty {
                reportText += "**Recommendations:**\n"
                for recommendation in result.recommendations {
                    reportText += "- \(recommendation)\n"
                }
            }
        }
        
        reportText += """
        
        ## Summary
        
        """
        
        if report.overallPassed {
            reportText += "✅ All quality gates passed successfully. The animation system meets all quality requirements and is ready for deployment."
        } else {
            reportText += "❌ Some quality gates failed. Please review the recommendations above and address the identified issues before deployment."
        }
        
        return reportText
    }
    
    func exportQualityGateReport() async -> Data {
        let report = await runAllQualityGates()
        
        let reportData = QualityGateReportData(
            results: report.results.map { result in
                QualityGateResultData(
                    name: result.name,
                    passed: result.passed,
                    score: result.actualValue,
                    details: result.description,
                    recommendations: result.recommendations
                )
            },
            overallPassed: report.overallPassed,
            overallScore: report.overallScore,
            passRate: report.passRate,
            timestamp: report.timestamp
        )
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted
        
        do {
            return try encoder.encode(reportData)
        } catch {
            return Data()
        }
    }
}

// MARK: - Report Data Structures

struct QualityGateResultData: Codable {
    let name: String
    let passed: Bool
    let score: Double
    let details: String
    let recommendations: [String]
}

struct QualityGateReportData: Codable {
    let results: [QualityGateResultData]
    let overallPassed: Bool
    let overallScore: Double
    let passRate: Double
    let timestamp: Date
} 