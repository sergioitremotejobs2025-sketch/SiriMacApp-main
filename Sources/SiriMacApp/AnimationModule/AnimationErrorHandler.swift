import Foundation
import SwiftUI

// MARK: - Animation Error Handler

/// Manages animation error handling and recovery
@MainActor
public class AnimationErrorHandler: AnimationErrorHandlerProtocol, ObservableObject {

    // MARK: - Properties

    @Published public private(set) var isInitialized: Bool = false
    
    private var errorHistory: [AnimationError] = []
    private var errorStatistics: [AnimationErrorType: Int] = [:]
    private var severityStatistics: [AnimationErrorSeverity: Int] = [:]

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
        // Clean up resources
        isInitialized = false
    }

    // MARK: - Error Handling

    public func handleError(_ error: AnimationError) async {
        guard isInitialized else { return }

        // Add error to history
        errorHistory.append(error)
        
        // Update statistics
        updateErrorStatistics(error)
        
        // Log error
        await logError(error)
        
        // In a real implementation, you might want to:
        // - Send error to crash reporting service
        // - Notify monitoring systems
        // - Attempt automatic recovery
        // - Show user-friendly error messages
    }

    public func getErrorHistory() async -> [AnimationError] {
        return errorHistory
    }

    public func getErrorStatistics() async -> AnimationErrorStatistics {
        return AnimationErrorStatistics(
            totalErrors: errorHistory.count,
            errorTypes: Dictionary(uniqueKeysWithValues: errorStatistics.map { ($0.rawValue, $1) }),
            averageResolutionTime: 0.0, // Placeholder value
            lastErrorDate: Date(), // Placeholder since AnimationError doesn't have timestamp
            errorTrend: "stable" // Placeholder value
        )
    }
    
    /// Gets the total count of errors
    public func getTotalErrorCount() -> Int {
        return errorHistory.count
    }
    
    /// Checks if an error is recoverable
    public func isErrorRecoverable(_ error: AnimationError) -> Bool {
        // Determine if error is recoverable based on error type
        switch error {
        case .initializationFailed, .systemResourceFailure, .deploymentError:
            return false // These are typically not recoverable
        case .performanceThresholdExceeded, .qualityCheckFailed, .timingFailure:
            return true // These can often be recovered from
        case .themeNotFound, .feedbackSubmissionFailed, .monitoringError:
            return true // These are usually recoverable
        case .voiceOverAnnouncementFailure, .delegateCallbackFailure:
            return true // These are often recoverable
        case .accessibilityFailure, .fallbackFailure, .systemError:
            return false // These are typically not recoverable
        case .performanceError, .qualityError, .feedbackError, .themeError, .ciError:
            return true // These can often be recovered from
        }
    }

    // MARK: - Private Methods

    private func updateErrorStatistics(_ error: AnimationError) {
        // Update type statistics - map error to appropriate type
        let errorType = getErrorType(from: error)
        errorStatistics[errorType, default: 0] += 1
        
        // Update severity statistics - map error to appropriate severity
        let errorSeverity = getErrorSeverity(from: error)
        severityStatistics[errorSeverity, default: 0] += 1
    }

    private func logError(_ error: AnimationError) async {
        let timestamp = DateFormatter.logFormatter.string(from: Date())
        let errorType = getErrorType(from: error)
        let errorSeverity = getErrorSeverity(from: error)
        let logMessage = "[\(timestamp)] [\(errorSeverity.rawValue.uppercased())] [\(errorType.rawValue)]: \(error.localizedDescription)"
        
        // In a real implementation, you might want to:
        // - Write to log file
        // - Send to logging service
        // - Console output for debugging
        print(logMessage)
    }

    // MARK: - Helper Methods

    /// Logs an info message
    public func logInfo(_ message: String) async {
        let timestamp = DateFormatter.logFormatter.string(from: Date())
        let logMessage = "[\(timestamp)] [INFO]: \(message)"
        print(logMessage)
    }

    /// Logs a warning message
    public func logWarning(_ message: String) async {
        let timestamp = DateFormatter.logFormatter.string(from: Date())
        let logMessage = "[\(timestamp)] [WARNING]: \(message)"
        print(logMessage)
    }

    /// Clears error history
    public func clearErrorHistory() {
        errorHistory.removeAll()
        errorStatistics.removeAll()
        severityStatistics.removeAll()
    }

    /// Gets errors by type
    public func getErrorsByType(_ type: AnimationErrorType) -> [AnimationError] {
        return errorHistory.filter { getErrorType(from: $0) == type }
    }

    /// Gets errors by severity
    public func getErrorsBySeverity(_ severity: AnimationErrorSeverity) -> [AnimationError] {
        return errorHistory.filter { getErrorSeverity(from: $0) == severity }
    }

    /// Gets recent errors (last N items)
    public func getRecentErrors(limit: Int = 10) -> [AnimationError] {
        return Array(errorHistory.suffix(limit))
    }

    /// Checks if there are any critical errors
    public func hasCriticalErrors() -> Bool {
        return errorHistory.contains { getErrorSeverity(from: $0) == .critical }
    }

    /// Gets the most common error type
    public func getMostCommonErrorType() -> AnimationErrorType? {
        return errorStatistics.max(by: { $0.value < $1.value })?.key
    }

    /// Gets the most common error severity
    public func getMostCommonErrorSeverity() -> AnimationErrorSeverity? {
        return severityStatistics.max(by: { $0.value < $1.value })?.key
    }
    
    // MARK: - Error Type Mapping
    
    private func getErrorType(from error: AnimationError) -> AnimationErrorType {
        switch error {
        case .initializationFailed:
            return .systemError
        case .performanceThresholdExceeded:
            return .performanceError
        case .qualityCheckFailed:
            return .qualityError
        case .themeNotFound:
            return .themeError
        case .feedbackSubmissionFailed:
            return .feedbackError
        case .monitoringError:
            return .systemError
        case .deploymentError:
            return .systemError
        case .timingFailure:
            return .timingError
        case .voiceOverAnnouncementFailure:
            return .voiceOverError
        case .delegateCallbackFailure:
            return .delegateError
        case .systemResourceFailure:
            return .resourceError
        case .accessibilityFailure:
            return .accessibilityError
        case .fallbackFailure:
            return .fallbackError
        case .systemError:
            return .systemError
        case .performanceError:
            return .performanceError
        case .qualityError:
            return .qualityError
        case .feedbackError:
            return .feedbackError
        case .themeError:
            return .themeError
        case .ciError:
            return .ciError
        }
    }
    
    private func getErrorSeverity(from error: AnimationError) -> AnimationErrorSeverity {
        switch error {
        case .initializationFailed, .deploymentError:
            return .critical
        case .performanceThresholdExceeded, .qualityCheckFailed:
            return .high
        case .themeNotFound, .monitoringError:
            return .medium
        case .feedbackSubmissionFailed:
            return .low
        case .timingFailure, .voiceOverAnnouncementFailure:
            return .low
        case .delegateCallbackFailure, .accessibilityFailure:
            return .medium
        case .systemResourceFailure, .fallbackFailure:
            return .high
        case .systemError, .performanceError, .qualityError, .feedbackError, .themeError, .ciError:
            return .critical
        }
    }
}

// MARK: - Date Formatter Extension

private extension DateFormatter {
    static let logFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
        return formatter
    }()
}
