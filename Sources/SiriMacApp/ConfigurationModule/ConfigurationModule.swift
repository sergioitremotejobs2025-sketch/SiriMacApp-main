import Foundation
import SwiftUI

// MARK: - Configuration Module Implementation

/// Main Configuration module implementation that coordinates all Configuration managers
@MainActor
public class ConfigurationModule: ConfigurationModuleInterface, ObservableObject {

    // MARK: - Properties

    /// Indicates whether the module has been initialized
    @Published public private(set) var isInitialized: Bool = false

    /// The configuration manager for core configuration operations
    public let configurationManager: ConfigurationManagerProtocol

    /// The configuration storage for persistence operations
    public let configurationStorage: ConfigurationStorageProtocol

    /// The configuration validator for validation operations
    public let configurationValidator: ConfigurationValidatorProtocol

    /// The configuration migration for version compatibility
    public let configurationMigration: ConfigurationMigratorProtocol

    /// The user preference manager for user preferences
    public let userPreferenceManager: UserPreferenceManagerProtocol

    /// The configuration error handler for error management
    public let configurationErrorHandler: ConfigurationErrorHandlerProtocol

    // MARK: - Initialization

    public init(
        configurationManager: ConfigurationManagerProtocol,
        configurationStorage: ConfigurationStorageProtocol,
        configurationValidator: ConfigurationValidatorProtocol,
        configurationMigration: ConfigurationMigratorProtocol,
        userPreferenceManager: UserPreferenceManagerProtocol,
        configurationErrorHandler: ConfigurationErrorHandlerProtocol
    ) {
        self.configurationManager = configurationManager
        self.configurationStorage = configurationStorage
        self.configurationValidator = configurationValidator
        self.configurationMigration = configurationMigration
        self.userPreferenceManager = userPreferenceManager
        self.configurationErrorHandler = configurationErrorHandler
    }

    // MARK: - Core Methods

    /// Initializes the configuration module
    public func initialize() async throws {
        guard !isInitialized else { return }
        
        // Initialize all managers
        try await configurationManager.initialize()
        try await configurationStorage.initialize()
        try await configurationValidator.initialize()
        try await configurationMigration.initialize()
        try await userPreferenceManager.initialize()
        try await configurationErrorHandler.initialize()
        
        isInitialized = true
    }

    /// Shuts down the configuration module
    public func shutdown() async {
        guard isInitialized else { return }
        
        // Shutdown all managers
        await configurationManager.shutdown()
        await configurationStorage.shutdown()
        await configurationValidator.shutdown()
        await configurationMigration.shutdown()
        await userPreferenceManager.shutdown()
        await configurationErrorHandler.shutdown()
        
        isInitialized = false
    }

    /// Gets the current status of the module
    public func getStatus() async -> ConfigurationModuleStatus {
        return ConfigurationModuleStatus(
            isInitialized: isInitialized,
            hasConfigurationManager: true,
            hasConfigurationStorage: true,
            hasConfigurationValidator: true,
            hasConfigurationMigration: true,
            hasUserPreferenceManager: true,
            hasConfigurationErrorHandler: true,
            lastUpdate: Date()
        )
    }

    // MARK: - Configuration Operations

    /// Loads configuration from storage
    public func loadConfiguration() async throws -> Bool {
        return try await configurationManager.loadConfiguration()
    }

    /// Saves configuration to storage
    public func saveConfiguration() async throws -> Bool {
        return try await configurationManager.saveConfiguration()
    }

    /// Exports configuration to external format
    public func exportConfiguration() async throws -> Bool {
        return try await configurationStorage.exportConfiguration()
    }

    /// Imports configuration from external format
    public func importConfiguration() async throws -> Bool {
        return try await configurationStorage.importConfiguration()
    }

    /// Validates current configuration
    public func validateConfiguration() async throws -> Bool {
        return try await configurationValidator.validateConfiguration()
    }

    /// Migrates configuration to latest version
    public func migrateConfiguration() async throws -> Bool {
        return try await configurationMigration.migrateConfiguration()
    }

    // MARK: - User Preference Operations

    /// Loads user preferences
    public func loadUserPreferences() async throws -> Bool {
        return try await userPreferenceManager.loadUserPreferences()
    }

    /// Saves user preferences
    public func saveUserPreferences() async throws -> Bool {
        return try await userPreferenceManager.saveUserPreferences()
    }

    // MARK: - Error Handling

    /// Handles configuration errors
    public func handleConfigurationError() async throws -> Bool {
        return try await configurationErrorHandler.handleConfigurationError()
    }
}
