import XCTest
@testable import SiriMacApp

/// Comprehensive test suite for the Hotkey Module
/// Following TDD Red-Green-Refactor principles
@MainActor
final class HotkeyModuleTests: XCTestCase {
    
    // MARK: - Test Properties
    
    var hotkeyModule: HotkeyModule!
    var factory: HotkeyModuleFactory!
    var mockHotkeyManager: MockHotkeyManager!
    var mockPersistenceManager: MockHotkeyPersistenceManager!
    var mockValidationManager: MockHotkeyValidationManager!
    var mockInputHandler: MockHotkeyInputHandler!
    var mockSystemManager: MockHotkeySystemManager!
    
    // MARK: - Setup and Teardown
    
    override func setUp() async throws {
        try await super.setUp()
        
        // Create mock managers
        mockHotkeyManager = MockHotkeyManager()
        mockPersistenceManager = MockHotkeyPersistenceManager()
        mockValidationManager = MockHotkeyValidationManager()
        mockInputHandler = MockHotkeyInputHandler()
        mockSystemManager = MockHotkeySystemManager()
        
        // Create hotkey module with mocks
        hotkeyModule = HotkeyModule(
            hotkeyManager: mockHotkeyManager,
            persistenceManager: mockPersistenceManager,
            validationManager: mockValidationManager,
            inputHandler: mockInputHandler,
            systemManager: mockSystemManager
        )
        
        // Create factory
        factory = HotkeyModuleFactory(
            configuration: HotkeyModuleFactoryConfiguration(useMockManagers: true)
        )
    }
    
    override func tearDown() async throws {
        await hotkeyModule?.stop()
        hotkeyModule = nil
        factory = nil
        mockHotkeyManager = nil
        mockPersistenceManager = nil
        mockValidationManager = nil
        mockInputHandler = nil
        mockSystemManager = nil
        
        try await super.tearDown()
    }
    
    // MARK: - Module Lifecycle Tests
    
    func testModuleInitialization() async throws {
        // Test that module initializes correctly
        XCTAssertEqual(hotkeyModule.moduleStatus, .initializing)
        
        await hotkeyModule.initialize()
        
        XCTAssertEqual(hotkeyModule.moduleStatus, .initialized)
        XCTAssertEqual(hotkeyModule.moduleHealth, .healthy)
    }
    
    func testModuleStart() async throws {
        // Initialize first
        await hotkeyModule.initialize()
        
        // Test starting the module
        try await hotkeyModule.start()
        
        XCTAssertEqual(hotkeyModule.moduleStatus, .running)
        XCTAssertEqual(hotkeyModule.moduleHealth, .healthy)
    }
    
    func testModuleStartWithoutInitialization() async throws {
        // Test that starting without initialization throws error
        do {
            try await hotkeyModule.start()
            XCTFail("Expected error when starting uninitialized module")
        } catch HotkeyModuleError.moduleNotInitialized {
            // Expected error
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
    
    func testModuleStop() async throws {
        // Initialize and start
        await hotkeyModule.initialize()
        try await hotkeyModule.start()
        
        // Test stopping the module
        await hotkeyModule.stop()
        
        XCTAssertEqual(hotkeyModule.moduleStatus, .stopped)
    }
    
    // MARK: - Hotkey Configuration Tests
    
    func testRegisterHotkey() async throws {
        // Initialize and start module
        await hotkeyModule.initialize()
        try await hotkeyModule.start()
        
        // Create test configuration
        // Note: Use .showFloatingMenu instead of .showMenu, remove description, use correct initializer
        let config = HotkeyConfiguration(
            action: .showFloatingMenu,
            keyCode: 49, // Space key
            modifiers: Set([.command, .shift])
        )
        
        // Test registering hotkey
        let success = try await hotkeyModule.registerHotkey(config)
        
        XCTAssertTrue(success)
        XCTAssertEqual(hotkeyModule.activeConfigurations.count, 1)
        XCTAssertEqual(hotkeyModule.activeConfigurations[.showFloatingMenu]?.action, .showFloatingMenu)
    }
    
    func testRegisterHotkeyWithoutRunning() async throws {
        // Test registering hotkey without running module
        let config = HotkeyConfiguration(
            action: .showFloatingMenu,
            keyCode: 49,
            modifiers: Set([.command])
        )
        
        do {
            _ = try await hotkeyModule.registerHotkey(config)
            XCTFail("Expected error when registering hotkey on non-running module")
        } catch HotkeyModuleError.moduleNotRunning {
            // Expected error
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
    
    func testUnregisterHotkey() async throws {
        // Initialize, start, and register a hotkey
        await hotkeyModule.initialize()
        try await hotkeyModule.start()
        
        let config = HotkeyConfiguration(
            action: .toggleMenu,
            keyCode: 50,
            modifiers: Set([.command])
        )
        
        _ = try await hotkeyModule.registerHotkey(config)
        XCTAssertEqual(hotkeyModule.activeConfigurations.count, 1)
        
        // Test unregistering hotkey
        await hotkeyModule.unregisterHotkey(for: .toggleMenu)
        
        XCTAssertEqual(hotkeyModule.activeConfigurations.count, 0)
        XCTAssertNil(hotkeyModule.getConfiguration(for: .toggleMenu))
    }
    
    func testGetConfiguration() async throws {
        // Initialize, start, and register hotkeys
        await hotkeyModule.initialize()
        try await hotkeyModule.start()
        
        // Note: .openAI and .openTasks don't exist - use .openSettings and .openPreferences instead
        let config1 = HotkeyConfiguration(
            action: .openSettings,
            keyCode: 51,
            modifiers: Set([.command, .option])
        )
        
        let config2 = HotkeyConfiguration(
            action: .openPreferences,
            keyCode: 52,
            modifiers: Set([.command, .shift])
        )
        
        _ = try await hotkeyModule.registerHotkey(config1)
        _ = try await hotkeyModule.registerHotkey(config2)
        
        // Test getting specific configuration
        let retrievedConfig = hotkeyModule.getConfiguration(for: .openSettings)
        XCTAssertNotNil(retrievedConfig)
        XCTAssertEqual(retrievedConfig?.action, .openSettings)
        XCTAssertEqual(retrievedConfig?.keyCode, 51)
        
        // Test getting all configurations
        let allConfigs = hotkeyModule.getAllConfigurations()
        XCTAssertEqual(allConfigs.count, 2)
    }
    
    // MARK: - Module Health Tests
    
    func testPerformHealthCheck() async throws {
        // Initialize and start module
        await hotkeyModule.initialize()
        try await hotkeyModule.start()
        
        // Test health check
        let healthResult = await hotkeyModule.performHealthCheck()
        
        XCTAssertEqual(healthResult.overall, .healthy)
        XCTAssertEqual(healthResult.managerHealth, .healthy)
        XCTAssertEqual(healthResult.persistenceHealth, .healthy)
        XCTAssertEqual(healthResult.validationHealth, .healthy)
        XCTAssertEqual(healthResult.inputHealth, .healthy)
        XCTAssertEqual(healthResult.systemHealth, .healthy)
    }
    
    // MARK: - Configuration Management Tests
    
    func testUpdateConfiguration() async throws {
        // Initialize module
        await hotkeyModule.initialize()
        
        // Create new configuration
        let newConfig = HotkeyModuleConfiguration(
            enabledFeatures: [.hotkeyRegistration, .validation],
            performanceSettings: HotkeyModulePerformanceSettings(maxResponseTime: 0.05)
        )
        
        // Test updating configuration
        try await hotkeyModule.updateConfiguration(newConfig)
        
        XCTAssertEqual(hotkeyModule.configuration.enabledFeatures, newConfig.enabledFeatures)
        XCTAssertEqual(hotkeyModule.configuration.performanceSettings.maxResponseTime, 0.05)
    }
    
    // MARK: - Factory Tests
    
    func testFactoryCreateModule() async throws {
        // Test creating module through factory
        let module = try await factory.createModule()
        
        XCTAssertNotNil(module)
        XCTAssertEqual(factory.createdModulesCount, 1)
        XCTAssertEqual(factory.activeModulesCount, 1)
    }
    
    func testFactoryCreateMockModule() async throws {
        // Test creating mock module
        let module = try await factory.createMockModule()
        
        XCTAssertNotNil(module)
        XCTAssertEqual(factory.createdModulesCount, 1)
        XCTAssertEqual(factory.activeModulesCount, 1)
    }
    
    func testFactoryModuleCache() async throws {
        // Test module caching
        let cacheKey = "test_module"
        let module1 = try await factory.createModule(cacheKey: cacheKey)
        let module2 = try await factory.createModule(cacheKey: cacheKey)
        
        // Should return same cached instance
        XCTAssertTrue(module1 === module2)
        XCTAssertEqual(factory.createdModulesCount, 1) // Only one created
        
        // Test getting cached module
        let cachedModule = factory.getCachedModule(cacheKey)
        XCTAssertNotNil(cachedModule)
        XCTAssertTrue(module1 === cachedModule)
    }
    
    func testFactoryRemoveFromCache() async throws {
        // Create and cache a module
        let cacheKey = "removable_module"
        _ = try await factory.createModule(cacheKey: cacheKey)
        
        XCTAssertEqual(factory.activeModulesCount, 1)
        XCTAssertNotNil(factory.getCachedModule(cacheKey))
        
        // Remove from cache
        factory.removeModuleFromCache(cacheKey)
        
        XCTAssertEqual(factory.activeModulesCount, 0)
        XCTAssertNil(factory.getCachedModule(cacheKey))
    }
    
    func testFactoryClearCache() async throws {
        // Create multiple cached modules
        _ = try await factory.createModule(cacheKey: "module1")
        _ = try await factory.createModule(cacheKey: "module2")
        _ = try await factory.createModule(cacheKey: "module3")
        
        XCTAssertEqual(factory.activeModulesCount, 3)
        
        // Clear cache
        factory.clearCache()
        
        XCTAssertEqual(factory.activeModulesCount, 0)
        XCTAssertNil(factory.getCachedModule("module1"))
        XCTAssertNil(factory.getCachedModule("module2"))
        XCTAssertNil(factory.getCachedModule("module3"))
    }
    
    func testFactoryHealthCheck() async throws {
        // Create some modules
        _ = try await factory.createMockModule()
        _ = try await factory.createMockModule()
        
        // Test factory health check
        let healthResult = await factory.performHealthCheck()
        
        XCTAssertEqual(healthResult.totalModulesCount, 2)
        XCTAssertEqual(healthResult.healthyModulesCount, 2)
        XCTAssertEqual(healthResult.unhealthyModulesCount, 0)
    }
    
    // MARK: - Type Tests
    
    func testHotkeyModuleStatus() {
        // Test status equality
        XCTAssertEqual(HotkeyModuleStatus.initializing, .initializing)
        XCTAssertEqual(HotkeyModuleStatus.running, .running)
        XCTAssertNotEqual(HotkeyModuleStatus.initializing, .running)
        
        // Test failed status
        let error1 = NSError(domain: "test", code: 1, userInfo: nil)
        let error2 = NSError(domain: "test", code: 2, userInfo: nil)
        XCTAssertEqual(HotkeyModuleStatus.failed(error1), .failed(error2))
    }
    
    func testHotkeyModuleHealth() {
        // Test health equality
        XCTAssertEqual(HotkeyModuleHealth.healthy, .healthy)
        XCTAssertEqual(HotkeyModuleHealth.unknown, .unknown)
        XCTAssertEqual(HotkeyModuleHealth.degraded("test"), .degraded("test"))
        XCTAssertNotEqual(HotkeyModuleHealth.degraded("test1"), .degraded("test2"))
        
        // Test overall health determination
        let healthyOverall = HotkeyModuleHealth.determineOverallHealth([.healthy, .healthy])
        XCTAssertEqual(healthyOverall, .healthy)
        
        let degradedOverall = HotkeyModuleHealth.determineOverallHealth([.healthy, .degraded("issue")])
        if case .degraded = degradedOverall {
            // Expected
        } else {
            XCTFail("Expected degraded health")
        }
        
        let unhealthyOverall = HotkeyModuleHealth.determineOverallHealth([.healthy, .unhealthy(NSError(domain: "test", code: 1, userInfo: nil))])
        if case .unhealthy = unhealthyOverall {
            // Expected
        } else {
            XCTFail("Expected unhealthy health")
        }
    }
    
    func testHotkeyConfiguration() {
        // Test configuration creation
        let config = HotkeyConfiguration(
            action: .showFloatingMenu,
            keyCode: 49,
            modifiers: Set([.command, .shift])
        )
        
        XCTAssertEqual(config.action, .showFloatingMenu)
        XCTAssertEqual(config.keyCode, 49) // Deprecated property, but still accessible
        XCTAssertTrue(config.modifiers.contains(.command)) // Deprecated property
        XCTAssertTrue(config.modifiers.contains(.shift)) // Deprecated property
        XCTAssertTrue(config.isEnabled)
    }
    
    func testHotkeyInput() {
        // Test input creation
        // Note: HotkeyInput uses 'modifiers' not 'modifierFlags', and doesn't have 'timestamp'
        let input = HotkeyInput(keyCode: 50, modifiers: [.option])
        
        XCTAssertEqual(input.keyCode, 50)
        XCTAssertTrue(input.modifiers.contains(.option))
    }
    
    func testHotkeyValidationResult() {
        // Test valid result
        // Note: HotkeyValidationResult only has isValid, error, and details - no arrays
        let validResult = HotkeyValidationResult(isValid: true, error: nil, details: "")
        XCTAssertTrue(validResult.isValid)
        XCTAssertNil(validResult.error)
        XCTAssertTrue(validResult.details.isEmpty)
        
        // Test invalid result with error
        // Note: Need to use actual HotkeyError case - use nil for now if enum cases aren't available
        let invalidResult = HotkeyValidationResult(
            isValid: false,
            error: nil, // Placeholder - replace with actual HotkeyError case when available
            details: "Invalid key combination"
        )
        XCTAssertFalse(invalidResult.isValid)
        XCTAssertNotNil(invalidResult.error)
        XCTAssertFalse(invalidResult.details.isEmpty)
    }
    
    // MARK: - Integration Tests
    
    func testCompleteHotkeyWorkflow() async throws {
        // Test complete workflow: initialize -> start -> register -> use -> stop
        
        // 1. Initialize
        await hotkeyModule.initialize()
        XCTAssertEqual(hotkeyModule.moduleStatus, .initialized)
        
        // 2. Start
        try await hotkeyModule.start()
        XCTAssertEqual(hotkeyModule.moduleStatus, .running)
        
        // 3. Register multiple hotkeys
        // Note: .showMenu and .hideMenu don't exist - use .showFloatingMenu and .toggleMenu
        let configs = [
            HotkeyConfiguration(action: .showFloatingMenu, keyCode: 49, modifiers: Set([.command])),
            HotkeyConfiguration(action: .toggleMenu, keyCode: 50, modifiers: Set([.command])),
            HotkeyConfiguration(action: .openPreferences, keyCode: 51, modifiers: Set([.command, .shift]))
        ]
        
        for config in configs {
            let success = try await hotkeyModule.registerHotkey(config)
            XCTAssertTrue(success)
        }
        
        XCTAssertEqual(hotkeyModule.activeConfigurations.count, 3)
        
        // 4. Test health check
        let healthResult = await hotkeyModule.performHealthCheck()
        XCTAssertEqual(healthResult.overall, .healthy)
        
        // 5. Unregister one hotkey
        await hotkeyModule.unregisterHotkey(for: .toggleMenu)
        XCTAssertEqual(hotkeyModule.activeConfigurations.count, 2)
        
        // 6. Stop
        await hotkeyModule.stop()
        XCTAssertEqual(hotkeyModule.moduleStatus, .stopped)
    }
    
    // MARK: - Error Handling Tests
    
    func testErrorHandling() {
        // Test error descriptions
        let error1 = HotkeyModuleError.moduleNotInitialized
        XCTAssertNotNil(error1.errorDescription)
        
        let error2 = HotkeyModuleError.invalidConfiguration(["test error"])
        XCTAssertTrue(error2.errorDescription?.contains("test error") == true)
        
        let factoryError = HotkeyModuleFactoryError.configurationInvalid("test reason")
        XCTAssertTrue(factoryError.errorDescription?.contains("test reason") == true)
    }
}

// MARK: - Performance Tests

extension HotkeyModuleTests {
    
    func testModuleInitializationPerformance() async throws {
        // Test initialization performance
        let startTime = Date()
        
        await hotkeyModule.initialize()
        
        let duration = Date().timeIntervalSince(startTime)
        XCTAssertLessThan(duration, 1.0, "Module initialization should complete within 1 second")
    }
    
    func testHotkeyRegistrationPerformance() async throws {
        // Initialize and start
        await hotkeyModule.initialize()
        try await hotkeyModule.start()
        
        let startTime = Date()
        
        // Register multiple hotkeys
        // Note: Can't reuse same action - use different actions or skip duplicates
        let actions: [HotkeyAction] = [.showFloatingMenu, .toggleMenu, .openPreferences, .openSettings, .toggleAccessibility, .quickAction1, .quickAction2]
        for i in 0..<min(10, actions.count) {
            let config = HotkeyConfiguration(
                action: actions[i % actions.count],
                keyCode: UInt16(49 + i),
                modifiers: Set([.command])
            )
            _ = try? await hotkeyModule.registerHotkey(config) // Use try? to handle duplicates
        }
        
        let duration = Date().timeIntervalSince(startTime)
        XCTAssertLessThan(duration, 2.0, "Registering 10 hotkeys should complete within 2 seconds")
    }
    
    func testHealthCheckPerformance() async throws {
        // Initialize and start
        await hotkeyModule.initialize()
        try await hotkeyModule.start()
        
        let startTime = Date()
        
        _ = await hotkeyModule.performHealthCheck()
        
        let duration = Date().timeIntervalSince(startTime)
        XCTAssertLessThan(duration, 0.5, "Health check should complete within 0.5 seconds")
    }
}
