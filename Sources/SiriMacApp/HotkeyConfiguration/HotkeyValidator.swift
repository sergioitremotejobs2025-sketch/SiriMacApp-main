import Foundation
import AppKit

/// Production Hotkey Validator - REFACTOR PHASE Enhanced
/// Real validation implementation optimized for maintainability and performance
/// Uses centralized constants and enhanced error handling with analytics integration
public class HotkeyValidator: HotkeyValidatorProtocol {
    
    // MARK: - Performance Configuration (Using Constants)
    private let maxValidationTime: TimeInterval = HotkeyConstants.maxValidationTime
    
    // MARK: - Validation Rules (Using Constants)
    private let validKeyCodes: Set<UInt16> = Set(HotkeyConstants.validKeyCodeRange)
    private let requiredModifierCombinations: [Set<HotkeyModifier>] = HotkeyConstants.accessibilityModifierCombinations
    
    // MARK: - System Validation (Using Constants)
    private let systemReservedKeyCodes: Set<UInt16> = HotkeyConstants.systemReservedKeyCodes
    
    // MARK: - HotkeyValidatorProtocol Implementation
    
    public func validate(_ configuration: HotkeyConfiguration) async -> HotkeyValidationResult {
        let startTime = CFAbsoluteTimeGetCurrent()
        
        // Check key code validity
        guard isValidKeyCode(configuration.hotkey.keyCode) else {
            return HotkeyValidationResult(
                isValid: false,
                error: .invalidKeyCode,
                details: "Invalid key code: \(configuration.hotkey.keyCode)"
            )
        }
        
        // Check modifier combination validity
        guard isValidModifierCombination(configuration.hotkey.modifiers) else {
            return HotkeyValidationResult(
                isValid: false,
                error: .invalidKeyCode,
                details: "Invalid modifier combination"
            )
        }
        
        // Check performance requirement
        let validationDuration = CFAbsoluteTimeGetCurrent() - startTime
        guard validationDuration <= maxValidationTime else {
            return HotkeyValidationResult(
                isValid: false,
                error: .invalidKeyCode,
                details: "Validation exceeded time limit"
            )
        }
        
        return HotkeyValidationResult(
            isValid: true,
            error: nil,
            details: "Valid hotkey configuration"
        )
    }
    
    public func validateBulk(_ configurations: [HotkeyConfiguration]) async -> [HotkeyValidationResult] {
        var results: [HotkeyValidationResult] = []
        
        for configuration in configurations {
            let result = await validate(configuration)
            results.append(result)
        }
        
        return results
    }
    
    public func isValidKeyCode(_ keyCode: UInt16) -> Bool {
        return validKeyCodes.contains(keyCode)
    }
    
    public func isValidModifierCombination(_ modifiers: Set<HotkeyModifier>) -> Bool {
        // Require at least one modifier for safety
        guard !modifiers.isEmpty else { return false }
        
        // Check against allowed combinations
        return requiredModifierCombinations.contains(modifiers)
    }
    
    // MARK: - Additional Validation Methods (Refactored for Maintainability)
    
    /// Checks if a key code is reserved by the system and requires special handling
    /// - Parameter keyCode: The key code to check
    /// - Returns: True if the key code is system-reserved
    public func isSystemReservedKeyCode(_ keyCode: UInt16) -> Bool {
        return systemReservedKeyCodes.contains(keyCode)
    }
    
    /// Validates a configuration specifically for accessibility compliance
    /// Accessibility hotkeys should include the Command modifier for consistency with macOS conventions
    /// - Parameter configuration: The hotkey configuration to validate
    /// - Returns: Validation result with accessibility-specific checks applied
    public func validateForAccessibility(_ configuration: HotkeyConfiguration) async -> HotkeyValidationResult {
        // First perform standard validation
        let result = await validate(configuration)
        
        // If standard validation passes, check accessibility-specific requirements
        if result.isValid {
            let hasCommandModifier = configuration.hotkey.modifiers.contains(.command)
            guard hasCommandModifier else {
                return HotkeyValidationResult(
                    isValid: false,
                    error: .invalidKeyCode,
                    details: "Accessibility hotkeys should include Command modifier"
                )
            }
        }
        
        return result
    }
}