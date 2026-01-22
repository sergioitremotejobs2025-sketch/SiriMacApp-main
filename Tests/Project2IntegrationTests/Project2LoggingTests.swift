import XCTest
@testable import SiriMacApp

actor MockFeatureLoggerState {
    var loggedEvents: [FeatureEvent] = []
    var loggedSuccesses: [String] = []
    var loggedErrors: [(type: FeatureErrorType, feature: String?, reason: String)] = []
    var loggedMetrics: [FeatureMetricsSummary] = []

    func appendEvent(_ event: FeatureEvent) {
        loggedEvents.append(event)
    }

    func appendSuccess(_ feature: String) {
        loggedSuccesses.append(feature)
    }

    func appendError(type: FeatureErrorType, feature: String?, reason: String) {
        loggedErrors.append((type, feature, reason))
    }

    func appendMetrics(_ summary: FeatureMetricsSummary) {
        loggedMetrics.append(summary)
    }
}

final class MockFeatureLogger: FeatureLogger {
    private let state = MockFeatureLoggerState()

    func logEventReceived(_ event: FeatureEvent) {
        Task { await state.appendEvent(event) }
    }

    func logActivationSuccess(feature: String) {
        Task { await state.appendSuccess(feature) }
    }

    func logError(type: FeatureErrorType, feature: String?, reason: String) {
        Task { await state.appendError(type: type, feature: feature, reason: reason) }
    }

    func logMetrics(_ summary: FeatureMetricsSummary) {
        Task { await state.appendMetrics(summary) }
    }

    func getLoggedEvents() async -> [FeatureEvent] {
        await state.loggedEvents
    }

    func getLoggedSuccesses() async -> [String] {
        await state.loggedSuccesses
    }

    func getLoggedErrors() async -> [(type: FeatureErrorType, feature: String?, reason: String)] {
        await state.loggedErrors
    }

    func getLoggedMetrics() async -> [FeatureMetricsSummary] {
        await state.loggedMetrics
    }
}

final class Project2LoggingTests: XCTestCase {
    func test_logging_LogsEventReceived() async {
        let logger = MockFeatureLogger()
        let state = FeatureStateManager()
        let bridge = DefaultNotificationBridge()
        let orchestrator = Project2IntegrationOrchestrator(bridge: bridge, stateManager: state, logger: logger)
        await orchestrator.start()

        await MainActor.run { bridge.post(event: FeatureEvent(name: "AIChat")) }

        let exp = expectation(description: "event logged")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { exp.fulfill() }
        await fulfillment(of: [exp], timeout: 1.0)

        let events = await logger.getLoggedEvents()
        XCTAssertEqual(events.count, 1)
        XCTAssertEqual(events.first?.name, "AIChat")
        await orchestrator.stop()
    }

    func test_logging_LogsActivationSuccess() async {
        let logger = MockFeatureLogger()
        let state = FeatureStateManager()
        let bridge = DefaultNotificationBridge()
        let orchestrator = Project2IntegrationOrchestrator(bridge: bridge, stateManager: state, logger: logger)
        await orchestrator.start()

        await MainActor.run { bridge.post(event: FeatureEvent(name: "TaskManagement")) }

        let exp = expectation(description: "success logged")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { exp.fulfill() }
        await fulfillment(of: [exp], timeout: 1.0)

        let successes = await logger.getLoggedSuccesses()
        XCTAssertEqual(successes.count, 1)
        XCTAssertEqual(successes.first, "TaskManagement")
        await orchestrator.stop()
    }

    func test_logging_LogsErrors() async {
        let logger = MockFeatureLogger()
        let state = FeatureStateManager()
        let bridge = DefaultNotificationBridge()
        let orchestrator = Project2IntegrationOrchestrator(bridge: bridge, stateManager: state, logger: logger)
        await orchestrator.start()

        await MainActor.run { bridge.post(event: FeatureEvent(name: "   ")) }
        await MainActor.run { bridge.post(event: FeatureEvent(name: "Unknown")) }

        let exp = expectation(description: "errors logged")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { exp.fulfill() }
        await fulfillment(of: [exp], timeout: 1.0)

        let errors = await logger.getLoggedErrors()
        XCTAssertEqual(errors.count, 2)
        XCTAssertEqual(errors[0].type, .emptyName)
        XCTAssertEqual(errors[1].type, .unknownFeature)
        XCTAssertEqual(errors[1].feature, "Unknown")
        await orchestrator.stop()
    }

    func test_logging_LogsMetrics() async {
        let logger = MockFeatureLogger()
        let state = FeatureStateManager()
        let bridge = DefaultNotificationBridge()
        let orchestrator = Project2IntegrationOrchestrator(bridge: bridge, stateManager: state, logger: logger)
        await orchestrator.start()

        await MainActor.run { bridge.post(event: FeatureEvent(name: "AIChat")) }
        await MainActor.run { bridge.post(event: FeatureEvent(name: "TaskManagement")) }
        await MainActor.run { bridge.post(event: FeatureEvent(name: "   ")) }

        let exp = expectation(description: "metrics ready")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { exp.fulfill() }
        await fulfillment(of: [exp], timeout: 1.0)

        await orchestrator.logMetrics()

        // Small delay for async logging
        let logExp = expectation(description: "metrics logged")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { logExp.fulfill() }
        await fulfillment(of: [logExp], timeout: 1.0)

        let metrics = await logger.getLoggedMetrics()
        XCTAssertEqual(metrics.count, 1)
        guard let summary = metrics.first else {
            XCTFail("No metrics logged")
            await orchestrator.stop()
            return
        }
        XCTAssertEqual(summary.totalEvents, 3)
        XCTAssertEqual(summary.successCount, 2)
        XCTAssertEqual(summary.errorCount, 1)
        await orchestrator.stop()
    }
}

