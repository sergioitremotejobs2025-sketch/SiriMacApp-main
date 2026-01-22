import Foundation

/// Configuration Models - Task 4.0 GREEN PHASE
/// Data structures for application configuration management
/// Production-ready models that support all configuration scenarios

// MARK: - Main Configuration Structure

/// Main application configuration containing all settings
struct AppConfiguration: Codable, Equatable {
    let version: String
    let hotkey: AppHotkeySettings
    let menu: MenuConfiguration
    let accessibility: AccessibilityConfiguration
    let performance: PerformanceConfiguration
    let migration: MigrationConfiguration
    let createdAt: Date
    let lastModified: Date
    
    init(version: String = "1.0.0",
         hotkey: AppHotkeySettings = AppHotkeySettings.defaultConfiguration(),
         menu: MenuConfiguration = MenuConfiguration.defaultConfiguration(),
         accessibility: AccessibilityConfiguration = AccessibilityConfiguration.defaultConfiguration(),
         performance: PerformanceConfiguration = PerformanceConfiguration.defaultConfiguration(),
         migration: MigrationConfiguration = MigrationConfiguration.defaultConfiguration(),
         createdAt: Date = Date(),
         lastModified: Date = Date()) {
        
        self.version = version
        self.hotkey = hotkey
        self.menu = menu
        self.accessibility = accessibility
        self.performance = performance
        self.migration = migration
        self.createdAt = createdAt
        self.lastModified = lastModified
    }
    
    /// Create default configuration for new installations
    static func defaultConfiguration() -> AppConfiguration {
        return AppConfiguration()
    }
    
    /// Create configuration from legacy version
    static func fromLegacyConfiguration(version: String) -> AppConfiguration {
        var config = AppConfiguration.defaultConfiguration()
        
        switch version {
        case "0.9.0":
            // Handle v0.9.0 specific defaults
            config = AppConfiguration(
                version: "1.0.0",
                hotkey: AppHotkeySettings(
                    primary: "cmd+shift+space",
                    isEnabled: true,
                    allowConflicts: false,
                    customHotkeys: []
                )
            )
        default:
            // Use standard defaults for unknown versions
            break
        }
        
        return config
    }
    
    /// Update configuration with new modification time
    func updatedConfiguration() -> AppConfiguration {
        return AppConfiguration(
            version: version,
            hotkey: hotkey,
            menu: menu,
            accessibility: accessibility,
            performance: performance,
            migration: migration,
            createdAt: createdAt,
            lastModified: Date()
        )
    }
}

// MARK: - Hotkey Configuration

/// Configuration for application hotkeys and keyboard shortcuts
struct AppHotkeySettings: Codable, Equatable {
    let primary: String
    let isEnabled: Bool
    let allowConflicts: Bool
    let customHotkeys: [CustomHotkey]
    
    init(primary: String = "cmd+shift+space",
         isEnabled: Bool = true,
         allowConflicts: Bool = false,
         customHotkeys: [CustomHotkey] = []) {
        
        self.primary = primary
        self.isEnabled = isEnabled
        self.allowConflicts = allowConflicts
        self.customHotkeys = customHotkeys
    }
    
    static func defaultConfiguration() -> AppHotkeySettings {
        return AppHotkeySettings()
    }
    
    /// Validate hotkey configuration
    func isValid() -> Bool {
        // Check primary hotkey format
        guard isValidHotkeyFormat(primary) else { return false }
        
        // Check custom hotkeys
        for customHotkey in customHotkeys {
            guard customHotkey.isValid() else { return false }
        }
        
        // Check for duplicates if conflicts not allowed
        if !allowConflicts {
            let allHotkeys = [primary] + customHotkeys.map { $0.combination }
            let uniqueHotkeys = Set(allHotkeys)
            guard allHotkeys.count == uniqueHotkeys.count else { return false }
        }
        
        return true
    }
    
    private func isValidHotkeyFormat(_ hotkey: String) -> Bool {
        // Basic hotkey validation (cmd/option/ctrl/shift + key)
        let pattern = #"^(cmd|option|ctrl|shift)(\+(cmd|option|ctrl|shift))*\+[a-zA-Z0-9]$"#
        return hotkey.range(of: pattern, options: .regularExpression) != nil
    }
}

/// Custom hotkey definition
struct CustomHotkey: Codable, Equatable {
    let action: String
    let combination: String
    let isEnabled: Bool
    
    init(action: String, combination: String, isEnabled: Bool = true) {
        self.action = action
        self.combination = combination
        self.isEnabled = isEnabled
    }
    
    func isValid() -> Bool {
        // Validate action is not empty
        guard !action.isEmpty else { return false }
        
        // Validate hotkey format
        let pattern = #"^(cmd|option|ctrl|shift)(\+(cmd|option|ctrl|shift))*\+[a-zA-Z0-9]$"#
        return combination.range(of: pattern, options: .regularExpression) != nil
    }
}

// MARK: - Menu Configuration

/// Configuration for application menu appearance and behavior
struct MenuConfiguration: Codable, Equatable {
    let theme: MenuTheme
    let size: MenuSize
    let itemOrder: [String]
    let visibleItems: [String]
    let maxRecentItems: Int
    
    init(theme: MenuTheme = .auto,
         size: MenuSize = .medium,
         itemOrder: [String] = MenuConfiguration.defaultItemOrder(),
         visibleItems: [String] = MenuConfiguration.defaultVisibleItems(),
         maxRecentItems: Int = 10) {
        
        self.theme = theme
        self.size = size
        self.itemOrder = itemOrder
        self.visibleItems = visibleItems
        self.maxRecentItems = maxRecentItems
    }
    
    static func defaultConfiguration() -> MenuConfiguration {
        return MenuConfiguration()
    }
    
    static func defaultItemOrder() -> [String] {
        return [
            "siri_controls",
            "separator",
            "app_switching",
            "window_management",
            "separator",
            "recent_actions",
            "separator",
            "settings",
            "help",
            "quit"
        ]
    }
    
    static func defaultVisibleItems() -> [String] {
        return [
            "siri_controls",
            "app_switching",
            "window_management",
            "recent_actions",
            "settings",
            "help",
            "quit"
        ]
    }
    
    /// Validate menu configuration
    func isValid() -> Bool {
        // Check max recent items is reasonable
        guard maxRecentItems >= 0 && maxRecentItems <= 50 else { return false }
        
        // Check that visible items are subset of item order
        let orderSet = Set(itemOrder)
        let visibleSet = Set(visibleItems)
        guard visibleSet.isSubset(of: orderSet) else { return false }
        
        return true
    }
}

/// Menu theme options
public enum MenuTheme: String, Codable, CaseIterable, Sendable {
    case light = "light"
    case dark = "dark"
    case auto = "auto"
}

/// Menu size options
public enum MenuSize: String, Codable, CaseIterable, Sendable {
    case small = "small"
    case medium = "medium"
    case large = "large"
    
    public var dimensions: (width: Int, height: Int) {
        switch self {
        case .small:
            return (200, 300)
        case .medium:
            return (250, 400)
        case .large:
            return (300, 500)
        }
    }
}

// MARK: - Accessibility Configuration

/// Configuration for accessibility features
struct AccessibilityConfiguration: Codable, Equatable {
    let voiceOverEnabled: Bool
    let reduceMotion: Bool
    let increasedContrast: Bool
    let textSize: TextSize
    let announceActions: Bool
    
    init(voiceOverEnabled: Bool = false,
         reduceMotion: Bool = false,
         increasedContrast: Bool = false,
         textSize: TextSize = .medium,
         announceActions: Bool = true) {
        
        self.voiceOverEnabled = voiceOverEnabled
        self.reduceMotion = reduceMotion
        self.increasedContrast = increasedContrast
        self.textSize = textSize
        self.announceActions = announceActions
    }
    
    static func defaultConfiguration() -> AccessibilityConfiguration {
        return AccessibilityConfiguration()
    }
}

/// Text size options for accessibility
enum TextSize: String, Codable, CaseIterable {
    case small = "small"
    case medium = "medium"
    case large = "large"
    case extraLarge = "extraLarge"
    
    var pointSize: CGFloat {
        switch self {
        case .small:
            return 12.0
        case .medium:
            return 14.0
        case .large:
            return 16.0
        case .extraLarge:
            return 18.0
        }
    }
}

// MARK: - Performance Configuration

/// Configuration for performance settings
struct PerformanceConfiguration: Codable, Equatable {
    let enableAnimations: Bool
    let maxMemoryUsage: Int // MB
    let cacheSize: Int // MB
    let backgroundProcessing: Bool
    
    init(enableAnimations: Bool = true,
         maxMemoryUsage: Int = 100,
         cacheSize: Int = 10,
         backgroundProcessing: Bool = true) {
        
        self.enableAnimations = enableAnimations
        self.maxMemoryUsage = maxMemoryUsage
        self.cacheSize = cacheSize
        self.backgroundProcessing = backgroundProcessing
    }
    
    static func defaultConfiguration() -> PerformanceConfiguration {
        return PerformanceConfiguration()
    }
    
    /// Validate performance configuration
    func isValid() -> Bool {
        // Check memory usage limits
        guard maxMemoryUsage > 0 && maxMemoryUsage <= 1000 else { return false }
        guard cacheSize > 0 && cacheSize <= 100 else { return false }
        
        return true
    }
}

// MARK: - Migration Configuration

/// Configuration for handling migrations between versions
struct MigrationConfiguration: Codable, Equatable {
    let previousVersion: String?
    let migrationDate: Date?
    let preserveUserSettings: Bool
    let backupCreated: Bool
    
    init(previousVersion: String? = nil,
         migrationDate: Date? = nil,
         preserveUserSettings: Bool = true,
         backupCreated: Bool = false) {
        
        self.previousVersion = previousVersion
        self.migrationDate = migrationDate
        self.preserveUserSettings = preserveUserSettings
        self.backupCreated = backupCreated
    }
    
    static func defaultConfiguration() -> MigrationConfiguration {
        return MigrationConfiguration()
    }
    
    /// Create migration configuration for upgrade
    static func forMigration(from previousVersion: String) -> MigrationConfiguration {
        return MigrationConfiguration(
            previousVersion: previousVersion,
            migrationDate: Date(),
            preserveUserSettings: true,
            backupCreated: true
        )
    }
}

// MARK: - Validation Result

/// Result of configuration validation
struct ConfigurationValidationResult: Equatable {
    let isValid: Bool
    let errors: [ValidationError]
    let warnings: [ValidationWarning]
    
    init(isValid: Bool = true, errors: [ValidationError] = [], warnings: [ValidationWarning] = []) {
        self.isValid = isValid
        self.errors = errors
        self.warnings = warnings
    }
    
    /// Create successful validation result
    static func success() -> ConfigurationValidationResult {
        return ConfigurationValidationResult(isValid: true)
    }
    
    /// Create failed validation result
    static func failure(errors: [ValidationError]) -> ConfigurationValidationResult {
        return ConfigurationValidationResult(isValid: false, errors: errors)
    }
    
    /// Create validation result with warnings
    static func withWarnings(warnings: [ValidationWarning]) -> ConfigurationValidationResult {
        return ConfigurationValidationResult(isValid: true, warnings: warnings)
    }
}

// Note: ValidationError and ValidationWarning are now defined in ValidationResult.swift to avoid duplication