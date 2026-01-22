import Foundation
import AppKit

@MainActor
public final class AppActivator {
    public static let shared = AppActivator()
    public var didBringToFront = false
    private init() {}

    public func bringToFront() {
        didBringToFront = true
        // Avoid crashing test environments without an NSApplication
        if let app = NSApplication.perform(NSSelectorFromString("sharedApplication"))?.takeUnretainedValue() as? NSApplication {
            app.activate(ignoringOtherApps: true)
        }
    }
}

@MainActor
public final class WindowRouter {
    public static let shared = WindowRouter()
    public var lastFeatureShown: String?
    private init() {}

    public func show(for feature: String) {
        lastFeatureShown = feature
        // Integration with real windows/tabs can be added later
    }
}


