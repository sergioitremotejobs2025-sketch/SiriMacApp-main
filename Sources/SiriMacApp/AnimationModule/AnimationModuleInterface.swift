import Foundation
import SwiftUI

// MARK: - Animation Module Interface

/// Protocol defining the contract for Animation module operations
@MainActor
public protocol AnimationModuleInterface: AnyObject, Sendable {

    // MARK: - Core Properties

    /// Indicates whether the module has been initialized
    var isInitialized: Bool { get }

    /// The animation system manager for core animation operations
    var animationSystemManager: AnimationSystemManagerProtocol { get }

    /// The animation performance manager for performance monitoring
    var animationPerformanceManager: AnimationPerformanceManagerProtocol { get }

    /// The animation quality manager for quality assurance
    var animationQualityManager: AnimationQualityManagerProtocol { get }

    /// The animation feedback manager for user feedback
    var animationFeedbackManager: AnimationFeedbackManagerProtocol { get }

    /// The animation theme manager for theme management
    var animationThemeManager: AnimationThemeManagerProtocol { get }

    /// The animation CI manager for continuous integration
    var animationCIManager: AnimationCIManagerProtocol { get }

    /// The animation error handler for error management
    var animationErrorHandler: AnimationErrorHandlerProtocol { get }

    // MARK: - Core Methods

    /// Initializes the animation module
    func initialize() async throws

    /// Shuts down the animation module
    func shutdown() async

    /// Gets the current status of the module
    func getStatus() async -> AnimationModuleStatus
}

// MARK: - Animation Module Status

public struct AnimationModuleStatus: Sendable, Codable {
    public let isInitialized: Bool
    public let isRunning: Bool
    public let errorCount: Int
    public let performanceScore: Double
    public let qualityScore: Double
    public let timestamp: Date
    
    public init(
        isInitialized: Bool,
        isRunning: Bool,
        errorCount: Int,
        performanceScore: Double,
        qualityScore: Double,
        timestamp: Date = Date()
    ) {
        self.isInitialized = isInitialized
        self.isRunning = isRunning
        self.errorCount = errorCount
        self.performanceScore = performanceScore
        self.qualityScore = qualityScore
        self.timestamp = timestamp
    }
}

// MARK: - Animation System Manager Protocol

@MainActor
public protocol AnimationSystemManagerProtocol: AnyObject, Sendable {
    var isInitialized: Bool { get }
    var isRunning: Bool { get }
    
    func initialize() async throws
    func shutdown() async
    func startAnimation(_ type: AnimationSystem.AnimationType) async throws
    func stopAnimation(_ type: AnimationSystem.AnimationType) async
    func pauseAnimation(_ type: AnimationSystem.AnimationType) async
    func resumeAnimation(_ type: AnimationSystem.AnimationType) async
    func getCurrentAnimationState() async -> AnimationState
}

// MARK: - Animation Performance Manager Protocol

@MainActor
public protocol AnimationPerformanceManagerProtocol: AnyObject, Sendable {
    var isInitialized: Bool { get }
    
    func initialize() async throws
    func shutdown() async
    func startPerformanceMonitoring() async throws
    func stopPerformanceMonitoring() async
    func getPerformanceMetrics() async -> [AnimationPerformanceMetric]
    func getPerformanceReport() async -> AnimationPerformanceReport
    func getPerformanceScore() async -> Double
}

// MARK: - Animation Quality Manager Protocol

@MainActor
public protocol AnimationQualityManagerProtocol: AnyObject, Sendable {
    var isInitialized: Bool { get }
    
    func initialize() async throws
    func shutdown() async
    func runQualityChecks() async -> [AnimationQualityCheck]
    func getQualityScore() async -> Double
    func generateQualityReport() async -> AnimationQualityReport
}

// MARK: - Animation Feedback Manager Protocol

@MainActor
public protocol AnimationFeedbackManagerProtocol: AnyObject, Sendable {
    var isInitialized: Bool { get }
    
    func initialize() async throws
    func shutdown() async
    func collectFeedback(_ feedback: AnimationFeedback) async
    func getFeedbackHistory() async -> [AnimationFeedback]
    func analyzeFeedback() async -> AnimationFeedbackAnalysis
}

// MARK: - Animation Theme Manager Protocol

@MainActor
public protocol AnimationThemeManagerProtocol: AnyObject, Sendable {
    var isInitialized: Bool { get }
    
    func initialize() async throws
    func shutdown() async
    func getCurrentTheme() async -> AnimationTheme
    func setTheme(_ theme: AnimationTheme) async
    func getAvailableThemes() async -> [AnimationTheme]
}

// MARK: - Animation CI Manager Protocol

@MainActor
public protocol AnimationCIManagerProtocol: AnyObject, Sendable {
    var isInitialized: Bool { get }
    
    func initialize() async throws
    func shutdown() async
    func runCIPipeline() async -> CIPipelineResult
    func getCIStatus() async -> CIStatus
    func getCIMetrics() async -> CIMetrics
}

// MARK: - Animation Error Handler Protocol

@MainActor
public protocol AnimationErrorHandlerProtocol: AnyObject, Sendable {
    var isInitialized: Bool { get }
    
    func initialize() async throws
    func shutdown() async
    func handleError(_ error: AnimationError) async
    func getErrorHistory() async -> [AnimationError]
    func getErrorStatistics() async -> AnimationErrorStatistics
}

// MARK: - Animation Types

public enum AnimationState: String, Sendable {
    case idle = "idle"
    case running = "running"
    case paused = "paused"
    case completed = "completed"
    case cancelled = "cancelled"
    case failed = "failed"
}

// MARK: - Animation Diagnostic Types
// These types are now defined in AnimationModuleTypes.swift to avoid duplication
