import Foundation
import SwiftUI

// MARK: - AI Error Types

/// Represents an AI error with type, message, and metadata
public struct AIErrorInfo: Identifiable {
    public let id: UUID
    public let type: AIErrorType
    let message: String
    let timestamp: Date
    let metadata: [String: Any]
    let severity: AIErrorSeverity
    
    init(type: AIErrorType, message: String, metadata: [String: Any] = [:], severity: AIErrorSeverity = .medium) {
        self.id = UUID()
        self.type = type
        self.message = message
        self.timestamp = Date()
        self.metadata = metadata
        self.severity = severity
    }
    
    // MARK: - Error Type Cases
    
    static func networkError(_ message: String) -> AIErrorInfo {
        return AIErrorInfo(type: .networkError, message: message)
    }
    
    static func authenticationError(_ message: String) -> AIErrorInfo {
        return AIErrorInfo(type: .authenticationError, message: message)
    }
    
    static func validationError(_ message: String) -> AIErrorInfo {
        return AIErrorInfo(type: .validationError, message: message)
    }
    
    static func rateLimitError(_ message: String) -> AIErrorInfo {
        return AIErrorInfo(type: .rateLimitError, message: message)
    }
    
    static func serverError(_ message: String, statusCode: Int) -> AIErrorInfo {
        var metadata: [String: Any] = [:]
        metadata["statusCode"] = statusCode
        return AIErrorInfo(type: .serverError, message: message, metadata: metadata)
    }
    
    static func timeoutError(_ message: String, duration: TimeInterval) -> AIErrorInfo {
        var metadata: [String: Any] = [:]
        metadata["timeoutDuration"] = duration
        return AIErrorInfo(type: .timeoutError, message: message, metadata: metadata)
    }
    
    static func quotaError(_ message: String, limit: Int, used: Int) -> AIErrorInfo {
        var metadata: [String: Any] = [:]
        metadata["quotaLimit"] = limit
        metadata["quotaUsed"] = used
        return AIErrorInfo(type: .quotaError, message: message, metadata: metadata)
    }
    
    static func modelError(_ message: String, modelName: String) -> AIErrorInfo {
        var metadata: [String: Any] = [:]
        metadata["modelName"] = modelName
        return AIErrorInfo(type: .modelError, message: message, metadata: metadata)
    }
    
    static func contentFilterError(_ message: String, violationType: String) -> AIErrorInfo {
        var metadata: [String: Any] = [:]
        metadata["violationType"] = violationType
        return AIErrorInfo(type: .contentFilterError, message: message, metadata: metadata)
    }
    
    static func unknownError(_ message: String) -> AIErrorInfo {
        return AIErrorInfo(type: .unknownError, message: message)
    }
    
    // MARK: - Computed Properties
    
    var statusCode: Int? {
        return metadata["statusCode"] as? Int
    }
    
    var timeoutDuration: TimeInterval? {
        return metadata["timeoutDuration"] as? TimeInterval
    }
    
    var quotaLimit: Int? {
        return metadata["quotaLimit"] as? Int
    }
    
    var quotaUsed: Int? {
        return metadata["quotaUsed"] as? Int
    }
    
    var modelName: String? {
        return metadata["modelName"] as? String
    }
    
    var violationType: String? {
        return metadata["violationType"] as? String
    }
}

/// Types of AI errors
public enum AIErrorType: String, CaseIterable, Equatable {
    case networkError = "network"
    case authenticationError = "authentication"
    case validationError = "validation"
    case rateLimitError = "rate_limit"
    case serverError = "server"
    case timeoutError = "timeout"
    case quotaError = "quota"
    case modelError = "model"
    case contentFilterError = "content_filter"
    case unknownError = "unknown"
}

/// Represents a handled error with additional context
public struct HandledError: Identifiable {
    public let id: UUID
    let error: AIErrorInfo
    let isHandled: Bool
    let handledAt: Date
    let handler: String
    let resolution: String?
    let severity: AIErrorSeverity
    
    init(error: AIErrorInfo, handler: String, resolution: String? = nil) {
        self.id = UUID()
        self.error = error
        self.isHandled = true
        self.handledAt = Date()
        self.handler = handler
        self.resolution = resolution
        self.severity = error.severity
    }
}

/// Error recovery strategy
struct RecoveryStrategy {
    let type: RecoveryType
    let description: String
    let maxAttempts: Int
    let backoffDelay: TimeInterval
    
    enum RecoveryType: String, CaseIterable {
        case retry = "retry"
        case fallback = "fallback"
        case escalate = "escalate"
        case ignore = "ignore"
    }
}

/// Error escalation level
enum AIEscalationLevel: String, CaseIterable, Equatable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case critical = "critical"
}

/// Error notification type
enum NotificationType: String, CaseIterable, Equatable {
    case info = "info"
    case warning = "warning"
    case error = "error"
    case critical = "critical"
}

/// Error statistics
struct ErrorStatistics {
    let totalErrors: Int
    let errorsByType: [AIErrorType: Int]
    let errorsByTime: [Date: Int]
    let averageResolutionTime: TimeInterval
}

/// Error trend analysis
struct AIErrorTrend {
    let errorType: AIErrorType
    let trend: TrendDirection
    let frequency: Int
    let period: TimeInterval
    
    enum TrendDirection: String, CaseIterable, Equatable {
        case increasing = "increasing"
        case decreasing = "decreasing"
        case stable = "stable"
    }
}

/// Error correlation analysis
struct ErrorCorrelation {
    let errorType: AIErrorType
    let frequency: Int
    let relatedErrors: [AIErrorType]
    let correlationStrength: Double
}

/// Error documentation
struct ErrorDocumentation {
    let description: String
    let solution: String
    let prevention: String
    let examples: [String]
}

// MARK: - AI Error Handler

/// Manages AI errors including handling, recovery, and analysis
@MainActor
final class AIErrorHandler: AIErrorHandlerProtocol, ObservableObject {
    
    // MARK: - Published Properties
    
    @Published private(set) var errorLog: [HandledError] = []
    @Published private(set) var retryCounts: [UUID: Int] = [:]
    @Published private(set) var errorMetrics: [ErrorMetric] = []
    @Published private(set) var errorHistory: [ErrorMetric] = []
    @Published private(set) var resolvedErrors: Int = 0
    @Published private(set) var averageResolutionTime: TimeInterval = 0.0
    
    // MARK: - Private Properties
    
    private let maxRetryAttempts = 3
    private let retryableErrorTypes: Set<AIErrorType> = [
        .networkError, .timeoutError, .serverError
    ]
    
    // MARK: - Initialization
    
    init() {
        setupErrorHandling()
    }
    
    // MARK: - Public Methods
    
    /// Handles an AI error and returns the handled version
    /// - Parameter error: The error to handle
    /// - Returns: The handled error
    func handleError(_ error: AIErrorInfo) -> HandledError {
        let handledError = HandledError(
            error: error,
            handler: "AIErrorHandler",
            resolution: getDefaultResolution(for: error)
        )
        
        errorLog.append(handledError)
        _ = logError(error)
        
        return handledError
    }
    
    /// Checks if an error can be retried
    /// - Parameter error: The error to check
    /// - Returns: True if the error can be retried
    func canRetry(_ error: AIErrorInfo) -> Bool {
        return retryableErrorTypes.contains(error.type) &&
               getRetryCount(for: error.id) < maxRetryAttempts
    }
    
    /// Gets the current retry count for an error
    /// - Parameter errorId: The error ID
    /// - Returns: The current retry count
    func getRetryCount(for errorId: UUID) -> Int {
        return retryCounts[errorId] ?? 0
    }
    
    /// Increments the retry count for an error
    /// - Parameter errorId: The error ID
    /// - Returns: True if increment was successful
    func incrementRetryCount(for errorId: UUID) -> Bool {
        let currentCount = getRetryCount(for: errorId)
        retryCounts[errorId] = currentCount + 1
        return true
    }
    
    /// Gets error suggestions for resolution
    /// - Parameter error: The error to get suggestions for
    /// - Returns: Array of suggestion strings
    func getErrorSuggestions(for error: AIErrorInfo) -> [String] {
        switch error.type {
        case .networkError:
            return [
                "Check your internet connection",
                "Verify the server is accessible",
                "Try again in a few minutes"
            ]
        case .authenticationError:
            return [
                "Verify your API key is correct",
                "Check your authentication credentials",
                "Ensure your account has proper permissions"
            ]
        case .validationError:
            return [
                "Review your input format",
                "Check required fields are filled",
                "Verify data types are correct"
            ]
        case .rateLimitError:
            return [
                "Wait before making another request",
                "Reduce request frequency",
                "Check your API usage limits"
            ]
        case .serverError:
            return [
                "Try again later",
                "Check server status",
                "Contact support if problem persists"
            ]
        case .timeoutError:
            return [
                "Check your internet speed",
                "Try a smaller request",
                "Increase timeout settings if possible"
            ]
        case .quotaError:
            return [
                "Check your API quota limits",
                "Upgrade your plan if needed",
                "Wait until quota resets"
            ]
        case .modelError:
            return [
                "Try a different model",
                "Check model availability",
                "Verify model parameters"
            ]
        case .contentFilterError:
            return [
                "Review your content",
                "Remove inappropriate material",
                "Use different wording"
            ]
        case .unknownError:
            return [
                "Try again",
                "Check system logs",
                "Contact support"
            ]
        }
    }
    
    /// Logs an error for tracking
    /// - Parameter error: The error to log
    /// - Returns: True if logging was successful
    func logError(_ error: AIErrorInfo) -> Bool {
        // In a real implementation, this would log to a file or external service
        print("AI Error Logged: \(error.type.rawValue) - \(error.message)")
        return true
    }
    
    /// Gets the current error log
    /// - Returns: Array of handled errors
    func getErrorLog() -> [HandledError] {
        return errorLog
    }
    
    /// Gets error statistics
    /// - Returns: Error statistics
    func getErrorStatistics() -> ErrorStatistics {
        let totalErrors = errorLog.count
        let errorsByType = Dictionary(grouping: errorLog, by: { $0.error.type })
            .mapValues { $0.count }
        let errorsByTime = Dictionary(grouping: errorLog, by: { Calendar.current.startOfDay(for: $0.handledAt) })
            .mapValues { $0.count }
        
        let resolutionTimes = errorLog.compactMap { handledError -> TimeInterval? in
            // In a real implementation, this would calculate actual resolution times
            return 5.0 // Mock resolution time
        }
        
        let averageResolutionTime = resolutionTimes.isEmpty ? 0 : resolutionTimes.reduce(0, +) / Double(resolutionTimes.count)
        
        return ErrorStatistics(
            totalErrors: totalErrors,
            errorsByType: errorsByType,
            errorsByTime: errorsByTime,
            averageResolutionTime: averageResolutionTime
        )
    }
    
    /// Clears the error log
    /// - Returns: True if clearing was successful
    func clearErrorLog() -> Bool {
        errorLog.removeAll()
        retryCounts.removeAll()
        errorMetrics.removeAll()
        return true
    }
    
    /// Gets recovery strategy for an error
    /// - Parameter error: The error to get strategy for
    /// - Returns: The recovery strategy, or nil if none available
    func getRecoveryStrategy(for error: AIErrorInfo) -> RecoveryStrategy? {
        switch error.type {
        case .networkError, .timeoutError:
            return RecoveryStrategy(
                type: .retry,
                description: "Retry the operation with exponential backoff",
                maxAttempts: 3,
                backoffDelay: 2.0
            )
        case .authenticationError:
            return RecoveryStrategy(
                type: .escalate,
                description: "Escalate to user for credential verification",
                maxAttempts: 1,
                backoffDelay: 0
            )
        case .quotaError:
            return RecoveryStrategy(
                type: .fallback,
                description: "Use alternative service or wait for quota reset",
                maxAttempts: 1,
                backoffDelay: 3600 // 1 hour
            )
        default:
            return RecoveryStrategy(
                type: .ignore,
                description: "Log error and continue",
                maxAttempts: 0,
                backoffDelay: 0
            )
        }
    }
    
    /// Checks if an error can be recovered from
    /// - Parameter error: The error to check
    /// - Returns: True if recovery is possible
    func canRecover(from error: AIErrorInfo) -> Bool {
        return getRecoveryStrategy(for: error)?.type != .ignore
    }
    
    /// Checks if an error should be escalated
    /// - Parameter error: The error to check
    /// - Returns: True if escalation is needed
    func shouldEscalateError(_ error: AIErrorInfo) -> Bool {
        switch error.type {
        case .serverError, .quotaError, .authenticationError:
            return true
        default:
            return false
        }
    }
    
    /// Gets escalation level for an error
    /// - Parameter error: The error to check
    /// - Returns: The escalation level
    func getEscalationLevel(for error: AIErrorInfo) -> AIEscalationLevel {
        switch error.type {
        case .serverError:
            return .critical
        case .quotaError, .authenticationError:
            return .high
        case .networkError, .timeoutError:
            return .medium
        default:
            return .low
        }
    }
    
    /// Checks if user should be notified about an error
    /// - Parameter error: The error to check
    /// - Returns: True if notification is needed
    func shouldNotifyUser(_ error: AIErrorInfo) -> Bool {
        switch error.type {
        case .quotaError, .authenticationError, .serverError:
            return true
        default:
            return false
        }
    }
    
    /// Gets notification type for an error
    /// - Parameter error: The error to check
    /// - Returns: The notification type
    func getNotificationType(for error: AIErrorInfo) -> NotificationType {
        switch error.type {
        case .serverError:
            return .critical
        case .quotaError, .authenticationError:
            return .warning
        default:
            return .info
        }
    }
    
    /// Records error metrics for analysis
    /// - Parameter error: The error to record
    /// - Returns: True if recording was successful
    func recordErrorMetric(_ error: AIErrorInfo) -> Bool {
        let metric = ErrorMetric(
            errorType: error.type,
            timestamp: Date(),
            severity: getSeverity(for: error.type)
        )
        errorMetrics.append(metric)
        return true
    }
    
    /// Gets error metrics
    /// - Returns: Array of error metrics
    func getErrorMetrics() -> [ErrorMetric] {
        return errorMetrics
    }
    
    /// Finds error correlations
    /// - Returns: Array of error correlations
    func findErrorCorrelations() -> [ErrorCorrelation] {
        let errorsByType = Dictionary(grouping: errorLog, by: { $0.error.type })
        
        return errorsByType.compactMap { errorType, handledErrors in
            guard handledErrors.count > 1 else { return nil }
            
            let relatedErrors = errorsByType.keys.filter { $0 != errorType }
            let correlationStrength = Double(handledErrors.count) / Double(errorLog.count)
            
            return ErrorCorrelation(
                errorType: errorType,
                frequency: handledErrors.count,
                relatedErrors: Array(relatedErrors),
                correlationStrength: correlationStrength
            )
        }
    }
    
    /// Gets error trends
    /// - Returns: Array of error trends
    func getErrorTrends() -> [AIErrorTrend] {
        let errorsByType = Dictionary(grouping: errorLog, by: { $0.error.type })
        
        return errorsByType.compactMap { errorType, handledErrors in
            guard handledErrors.count > 1 else { return nil }
            
            let sortedErrors = handledErrors.sorted { $0.handledAt < $1.handledAt }
            let firstError = sortedErrors.first!
            let lastError = sortedErrors.last!
            let period = lastError.handledAt.timeIntervalSince(firstError.handledAt)
            
            let trend: AIErrorTrend.TrendDirection
            if handledErrors.count >= 3 {
                trend = .increasing
            } else {
                trend = .stable
            }
            
            return AIErrorTrend(
                errorType: errorType,
                trend: trend,
                frequency: handledErrors.count,
                period: period
            )
        }
    }
    
    /// Gets error prevention tips
    /// - Parameter error: The error to get tips for
    /// - Returns: Array of prevention tips
    func getErrorPreventionTips(for error: AIErrorInfo) -> [String] {
        switch error.type {
        case .networkError:
            return [
                "Use a stable internet connection",
                "Check firewall settings",
                "Verify network configuration"
            ]
        case .authenticationError:
            return [
                "Verify your API key is correct",
                "Keep API keys secure",
                "Regularly rotate credentials",
                "Use environment variables for secrets"
            ]
        case .validationError:
            return [
                "Implement input validation",
                "Use proper data types",
                "Add client-side validation"
            ]
        case .rateLimitError:
            return [
                "Implement request throttling",
                "Use exponential backoff",
                "Monitor API usage"
            ]
        default:
            return [
                "Implement comprehensive error handling",
                "Add logging and monitoring",
                "Use circuit breaker patterns"
            ]
        }
    }
    
    /// Gets error documentation
    /// - Parameter error: The error to get documentation for
    /// - Returns: Error documentation, or nil if not available
    func getErrorDocumentation(for error: AIErrorInfo) -> ErrorDocumentation? {
        switch error.type {
        case .rateLimitError:
            return ErrorDocumentation(
                description: "API rate limit exceeded",
                solution: "Wait for rate limit reset or implement throttling",
                prevention: "Monitor API usage and implement backoff strategies",
                examples: ["Too many requests per minute", "Daily quota exceeded"]
            )
        default:
            return ErrorDocumentation(
                description: "An error occurred during AI operation",
                solution: "Check error details and implement appropriate handling",
                prevention: "Use proper error handling and validation",
                examples: ["Network issues", "Invalid input", "Server errors"]
            )
        }
    }
    
    // MARK: - Private Methods
    
    private func setupErrorHandling() {
        // In a real implementation, this would set up error monitoring
        // and integration with external logging services
    }
    
    private func getDefaultResolution(for error: AIErrorInfo) -> String {
        switch error.type {
        case .networkError:
            return "Retry operation"
        case .authenticationError:
            return "Verify credentials"
        case .validationError:
            return "Check input format"
        case .rateLimitError:
            return "Wait and retry"
        case .serverError:
            return "Contact support"
        case .timeoutError:
            return "Increase timeout or retry"
        case .quotaError:
            return "Check quota limits"
        case .modelError:
            return "Use alternative model"
        case .contentFilterError:
            return "Review content"
        case .unknownError:
            return "Investigate further"
        }
    }
    
    private func getSeverity(for errorType: AIErrorType) -> AIErrorSeverity {
        switch errorType {
        case .serverError:
            return .critical
        case .authenticationError, .quotaError:
            return .high
        case .networkError, .timeoutError:
            return .medium
        default:
            return .low
        }
    }
    
    // MARK: - Protocol Required Methods
    
    func handleError(_ error: AIErrorInfo) async throws -> HandledError {
        // Log the error
        await logError(error)
        
        // Get resolution
        let resolution = getDefaultResolution(for: error)
        
        // Create handled error
        let handledError = HandledError(
            error: error,
            handler: "AIErrorHandler",
            resolution: resolution
        )
        
        // Store error for analysis
        errorHistory.append(ErrorMetric(
            errorType: error.type,
            timestamp: error.timestamp,
            severity: error.severity
        ))
        
        return handledError
    }
    
    func logError(_ error: AIErrorInfo) async {
        // Log error to history
        errorHistory.append(ErrorMetric(
            errorType: error.type,
            timestamp: error.timestamp,
            severity: error.severity
        ))
        
        // In a real implementation, this would log to external services
        print("AI Error logged: \(error.type) - \(error.message)")
    }
    
    func getErrorStatistics() async -> AIErrorStatistics {
        let errorsByType = Dictionary(grouping: errorHistory, by: { $0.errorType.rawValue })
            .mapValues { $0.count }
        
        let errorsBySeverity = Dictionary(grouping: errorHistory, by: { $0.severity.rawValue })
            .mapValues { $0.count }
        
        let totalErrors = errorHistory.count
        let resolutionRate = totalErrors > 0 ? Double(resolvedErrors) / Double(totalErrors) : 1.0
        
        return AIErrorStatistics(
            totalErrors: totalErrors,
            errorsBySeverity: errorsBySeverity,
            errorsByType: errorsByType,
            averageResolutionTime: averageResolutionTime,
            resolutionRate: resolutionRate
        )
    }
    
    func initialize() async throws {
        setupErrorHandling()
        print("AIErrorHandler initialized")
    }
    
    func resetToDefaults() async {
        errorHistory.removeAll()
        resolvedErrors = 0
        averageResolutionTime = 0.0
    }
    
    func performDiagnostics() async -> AIErrorDiagnostics {
        let errorsByType = Dictionary(grouping: errorHistory, by: { $0.errorType.rawValue })
            .mapValues { $0.count }
        
        return AIErrorDiagnostics(
            totalErrors: errorHistory.count,
            errorsByType: errorsByType,
            lastError: errorHistory.last?.timestamp,
            errorResolutionRate: errorHistory.count > 0 ? Double(resolvedErrors) / Double(errorHistory.count) : 1.0
        )
    }
}

// MARK: - Supporting Types

/// Error metric for analysis
struct ErrorMetric {
    let errorType: AIErrorType
    let timestamp: Date
    let severity: AIErrorSeverity
}

/// Error severity levels
public enum AIErrorSeverity: String, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case critical = "critical"
}
