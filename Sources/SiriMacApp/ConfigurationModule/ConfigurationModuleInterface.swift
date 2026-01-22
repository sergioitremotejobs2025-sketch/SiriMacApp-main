import Foundation
import SwiftUI

// MARK: - Configuration Module Interface
// This file defines the public interface for the Configuration Module
// All type definitions are imported from ConfigurationModuleTypes.swift

// MARK: - Configuration Module Protocol

@MainActor
public protocol ConfigurationModuleInterface: AnyObject, Sendable {
    var configurationManager: ConfigurationManagerProtocol { get }
    var configurationStorage: ConfigurationStorageProtocol { get }
    var configurationValidator: ConfigurationValidatorProtocol { get }
    var configurationMigration: ConfigurationMigratorProtocol { get }
    var userPreferenceManager: UserPreferenceManagerProtocol { get }
    var configurationErrorHandler: ConfigurationErrorHandlerProtocol { get }
    
    /// Initializes the configuration module
    func initialize() async throws
    
    /// Shuts down the configuration module
    func shutdown() async
    
    /// Loads configuration
    func loadConfiguration() async throws -> Bool
    
    /// Saves configuration
    func saveConfiguration() async throws -> Bool
    
    /// Exports configuration
    func exportConfiguration() async throws -> Bool
    
    /// Imports configuration
    func importConfiguration() async throws -> Bool
    
    /// Validates configuration
    func validateConfiguration() async throws -> Bool
    
    /// Migrates configuration
    func migrateConfiguration() async throws -> Bool
    
    /// Loads user preferences
    func loadUserPreferences() async throws -> Bool

    /// Saves user preferences
    func saveUserPreferences() async throws -> Bool

    // MARK: - Error Handling

    /// Handles configuration errors
    func handleConfigurationError() async throws -> Bool
}

// MARK: - Configuration Manager Protocol

@MainActor
public protocol ConfigurationManagerProtocol: AnyObject, Sendable {
    func initialize() async throws
    func shutdown() async
    func loadConfiguration() async throws -> Bool
    func saveConfiguration() async throws -> Bool
}

// MARK: - User Preference Manager Protocol

@MainActor
public protocol UserPreferenceManagerProtocol: AnyObject, Sendable {
    func initialize() async throws
    func shutdown() async
    func loadUserPreferences() async throws -> Bool
    func saveUserPreferences() async throws -> Bool
}

// MARK: - Configuration Error Handler Protocol

@MainActor
public protocol ConfigurationErrorHandlerProtocol: AnyObject, Sendable {
    func initialize() async throws
    func shutdown() async
    func handleConfigurationError() async throws -> Bool
}

// MARK: - Configuration Module Status

public struct ConfigurationModuleStatus: Sendable {
    public let isInitialized: Bool
    public let hasConfigurationManager: Bool
    public let hasConfigurationStorage: Bool
    public let hasConfigurationValidator: Bool
    public let hasConfigurationMigration: Bool
    public let hasUserPreferenceManager: Bool
    public let hasConfigurationErrorHandler: Bool
    public let lastUpdate: Date
    
    public init(
        isInitialized: Bool,
        hasConfigurationManager: Bool = false,
        hasConfigurationStorage: Bool = false,
        hasConfigurationValidator: Bool = false,
        hasConfigurationMigration: Bool = false,
        hasUserPreferenceManager: Bool = false,
        hasConfigurationErrorHandler: Bool = false,
        lastUpdate: Date = Date()
    ) {
        self.isInitialized = isInitialized
        self.hasConfigurationManager = hasConfigurationManager
        self.hasConfigurationStorage = hasConfigurationStorage
        self.hasConfigurationValidator = hasConfigurationValidator
        self.hasConfigurationMigration = hasConfigurationMigration
        self.hasUserPreferenceManager = hasUserPreferenceManager
        self.hasConfigurationErrorHandler = hasConfigurationErrorHandler
        self.lastUpdate = lastUpdate
    }
}
