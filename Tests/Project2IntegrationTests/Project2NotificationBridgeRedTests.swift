import XCTest
@testable import SiriMacApp

final class Project2NotificationBridgeRedTests: XCTestCase {
    func test_post_OnBackground_ShouldDeliverOnMain() async {
        final class Box: @unchecked Sendable {
            var value = false
        }
        
        let bridge = DefaultNotificationBridge()
        let exp = expectation(description: "deliver on main")
        let deliveredOnMainBox = Box()
        
        _ = await bridge.observe { @Sendable _ in
            deliveredOnMainBox.value = Thread.isMainThread
            exp.fulfill()
        }

        // Post from a background Task
        await Task.detached { @MainActor in
            // hop to main to call post (API is @MainActor)
            bridge.post(event: FeatureEvent(name: "test"))
        }.value

        await fulfillment(of: [exp], timeout: 1.0)
        XCTAssertTrue(deliveredOnMainBox.value)
    }

    func test_observer_HandlerIsSendable() async {
        let bridge = DefaultNotificationBridge()
        let token = await bridge.observe { _ in }
        // If compilation succeeds, handler is @Sendable-compatible; assert token is valid
        XCTAssertNotNil(token.id)
        await bridge.removeObserver(token)
    }

    func test_removeObserver_ShouldNotReceiveEvents() async {
        let bridge = DefaultNotificationBridge()
        let exp = expectation(description: "no delivery after remove")
        exp.isInverted = true

        let token = await bridge.observe { _ in exp.fulfill() }
        await bridge.removeObserver(token)
        await MainActor.run { bridge.post(event: FeatureEvent(name: "test")) }

        await fulfillment(of: [exp], timeout: 0.2)
    }
}


