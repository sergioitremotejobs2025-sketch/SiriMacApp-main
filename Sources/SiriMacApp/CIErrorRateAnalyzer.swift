// Subtask 3.10: CI Error Rate Analyzer
import Foundation

// MARK: - Error Analysis Results

struct ErrorAnalysisResult {
    let errorMetrics: ErrorMetrics
    let errorHistory: [ErrorEntry]
    let criticalErrors: [ErrorEntry]
    let warningErrors: [ErrorEntry]
    let errorTrend: ErrorTrend
    let recommendations: [String]
    let timestamp: Date
}

// ErrorMetrics is defined in AnimationSystemQualityAssurance.swift
// Using shared ErrorMetrics definition

struct ErrorEntry {
    let id: UUID
    let errorType: AnimationError
    let animationType: AnimationSystem.AnimationType
    let timestamp: Date
    let severity: ErrorSeverity
    let description: String
    let recovered: Bool
    let recoveryTime: TimeInterval?
}

// ErrorSeverity is defined in AnimationErrorHandling.swift
// Using shared ErrorSeverity definition

enum ErrorSeverity: String, CaseIterable {
    case critical = "Critical"
    case high = "High"
    case medium = "Medium"
    case low = "Low"
    case warning = "Warning"
    case info = "Info"
}

enum ErrorTrend: String, CaseIterable {
    case decreasing = "Decreasing"
    case stable = "Stable"
    case increasing = "Increasing"
    case unknown = "Unknown"
}

// MARK: - CI Error Rate Analyzer

@MainActor
final class CIErrorRateAnalyzer {
    private let errorHandler: AnimationErrorHandler
    private let performanceMonitor: AnimationPerformanceMonitor
    private let qualityAssurance: AnimationQualityAssurance
    
    init(
        errorHandler: AnimationErrorHandler,
        performanceMonitor: AnimationPerformanceMonitor,
        qualityAssurance: AnimationQualityAssurance
    ) {
        self.errorHandler = errorHandler
        self.performanceMonitor = performanceMonitor
        self.qualityAssurance = qualityAssurance
    }
    
    // MARK: - Main Error Analysis
    
    func analyzeErrorRates() async -> ErrorAnalysisResult {
        // Get error history
        let errorHistory = await getErrorHistory()
        
        // Calculate error metrics
        let errorMetrics = calculateErrorMetrics(from: errorHistory)
        
        // Categorize errors
        let criticalErrors = categorizeErrors(errorHistory, severity: .critical)
        let warningErrors = categorizeErrors(errorHistory, severity: .warning)
        
        // Determine error trend
        let errorTrend = determineErrorTrend(errorHistory)
        
        // Generate recommendations
        let recommendations = generateRecommendations(
            metrics: errorMetrics,
            errorHistory: errorHistory,
            criticalErrors: criticalErrors,
            warningErrors: warningErrors,
            trend: errorTrend
        )
        
        return ErrorAnalysisResult(
            errorMetrics: errorMetrics,
            errorHistory: errorHistory,
            criticalErrors: criticalErrors,
            warningErrors: warningErrors,
            errorTrend: errorTrend,
            recommendations: recommendations,
            timestamp: Date()
        )
    }
    
    // MARK: - Error History Processing
    
    private func getErrorHistory() async -> [ErrorEntry] {
        let rawErrors = await errorHandler.getErrorHistory()
        var errorEntries: [ErrorEntry] = []
        
        for (index, error) in rawErrors.enumerated() {
            let entry = ErrorEntry(
                id: UUID(),
                errorType: error,
                animationType: getAnimationType(for: error),
                timestamp: Date().addingTimeInterval(-Double(index * 60)), // Simulate timestamps
                severity: getErrorSeverity(for: error),
                description: error.localizedDescription,
                recovered: isErrorRecovered(error),
                recoveryTime: getRecoveryTime(for: error)
            )
            errorEntries.append(entry)
        }
        
        return errorEntries
    }
    
    private func getAnimationType(for error: AnimationError) -> AnimationSystem.AnimationType {
        // Determine animation type from error context
        // This would require more sophisticated analysis
        return .menuAppearance
    }
    
    private func getErrorSeverity(for error: AnimationError) -> ErrorSeverity {
        switch error {
        case .initializationFailed:
            return .critical
        case .performanceThresholdExceeded:
            return .high
        case .qualityCheckFailed:
            return .medium
        case .themeNotFound:
            return .low
        case .feedbackSubmissionFailed:
            return .low
        case .monitoringError:
            return .medium
        case .deploymentError:
            return .critical
        case .timingFailure:
            return .critical
        case .voiceOverAnnouncementFailure:
            return .warning
        case .delegateCallbackFailure:
            return .warning
        case .systemResourceFailure:
            return .critical
        case .accessibilityFailure:
            return .critical
        case .fallbackFailure:
            return .critical
        case .systemError:
            return .critical
        case .performanceError:
            return .high
        case .qualityError:
            return .medium
        case .feedbackError:
            return .low
        case .themeError:
            return .low
        case .ciError:
            return .medium
        }
    }
    
    private func isErrorRecovered(_ error: AnimationError) -> Bool {
        // Check if error was recovered
        // This would require tracking recovery attempts
        return errorHandler.isErrorRecoverable(error)
    }
    
    private func getRecoveryTime(for error: AnimationError) -> TimeInterval? {
        // Get recovery time for error
        // This would require tracking recovery timing
        return nil
    }
    
    // MARK: - Error Metrics Calculation
    
    private func calculateErrorMetrics(from errorHistory: [ErrorEntry]) -> ErrorMetrics {
        let totalErrors = errorHistory.count
        let totalAnimations = performanceMonitor.getPerformanceHistory().count
        let errorRate = totalAnimations > 0 ? Double(totalErrors) / Double(totalAnimations) * 100 : 0
        
        let lastError = errorHistory.last?.description
        let errorTypes = Array(Set(errorHistory.map { $0.errorType.localizedDescription }))
        
        return ErrorMetrics(
            errorCount: totalErrors,
            errorRate: errorRate,
            lastError: lastError,
            errorTypes: errorTypes
        )
    }
    
    private func calculateErrorScore(
        totalErrors: Int,
        criticalErrors: Int,
        errorRate: Double,
        recoveryRate: Double
    ) -> Int {
        var score = 100
        
        // Deduct points for total errors
        score -= min(totalErrors * 2, 40)
        
        // Deduct points for critical errors
        score -= min(criticalErrors * 5, 30)
        
        // Deduct points for high error rate
        if errorRate > 10 {
            score -= 20
        } else if errorRate > 5 {
            score -= 10
        }
        
        // Add points for good recovery rate
        if recoveryRate >= 90 {
            score += 10
        } else if recoveryRate >= 80 {
            score += 5
        }
        
        return max(0, score)
    }
    
    // MARK: - Error Categorization
    
    private func categorizeErrors(_ errors: [ErrorEntry], severity: ErrorSeverity) -> [ErrorEntry] {
        return errors.filter { $0.severity == severity }
    }
    
    // MARK: - Error Trend Analysis
    
    private func determineErrorTrend(_ errorHistory: [ErrorEntry]) -> ErrorTrend {
        guard errorHistory.count >= 10 else {
            return .unknown
        }
        
        // Split errors into recent and older groups
        let recentErrors = Array(errorHistory.prefix(5))
        let olderErrors = Array(errorHistory.suffix(5))
        
        let recentCount = recentErrors.count
        let olderCount = olderErrors.count
        
        if recentCount < olderCount {
            return .decreasing
        } else if recentCount > olderCount {
            return .increasing
        } else {
            return .stable
        }
    }
    
    // MARK: - Recommendations Generation
    
    private func generateRecommendations(
        metrics: ErrorMetrics,
        errorHistory: [ErrorEntry],
        criticalErrors: [ErrorEntry],
        warningErrors: [ErrorEntry],
        trend: ErrorTrend
    ) -> [String] {
        var recommendations: [String] = []
        
        // Check total error count
        if metrics.errorCount > 20 {
            recommendations.append("High total error count (\(metrics.errorCount)) - investigate root causes")
        }
        
        // Check critical errors
        let criticalErrorCount = criticalErrors.count
        if criticalErrorCount > 0 {
            recommendations.append("Critical errors detected (\(criticalErrorCount)) - fix immediately")
        }
        
        // Check error rate
        if metrics.errorRate > 10 {
            recommendations.append("Error rate too high (\(String(format: "%.1f", metrics.errorRate))%) - implement better error handling")
        } else if metrics.errorRate > 5 {
            recommendations.append("Error rate elevated (\(String(format: "%.1f", metrics.errorRate))%) - monitor closely")
        }
        
        // Check recovery rate (calculate from error history)
        let recoveredErrors = errorHistory.filter { $0.recovered }.count
        let recoveryRate = errorHistory.isEmpty ? 100.0 : Double(recoveredErrors) / Double(errorHistory.count) * 100
        if recoveryRate < 80 {
            recommendations.append("Low error recovery rate (\(String(format: "%.1f", recoveryRate))%) - improve error recovery mechanisms")
        }
        
        // Check error trend
        switch trend {
        case .increasing:
            recommendations.append("Error trend is increasing - investigate recent changes")
        case .stable:
            if metrics.errorCount > 0 {
                recommendations.append("Error trend is stable but errors exist - implement preventive measures")
            }
        case .decreasing:
            recommendations.append("Error trend is decreasing - continue current practices")
        case .unknown:
            recommendations.append("Error trend unknown - collect more data")
        }
        
        // Specific error type recommendations
        if !criticalErrors.isEmpty {
            let timingFailures = criticalErrors.filter { 
                if case .timingFailure = $0.errorType { return true }
                return false
            }
            if !timingFailures.isEmpty {
                recommendations.append("Timing failures detected - optimize animation timing")
            }
            
            let resourceFailures = criticalErrors.filter {
                if case .systemResourceFailure = $0.errorType { return true }
                return false
            }
            if !resourceFailures.isEmpty {
                recommendations.append("System resource failures detected - check resource management")
            }
        }
        
        if !warningErrors.isEmpty {
            let voiceOverFailures = warningErrors.filter {
                if case .voiceOverAnnouncementFailure = $0.errorType { return true }
                return false
            }
            if !voiceOverFailures.isEmpty {
                recommendations.append("VoiceOver announcement failures - improve accessibility integration")
            }
            
            let delegateFailures = warningErrors.filter {
                if case .delegateCallbackFailure = $0.errorType { return true }
                return false
            }
            if !delegateFailures.isEmpty {
                recommendations.append("Delegate callback failures - check delegate implementations")
            }
        }
        
        // General recommendations
        if recommendations.isEmpty {
            recommendations.append("Error rates are within acceptable limits")
        } else {
            recommendations.append("Implement comprehensive error monitoring and alerting")
            recommendations.append("Add automated error recovery mechanisms")
        }
        
        return recommendations
    }
    
    // MARK: - Report Generation
    
    func generateErrorReport() async -> String {
        let analysis = await analyzeErrorRates()
        
        var report = """
        # Animation System Error Rate Report
        
        **Generated:** \(analysis.timestamp)
        **Error Count:** \(analysis.errorMetrics.errorCount)
        **Error Trend:** \(analysis.errorTrend.rawValue)
        
        ## Error Metrics
        
        - **Error Count:** \(analysis.errorMetrics.errorCount)
        - **Error Rate:** \(String(format: "%.1f", analysis.errorMetrics.errorRate))%
        - **Last Error:** \(analysis.errorMetrics.lastError ?? "None")
        - **Error Types:** \(analysis.errorMetrics.errorTypes.joined(separator: ", "))
        
        ## Error Breakdown
        
        ### Critical Errors (\(analysis.criticalErrors.count))
        
        """
        
        for error in analysis.criticalErrors {
            report += """
        - **\(error.errorType.localizedDescription)**
          - Animation Type: \(error.animationType.rawValue)
          - Timestamp: \(error.timestamp)
          - Recovered: \(error.recovered ? "Yes" : "No")
          
        """
        }
        
        report += """
        
        ### Warning Errors (\(analysis.warningErrors.count))
        
        """
        
        for error in analysis.warningErrors {
            report += """
        - **\(error.errorType.localizedDescription)**
          - Animation Type: \(error.animationType.rawValue)
          - Timestamp: \(error.timestamp)
          - Recovered: \(error.recovered ? "Yes" : "No")
          
        """
        }
        
        report += """
        
        ## Recommendations
        
        """
        
        for recommendation in analysis.recommendations {
            report += "- \(recommendation)\n"
        }
        
        return report
    }
    
    func exportErrorReport() async -> Data {
        let analysis = await analyzeErrorRates()
        
        let reportData = ErrorReportData(
            errorMetrics: ErrorMetricsData(
                errorCount: analysis.errorMetrics.errorCount,
                errorRate: analysis.errorMetrics.errorRate,
                lastError: analysis.errorMetrics.lastError ?? "",
                errorTypes: analysis.errorMetrics.errorTypes
            ),
            criticalErrors: analysis.criticalErrors.map { error in
                ErrorEntryData(
                    id: error.id.uuidString,
                    errorType: error.errorType.localizedDescription,
                    animationType: error.animationType.rawValue,
                    timestamp: error.timestamp,
                    severity: error.severity.rawValue,
                    description: error.description,
                    recovered: error.recovered,
                    recoveryTime: error.recoveryTime
                )
            },
            warningErrors: analysis.warningErrors.map { error in
                ErrorEntryData(
                    id: error.id.uuidString,
                    errorType: error.errorType.localizedDescription,
                    animationType: error.animationType.rawValue,
                    timestamp: error.timestamp,
                    severity: error.severity.rawValue,
                    description: error.description,
                    recovered: error.recovered,
                    recoveryTime: error.recoveryTime
                )
            },
            errorTrend: analysis.errorTrend.rawValue,
            recommendations: analysis.recommendations,
            timestamp: analysis.timestamp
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

struct ErrorMetricsData: Codable {
    let errorCount: Int
    let errorRate: Double
    let lastError: String
    let errorTypes: [String]
}

struct ErrorEntryData: Codable {
    let id: String
    let errorType: String
    let animationType: String
    let timestamp: Date
    let severity: String
    let description: String
    let recovered: Bool
    let recoveryTime: TimeInterval?
}

struct ErrorReportData: Codable {
    let errorMetrics: ErrorMetricsData
    let criticalErrors: [ErrorEntryData]
    let warningErrors: [ErrorEntryData]
    let errorTrend: String
    let recommendations: [String]
    let timestamp: Date
} 