import XCTest

final class NotificationBridgeRedTests: XCTestCase {
    func test_post_OnBackground_ShouldDeliverOnMain() {
        XCTFail("red phase - implement NotificationBridge delivery hop to main actor")
    }

    func test_observer_HandlerIsSendable() {
        XCTFail("red phase - ensure observer handler is @Sendable safe across actor boundaries")
    }
}


