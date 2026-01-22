import Foundation
import SwiftUI

@MainActor
public final class ViewLifecycleManager: ObservableObject {
    @Published public private(set) var isInitialized: Bool = false
    @Published public private(set) var isVisible: Bool = false

    public init() {}

    public func initialize() async {
        guard !isInitialized else { return }
        isInitialized = true
    }

    public func onAppear() async {
        isVisible = true
    }

    public func onDisappear() async {
        isVisible = false
    }

    public func dispose() async {
        isVisible = false
        isInitialized = false
    }

    // Note: Avoid mutating @MainActor state from deinit
}


