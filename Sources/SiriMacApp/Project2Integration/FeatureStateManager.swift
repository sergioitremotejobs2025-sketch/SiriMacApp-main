import Foundation

public enum FeatureErrorType: String, Sendable, CaseIterable {
    case emptyName
    case unknownFeature
    case malformedPayload
}

public actor FeatureStateManager {
    public private(set) var lastActivatedFeature: String?
    public private(set) var errorCount: Int = 0
    public private(set) var errorTypeCounts: [FeatureErrorType: Int] = [:]
    public private(set) var successCount: Int = 0

    public init() {}

    public func setActiveFeature(_ name: String) {
        lastActivatedFeature = name
        successCount += 1
    }

    public func recordError(type: FeatureErrorType) {
        errorCount += 1
        errorTypeCounts[type, default: 0] += 1
    }

    public func getErrorPercentage(by type: FeatureErrorType) -> Double {
        let total = errorCount
        guard total > 0 else { return 0.0 }
        return Double(errorTypeCounts[type, default: 0]) / Double(total) * 100.0
    }

    public func getSuccessRate() -> Double {
        let total = successCount + errorCount
        guard total > 0 else { return 0.0 }
        return Double(successCount) / Double(total) * 100.0
    }

    public func getMetricsSummary() -> FeatureMetricsSummary {
        FeatureMetricsSummary(
            totalEvents: successCount + errorCount,
            successCount: successCount,
            errorCount: errorCount,
            successRate: getSuccessRate(),
            errorTypePercentages: Dictionary(uniqueKeysWithValues: FeatureErrorType.allCases.map { type in
                (type, getErrorPercentage(by: type))
            })
        )
    }
}

public struct FeatureMetricsSummary: Sendable {
    public let totalEvents: Int
    public let successCount: Int
    public let errorCount: Int
    public let successRate: Double
    public let errorTypePercentages: [FeatureErrorType: Double]
}


