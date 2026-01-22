import XCTest
@testable import SiriMacApp

final class Project2StateAndErrorTests: XCTestCase {
    func test_stateManagement_TracksLastActivatedFeature() async {
        let state = FeatureStateManager()
        let bridge = DefaultNotificationBridge()
        let orchestrator = Project2IntegrationOrchestrator(bridge: bridge, stateManager: state)
        await orchestrator.start()

        await MainActor.run { bridge.post(event: FeatureEvent(name: "AIChat")) }

        // allow async dispatch
        let exp = expectation(description: "state update")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { exp.fulfill() }
        await fulfillment(of: [exp], timeout: 1.0)

        let last = await state.lastActivatedFeature
        XCTAssertEqual(last, "AIChat")
        await orchestrator.stop()
    }

    func test_errorHandling_InvalidEvent_IncrementsErrorCount() async {
        let state = FeatureStateManager()
        let bridge = DefaultNotificationBridge()
        let orchestrator = Project2IntegrationOrchestrator(bridge: bridge, stateManager: state)
        await orchestrator.start()

        await MainActor.run { bridge.post(event: FeatureEvent(name: "   ")) }

        let exp = expectation(description: "error recorded")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { exp.fulfill() }
        await fulfillment(of: [exp], timeout: 1.0)

        let errors = await state.errorCount
        XCTAssertEqual(errors, 1)
        let types = await state.errorTypeCounts
        XCTAssertEqual(types[.emptyName], 1)
        await orchestrator.stop()
    }

    func test_errorHandling_UnknownFeature_IncrementsUnknownFeature() async {
        let state = FeatureStateManager()
        let bridge = DefaultNotificationBridge()
        let orchestrator = Project2IntegrationOrchestrator(bridge: bridge, stateManager: state)
        await orchestrator.start()

        await MainActor.run { bridge.post(event: FeatureEvent(name: "NonexistentFeature")) }

        let exp = expectation(description: "unknown feature recorded")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { exp.fulfill() }
        await fulfillment(of: [exp], timeout: 1.0)

        let types = await state.errorTypeCounts
        XCTAssertEqual(types[.unknownFeature], 1)
        await orchestrator.stop()
    }

    func test_errorHandling_MalformedPayload_IncrementsMalformedPayload() async {
        let state = FeatureStateManager()
        let bridge = DefaultNotificationBridge()
        let orchestrator = Project2IntegrationOrchestrator(bridge: bridge, stateManager: state)
        await orchestrator.start()

        await MainActor.run { bridge.post(event: FeatureEvent(name: "AIChat", userInfoJSON: "{not json}")) }

        let exp = expectation(description: "malformed payload recorded")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { exp.fulfill() }
        await fulfillment(of: [exp], timeout: 1.0)

        let types = await state.errorTypeCounts
        XCTAssertEqual(types[.malformedPayload], 1)
        await orchestrator.stop()
    }

    func test_metricsAggregation_ErrorPercentages() async {
        let state = FeatureStateManager()
        await state.recordError(type: .emptyName)
        await state.recordError(type: .emptyName)
        await state.recordError(type: .unknownFeature)

        let emptyPct = await state.getErrorPercentage(by: .emptyName)
        XCTAssertEqual(emptyPct, 66.666, accuracy: 0.1)
        let unknownPct = await state.getErrorPercentage(by: .unknownFeature)
        XCTAssertEqual(unknownPct, 33.333, accuracy: 0.1)
    }

    func test_metricsAggregation_SuccessRate() async {
        let state = FeatureStateManager()
        await state.setActiveFeature("AIChat")
        await state.setActiveFeature("TaskManagement")
        await state.recordError(type: .unknownFeature)

        let rate = await state.getSuccessRate()
        XCTAssertEqual(rate, 66.666, accuracy: 0.1)
    }

    func test_metricsAggregation_Summary() async {
        let state = FeatureStateManager()
        await state.setActiveFeature("AIChat")
        await state.setActiveFeature("TaskManagement")
        await state.recordError(type: .emptyName)

        let summary = await state.getMetricsSummary()
        XCTAssertEqual(summary.totalEvents, 3)
        XCTAssertEqual(summary.successCount, 2)
        XCTAssertEqual(summary.errorCount, 1)
        XCTAssertEqual(summary.successRate, 66.666, accuracy: 0.1)
        XCTAssertEqual(summary.errorTypePercentages[.emptyName] ?? 0, 100.0, accuracy: 0.1)
    }
}


