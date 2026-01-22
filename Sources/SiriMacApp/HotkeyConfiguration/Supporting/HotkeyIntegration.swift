import Foundation

/// Hotkey Integration Support - REFACTOR PHASE Future-Proofing
/// Preparation interfaces and utilities for Task 4.2 Menu Customization integration
/// Provides seamless integration points and configuration management
// Step 1 (BUILD_ERRORS_12_JULY_2025.md): Add @MainActor for concurrency safety

@MainActor
public class HotkeyIntegration {
    
    // MARK: - Singleton Instance
    
    public static let shared = HotkeyIntegration()
    
    private init() {
        setupIntegrationPoints()
    }
    
    // MARK: - Menu Integration Delegates
    
    public weak var menuCustomizationDelegate: MenuCustomizationDelegate?
    public weak var configurationSyncDelegate: ConfigurationSyncDelegate?
    
    // MARK: - Integration State
    
    private var menuHotkeyMappings: [String: HotkeyConfiguration] = [:]
    // Removed: private var syncQueue = DispatchQueue(label: "hotkey.integration.sync", qos: .userInitiated)
    
    // MARK: - Menu Customization Integration
    
    /// Register a menu item for hotkey customization
    public func registerMenuItemForCustomization(_ menuItemId: String, defaultHotkey: HotkeyConfiguration?) {
        if let defaultHotkey = defaultHotkey {
            menuHotkeyMappings[menuItemId] = defaultHotkey
        }
        // Notify delegate of new menu item registration
        menuCustomizationDelegate?.menuItemRegistered(menuItemId, defaultHotkey: defaultHotkey)
    }
    
    /// Unregister a menu item from hotkey customization
    public func unregisterMenuItemFromCustomization(_ menuItemId: String) {
        menuHotkeyMappings.removeValue(forKey: menuItemId)
        menuCustomizationDelegate?.menuItemUnregistered(menuItemId)
    }
    
    /// Get current hotkey mapping for a menu item
    public func getHotkeyMapping(for menuItemId: String) -> HotkeyConfiguration? {
        return menuHotkeyMappings[menuItemId]
    }
    
    /// Update hotkey mapping for a menu item
    public func updateHotkeyMapping(for menuItemId: String, hotkey: HotkeyConfiguration) {
        menuHotkeyMappings[menuItemId] = hotkey
        menuCustomizationDelegate?.hotkeyMappingUpdated(menuItemId, newHotkey: hotkey)
        configurationSyncDelegate?.syncConfigurationChange(menuItemId, hotkey: hotkey)
    }
    
    /// Get all menu item hotkey mappings
    public func getAllMenuHotkeyMappings() -> [String: HotkeyConfiguration] {
        return menuHotkeyMappings
    }
    
    // MARK: - Configuration Synchronization
    
    /// Synchronize hotkey configurations with external systems
    public func synchronizeConfigurations() async {
        let mappings = getAllMenuHotkeyMappings()
        
        for (menuItemId, hotkey) in mappings {
            await configurationSyncDelegate?.syncConfiguration(menuItemId, hotkey: hotkey)
        }
    }
    
    /// Import hotkey configurations from external source
    public func importConfigurations(_ configurations: [String: HotkeyConfiguration]) async {
        for (menuItemId, hotkey) in configurations {
            updateHotkeyMapping(for: menuItemId, hotkey: hotkey)
        }
        
        await synchronizeConfigurations()
    }
    
    /// Export current hotkey configurations
    public func exportConfigurations() -> [String: HotkeyConfiguration] {
        return getAllMenuHotkeyMappings()
    }
    
    // MARK: - Validation and Conflict Resolution
    
    /// Validate menu hotkey configuration for conflicts
    public func validateMenuHotkey(_ menuItemId: String, hotkey: HotkeyConfiguration) async -> ValidationResult {
        // Use existing HotkeyManager validation logic
        // This will be connected to the actual HotkeyManager in Task 4.2
        
        return ValidationResult(
            isValid: true,
            errors: [],
            warnings: []
        )
    }
    
    /// Resolve conflicts between menu hotkeys and system hotkeys
    public func resolveMenuHotkeyConflicts() async -> [ConflictResolution] {
        var resolutions: [ConflictResolution] = []
        
        let mappings = getAllMenuHotkeyMappings()
        
        for (menuItemId, hotkey) in mappings {
            let validationResult = await validateMenuHotkey(menuItemId, hotkey: hotkey)
            
            if !validationResult.isValid {
                let resolution = ConflictResolution.suggestAlternative
                resolutions.append(resolution)
            }
        }
        
        return resolutions
    }
    
    // MARK: - Analytics Integration
    
    /// Track menu hotkey usage for analytics
    public func trackMenuHotkeyUsage(_ menuItemId: String, hotkey: HotkeyConfiguration) {
        HotkeyAnalytics.shared.trackAnalyticsEvent(
            "menu_hotkey_used",
            parameters: [
                "menu_item_id": menuItemId,
                "action": hotkey.action.rawValue,
                "key_code": hotkey.hotkey.keyCode,
                "modifier_count": hotkey.hotkey.modifiers.count
            ]
        )
    }
    
    /// Get menu hotkey usage statistics
    public func getMenuHotkeyUsageStatistics() -> MenuHotkeyUsageStatistics {
        return MenuHotkeyUsageStatistics(
            totalMenuItems: menuHotkeyMappings.count,
            activeHotkeys: menuHotkeyMappings.filter { !$0.value.hotkey.modifiers.isEmpty }.count,
            lastUpdated: Date()
        )
    }
    
    // MARK: - UI Integration Utilities
    
    /// Generate display string for hotkey configuration
    public func generateDisplayString(for hotkey: HotkeyConfiguration) -> String {
        var components: [String] = []
        
        if hotkey.hotkey.modifiers.contains(.command) {
            components.append("⌘")
        }
        if hotkey.hotkey.modifiers.contains(.option) {
            components.append("⌥")
        }
        if hotkey.hotkey.modifiers.contains(.shift) {
            components.append("⇧")
        }
        if hotkey.hotkey.modifiers.contains(.control) {
            components.append("⌃")
        }
        
        // Convert key code to display character
        let keyDisplay = keyCodeToDisplayString(hotkey.hotkey.keyCode)
        components.append(keyDisplay)
        
        return components.joined(separator: "")
    }
    
    /// Parse hotkey from user input string
    public func parseHotkeyFromInput(_ input: String) -> HotkeyConfiguration? {
        // This will be implemented in Task 4.2 for UI integration
        // For now, return nil as placeholder
        return nil
    }
    
    // MARK: - Default Configuration Setup
    
    /// Setup default menu hotkey configurations
    public func setupDefaultMenuConfigurations() {
        let defaultConfigurations = MenuIntegrationConstants.defaultMenuHotkeys
        
        for (menuItemId, hotkey) in defaultConfigurations {
            registerMenuItemForCustomization(menuItemId, defaultHotkey: hotkey)
        }
    }
    
    /// Reset all menu configurations to defaults
    public func resetToDefaultConfigurations() {
        menuHotkeyMappings.removeAll()
        setupDefaultMenuConfigurations()
    }
    
    // MARK: - Private Implementation
    
    private func setupIntegrationPoints() {
        // Initialize default configurations
        setupDefaultMenuConfigurations()
        
        // Setup periodic synchronization
        Timer.scheduledTimer(withTimeInterval: 60, repeats: true) { _ in
            Task {
                await self.synchronizeConfigurations()
            }
        }
    }
    
    private func keyCodeToDisplayString(_ keyCode: UInt16) -> String {
        switch keyCode {
        case 49: return "Space"
        case 48: return "Tab"
        case 53: return "Esc"
        case 36: return "Return"
        case 44: return "/"
        case 45: return "N"
        case 46: return "M"
        case 47: return "."
        default: return String(UnicodeScalar(keyCode + 64) ?? UnicodeScalar(65)!)
        }
    }
    
    private func trackAnalyticsEvent(_ event: String, parameters: [String: Any]) {
        HotkeyAnalytics.shared.trackAnalyticsEvent(event, parameters: parameters)
    }
}

// MARK: - Integration Protocols

/// Delegate for menu customization integration
public protocol MenuCustomizationDelegate: AnyObject {
    func menuItemRegistered(_ menuItemId: String, defaultHotkey: HotkeyConfiguration?)
    func menuItemUnregistered(_ menuItemId: String)
    func hotkeyMappingUpdated(_ menuItemId: String, newHotkey: HotkeyConfiguration)
}

/// Delegate for configuration synchronization
public protocol ConfigurationSyncDelegate: AnyObject {
    func syncConfiguration(_ menuItemId: String, hotkey: HotkeyConfiguration) async
    func syncConfigurationChange(_ menuItemId: String, hotkey: HotkeyConfiguration)
}

// MARK: - Supporting Types

public struct MenuHotkeyUsageStatistics {
    let totalMenuItems: Int
    let activeHotkeys: Int
    let lastUpdated: Date
}

// MARK: - Extensions

extension HotkeyIntegration {
    
    /// Convenience method for Task 4.2 integration
    public func prepareForMenuCustomization() -> MenuCustomizationPreparation {
        return MenuCustomizationPreparation(
            registeredMenuItems: Array(menuHotkeyMappings.keys),
            defaultConfigurations: MenuIntegrationConstants.defaultMenuHotkeys,
            customizableActions: MenuIntegrationConstants.customizableMenuActions
        )
    }
}

public struct MenuCustomizationPreparation {
    let registeredMenuItems: [String]
    let defaultConfigurations: [String: HotkeyConfiguration]
    let customizableActions: Set<String>
}