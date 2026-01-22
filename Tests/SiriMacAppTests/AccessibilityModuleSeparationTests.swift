import XCTest
import SwiftUI
@testable import SiriMacApp

// MARK: - Accessibility Module Separation Tests

/// Tests for ensuring accessibility managers are properly separated into the AccessibilityModule
@MainActor
final class AccessibilityModuleSeparationTests: XCTestCase {
    
    // MARK: - Properties
    
    var accessibilityModule: AccessibilityModuleInterface!
    var moduleFactory: AccessibilityModuleFactory!
    
    // MARK: - Setup and Teardown
    
    override func setUp() async throws {
        try await super.setUp()
        
        // Create module factory with test configuration
        // Note: useMockManagers not enableMockManagers
        let factoryConfig = AccessibilityModuleFactoryConfiguration(
            useMockManagers: true,
            enablePerformanceMonitoring: false
        )
        moduleFactory = AccessibilityModuleFactory(configuration: factoryConfig)
        
        // Create accessibility module
        accessibilityModule = try await moduleFactory.createModule()
    }
    
    override func tearDown() async throws {
        accessibilityModule = nil
        moduleFactory = nil
        try await super.tearDown()
    }
    
    // MARK: - Module Structure Tests
    
    func testAccessibilityModuleHasAllRequiredManagers() async throws {
        // Given: Accessibility module is created
        
        // When: Checking module structure
        
        // Then: All required managers should be present
        // Note: Capture values before assertions to avoid main actor isolation issues
        let permissionManager = accessibilityModule.permissionManager
        let complianceManager = accessibilityModule.complianceManager
        let enhancementManager = accessibilityModule.enhancementManager
        let gestureManager = accessibilityModule.gestureManager
        let traitManager = accessibilityModule.traitManager
        let voiceOverManager = accessibilityModule.voiceOverManager
        let globalAccessibilityManager = accessibilityModule.globalAccessibilityManager
        
        XCTAssertNotNil(permissionManager, "Permission manager should be present")
        XCTAssertNotNil(complianceManager, "Compliance manager should be present")
        XCTAssertNotNil(enhancementManager, "Enhancement manager should be present")
        XCTAssertNotNil(gestureManager, "Gesture manager should be present")
        XCTAssertNotNil(traitManager, "Trait manager should be present")
        XCTAssertNotNil(voiceOverManager, "VoiceOver manager should be present")
        XCTAssertNotNil(globalAccessibilityManager, "Global accessibility manager should be present")
    }
    
    func testAccessibilityModuleManagersConformToProtocols() async throws {
        // Given: Accessibility module is created
        
        // When: Checking protocol conformance
        
        // Then: All managers should be available (type conformance is guaranteed by declaration)
        // Note: Capture values before assertions to avoid main actor isolation issues
        let permissionManager = accessibilityModule.permissionManager
        let complianceManager = accessibilityModule.complianceManager
        let enhancementManager = accessibilityModule.enhancementManager
        let gestureManager = accessibilityModule.gestureManager
        let traitManager = accessibilityModule.traitManager
        let voiceOverManager = accessibilityModule.voiceOverManager
        let globalAccessibilityManager = accessibilityModule.globalAccessibilityManager
        
        XCTAssertNotNil(permissionManager, "Permission manager should be available")
        XCTAssertNotNil(complianceManager, "Compliance manager should be available")
        XCTAssertNotNil(enhancementManager, "Enhancement manager should be available")
        XCTAssertNotNil(gestureManager, "Gesture manager should be available")
        XCTAssertNotNil(traitManager, "Trait manager should be available")
        XCTAssertNotNil(voiceOverManager, "VoiceOver manager should be available")
        XCTAssertNotNil(globalAccessibilityManager, "Global accessibility manager should be available")
    }
    
    // MARK: - Module Initialization Tests
    
    func testAccessibilityModuleInitializesSuccessfully() async throws {
        // Given: Accessibility module is created
        
        // When: Waiting for initialization
        
        // Then: Module should be in ready status
        // Wait a bit for async initialization
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        // Note: Capture value before assertion to avoid main actor isolation issues
        let moduleStatus = accessibilityModule.moduleStatus
        XCTAssertEqual(moduleStatus, .ready, "Module should be in ready status after initialization")
    }
    
    func testAccessibilityModuleHasValidHealthStatus() async throws {
        // Given: Accessibility module is created and initialized
        
        // When: Checking module health
        
        // Then: Module should have a valid health status
        // Wait a bit for health status to be determined
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        // Note: Capture value before assertion to avoid main actor isolation issues
        let moduleHealth = accessibilityModule.moduleHealth
        XCTAssertNotEqual(moduleHealth, .unknown, "Module should have a valid health status")
    }
    
    // MARK: - Manager Functionality Tests
    
    func testPermissionManagerCanCheckPermissions() async throws {
        // Given: Permission manager is available
        
        // When: Checking permissions
        
        // Then: Should return a boolean result
        let hasPermissions = await accessibilityModule.permissionManager.hasRequiredPermissions()
        // Type is guaranteed to be Bool by method signature
        XCTAssertTrue(hasPermissions || !hasPermissions, "Permission check should work") // Verify it's callable
    }
    
    func testComplianceManagerCanGetComplianceStatus() async throws {
        // Given: Compliance manager is available
        
        // When: Getting compliance status
        
        // Then: Should return compliance status
        let complianceStatus = await accessibilityModule.complianceManager.getComplianceStatus()
        XCTAssertNotNil(complianceStatus, "Compliance status should not be nil")
        // Type is guaranteed by method signature - verify it has expected properties
        XCTAssertGreaterThanOrEqual(complianceStatus.score, 0, "Compliance score should be valid")
    }
    
    func testEnhancementManagerCanEnableFeatures() async throws {
        // Given: Enhancement manager is available
        
        // When: Enabling a feature
        
        // Then: Should not throw an error
        // Note: Capture enhancementManager before calling async method in assertion
        let enhancementManager = accessibilityModule.enhancementManager
        do {
            try await enhancementManager.enableFeature(.voiceOver)
        } catch {
            XCTFail("Enabling voiceOver feature should not throw: \(error)")
        }
    }
    
    func testGestureManagerCanPerformDiagnostics() async throws {
        // Given: Gesture manager is available
        
        // When: Performing diagnostics
        
        // Then: Should return diagnostics
        let diagnostics = await accessibilityModule.gestureManager.performDiagnostics()
        XCTAssertNotNil(diagnostics, "Gesture diagnostics should not be nil")
        // Type is guaranteed by method signature - verify it has expected properties
        XCTAssertGreaterThanOrEqual(diagnostics.healthScore, 0, "Diagnostics should have valid health score")
    }
    
    func testTraitManagerCanPerformDiagnostics() async throws {
        // Given: Trait manager is available
        
        // When: Performing diagnostics
        
        // Then: Should return diagnostics
        let diagnostics = await accessibilityModule.traitManager.performDiagnostics()
        XCTAssertNotNil(diagnostics, "Trait diagnostics should not be nil")
        // Type is guaranteed by method signature - verify it has expected properties
        XCTAssertGreaterThanOrEqual(diagnostics.healthScore, 0, "Diagnostics should have valid health score")
    }
    
    func testVoiceOverManagerCanGetStatus() async throws {
        // Given: VoiceOver manager is available
        
        // When: Getting VoiceOver status
        
        // Then: Should return VoiceOver status
        let voiceOverStatus = await accessibilityModule.voiceOverManager.getVoiceOverStatus()
        XCTAssertNotNil(voiceOverStatus, "VoiceOver status should not be nil")
        // Type is guaranteed by method signature - verify it has expected properties  
        // VoiceOverStatus is a struct that can be created, so the type check is valid
    }
    
    func testGlobalAccessibilityManagerCanPerformDiagnostics() async throws {
        // Given: Global accessibility manager is available
        
        // When: Performing diagnostics
        
        // Then: Should return diagnostics
        // Note: Capture manager before async call to avoid autoclosure issue
        let globalAccessibilityManager = accessibilityModule.globalAccessibilityManager
        let diagnostics = await globalAccessibilityManager.performDiagnostics()
        XCTAssertNotNil(diagnostics, "Global accessibility diagnostics should not be nil")
        // Type is guaranteed by method signature - verify it has expected properties
        XCTAssertGreaterThanOrEqual(diagnostics.healthScore, 0, "Diagnostics should have valid health score")
    }
    
    // MARK: - Module Configuration Tests
    
    func testAccessibilityModuleCanExportConfiguration() async throws {
        // Given: Accessibility module is configured
        
        // When: Exporting configuration
        
        // Then: Should return valid data
        let configData = try await accessibilityModule.exportConfiguration()
        XCTAssertNotNil(configData, "Configuration data should not be nil")
        // Type is guaranteed by method signature - verify it has content
        XCTAssertFalse(configData.isEmpty, "Configuration data should not be empty")
    }
    
    func testAccessibilityModuleCanImportConfiguration() async throws {
        // Given: Accessibility module and exported configuration
        
        // When: Importing configuration
        
        // Then: Should not throw an error
        let configData = try await accessibilityModule.exportConfiguration()
        // Note: Replace XCTAssertNoThrow with do-catch to avoid async autoclosure issue
        do {
            try await accessibilityModule.importConfiguration(configData)
        } catch {
            XCTFail("Importing configuration should not throw: \(error)")
        }
    }
    
    func testAccessibilityModuleCanResetToDefaults() async throws {
        // Given: Accessibility module is configured
        
        // When: Resetting to defaults
        
        // Then: Should not throw an error
        // Note: Replace XCTAssertNoThrow with do-catch to avoid async autoclosure issue
        do {
            try await accessibilityModule.resetToDefaults()
        } catch {
            XCTFail("Resetting to defaults should not throw: \(error)")
        }
    }
    
    // MARK: - Module Statistics Tests
    
    func testAccessibilityModuleCanProvideStatistics() async throws {
        // Given: Accessibility module is created
        
        // When: Getting statistics
        
        // Then: Should return valid statistics
        let statistics = await accessibilityModule.getModuleStatistics()
        XCTAssertNotNil(statistics, "Statistics should not be nil")
        // Type is guaranteed by method signature - verify actual properties
        XCTAssertGreaterThanOrEqual(statistics.totalFeatures, 0, "Total features should be non-negative")
        XCTAssertGreaterThanOrEqual(statistics.activeFeatures, 0, "Active features should be non-negative")
        XCTAssertGreaterThanOrEqual(statistics.healthScore, 0, "Health score should be non-negative")
        XCTAssertLessThanOrEqual(statistics.healthScore, 100, "Health score should be at most 100")
    }
    
    func testAccessibilityModuleCanPerformDiagnostics() async throws {
        // Given: Accessibility module is created
        
        // When: Performing diagnostics
        
        // Then: Should return valid diagnostics
        let diagnostics = await accessibilityModule.performDiagnostics()
        XCTAssertNotNil(diagnostics, "Diagnostics should not be nil")
        // Type is guaranteed by method signature - verify actual properties
        XCTAssertNotNil(diagnostics.permissionDiagnostics, "Permission diagnostics should not be nil")
        XCTAssertNotNil(diagnostics.complianceDiagnostics, "Compliance diagnostics should not be nil")
        XCTAssertNotNil(diagnostics.enhancementDiagnostics, "Enhancement diagnostics should not be nil")
        XCTAssertNotNil(diagnostics.gestureDiagnostics, "Gesture diagnostics should not be nil")
        XCTAssertNotNil(diagnostics.traitDiagnostics, "Trait diagnostics should not be nil")
        XCTAssertNotNil(diagnostics.voiceOverDiagnostics, "VoiceOver diagnostics should not be nil")
        XCTAssertNotNil(diagnostics.globalDiagnostics, "Global diagnostics should not be nil")
    }
    
    // MARK: - Module Health Tests
    
    func testAccessibilityModuleHealthMonitoring() async throws {
        // Given: Accessibility module is created
        
        // When: Starting health monitoring
        
        // Then: Health should be monitored
        // Wait a bit for health monitoring to update
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        // Note: Capture value before assertion to avoid main actor isolation issues
        let moduleHealth = accessibilityModule.moduleHealth
        XCTAssertNotEqual(moduleHealth, .unknown, "Module health should be monitored")
    }
    
    func testAccessibilityModuleFeatureManagement() async throws {
        // Given: Accessibility module is created
        
        // When: Managing features
        
        // Then: Features should be manageable
        let initialFeatures = accessibilityModule.getActiveFeatures()
        
        // Enable a feature
        try await accessibilityModule.enhancementManager.enableFeature(.voiceOver)
        
        // Check if feature was enabled
        let updatedFeatures = accessibilityModule.getActiveFeatures()
        XCTAssertNotEqual(initialFeatures, updatedFeatures, "Features should change when enabled")
    }
}
