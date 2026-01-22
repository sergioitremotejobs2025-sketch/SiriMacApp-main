import Foundation

// MARK: - User Preferences Models (Task 4.3 - RED PHASE)

/// Preference categories for organization
public enum PreferenceCategory: String, Codable, CaseIterable, Sendable {
    case general = "general"
    case appearance = "appearance"
    case privacy = "privacy"
    case advanced = "advanced"
}

/// Preference keys for type-safe access
public enum PreferenceKey: String, Codable, CaseIterable {
    // General
    case launchAtLogin
    case showInMenuBar
    case autoCheckUpdates
    
    // Appearance
    case defaultAIProvider
    case language
    
    // Privacy
    case enableAnalytics
    case enableNotifications
    case dataRetentionDays
    
    // Advanced
    case customAPIEndpoint
    
    var category: PreferenceCategory {
        switch self {
        case .launchAtLogin, .showInMenuBar, .autoCheckUpdates:
            return .general
        case .defaultAIProvider, .language:
            return .appearance
        case .enableAnalytics, .enableNotifications, .dataRetentionDays:
            return .privacy
        case .customAPIEndpoint:
            return .advanced
        }
    }
}

/// AI provider options
public enum AIProvider: String, Codable, CaseIterable, Sendable {
    case openAI = "openai"
    case anthropic = "anthropic"
    case google = "google"
    case custom = "custom"
}

/// Language options
public enum Language: String, Codable, CaseIterable, Sendable {
    case english = "english"
    case spanish = "spanish"
    case french = "french"
    case german = "german"
    case japanese = "japanese"
    case chinese = "chinese"
}

/// Export/Import format options
public enum PreferenceExportFormat: String, Codable {
    case json = "json"
    case plist = "plist"
}

/// User preferences model
public struct UserPreferences: Equatable, Codable, Sendable {
    // General
    public var launchAtLogin: Bool
    public var showInMenuBar: Bool
    public var autoCheckUpdates: Bool
    
    // Appearance
    public var defaultAIProvider: AIProvider
    public var language: Language
    
    // Privacy
    public var enableAnalytics: Bool
    public var enableNotifications: Bool
    public var dataRetentionDays: Int
    
    // Advanced
    public var customAPIEndpoint: String?
    
    // Metadata
    public var version: String
    public var lastModified: Date
    
    public init(
        launchAtLogin: Bool = false,
        showInMenuBar: Bool = true,
        autoCheckUpdates: Bool = true,
        defaultAIProvider: AIProvider = .openAI,
        language: Language = .english,
        enableAnalytics: Bool = false,
        enableNotifications: Bool = true,
        dataRetentionDays: Int = 30,
        customAPIEndpoint: String? = nil,
        version: String = "2.0",
        lastModified: Date = Date()
    ) {
        self.launchAtLogin = launchAtLogin
        self.showInMenuBar = showInMenuBar
        self.autoCheckUpdates = autoCheckUpdates
        self.defaultAIProvider = defaultAIProvider
        self.language = language
        self.enableAnalytics = enableAnalytics
        self.enableNotifications = enableNotifications
        self.dataRetentionDays = dataRetentionDays
        self.customAPIEndpoint = customAPIEndpoint
        self.version = version
        self.lastModified = lastModified
    }
    
    public static var `default`: UserPreferences {
        UserPreferences()
    }
}

/// User preferences errors
public enum UserPreferencesError: Error, Equatable {
    case invalidValue
    case persistenceFailure
    case corruptedData
    case incompatibleData
    case migrationFailure
    case invalidImportData
    case exportFailure
    case systemError(String)
    
    public static func == (lhs: UserPreferencesError, rhs: UserPreferencesError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidValue, .invalidValue),
             (.persistenceFailure, .persistenceFailure),
             (.corruptedData, .corruptedData),
             (.incompatibleData, .incompatibleData),
             (.migrationFailure, .migrationFailure),
             (.invalidImportData, .invalidImportData),
             (.exportFailure, .exportFailure):
            return true
        case (.systemError(let lhsMsg), .systemError(let rhsMsg)):
            return lhsMsg == rhsMsg
        default:
            return false
        }
    }
}

/// Result type for preference operations
public struct UserPreferencesResult {
    public let isSuccess: Bool
    public let error: UserPreferencesError?
    
    public init(isSuccess: Bool, error: UserPreferencesError? = nil) {
        self.isSuccess = isSuccess
        self.error = error
    }
}

/// Validation result for preferences
public struct PreferenceValidationResult {
    public let isValid: Bool
    public let error: UserPreferencesError?
    
    public init(isValid: Bool, error: UserPreferencesError? = nil) {
        self.isValid = isValid
        self.error = error
    }
}

/// Export result with data
public struct PreferenceExportResult {
    public let isSuccess: Bool
    public let data: Data?
    public let error: UserPreferencesError?
    
    public init(isSuccess: Bool, data: Data? = nil, error: UserPreferencesError? = nil) {
        self.isSuccess = isSuccess
        self.data = data
        self.error = error
    }
}

/// Import result
public struct PreferenceImportResult {
    public let isSuccess: Bool
    public let importedCount: Int
    public let error: UserPreferencesError?
    
    public init(isSuccess: Bool, importedCount: Int = 0, error: UserPreferencesError? = nil) {
        self.isSuccess = isSuccess
        self.importedCount = importedCount
        self.error = error
    }
}

/// Migration history record
public struct MigrationRecord: Equatable, Codable {
    public let fromVersion: String
    public let toVersion: String
    public let timestamp: Date
    public let success: Bool
    
    public init(fromVersion: String, toVersion: String, timestamp: Date = Date(), success: Bool = true) {
        self.fromVersion = fromVersion
        self.toVersion = toVersion
        self.timestamp = timestamp
        self.success = success
    }
}

/// Migration result
public struct PreferenceMigrationResult {
    public let isSuccess: Bool
    public let migratedVersion: String?
    public let error: UserPreferencesError?
    
    public init(isSuccess: Bool, migratedVersion: String? = nil, error: UserPreferencesError? = nil) {
        self.isSuccess = isSuccess
        self.migratedVersion = migratedVersion
        self.error = error
    }
}

// MARK: - Notification Names

extension Notification.Name {
    /// Posted when a user preference changes
    public static let userPreferenceChanged = Notification.Name("userPreferenceChanged")
    
    /// Posted when a category of preferences changes
    public static let userPreferenceCategoryChanged = Notification.Name("userPreferenceCategoryChanged")
    
    // Note: appSettingsChanged is defined in NotificationNames.swift to avoid duplicates
}

