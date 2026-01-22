import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class UIPolishAndRefinementsEnabledTests: XCTestCase {
    func testApplyCompletePolish_FailsWithAllDisabled() async {
        let manager = UIPolishAndRefinementsManager()
        let config = UIPolishConfiguration(
            visualFeedback: false,
            hapticFeedback: false,
            smoothTransitions: false,
            microInteractions: false
        )
        let result = await manager.applyCompletePolish(to: Text("Test"), configuration: config)
        XCTAssertFalse(result)
        XCTAssertEqual(manager.currentPolishState, .failed)
    }
}


