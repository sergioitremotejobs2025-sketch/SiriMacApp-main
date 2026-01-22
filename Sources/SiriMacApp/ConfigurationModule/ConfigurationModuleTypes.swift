import Foundation
import SwiftUI

// MARK: - Configuration Module Types

// MARK: - Configuration Error Types

public enum ConfigurationError: Error, Sendable, LocalizedError {
    case corruptedData
    case validationFailed
    case storageError
    case migrationFailed
    case invalidVersion
    case fileNotFound
    case permissionDenied
    case timeout
    
    public var errorDescription: String? {
        switch self {
        case .corruptedData:
            return "Configuration data is corrupted"
        case .validationFailed:
            return "Configuration validation failed"
        case .storageError:
            return "Configuration storage error"
        case .migrationFailed:
            return "Configuration migration failed"
        case .invalidVersion:
            return "Invalid configuration version"
        case .fileNotFound:
            return "Configuration file not found"
        case .permissionDenied:
            return "Permission denied for configuration access"
        case .timeout:
            return "Configuration operation timed out"
        }
    }
}

// MARK: - Configuration Status Types

public enum ConfigurationStatus: String, Sendable, Codable {
    case unknown
    case loading
    case loaded
    case saving
    case saved
    case error
    case migrating
    case validating
}

// MARK: - Configuration Migration Types

// ConfigurationValidationResult is defined in ConfigurationModels.swift to avoid duplication

public struct ConfigurationMigrationResult: Sendable, Codable {
    public let success: Bool
    public let fromVersion: String
    public let toVersion: String
    public let changes: [String]
    public let errors: [String]
    
    public init(success: Bool, fromVersion: String, toVersion: String, changes: [String], errors: [String]) {
        self.success = success
        self.fromVersion = fromVersion
        self.toVersion = toVersion
        self.changes = changes
        self.errors = errors
    }
}

// MARK: - Configuration Export/Import Types

public enum ConfigurationFormat: String, Sendable, Codable {
    case json
    case xml
    case yaml
    case plist
}

public struct ConfigurationExportResult: Sendable, Codable {
    public let success: Bool
    public let data: Data?
    public let format: ConfigurationFormat
    public let filename: String
    public let error: String?
    
    public init(success: Bool, data: Data?, format: ConfigurationFormat, filename: String, error: String?) {
        self.success = success
        self.data = data
        self.format = format
        self.filename = filename
        self.error = error
    }
}

public struct ConfigurationImportResult: Sendable, Codable {
    public let success: Bool
    public let importedItems: Int
    public let errors: [String]
    public let warnings: [String]
    
    public init(success: Bool, importedItems: Int, errors: [String], warnings: [String]) {
        self.success = success
        self.importedItems = importedItems
        self.errors = errors
        self.warnings = warnings
    }
}

// MARK: - User Preference Types

// UserPreference is defined in UserPreferenceModels.swift to avoid duplication
// Temporarily commented out to fix visibility issues
/*
public struct UserPreferenceCategory: Sendable, Codable, Identifiable {
    public let id: String
    public let name: String
    public let description: String
    public let preferences: [UserPreference]
    
    public init(id: String, name: String, description: String, preferences: [UserPreference]) {
        self.id = id
        self.name = name
        self.description = description
        self.preferences = preferences
    }
}
*/

// MARK: - Configuration Statistics Types

public struct ConfigurationStatistics: Sendable, Codable {
    public let totalConfigurations: Int
    public let validConfigurations: Int
    public let invalidConfigurations: Int
    public let lastBackupDate: Date?
    public let lastValidationDate: Date?
    public let lastMigrationDate: Date?
    public let averageValidationScore: Double
    
    public init(totalConfigurations: Int, validConfigurations: Int, invalidConfigurations: Int, lastBackupDate: Date?, lastValidationDate: Date?, lastMigrationDate: Date?, averageValidationScore: Double) {
        self.totalConfigurations = totalConfigurations
        self.validConfigurations = validConfigurations
        self.invalidConfigurations = invalidConfigurations
        self.lastBackupDate = lastBackupDate
        self.lastValidationDate = lastValidationDate
        self.lastMigrationDate = lastMigrationDate
        self.averageValidationScore = averageValidationScore
    }
}

// MARK: - Configuration Protocol Definitions

/// Protocol for configuration storage operations
@MainActor
public protocol ConfigurationStorageProtocol: AnyObject, Sendable {
    // Core storage operations
    // func save(_ configuration: AppConfiguration, to url: URL?, completion: @escaping (Result<Void, Error>) -> Void)
    // func load(from url: URL?, completion: @escaping (Result<AppConfiguration, Error>) -> Void)
    
    // Extended interface operations
    func initialize() async throws
    func shutdown() async
    func exportConfiguration() async throws -> Bool
    func importConfiguration() async throws -> Bool
}

/// Protocol for configuration validation
@MainActor
public protocol ConfigurationValidatorProtocol: AnyObject, Sendable {
    // Core validation operations
    // func validateConfiguration(_ configuration: AppConfiguration) -> ValidationResult
    
    // Extended interface operations
    func initialize() async throws
    func shutdown() async
    func validateConfiguration() async throws -> Bool
}

/// Protocol for configuration migration
@MainActor
public protocol ConfigurationMigratorProtocol: AnyObject, Sendable {
    // Core migration operations
    // func migrateConfiguration(_ configuration: AppConfiguration, from oldVersion: String, to newVersion: String, completion: @escaping (Result<AppConfiguration, Error>) -> Void)
    
    // Extended interface operations
    func initialize() async throws
    func shutdown() async
    func migrateConfiguration() async throws -> Bool
}

// MARK: - Performance Types

/// Performance baseline for measuring and comparing performance metrics
public struct PerformanceBaseline: Sendable, Codable, Equatable {
    public let averageDuration: TimeInterval
    public let averageMemoryUsage: Int // in MB
    public let averageCPUUsage: Double // percentage
    public let timestamp: Date
    public let sampleCount: Int
    
    public init(averageDuration: TimeInterval, averageMemoryUsage: Int, averageCPUUsage: Double, timestamp: Date = Date(), sampleCount: Int = 1) {
        self.averageDuration = averageDuration
        self.averageMemoryUsage = averageMemoryUsage
        self.averageCPUUsage = averageCPUUsage
        self.timestamp = timestamp
        self.sampleCount = sampleCount
    }
}
