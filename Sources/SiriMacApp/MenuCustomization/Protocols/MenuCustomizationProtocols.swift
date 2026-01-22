import Foundation

// MARK: - Menu Customization Protocols (Task 4.2 - RED PHASE)

/// Protocol for menu customization persistence
public protocol MenuCustomizationPersistenceProtocol {
    /// Save menu customization settings
    func save(_ settings: MenuCustomizationSettingsV2) async -> Result<Void, MenuCustomizationError>
    
    /// Load menu customization settings
    func load() async -> Result<MenuCustomizationSettingsV2, MenuCustomizationError>
    
    /// Clear all saved settings
    func clear() async -> Result<Void, MenuCustomizationError>
}

/// Protocol for menu customization validation
public protocol MenuCustomizationValidatorProtocol {
    /// Validate complete settings
    func validateSettings(_ settings: MenuCustomizationSettingsV2) async -> MenuValidationResult
    
    /// Validate theme option
    func validateTheme(_ theme: MenuTheme) async -> MenuValidationResult
    
    /// Validate size option
    func validateSize(_ size: MenuSize) async -> MenuValidationResult
    
    /// Validate item order
    func validateItemOrder(_ order: [String]) async -> MenuValidationResult
    
    /// Validate visible items
    func validateVisibleItems(_ items: Set<String>) async -> MenuValidationResult
}

