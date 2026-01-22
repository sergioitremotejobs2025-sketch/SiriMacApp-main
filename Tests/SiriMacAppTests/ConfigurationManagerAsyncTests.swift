import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class ConfigurationManagerAsyncTests: XCTestCase {
    
    func testConfigurationManagerLoadConfigurationAsync() async throws {
        // This test will fail until we implement async/await
        let manager = ConfigurationManager.shared
        let config = try await manager.loadConfigurationAsync()
        XCTAssertNotNil(config)
        XCTAssertNotNil(config.version)
    }
    
    func testConfigurationManagerSaveConfigurationAsync() async throws {
        let manager = ConfigurationManager.shared
        let testConfig = AppConfiguration.defaultConfiguration()
        let success = try await manager.saveConfigurationAsync(testConfig)
        XCTAssertTrue(success)
    }
    
    func testConfigurationManagerValidateConfigurationAsync() async throws {
        let manager = ConfigurationManager.shared
        let testConfig = AppConfiguration.defaultConfiguration()
        let isValid = try await manager.validateConfigurationAsync(testConfig)
        XCTAssertTrue(isValid)
    }
    
    func testConfigurationManagerResetConfigurationAsync() async throws {
        let manager = ConfigurationManager.shared
        let success = try await manager.resetConfigurationAsync()
        XCTAssertTrue(success)
    }
    
    func testConfigurationManagerExportConfigurationAsync() async throws {
        let manager = ConfigurationManager.shared
        let exportedData = try await manager.exportConfigurationAsync()
        XCTAssertNotNil(exportedData)
        XCTAssertFalse(exportedData.isEmpty)
    }
    
    func testConfigurationManagerImportConfigurationAsync() async throws {
        let manager = ConfigurationManager.shared
        let testData = "{\"appName\":\"Imported App\"}"
        let success = try await manager.importConfigurationAsync(testData)
        XCTAssertTrue(success)
    }
    
    func testConfigurationManagerUpdateConfigurationAsync() async throws {
        let manager = ConfigurationManager.shared
        let updates = ["theme": "dark", "fontSize": "large"]
        let success = try await manager.updateConfigurationAsync(updates)
        XCTAssertTrue(success)
    }
    
    func testConfigurationManagerGetConfigurationValueAsync() async throws {
        let manager = ConfigurationManager.shared
        let value = try await manager.getConfigurationValueAsync(for: "appName")
        XCTAssertNotNil(value)
    }
    
    func testConfigurationManagerSetConfigurationValueAsync() async throws {
        let manager = ConfigurationManager.shared
        let success = try await manager.setConfigurationValueAsync("testValue", for: "testKey")
        XCTAssertTrue(success)
    }
    
    func testConfigurationManagerHasConfigurationKeyAsync() async throws {
        let manager = ConfigurationManager.shared
        let hasKey = try await manager.hasConfigurationKeyAsync("appName")
        XCTAssertTrue(hasKey)
    }
    
    func testConfigurationManagerRemoveConfigurationKeyAsync() async throws {
        let manager = ConfigurationManager.shared
        let success = try await manager.removeConfigurationKeyAsync("testKey")
        XCTAssertTrue(success)
    }
    
    func testConfigurationManagerClearConfigurationAsync() async throws {
        let manager = ConfigurationManager.shared
        let success = try await manager.clearConfigurationAsync()
        XCTAssertTrue(success)
    }
    
    func testConfigurationManagerGetConfigurationKeysAsync() async throws {
        let manager = ConfigurationManager.shared
        let keys = try await manager.getConfigurationKeysAsync()
        XCTAssertNotNil(keys)
        XCTAssertFalse(keys.isEmpty)
    }
    
    func testConfigurationManagerGetConfigurationValuesAsync() async throws {
        let manager = ConfigurationManager.shared
        let values = try await manager.getConfigurationValuesAsync()
        XCTAssertNotNil(values)
        XCTAssertFalse(values.isEmpty)
    }
}


