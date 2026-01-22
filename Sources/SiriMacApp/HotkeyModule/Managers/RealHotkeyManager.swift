import Foundation
import SwiftUI

// MARK: - Real Hotkey Manager (Green Phase)

@MainActor
public final class RealHotkeyManager: ObservableObject, HotkeyManagerProtocol {
    // MARK: - State
    private var configuration: HotkeyManagerConfiguration
    private var registeredConfigurations: [HotkeyAction: HotkeyConfiguration] = [:]

    // MARK: - Init
    public init(configuration: HotkeyManagerConfiguration = HotkeyManagerConfiguration()) {
        self.configuration = configuration
    }

    // MARK: - HotkeyManagerProtocol
    public func initialize() async throws {
        // Nothing to initialize for the in-memory manager
    }

    public func start() async throws {
        // No-op for now (could hook into Carbon/EventTap in future)
    }

    public func stop() async {
        // Unregister all configurations (in-memory only for now)
        registeredConfigurations.removeAll()
    }

    public func register(_ configuration: HotkeyConfiguration) async throws -> Bool {
        // Enforce capacity
        if registeredConfigurations.count >= self.configuration.maxRegisteredHotkeys {
            return false
        }

        // Optional conflict detection: prevent duplicates of same key/modifiers for different actions
        if self.configuration.enableConflictDetection {
            // App-level duplicates
            let exists = registeredConfigurations.values.contains { existing in
                existing.hotkey.keyCode == configuration.hotkey.keyCode &&
                existing.hotkey.modifiers == configuration.hotkey.modifiers
            }
            if exists { return false }

            // System-level conflicts (instantiate locally to avoid actor crossing)
            let detector = SystemConflictDetector()
            let systemResult = await detector.checkSystemConflict(for: configuration)
            if systemResult.hasConflict { return false }
        }

        registeredConfigurations[configuration.action] = configuration
        return true
    }

    public func unregister(for action: HotkeyAction) async {
        registeredConfigurations.removeValue(forKey: action)
    }

    public func getHealth() async -> HotkeyModuleHealth {
        return .healthy
    }

    public func updateConfiguration(_ config: HotkeyManagerConfiguration) async {
        self.configuration = config
        // No dynamic behavior needed for now
    }
}


