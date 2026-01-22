import XCTest
@testable import SiriMacApp

final class Project2FeatureActivationRedTests: XCTestCase {
    func test_activate_OnEvent_ShouldBringAppToFront() async {
        // Reset state
        await MainActor.run { AppActivator.shared.didBringToFront = false }

        let actor = FeatureActivationActor()
        await actor.activate(event: FeatureEvent(name: "testFeature"))

        let broughtToFront = await MainActor.run { AppActivator.shared.didBringToFront }
        XCTAssertTrue(broughtToFront)
    }

    func test_activate_ShowsCorrectWindowForFeature() async {
        await MainActor.run { WindowRouter.shared.lastFeatureShown = nil }

        let actor = FeatureActivationActor()
        await actor.activate(event: FeatureEvent(name: "AIChat"))

        let lastShown = await MainActor.run { WindowRouter.shared.lastFeatureShown }
        XCTAssertEqual(lastShown, "AIChat")
    }
}


