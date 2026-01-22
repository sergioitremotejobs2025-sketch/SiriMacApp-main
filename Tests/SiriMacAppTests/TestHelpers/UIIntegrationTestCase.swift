import XCTest
import AppKit
import SwiftUI

@MainActor
class UIIntegrationTestCase: XCTestCase {
    override func setUp() {
        super.setUp()
        _ = TestWindowBootstrap.ensureKeyWindow(withRootView: EmptyView())
    }
}


