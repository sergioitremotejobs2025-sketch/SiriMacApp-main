import Foundation

public final class Project2IntegrationOrchestrator: @unchecked Sendable {
    private let bridge: NotificationBridge
    private let activationActor: FeatureActivationActor
    private let stateManager: FeatureStateManager?
    private let logger: FeatureLogger?
    private var token: ObservationToken?
    private let knownFeatures: Set<String>

    public init(bridge: NotificationBridge = DefaultNotificationBridge(),
                activationActor: FeatureActivationActor = FeatureActivationActor(),
                stateManager: FeatureStateManager? = nil,
                logger: FeatureLogger? = nil,
                knownFeatures: Set<String> = ["AIChat", "TaskManagement", "TextSummarization"]) {
        self.bridge = bridge
        self.activationActor = activationActor
        self.stateManager = stateManager
        self.logger = logger
        self.knownFeatures = knownFeatures
    }

    public func start() async {
        token = await bridge.observe { [activationActor, stateManager, knownFeatures, logger] event in
            Task {
                logger?.logEventReceived(event)
                let trimmed = event.name.trimmingCharacters(in: .whitespacesAndNewlines)
                if trimmed.isEmpty {
                    await stateManager?.recordError(type: .emptyName)
                    logger?.logError(type: .emptyName, feature: nil, reason: "Feature name is empty or whitespace")
                    return
                }
                if !knownFeatures.contains(trimmed) {
                    await stateManager?.recordError(type: .unknownFeature)
                    logger?.logError(type: .unknownFeature, feature: trimmed, reason: "Feature not in known set: \(knownFeatures)")
                    return
                }
                if let json = event.userInfoJSON, !json.isEmpty {
                    if json.data(using: .utf8).flatMap({ try? JSONSerialization.jsonObject(with: $0) }) == nil {
                        await stateManager?.recordError(type: .malformedPayload)
                        logger?.logError(type: .malformedPayload, feature: trimmed, reason: "Invalid JSON in userInfoJSON")
                        return
                    }
                }
                await activationActor.activate(event: event)
                await stateManager?.setActiveFeature(trimmed)
                logger?.logActivationSuccess(feature: trimmed)
            }
        }
    }

    public func logMetrics() async {
        guard let stateManager else { return }
        let summary = await stateManager.getMetricsSummary()
        logger?.logMetrics(summary)
    }

    public func stop() async {
        if let token { await bridge.removeObserver(token) }
        token = nil
    }
}


