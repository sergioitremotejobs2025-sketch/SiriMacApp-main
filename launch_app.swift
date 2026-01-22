#!/usr/bin/env swift

import Foundation
import AppKit

// Set up the application environment
let app = NSApplication.shared
app.setActivationPolicy(.regular)

// Create a simple window to test
let window = NSWindow(
    contentRect: NSRect(x: 0, y: 0, width: 800, height: 600),
    styleMask: [.titled, .closable, .miniaturizable, .resizable],
    backing: .buffered,
    defer: false
)

window.title = "Siri Mac App"
window.center()
window.makeKeyAndOrderFront(nil)

// Activate the app
app.activate(ignoringOtherApps: true)

// Run the app
app.run() 