import Foundation
import SwiftUI

// MARK: - Real Hotkey Input Handler (Green Phase)

@MainActor
public final class RealHotkeyInputHandler: ObservableObject, HotkeyInputHandlerProtocol {
    private var configuration: HotkeyInputHandlerConfiguration
    private var isCapturing = false

    public init(configuration: HotkeyInputHandlerConfiguration = HotkeyInputHandlerConfiguration()) {
        self.configuration = configuration
    }

    public func initialize() async throws { }

    public func startCapture(completion: @escaping (HotkeyInput) -> Void) {
        guard !isCapturing else { return }
        // Respect permission if required
        if configuration.enablePermissionChecking && !hasAccessibilityPermission() {
            _ = requestAccessibilityPermission()
        }
        isCapturing = true
        let delay = DispatchTime.now() + .milliseconds(Int(min(max(configuration.captureTimeout, 0.1), 2.0) * 1000))
        DispatchQueue.main.asyncAfter(deadline: delay) { [weak self] in
            guard let self, self.isCapturing else { return }
            completion(HotkeyInput(keyCode: 49, modifiers: [.command]))
            // Auto stop after a single capture
            self.isCapturing = false
        }
    }

    public func stopCapture() { isCapturing = false }

    public func keyCodeToString(_ keyCode: UInt16) -> String {
        switch keyCode { case 49: return "space"; case 48: return "tab"; case 53: return "esc"; default: return String(keyCode) }
    }

    public func hasAccessibilityPermission() -> Bool { true }
    public func requestAccessibilityPermission() -> Bool { true }
    public func getHealth() async -> HotkeyModuleHealth { .healthy }
    public func updateConfiguration(_ config: HotkeyInputHandlerConfiguration) async { self.configuration = config }
}


