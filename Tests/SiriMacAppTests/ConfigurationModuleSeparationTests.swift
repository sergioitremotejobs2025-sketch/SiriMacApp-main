import XCTest
import SwiftUI
@testable import SiriMacApp

// MARK: - Configuration Module Separation Tests

/// Tests for the configuration module separation implementation
@MainActor
final class ConfigurationModuleSeparationTests: XCTestCase {

    // MARK: - Test Properties

    var configurationModule: ConfigurationModule!
    fileprivate var mockConfigurationManager: MockConfigurationManager!
    fileprivate var mockConfigurationStorage: MockConfigurationStorage!
    fileprivate var mockConfigurationValidator: MockConfigurationValidator!
    fileprivate var mockConfigurationMigration: MockConfigurationMigration!
    fileprivate var mockUserPreferenceManager: MockUserPreferenceManager!
    fileprivate var mockConfigurationErrorHandler: MockConfigurationErrorHandler!

    // MARK: - Test Setup

    override func setUp() async throws {
        
        // Create mock dependencies
        mockConfigurationManager = MockConfigurationManager()
        mockConfigurationStorage = MockConfigurationStorage()
        mockConfigurationValidator = MockConfigurationValidator()
        mockConfigurationMigration = MockConfigurationMigration()
        mockUserPreferenceManager = MockUserPreferenceManager()
        mockConfigurationErrorHandler = MockConfigurationErrorHandler()
        
        // Create configuration module with mocks
        configurationModule = ConfigurationModule(
            configurationManager: mockConfigurationManager,
            configurationStorage: mockConfigurationStorage,
            configurationValidator: mockConfigurationValidator,
            configurationMigration: mockConfigurationMigration,
            userPreferenceManager: mockUserPreferenceManager,
            configurationErrorHandler: mockConfigurationErrorHandler
        )
    }

    override func tearDown() async throws {
        configurationModule = nil
        mockConfigurationManager = nil
        mockConfigurationStorage = nil
        mockConfigurationValidator = nil
        mockConfigurationMigration = nil
        mockUserPreferenceManager = nil
        mockConfigurationErrorHandler = nil
    }

    // MARK: - Module Initialization Tests

    func testModuleInitialization() async throws {
        // Given: Module is not initialized
        XCTAssertFalse(configurationModule.isInitialized)
        
        // When: Initialize the module
        try await configurationModule.initialize()
        
        // Then: Module should be initialized
        XCTAssertTrue(configurationModule.isInitialized)
    }

    func testModuleShutdown() async throws {
        // Given: Module is initialized
        try await configurationModule.initialize()
        XCTAssertTrue(configurationModule.isInitialized)
        
        // When: Shutdown the module
        await configurationModule.shutdown()
        
        // Then: Module should be shut down
        XCTAssertFalse(configurationModule.isInitialized)
    }

    // MARK: - Configuration Manager Integration Tests

    func testConfigurationManagerAccess() async throws {
        // Given: Module is initialized
        try await configurationModule.initialize()
        
        // When: Access configuration manager
        let manager = configurationModule.configurationManager
        
        // Then: Should return the configured manager
        XCTAssertNotNil(manager)
        XCTAssertTrue(manager === mockConfigurationManager)
    }

    func testConfigurationLoading() async throws {
        // Given: Module is initialized and mock returns success
        try await configurationModule.initialize()
        mockConfigurationManager.shouldSucceed = true
        
        // When: Load configuration
        let result = try await configurationModule.loadConfiguration()
        
        // Then: Should return success
        XCTAssertTrue(result)
    }

    func testConfigurationSaving() async throws {
        // Given: Module is initialized and mock returns success
        try await configurationModule.initialize()
        mockConfigurationManager.shouldSucceed = true
        
        // When: Save configuration
        let result = try await configurationModule.saveConfiguration()
        
        // Then: Should return success
        XCTAssertTrue(result)
    }

    // MARK: - Configuration Storage Integration Tests

    func testConfigurationStorageAccess() async throws {
        // Given: Module is initialized
        try await configurationModule.initialize()
        
        // When: Access configuration storage
        let storage = configurationModule.configurationStorage
        
        // Then: Should return the configured storage
        XCTAssertNotNil(storage)
        XCTAssertTrue(storage === mockConfigurationStorage)
    }

    func testConfigurationExport() async throws {
        // Given: Module is initialized and mock returns success
        try await configurationModule.initialize()
        mockConfigurationStorage.shouldSucceed = true
        
        // When: Export configuration
        let result = try await configurationModule.exportConfiguration()
        
        // Then: Should return success
        XCTAssertTrue(result)
    }

    func testConfigurationImport() async throws {
        // Given: Module is initialized and mock returns success
        try await configurationModule.initialize()
        mockConfigurationStorage.shouldSucceed = true
        
        // When: Import configuration
        let result = try await configurationModule.importConfiguration()
        
        // Then: Should return success
        XCTAssertTrue(result)
    }

    // MARK: - Configuration Validation Integration Tests

    func testConfigurationValidation() async throws {
        // Given: Module is initialized and mock returns success
        try await configurationModule.initialize()
        mockConfigurationValidator.shouldSucceed = true
        
        // When: Validate configuration
        let result = try await configurationModule.validateConfiguration()
        
        // Then: Should return success
        XCTAssertTrue(result)
    }

    func testConfigurationValidationFailure() async throws {
        // Given: Module is initialized and mock returns failure
        try await configurationModule.initialize()
        mockConfigurationValidator.shouldSucceed = false
        
        // When: Validate configuration
        let result = try await configurationModule.validateConfiguration()
        
        // Then: Should return failure
        XCTAssertFalse(result)
    }

    // MARK: - Configuration Migration Integration Tests

    func testConfigurationMigration() async throws {
        // Given: Module is initialized and mock returns success
        try await configurationModule.initialize()
        mockConfigurationMigration.shouldSucceed = true
        
        // When: Migrate configuration
        let result = try await configurationModule.migrateConfiguration()
        
        // Then: Should return success
        XCTAssertTrue(result)
    }

    func testConfigurationMigrationFailure() async throws {
        // Given: Module is initialized and mock returns failure
        try await configurationModule.initialize()
        mockConfigurationMigration.shouldSucceed = false
        
        // When: Migrate configuration
        let result = try await configurationModule.migrateConfiguration()
        
        // Then: Should return failure
        XCTAssertFalse(result)
    }

    // MARK: - User Preference Manager Integration Tests

    func testUserPreferenceManagerAccess() async throws {
        // Given: Module is initialized
        try await configurationModule.initialize()
        
        // When: Access user preference manager
        let manager = configurationModule.userPreferenceManager
        
        // Then: Should return the configured manager
        XCTAssertNotNil(manager)
        XCTAssertTrue(manager === mockUserPreferenceManager)
    }

    func testUserPreferenceLoading() async throws {
        // Given: Module is initialized and mock returns success
        try await configurationModule.initialize()
        mockUserPreferenceManager.shouldSucceed = true
        
        // When: Load user preferences
        let result = try await configurationModule.loadUserPreferences()
        
        // Then: Should return success
        XCTAssertTrue(result)
    }

    func testUserPreferenceSaving() async throws {
        // Given: Module is initialized and mock returns success
        try await configurationModule.initialize()
        mockUserPreferenceManager.shouldSucceed = true
        
        // When: Save user preferences
        let result = try await configurationModule.saveUserPreferences()
        
        // Then: Should return success
        XCTAssertTrue(result)
    }

    // MARK: - Error Handling Integration Tests

    func testConfigurationErrorHandlerAccess() async throws {
        // Given: Module is initialized
        try await configurationModule.initialize()
        
        // When: Access configuration error handler
        let handler = configurationModule.configurationErrorHandler
        
        // Then: Should return the configured handler
        XCTAssertNotNil(handler)
        XCTAssertTrue(handler === mockConfigurationErrorHandler)
    }

    func testErrorHandling() async throws {
        // Given: Module is initialized and mock returns success
        try await configurationModule.initialize()
        mockConfigurationErrorHandler.shouldSucceed = true
        
        // When: Handle configuration error
        let result = try await configurationModule.handleConfigurationError()
        
        // Then: Should return success
        XCTAssertTrue(result)
    }

    // MARK: - Module Status Tests

    func testModuleStatus() async throws {
        // Given: Module is initialized
        try await configurationModule.initialize()
        
        // When: Get module status
        let status = await configurationModule.getStatus()
        
        // Then: Should return proper status
        XCTAssertTrue(status.isInitialized)
        XCTAssertTrue(status.hasConfigurationManager)
        XCTAssertTrue(status.hasConfigurationStorage)
        XCTAssertTrue(status.hasConfigurationValidator)
        XCTAssertTrue(status.hasConfigurationMigration)
        XCTAssertTrue(status.hasUserPreferenceManager)
        XCTAssertTrue(status.hasConfigurationErrorHandler)
    }

    // MARK: - Module Factory Tests

    func testModuleFactoryCreation() async throws {
        // Given: Module factory with mock configuration
        let factory = ConfigurationModuleFactory(configuration: .init(enableMockManagers: true))
        
        // When: Create module
        let module = factory.createConfigurationModule()
        
        // Then: Should create module with mock managers
        XCTAssertNotNil(module)
        XCTAssertFalse(module.isInitialized)
    }

    func testModuleFactoryRealManagers() async throws {
        // Given: Module factory with real configuration
        let factory = ConfigurationModuleFactory(configuration: .init(enableMockManagers: false))
        
        // When: Create module
        let module = factory.createConfigurationModule()
        
        // Then: Should create module with real managers
        XCTAssertNotNil(module)
        XCTAssertFalse(module.isInitialized)
    }
}

// MARK: - Mock Implementations

@MainActor
private class MockConfigurationManager: ConfigurationManagerProtocol {
    var shouldSucceed = true
    
    func initialize() async throws {}
    func shutdown() async {}
    
    func loadConfiguration() async throws -> Bool {
        return shouldSucceed
    }
    
    func saveConfiguration() async throws -> Bool {
        return shouldSucceed
    }
}

@MainActor
private class MockConfigurationStorage: ConfigurationStorageProtocol {
    var shouldSucceed = true
    
    func initialize() async throws {}
    func shutdown() async {}
    
    func exportConfiguration() async throws -> Bool {
        return shouldSucceed
    }
    
    func importConfiguration() async throws -> Bool {
        return shouldSucceed
    }
}

@MainActor
private class MockConfigurationValidator: ConfigurationValidatorProtocol {
    var shouldSucceed = true
    
    func initialize() async throws {}
    func shutdown() async {}
    
    func validateConfiguration() async throws -> Bool {
        return shouldSucceed
    }
}

@MainActor
private class MockConfigurationMigration: ConfigurationMigratorProtocol {
    var shouldSucceed = true
    
    func initialize() async throws {}
    func shutdown() async {}
    
    func migrateConfiguration() async throws -> Bool {
        return shouldSucceed
    }
}

@MainActor
private class MockUserPreferenceManager: UserPreferenceManagerProtocol {
    var shouldSucceed = true
    
    func initialize() async throws {}
    func shutdown() async {}
    
    func loadUserPreferences() async throws -> Bool {
        return shouldSucceed
    }
    
    func saveUserPreferences() async throws -> Bool {
        return shouldSucceed
    }
}

@MainActor
private class MockConfigurationErrorHandler: ConfigurationErrorHandlerProtocol {
    var shouldSucceed = true
    
    func initialize() async throws {}
    func shutdown() async {}
    
    func handleConfigurationError() async throws -> Bool {
        return shouldSucceed
    }
}
