import Foundation

// MARK: - Error Handling Request/Result Types

/// Request for user error notification
public struct UserErrorNotificationRequest {
    public let errorType: ErrorType
    public let severityLevel: SeverityLevel
    public let userContext: String
    public let actionableSteps: [String]
    
    public init(errorType: ErrorType, severityLevel: SeverityLevel, userContext: String, actionableSteps: [String]) {
        self.errorType = errorType
        self.severityLevel = severityLevel
        self.userContext = userContext
        self.actionableSteps = actionableSteps
    }
}

/// Result of user error notification
public struct UserErrorNotificationResult {
    public let notificationDisplayed: Bool
    public let userAcknowledged: Bool
    public let displayTime: TimeInterval
    public let accessibilitySupported: Bool
    
    public init(notificationDisplayed: Bool, userAcknowledged: Bool, displayTime: TimeInterval, accessibilitySupported: Bool) {
        self.notificationDisplayed = notificationDisplayed
        self.userAcknowledged = userAcknowledged
        self.displayTime = displayTime
        self.accessibilitySupported = accessibilitySupported
    }
}

/// Request for accessibility error feedback
public struct AccessibilityErrorFeedbackRequest {
    public let errorType: ErrorType
    public let severityLevel: SeverityLevel
    public let userAccessibilitySettings: [String: Bool]
    
    public init(errorType: ErrorType, severityLevel: SeverityLevel, userAccessibilitySettings: [String: Bool]) {
        self.errorType = errorType
        self.severityLevel = severityLevel
        self.userAccessibilitySettings = userAccessibilitySettings
    }
}

/// Result of accessibility error feedback
public struct AccessibilityErrorFeedbackResult {
    public let voiceOverAnnouncement: Bool
    public let highContrastSupport: Bool
    public let keyboardNavigation: Bool
    public let feedbackTime: TimeInterval
    
    public init(voiceOverAnnouncement: Bool, highContrastSupport: Bool, keyboardNavigation: Bool, feedbackTime: TimeInterval) {
        self.voiceOverAnnouncement = voiceOverAnnouncement
        self.highContrastSupport = highContrastSupport
        self.keyboardNavigation = keyboardNavigation
        self.feedbackTime = feedbackTime
    }
}

/// Request for progress feedback
public struct ProgressFeedbackRequest {
    public let operationType: String
    public let currentProgress: Double
    public let operationStartTime: Date
    public let estimatedTotalTime: TimeInterval
    
    public init(operationType: String, currentProgress: Double, operationStartTime: Date, estimatedTotalTime: TimeInterval) {
        self.operationType = operationType
        self.currentProgress = currentProgress
        self.operationStartTime = operationStartTime
        self.estimatedTotalTime = estimatedTotalTime
    }
}

/// Result of progress feedback
public struct ProgressFeedbackResult {
    public let progressUpdated: Bool
    public let timeRemainingEstimate: TimeInterval
    public let userCancelled: Bool
    public let feedbackTime: TimeInterval
    
    public init(progressUpdated: Bool, timeRemainingEstimate: TimeInterval, userCancelled: Bool, feedbackTime: TimeInterval) {
        self.progressUpdated = progressUpdated
        self.timeRemainingEstimate = timeRemainingEstimate
        self.userCancelled = userCancelled
        self.feedbackTime = feedbackTime
    }
}

// MARK: - Mock Classes for Error Handling

/// Mock user interface for error handling testing
public class MockUserInterface {
    public init() {}
    
    public func displayNotification(_ message: String) {
        // Mock implementation for testing
    }
    
    public func showProgress(_ progress: Double) {
        // Mock implementation for testing
    }
}

/// Mock VoiceOver manager for accessibility testing
public class MockVoiceOverManager {
    public init() {}
    
    public func announce(_ message: String) {
        // Mock implementation for testing
    }
}

// MARK: - Supporting Error Types

/// Error types for classification
public enum ErrorType {
    case timeout
    case resourceExhaustion
    case renderingFailure
    case memoryLeak
    case corruption
    case unknown
}

/// Severity levels for errors
public enum SeverityLevel: String, CaseIterable {
    case info = "info"
    case warning = "warning"
    case error = "error"
    case critical = "critical"
}