import AppKit
import SwiftUI

@MainActor
enum TestWindowBootstrap {
    /// Ensures there is a key window and a content view attached for tests that expect NSApp.mainWindow.
    /// Returns the created window if a new one was needed; otherwise returns the existing key window.
    @discardableResult
    static func ensureKeyWindow<T: View>(withRootView rootView: T = EmptyView()) -> NSWindow {
        let app = NSApplication.shared
        if let existing = app.keyWindow ?? app.mainWindow {
            return existing
        }
        let window = NSWindow(
            contentRect: NSRect(x: 0, y: 0, width: 800, height: 600),
            styleMask: [.titled, .closable, .resizable, .miniaturizable],
            backing: .buffered,
            defer: false
        )
        window.isReleasedWhenClosed = false
        window.title = "Test Window"
        window.contentView = NSHostingView(rootView: rootView)
        window.makeKeyAndOrderFront(nil)
        app.activate(ignoringOtherApps: true)
        return window
    }
}


