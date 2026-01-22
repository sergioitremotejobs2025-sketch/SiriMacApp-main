import Foundation
import SwiftUI

// MARK: - Animation Module Types

// MARK: - Animation Feedback Types

public struct AnimationFeedback: Sendable, Codable, Identifiable {
    public let id: String
    public let type: FeedbackType
    public let rating: Int
    public let comment: String
    public let timestamp: Date
    public let severity: FeedbackSeverity
    public let title: String
    public let description: String
    public let isAnonymous: Bool
    
    public init(
        id: String = UUID().uuidString,
        type: FeedbackType,
        rating: Int,
        comment: String,
        timestamp: Date = Date(),
        severity: FeedbackSeverity = .medium,
        title: String = "",
        description: String = "",
        isAnonymous: Bool = true
    ) {
        self.id = id
        self.type = type
        self.rating = rating
        self.comment = comment
        self.timestamp = timestamp
        self.severity = severity
        self.title = title
        self.description = description
        self.isAnonymous = isAnonymous
    }
}

public enum FeedbackType: String, Sendable, Codable, CaseIterable {
    case positive = "Positive"
    case negative = "Negative"
    case suggestion = "Suggestion"
    case bug = "Bug"
    case performanceIssue = "Performance Issue"
    case accessibilityProblem = "Accessibility Problem"
    case general = "General"
    
    public var description: String {
        switch self {
        case .positive:
            return "Positive feedback about animation performance or user experience"
        case .negative:
            return "Negative feedback about animation issues or problems"
        case .suggestion:
            return "Suggestions for improving animations or user experience"
        case .bug:
            return "Bug reports related to animation functionality"
        case .performanceIssue:
            return "Performance-related issues with animations"
        case .accessibilityProblem:
            return "Accessibility issues with animations"
        case .general:
            return "General feedback about the animation system"
        }
    }
}

public enum FeedbackSeverity: String, Sendable, Codable, CaseIterable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
    case critical = "Critical"
    
    public var color: Color {
        switch self {
        case .low:
            return .green
        case .medium:
            return .yellow
        case .high:
            return .orange
        case .critical:
            return .red
        }
    }
}

// MARK: - CI Pipeline Types

public struct CIPipelineResult: Sendable, Codable {
    public let success: Bool
    public let duration: TimeInterval
    public let testsPassed: Int
    public let testsFailed: Int
    
    public init(success: Bool, duration: TimeInterval, testsPassed: Int, testsFailed: Int) {
        self.success = success
        self.duration = duration
        self.testsPassed = testsPassed
        self.testsFailed = testsFailed
    }
}

// MARK: - Animation Performance Types

public struct AnimationPerformanceMetric: Sendable, Codable, Identifiable {
    public let id: String
    public let type: String
    public let startTime: CFAbsoluteTime
    public let endTime: CFAbsoluteTime
    public let duration: TimeInterval
    public let frameRate: Double
    public let memoryUsage: Int64
    
    public init(
        id: String = UUID().uuidString,
        type: String,
        startTime: CFAbsoluteTime,
        endTime: CFAbsoluteTime,
        duration: TimeInterval,
        frameRate: Double,
        memoryUsage: Int64
    ) {
        self.id = id
        self.type = type
        self.startTime = startTime
        self.endTime = endTime
        self.duration = duration
        self.frameRate = frameRate
        self.memoryUsage = memoryUsage
    }
}

public struct AnimationPerformanceReport: Sendable, Codable {
    public let totalAnimations: Int
    public let averageDuration: TimeInterval
    public let averageFrameRate: Double
    public let peakMemoryUsage: Int64
    public let metrics: [AnimationPerformanceMetric]
    public let timestamp: Date
    
    public init(
        totalAnimations: Int,
        averageDuration: TimeInterval,
        averageFrameRate: Double,
        peakMemoryUsage: Int64,
        metrics: [AnimationPerformanceMetric],
        timestamp: Date = Date()
    ) {
        self.totalAnimations = totalAnimations
        self.averageDuration = averageDuration
        self.averageFrameRate = averageFrameRate
        self.peakMemoryUsage = peakMemoryUsage
        self.metrics = metrics
        self.timestamp = timestamp
    }
}

// MARK: - Animation Quality Types

public struct AnimationQualityCheck: Sendable, Codable, Identifiable {
    public let id: String
    public let name: String
    public let status: QualityCheckStatus
    public let score: Double
    public let details: String
    public let recommendations: [String]
    
    public init(
        id: String = UUID().uuidString,
        name: String,
        status: QualityCheckStatus,
        score: Double,
        details: String,
        recommendations: [String]
    ) {
        self.id = id
        self.name = name
        self.status = status
        self.score = score
        self.details = details
        self.recommendations = recommendations
    }
}

public enum QualityCheckStatus: String, Sendable, Codable {
    case passed = "Passed"
    case failed = "Failed"
    case warning = "Warning"
    case pending = "Pending"
}

public struct AnimationQualityReport: Sendable, Codable {
    public let overallScore: Double
    public let checks: [AnimationQualityCheck]
    public let timestamp: Date
    public let recommendations: [String]
    
    // Computed properties for pipeline compatibility
    public var passedGates: Int {
        checks.filter { $0.status == .passed }.count
    }
    
    public var totalGates: Int {
        checks.count
    }
    
    public var failedGates: [AnimationQualityCheck] {
        checks.filter { $0.status == .failed }
    }
    
    public init(
        overallScore: Double,
        checks: [AnimationQualityCheck],
        timestamp: Date = Date(),
        recommendations: [String] = []
    ) {
        self.overallScore = overallScore
        self.checks = checks
        self.timestamp = timestamp
        self.recommendations = recommendations
    }
}

// MARK: - CI Types

public enum CIStatus: String, Sendable, Codable {
    case idle
    case running
    case completed
    case failed
    case cancelled
}

public struct CIMetrics: Sendable, Codable {
    public let buildTime: TimeInterval
    public let testCount: Int
    public let passedTests: Int
    public let failedTests: Int
    public let coverage: Double
    public let timestamp: Date
    
    public init(buildTime: TimeInterval, testCount: Int, passedTests: Int, failedTests: Int, coverage: Double, timestamp: Date = Date()) {
        self.buildTime = buildTime
        self.testCount = testCount
        self.passedTests = passedTests
        self.failedTests = failedTests
        self.coverage = coverage
        self.timestamp = timestamp
    }
}

// MARK: - Error Statistics Types

public struct AnimationErrorStatistics: Sendable, Codable {
    public let totalErrors: Int
    public let errorTypes: [String: Int]
    public let averageResolutionTime: TimeInterval
    public let lastErrorDate: Date?
    public let errorTrend: String
    
    public init(totalErrors: Int, errorTypes: [String: Int], averageResolutionTime: TimeInterval, lastErrorDate: Date?, errorTrend: String) {
        self.totalErrors = totalErrors
        self.errorTypes = errorTypes
        self.averageResolutionTime = averageResolutionTime
        self.lastErrorDate = lastErrorDate
        self.errorTrend = errorTrend
    }
}

// MARK: - Animation Theme Types

public struct AnimationTheme: Sendable, Codable, Identifiable, Equatable, Hashable {
    public let id: String
    public let name: String
    public let description: String
    public let primaryColor: String
    public let secondaryColor: String
    public let backgroundColor: String
    public let textColor: String
    public let accentColor: String
    public let isDarkMode: Bool
    public let animationSpeed: Double
    public let accessibilityAware: Bool
    public let highContrast: Bool
    public let reducedMotion: Bool
    public let minimal: Bool
    public let curve: AnimationCurve
    public let duration: TimeInterval
    
    public init(id: String, name: String, description: String, primaryColor: String, secondaryColor: String, backgroundColor: String, textColor: String, accentColor: String, isDarkMode: Bool, animationSpeed: Double, accessibilityAware: Bool, highContrast: Bool, reducedMotion: Bool, minimal: Bool = false, curve: AnimationCurve = .easeInOut, duration: TimeInterval = 0.3) {
        self.id = id
        self.name = name
        self.description = description
        self.primaryColor = primaryColor
        self.secondaryColor = secondaryColor
        self.backgroundColor = backgroundColor
        self.textColor = textColor
        self.accentColor = accentColor
        self.isDarkMode = isDarkMode
        self.animationSpeed = animationSpeed
        self.accessibilityAware = accessibilityAware
        self.highContrast = highContrast
        self.reducedMotion = reducedMotion
        self.minimal = minimal
        self.curve = curve
        self.duration = duration
    }
}

// MARK: - Animation Error Types

public enum AnimationError: Error, Sendable, LocalizedError, Codable {
    case initializationFailed(String)
    case performanceThresholdExceeded(String)
    case qualityCheckFailed(String)
    case themeNotFound(String)
    case feedbackSubmissionFailed(String)
    case monitoringError(String)
    case deploymentError(String)
    case timingFailure(String)
    case voiceOverAnnouncementFailure(String)
    case delegateCallbackFailure(String)
    case systemResourceFailure(String)
    case accessibilityFailure(String)
    case fallbackFailure(String)
    case systemError(String)
    case performanceError(String)
    case qualityError(String)
    case feedbackError(String)
    case themeError(String)
    case ciError(String)
    
    public var errorDescription: String? {
        switch self {
        case .initializationFailed(let message):
            return "Initialization failed: \(message)"
        case .performanceThresholdExceeded(let message):
            return "Performance threshold exceeded: \(message)"
        case .qualityCheckFailed(let message):
            return "Quality check failed: \(message)"
        case .themeNotFound(let message):
            return "Theme not found: \(message)"
        case .feedbackSubmissionFailed(let message):
            return "Feedback submission failed: \(message)"
        case .monitoringError(let message):
            return "Monitoring error: \(message)"
        case .deploymentError(let message):
            return "Deployment error: \(message)"
        case .timingFailure(let message):
            return "Timing failure: \(message)"
        case .voiceOverAnnouncementFailure(let message):
            return "VoiceOver announcement failure: \(message)"
        case .delegateCallbackFailure(let message):
            return "Delegate callback failure: \(message)"
        case .systemResourceFailure(let message):
            return "System resource failure: \(message)"
        case .accessibilityFailure(let message):
            return "Accessibility failure: \(message)"
        case .fallbackFailure(let message):
            return "Fallback failure: \(message)"
        case .systemError(let message):
            return "System error: \(message)"
        case .performanceError(let message):
            return "Performance error: \(message)"
        case .qualityError(let message):
            return "Quality error: \(message)"
        case .feedbackError(let message):
            return "Feedback error: \(message)"
        case .themeError(let message):
            return "Theme error: \(message)"
        case .ciError(let message):
            return "CI error: \(message)"
        }
    }
}

// MARK: - Animation Error Severity Types

public enum AnimationErrorSeverity: String, Sendable, Codable {
    case low
    case medium
    case high
    case critical
}

public enum AnimationErrorType: String, Sendable, Codable {
    case systemError
    case performanceError
    case qualityError
    case feedbackError
    case themeError
    case ciError
    case timingError
    case voiceOverError
    case delegateError
    case resourceError
    case accessibilityError
    case fallbackError
}

// MARK: - Feedback Analysis Types

public struct AnimationFeedbackAnalysis: Sendable, Codable {
    public let totalFeedback: Int
    public let positiveCount: Int
    public let negativeCount: Int
    public let averageRating: Double
    public let topIssues: [String]
    public let recommendations: [String]
    public let timestamp: Date
    
    public init(
        totalFeedback: Int,
        positiveCount: Int,
        negativeCount: Int,
        averageRating: Double,
        topIssues: [String],
        recommendations: [String],
        timestamp: Date = Date()
    ) {
        self.totalFeedback = totalFeedback
        self.positiveCount = positiveCount
        self.negativeCount = negativeCount
        self.averageRating = averageRating
        self.topIssues = topIssues
        self.recommendations = recommendations
        self.timestamp = timestamp
    }
}

// MARK: - Performance Analysis Types

public struct PerformanceRegression: Sendable, Codable {
    public let isRegression: Bool
    public let durationIncrease: TimeInterval
    public let memoryIncrease: UInt64
    public let cpuIncrease: Double
    
    public init(
        isRegression: Bool,
        durationIncrease: TimeInterval,
        memoryIncrease: UInt64,
        cpuIncrease: Double
    ) {
        self.isRegression = isRegression
        self.durationIncrease = durationIncrease
        self.memoryIncrease = memoryIncrease
        self.cpuIncrease = cpuIncrease
    }
}

public struct PerformanceOptimization: Sendable, Codable, Identifiable {
    public let id: String
    public let type: OptimizationType
    public let isApplied: Bool
    
    public init(
        id: String,
        type: OptimizationType,
        isApplied: Bool
    ) {
        self.id = id
        self.type = type
        self.isApplied = isApplied
    }
}

public enum OptimizationType: String, Sendable, Codable, CaseIterable {
    case simplifyRendering = "Simplify Rendering"
    case reduceComplexity = "Reduce Complexity"
    case optimizeMemory = "Optimize Memory"
    case improveTiming = "Improve Timing"
    case enhanceAccessibility = "Enhance Accessibility"
}

public struct RealTimeMonitoringData: Sendable, Codable {
    public let timestamp: Date
    public let frameRate: Double
    public let cpuUsage: Double
    public let memoryUsage: Double
    public let isOptimal: Bool
    
    public init(
        timestamp: Date = Date(),
        frameRate: Double,
        cpuUsage: Double,
        memoryUsage: Double,
        isOptimal: Bool
    ) {
        self.timestamp = timestamp
        self.frameRate = frameRate
        self.cpuUsage = cpuUsage
        self.memoryUsage = memoryUsage
        self.isOptimal = isOptimal
    }
}
