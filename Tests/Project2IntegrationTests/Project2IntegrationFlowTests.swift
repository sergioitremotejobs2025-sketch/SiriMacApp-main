import XCTest
@testable import SiriMacApp

final class Project2IntegrationFlowTests: XCTestCase {
    func test_postingEvent_ActivatesFeatureAndBringsAppFront() async {
        // Reset UI state
        await MainActor.run {
            AppActivator.shared.didBringToFront = false
            WindowRouter.shared.lastFeatureShown = nil
        }

        // Given orchestrator wiring bridge → activation
        let bridge = DefaultNotificationBridge()
        let orchestrator = Project2IntegrationOrchestrator(bridge: bridge)
        await orchestrator.start()

        // When posting event
        await MainActor.run { bridge.post(event: FeatureEvent(name: "TaskManagement")) }

        // Then: UI app activation and correct feature routing
        // Allow a short async delay for activation
        let exp = expectation(description: "activation")
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { exp.fulfill() }
        await fulfillment(of: [exp], timeout: 1.0)

        let brought = await MainActor.run { AppActivator.shared.didBringToFront }
        let shown = await MainActor.run { WindowRouter.shared.lastFeatureShown }
        XCTAssertTrue(brought)
        XCTAssertEqual(shown, "TaskManagement")

        await orchestrator.stop()
    }
}


