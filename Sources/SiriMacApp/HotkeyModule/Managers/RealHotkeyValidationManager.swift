import Foundation
import SwiftUI

// MARK: - Real Hotkey Validation Manager (Green Phase)

@MainActor
public final class RealHotkeyValidationManager: ObservableObject, HotkeyValidationManagerProtocol {
    private var configuration: HotkeyValidationConfiguration

    public init(configuration: HotkeyValidationConfiguration = HotkeyValidationConfiguration()) {
        self.configuration = configuration
    }

    public func initialize() async throws {
        // No-op for now
    }

    public func validate(_ configuration: HotkeyConfiguration) async -> HotkeyValidationResult {
        if self.configuration.enableStrictValidation {
            // Instantiate validator locally to avoid crossing actor boundaries with self
            let v = HotkeyValidator()
            return await v.validate(configuration)
        } else {
            // Relaxed: only check key/modifiers presence
            let v = HotkeyValidator()
            let hasKey = v.isValidKeyCode(configuration.hotkey.keyCode)
            let hasMods = v.isValidModifierCombination(configuration.hotkey.modifiers)
            return HotkeyValidationResult(
                isValid: hasKey && hasMods,
                error: hasKey && hasMods ? nil : .invalidKeyCode,
                details: hasKey && hasMods ? "OK" : "Invalid key/modifiers"
            )
        }
    }

    public func validateBatch(_ configurations: [HotkeyConfiguration]) async -> [HotkeyValidationResult] {
        var results: [HotkeyValidationResult] = []
        for cfg in configurations { results.append(await validate(cfg)) }
        return results
    }

    public func getHealth() async -> HotkeyModuleHealth { .healthy }

    public func updateConfiguration(_ config: HotkeyValidationConfiguration) async { self.configuration = config }
}


