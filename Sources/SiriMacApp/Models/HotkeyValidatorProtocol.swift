import Foundation

/// Protocol for hotkey validation operations
public protocol HotkeyValidatorProtocol {
    func validate(_ configuration: HotkeyConfiguration) async -> HotkeyValidationResult
    func validateBulk(_ configurations: [HotkeyConfiguration]) async -> [HotkeyValidationResult]
    func isValidKeyCode(_ keyCode: UInt16) -> Bool
    func isValidModifierCombination(_ modifiers: Set<HotkeyModifier>) -> Bool
    func validateForAccessibility(_ configuration: HotkeyConfiguration) async -> HotkeyValidationResult
} 