import Foundation

public protocol FeatureLogger: Sendable {
    func logEventReceived(_ event: FeatureEvent)
    func logActivationSuccess(feature: String)
    func logError(type: FeatureErrorType, feature: String?, reason: String)
    func logMetrics(_ summary: FeatureMetricsSummary)
}

public final class ConsoleFeatureLogger: FeatureLogger {
    public init() {}

    public func logEventReceived(_ event: FeatureEvent) {
        print("[FeatureBridge] Event received: \(event.name)")
    }

    public func logActivationSuccess(feature: String) {
        print("[FeatureBridge] ✓ Activated: \(feature)")
    }

    public func logError(type: FeatureErrorType, feature: String?, reason: String) {
        let featureDesc = feature ?? "unknown"
        print("[FeatureBridge] ✗ Error [\(type.rawValue)] for '\(featureDesc)': \(reason)")
    }

    public func logMetrics(_ summary: FeatureMetricsSummary) {
        print("[FeatureBridge] Metrics - Total: \(summary.totalEvents), Success: \(summary.successCount), Errors: \(summary.errorCount), Success Rate: \(String(format: "%.1f", summary.successRate))%")
        for (type, percentage) in summary.errorTypePercentages where percentage > 0 {
            print("  - \(type.rawValue): \(String(format: "%.1f", percentage))%")
        }
    }
}

public final class SilentFeatureLogger: FeatureLogger {
    public init() {}
    public func logEventReceived(_ event: FeatureEvent) {}
    public func logActivationSuccess(feature: String) {}
    public func logError(type: FeatureErrorType, feature: String?, reason: String) {}
    public func logMetrics(_ summary: FeatureMetricsSummary) {}
}

