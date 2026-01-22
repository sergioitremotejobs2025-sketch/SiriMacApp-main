import XCTest
@testable import SiriMacApp

@MainActor
final class AccessibilityModuleTests: XCTestCase {
    
    var accessibilityModule: AccessibilityModuleInterface!
    var accessibilityModuleFactory: AccessibilityModuleFactory!
    
    override func setUp() async throws {
        try await super.setUp()
        
        // Create factory with mock managers for testing
        let factoryConfig = AccessibilityModuleFactoryConfiguration(
            useMockManagers: true,
            maxCachedModules: 5,
            enableModuleValidation: true,
            enablePerformanceMonitoring: true,
            enableErrorReporting: true
        )
        
        accessibilityModuleFactory = AccessibilityModuleFactory(configuration: factoryConfig)
        
        // Create module instance for testing
        accessibilityModule = try await accessibilityModuleFactory.createModule()
    }
    
    override func tearDown() async throws {
        accessibilityModule = nil
        accessibilityModuleFactory = nil
        try await super.tearDown()
    }
    
    // MARK: - Accessibility Module Interface Tests
    
    func testAccessibilityModuleInterfaceInitialization() {
        XCTAssertNotNil(accessibilityModule)
        XCTAssertEqual(accessibilityModule.moduleStatus, .ready)
        XCTAssertNotEqual(accessibilityModule.moduleHealth, .unknown)
        XCTAssertTrue(accessibilityModule.activeFeatures.isEmpty)
    }
    
    func testAccessibilityModuleInterfaceProperties() {
        XCTAssertNotNil(accessibilityModule.permissionManager)
        XCTAssertNotNil(accessibilityModule.complianceManager)
        XCTAssertNotNil(accessibilityModule.enhancementManager)
        XCTAssertNotNil(accessibilityModule.gestureManager)
        XCTAssertNotNil(accessibilityModule.traitManager)
        XCTAssertNotNil(accessibilityModule.voiceOverManager)
        XCTAssertNotNil(accessibilityModule.globalAccessibilityManager)
    }
    
    func testAccessibilityModuleInterfaceStatusMethods() {
        let status = accessibilityModule.getModuleStatus()
        XCTAssertEqual(status, .ready)
        
        let health = accessibilityModule.getModuleHealth()
        XCTAssertNotEqual(health, .unknown)
        
        let features = accessibilityModule.getActiveFeatures()
        XCTAssertTrue(features.isEmpty)
    }
    
    func testAccessibilityModuleInterfaceFeatureManagement() async throws {
        // Test enabling a feature
        try await accessibilityModule.enableFeature(.voiceOver)
        XCTAssertTrue(accessibilityModule.isFeatureEnabled(.voiceOver))
        XCTAssertTrue(accessibilityModule.activeFeatures.contains(.voiceOver))
        
        // Test disabling a feature
        try await accessibilityModule.disableFeature(.voiceOver)
        XCTAssertFalse(accessibilityModule.isFeatureEnabled(.voiceOver))
        XCTAssertFalse(accessibilityModule.activeFeatures.contains(.voiceOver))
    }
    
    func testAccessibilityModuleInterfaceMultipleFeatures() async throws {
        let features: [AccessibilityFeature] = [.voiceOver, .dynamicType, .highContrast]
        
        // Enable multiple features
        for feature in features {
            try await accessibilityModule.enableFeature(feature)
        }
        
        // Verify all features are enabled
        for feature in features {
            XCTAssertTrue(accessibilityModule.isFeatureEnabled(feature))
        }
        
        XCTAssertEqual(accessibilityModule.activeFeatures.count, features.count)
    }
    
    func testAccessibilityModuleInterfaceStatistics() async {
        let statistics = await accessibilityModule.getModuleStatistics()
        
        XCTAssertEqual(statistics.totalFeatures, AccessibilityFeature.allCases.count)
        XCTAssertEqual(statistics.activeFeatures, 0)
        XCTAssertGreaterThan(statistics.healthScore, 0)
        XCTAssertNotNil(statistics.lastHealthCheck)
        XCTAssertEqual(statistics.moduleStatus, .ready)
        XCTAssertNotEqual(statistics.moduleHealth, .unknown)
        XCTAssertEqual(statistics.featureUsagePercentage, 0.0)
    }
    
    func testAccessibilityModuleInterfaceDiagnostics() async {
        let diagnostics = await accessibilityModule.performDiagnostics()
        
        XCTAssertNotNil(diagnostics.permissionDiagnostics)
        XCTAssertNotNil(diagnostics.complianceDiagnostics)
        XCTAssertNotNil(diagnostics.enhancementDiagnostics)
        XCTAssertNotNil(diagnostics.gestureDiagnostics)
        XCTAssertNotNil(diagnostics.traitDiagnostics)
        XCTAssertNotNil(diagnostics.voiceOverDiagnostics)
        XCTAssertNotNil(diagnostics.globalDiagnostics)
        XCTAssertNotNil(diagnostics.timestamp)
        XCTAssertNotEqual(diagnostics.overallHealth, .unknown)
    }
    
    func testAccessibilityModuleInterfaceConfigurationExportImport() async throws {
        // Enable some features first
        try await accessibilityModule.enableFeature(.voiceOver)
        try await accessibilityModule.enableFeature(.dynamicType)
        
        // Export configuration
        let exportedData = try await accessibilityModule.exportConfiguration()
        XCTAssertFalse(exportedData.isEmpty)
        
        // Clear features
        try await accessibilityModule.resetToDefaults()
        XCTAssertTrue(accessibilityModule.activeFeatures.isEmpty)
        
        // Import configuration
        try await accessibilityModule.importConfiguration(exportedData)
        
        // Verify features are restored
        XCTAssertTrue(accessibilityModule.isFeatureEnabled(.voiceOver))
        XCTAssertTrue(accessibilityModule.isFeatureEnabled(.dynamicType))
    }
    
    func testAccessibilityModuleInterfaceResetToDefaults() async throws {
        // Enable some features
        try await accessibilityModule.enableFeature(.voiceOver)
        try await accessibilityModule.enableFeature(.dynamicType)
        XCTAssertEqual(accessibilityModule.activeFeatures.count, 2)
        
        // Reset to defaults
        try await accessibilityModule.resetToDefaults()
        XCTAssertTrue(accessibilityModule.activeFeatures.isEmpty)
    }
    
    // MARK: - Accessibility Module Factory Tests
    
    func testAccessibilityModuleFactoryInitialization() {
        XCTAssertNotNil(accessibilityModuleFactory)
        XCTAssertEqual(accessibilityModuleFactory.factoryStatus, .idle)
        XCTAssertEqual(accessibilityModuleFactory.createdModulesCount, 1)
        XCTAssertEqual(accessibilityModuleFactory.activeModulesCount, 1)
    }
    
    func testAccessibilityModuleFactoryConfiguration() {
        let config = accessibilityModuleFactory.configuration
        XCTAssertTrue(config.useMockManagers)
        XCTAssertEqual(config.maxCachedModules, 5)
        XCTAssertTrue(config.enableModuleValidation)
        XCTAssertTrue(config.enablePerformanceMonitoring)
        XCTAssertTrue(config.enableErrorReporting)
    }
    
    func testAccessibilityModuleFactoryModuleCreation() async throws {
        let module = try await accessibilityModuleFactory.createModule()
        XCTAssertNotNil(module)
        XCTAssertEqual(accessibilityModuleFactory.createdModulesCount, 2)
        XCTAssertEqual(accessibilityModuleFactory.activeModulesCount, 2)
    }
    
    func testAccessibilityModuleFactoryCachedModule() async throws {
        let cacheKey = "test-module"
        
        // Create and cache a module
        let module = try await accessibilityModuleFactory.createModule(cacheKey: cacheKey)
        XCTAssertNotNil(module)
        
        // Retrieve cached module
        let cachedModule = accessibilityModuleFactory.getCachedModule(forKey: cacheKey)
        XCTAssertNotNil(cachedModule)
        XCTAssertTrue(cachedModule === module)
    }
    
    func testAccessibilityModuleFactoryRemoveCachedModule() async throws {
        let cacheKey = "test-module"
        
        // Create and cache a module
        _ = try await accessibilityModuleFactory.createModule(cacheKey: cacheKey)
        XCTAssertNotNil(accessibilityModuleFactory.getCachedModule(forKey: cacheKey))
        
        // Remove cached module
        accessibilityModuleFactory.removeCachedModule(forKey: cacheKey)
        XCTAssertNil(accessibilityModuleFactory.getCachedModule(forKey: cacheKey))
    }
    
    func testAccessibilityModuleFactoryClearCache() async throws {
        // Create multiple cached modules
        _ = try await accessibilityModuleFactory.createModule(cacheKey: "module1")
        _ = try await accessibilityModuleFactory.createModule(cacheKey: "module2")
        
        XCTAssertEqual(accessibilityModuleFactory.createdModulesCount, 3)
        XCTAssertEqual(accessibilityModuleFactory.activeModulesCount, 3)
        
        // Clear cache
        await accessibilityModuleFactory.clearCache()
        XCTAssertEqual(accessibilityModuleFactory.activeModulesCount, 0)
    }
    
    func testAccessibilityModuleFactoryStatistics() {
        let statistics = accessibilityModuleFactory.getFactoryStatistics()
        
        XCTAssertEqual(statistics.factoryStatus, .idle)
        XCTAssertEqual(statistics.createdModulesCount, 1)
        XCTAssertEqual(statistics.activeModulesCount, 1)
        XCTAssertEqual(statistics.cachedModulesCount, 0)
        XCTAssertNotNil(statistics.configuration)
        XCTAssertNotNil(statistics.timestamp)
        XCTAssertEqual(statistics.cacheUtilizationPercentage, 0.0)
    }
    
    func testAccessibilityModuleFactoryConfigurationValidation() {
        let validation = accessibilityModuleFactory.validateConfiguration()
        
        XCTAssertTrue(validation.isValid)
        XCTAssertEqual(validation.score, 100)
        XCTAssertTrue(validation.issues.isEmpty)
        XCTAssertTrue(validation.recommendations.isEmpty)
    }
    
    func testAccessibilityModuleFactoryResetToDefaults() async {
        // Create some modules first
        _ = try? await accessibilityModuleFactory.createModule()
        _ = try? await accessibilityModuleFactory.createModule()
        
        XCTAssertEqual(accessibilityModuleFactory.createdModulesCount, 3)
        XCTAssertEqual(accessibilityModuleFactory.activeModulesCount, 3)
        
        // Reset to defaults
        await accessibilityModuleFactory.resetToDefaults()
        
        XCTAssertEqual(accessibilityModuleFactory.createdModulesCount, 0)
        XCTAssertEqual(accessibilityModuleFactory.activeModulesCount, 0)
        XCTAssertEqual(accessibilityModuleFactory.factoryStatus, .idle)
    }
    
    // MARK: - Supporting Types Tests
    
    func testAccessibilityModuleStatus() {
        let statuses = AccessibilityModuleStatus.allCases
        XCTAssertEqual(statuses.count, 5)
        XCTAssertTrue(statuses.contains(.initializing))
        XCTAssertTrue(statuses.contains(.ready))
        XCTAssertTrue(statuses.contains(.error))
        XCTAssertTrue(statuses.contains(.disabled))
        XCTAssertTrue(statuses.contains(.maintenance))
    }
    
    func testAccessibilityModuleHealth() {
        let healthLevels = AccessibilityModuleHealth.allCases
        XCTAssertEqual(healthLevels.count, 6)
        XCTAssertTrue(healthLevels.contains(.excellent))
        XCTAssertTrue(healthLevels.contains(.good))
        XCTAssertTrue(healthLevels.contains(.fair))
        XCTAssertTrue(healthLevels.contains(.poor))
        XCTAssertTrue(healthLevels.contains(.critical))
        XCTAssertTrue(healthLevels.contains(.unknown))
    }
    
    func testAccessibilityFeatures() {
        let features = AccessibilityFeature.allCases
        XCTAssertEqual(features.count, 16)
        XCTAssertTrue(features.contains(.voiceOver))
        XCTAssertTrue(features.contains(.dynamicType))
        XCTAssertTrue(features.contains(.highContrast))
        XCTAssertTrue(features.contains(.reducedMotion))
        XCTAssertTrue(features.contains(.focusEnhancement))
        XCTAssertTrue(features.contains(.colorAccessibility))
        XCTAssertTrue(features.contains(.audioEnhancement))
        XCTAssertTrue(features.contains(.hapticFeedback))
        XCTAssertTrue(features.contains(.gestureRecognition))
        XCTAssertTrue(features.contains(.voiceControl))
        XCTAssertTrue(features.contains(.keyboardNavigation))
        XCTAssertTrue(features.contains(.screenReader))
        XCTAssertTrue(features.contains(.magnification))
        XCTAssertTrue(features.contains(.contrastEnhancement))
        XCTAssertTrue(features.contains(.textToSpeech))
    }
    
    func testAccessibilityModuleConfiguration() {
        let config = AccessibilityModuleConfiguration()
        
        XCTAssertTrue(config.enableAutoConfiguration)
        XCTAssertTrue(config.enableHealthMonitoring)
        XCTAssertEqual(config.healthCheckInterval, 30.0)
        XCTAssertFalse(config.enableFeatureAutoEnable)
        XCTAssertTrue(config.enableComplianceMonitoring)
        XCTAssertTrue(config.enablePerformanceMonitoring)
        XCTAssertTrue(config.enableErrorReporting)
        XCTAssertTrue(config.enableAnalytics)
    }
    
    func testAccessibilityModuleConfigurationCustomization() {
        let config = AccessibilityModuleConfiguration(
            enableAutoConfiguration: false,
            enableHealthMonitoring: false,
            healthCheckInterval: 60.0,
            enableFeatureAutoEnable: true,
            enableComplianceMonitoring: false,
            enablePerformanceMonitoring: false,
            enableErrorReporting: false,
            enableAnalytics: false
        )
        
        XCTAssertFalse(config.enableAutoConfiguration)
        XCTAssertFalse(config.enableHealthMonitoring)
        XCTAssertEqual(config.healthCheckInterval, 60.0)
        XCTAssertTrue(config.enableFeatureAutoEnable)
        XCTAssertFalse(config.enableComplianceMonitoring)
        XCTAssertFalse(config.enablePerformanceMonitoring)
        XCTAssertFalse(config.enableErrorReporting)
        XCTAssertFalse(config.enableAnalytics)
    }
    
    func testAccessibilityModuleStatistics() {
        let statistics = AccessibilityModuleStatistics(
            totalFeatures: 16,
            activeFeatures: 5,
            healthScore: 85,
            lastHealthCheck: Date(),
            moduleStatus: .ready,
            moduleHealth: .good
        )
        
        XCTAssertEqual(statistics.totalFeatures, 16)
        XCTAssertEqual(statistics.activeFeatures, 5)
        XCTAssertEqual(statistics.healthScore, 85)
        XCTAssertNotNil(statistics.lastHealthCheck)
        XCTAssertEqual(statistics.moduleStatus, .ready)
        XCTAssertEqual(statistics.moduleHealth, .good)
        XCTAssertEqual(statistics.featureUsagePercentage, 31.25, accuracy: 0.01)
    }
    
    func testAccessibilityModuleDiagnostics() {
        let diagnostics = AccessibilityModuleDiagnostics(
            permissionDiagnostics: AccessibilityDiagnostics(healthScore: 95),
            complianceDiagnostics: AccessibilityDiagnostics(healthScore: 85),
            enhancementDiagnostics: AccessibilityDiagnostics(healthScore: 90),
            gestureDiagnostics: AccessibilityDiagnostics(healthScore: 88),
            traitDiagnostics: AccessibilityDiagnostics(healthScore: 92),
            voiceOverDiagnostics: AccessibilityDiagnostics(healthScore: 95),
            globalDiagnostics: AccessibilityDiagnostics(healthScore: 87),
            timestamp: Date()
        )
        
        XCTAssertNotNil(diagnostics.permissionDiagnostics)
        XCTAssertNotNil(diagnostics.complianceDiagnostics)
        XCTAssertNotNil(diagnostics.enhancementDiagnostics)
        XCTAssertNotNil(diagnostics.gestureDiagnostics)
        XCTAssertNotNil(diagnostics.traitDiagnostics)
        XCTAssertNotNil(diagnostics.voiceOverDiagnostics)
        XCTAssertNotNil(diagnostics.globalDiagnostics)
        XCTAssertNotNil(diagnostics.timestamp)
        XCTAssertEqual(diagnostics.overallHealth, .good)
    }
    
    func testAccessibilityDiagnostics() {
        let diagnostics = AccessibilityDiagnostics(
            healthScore: 85,
            issues: ["Minor issue detected"],
            recommendations: ["Apply recommended fix"],
            timestamp: Date()
        )
        
        XCTAssertEqual(diagnostics.healthScore, 85)
        XCTAssertEqual(diagnostics.issues.count, 1)
        XCTAssertEqual(diagnostics.recommendations.count, 1)
        XCTAssertNotNil(diagnostics.timestamp)
    }
    
    func testAccessibilityModuleExportConfiguration() {
        let config = AccessibilityModuleConfiguration()
        let features: [AccessibilityFeature] = [.voiceOver, .dynamicType]
        let exportConfig = AccessibilityModuleExportConfiguration(
            configuration: config,
            activeFeatures: features,
            timestamp: Date()
        )
        
        XCTAssertEqual(exportConfig.configuration, config)
        XCTAssertEqual(exportConfig.activeFeatures, features)
        XCTAssertNotNil(exportConfig.timestamp)
    }
    
    // MARK: - Factory Supporting Types Tests
    
    func testAccessibilityModuleFactoryStatus() {
        let statuses = AccessibilityModuleFactoryStatus.allCases
        XCTAssertEqual(statuses.count, 4)
        XCTAssertTrue(statuses.contains(.idle))
        XCTAssertTrue(statuses.contains(.creating))
        XCTAssertTrue(statuses.contains(.error))
        XCTAssertTrue(statuses.contains(.maintenance))
    }
    
    func testAccessibilityModuleFactoryConfigurationType() {
        let config = AccessibilityModuleFactoryConfiguration()
        
        XCTAssertFalse(config.useMockManagers)
        XCTAssertEqual(config.maxCachedModules, 10)
        XCTAssertTrue(config.enableModuleValidation)
        XCTAssertTrue(config.enablePerformanceMonitoring)
        XCTAssertTrue(config.enableErrorReporting)
        XCTAssertNotNil(config.defaultModuleConfiguration)
    }
    
    func testAccessibilityModuleFactoryConfigurationTypeCustomization() {
        let config = AccessibilityModuleFactoryConfiguration(
            useMockManagers: true,
            maxCachedModules: 5,
            enableModuleValidation: false,
            enablePerformanceMonitoring: false,
            enableErrorReporting: false
        )
        
        XCTAssertTrue(config.useMockManagers)
        XCTAssertEqual(config.maxCachedModules, 5)
        XCTAssertFalse(config.enableModuleValidation)
        XCTAssertFalse(config.enablePerformanceMonitoring)
        XCTAssertFalse(config.enableErrorReporting)
    }
    
    func testAccessibilityModuleFactoryStatisticsType() {
        let config = AccessibilityModuleFactoryConfiguration(maxCachedModules: 10)
        let statistics = AccessibilityModuleFactoryStatistics(
            factoryStatus: .idle,
            createdModulesCount: 5,
            activeModulesCount: 3,
            cachedModulesCount: 2,
            configuration: config,
            timestamp: Date()
        )
        
        XCTAssertEqual(statistics.factoryStatus, .idle)
        XCTAssertEqual(statistics.createdModulesCount, 5)
        XCTAssertEqual(statistics.activeModulesCount, 3)
        XCTAssertEqual(statistics.cachedModulesCount, 2)
        XCTAssertEqual(statistics.configuration, config)
        XCTAssertNotNil(statistics.timestamp)
        XCTAssertEqual(statistics.cacheUtilizationPercentage, 20.0)
    }
    
    func testAccessibilityModuleFactoryValidationResult() {
        let validation = AccessibilityModuleFactoryValidationResult(
            isValid: true,
            score: 100,
            issues: [],
            recommendations: [],
            timestamp: Date()
        )
        
        XCTAssertTrue(validation.isValid)
        XCTAssertEqual(validation.score, 100)
        XCTAssertTrue(validation.issues.isEmpty)
        XCTAssertTrue(validation.recommendations.isEmpty)
        XCTAssertNotNil(validation.timestamp)
    }
    
    func testAccessibilityModuleFactoryError() {
        let error = AccessibilityModuleFactoryError.creationFailed(NSError(domain: "Test", code: 1))
        
        XCTAssertNotNil(error.errorDescription)
        XCTAssertTrue(error.errorDescription?.contains("Failed to create accessibility module") == true)
    }
    
    // MARK: - Additional Supporting Types Tests
    
    func testAccessibilityComplianceStatus() {
        let status = AccessibilityComplianceStatus(
            score: 85,
            level: .aa,
            issues: ["Minor issue"],
            recommendations: ["Apply fix"],
            lastCheck: Date()
        )
        
        XCTAssertEqual(status.score, 85)
        XCTAssertEqual(status.level, .aa)
        XCTAssertEqual(status.issues.count, 1)
        XCTAssertEqual(status.recommendations.count, 1)
        XCTAssertNotNil(status.lastCheck)
    }
    
    func testAccessibilityComplianceLevel() {
        let levels = AccessibilityComplianceLevel.allCases
        XCTAssertEqual(levels.count, 4)
        XCTAssertTrue(levels.contains(.a))
        XCTAssertTrue(levels.contains(.aa))
        XCTAssertTrue(levels.contains(.aaa))
        XCTAssertTrue(levels.contains(.nonCompliant))
    }
    
    func testAccessibilityEnhancementStatus() {
        let status = AccessibilityEnhancementStatus(
            isEnabled: true,
            activeEnhancements: ["Feature1", "Feature2"],
            performanceMetrics: AccessibilityPerformanceMetrics(),
            lastUpdate: Date()
        )
        
        XCTAssertTrue(status.isEnabled)
        XCTAssertEqual(status.activeEnhancements.count, 2)
        XCTAssertNotNil(status.performanceMetrics)
        XCTAssertNotNil(status.lastUpdate)
    }
    
    func testAccessibilityPerformanceMetrics() {
        let metrics = AccessibilityPerformanceMetrics(
            responseTime: 0.1,
            memoryUsage: 1024 * 1024,
            cpuUsage: 5.0,
            batteryImpact: .medium
        )
        
        XCTAssertEqual(metrics.responseTime, 0.1)
        XCTAssertEqual(metrics.memoryUsage, 1024 * 1024)
        XCTAssertEqual(metrics.cpuUsage, 5.0)
        XCTAssertEqual(metrics.batteryImpact, .medium)
    }
    
    func testAccessibilityBatteryImpact() {
        let impacts = AccessibilityBatteryImpact.allCases
        XCTAssertEqual(impacts.count, 4)
        XCTAssertTrue(impacts.contains(.low))
        XCTAssertTrue(impacts.contains(.medium))
        XCTAssertTrue(impacts.contains(.high))
        XCTAssertTrue(impacts.contains(.critical))
    }
    
    func testVoiceOverStatus() {
        let status = VoiceOverStatus(
            isEnabled: true,
            isRunning: true,
            currentFocus: "Main Content",
            lastAnnouncement: "Page loaded",
            lastUpdate: Date()
        )
        
        XCTAssertTrue(status.isEnabled)
        XCTAssertTrue(status.isRunning)
        XCTAssertEqual(status.currentFocus, "Main Content")
        XCTAssertEqual(status.lastAnnouncement, "Page loaded")
        XCTAssertNotNil(status.lastUpdate)
    }
    
    // MARK: - Integration Tests
    
    func testAccessibilityModuleIntegration() async throws {
        // Test complete module lifecycle
        XCTAssertEqual(accessibilityModule.moduleStatus, .ready)
        
        // Enable features
        try await accessibilityModule.enableFeature(.voiceOver)
        try await accessibilityModule.enableFeature(.dynamicType)
        
        // Verify features are enabled
        XCTAssertTrue(accessibilityModule.isFeatureEnabled(.voiceOver))
        XCTAssertTrue(accessibilityModule.isFeatureEnabled(.dynamicType))
        
        // Get statistics
        let statistics = await accessibilityModule.getModuleStatistics()
        XCTAssertEqual(statistics.activeFeatures, 2)
        XCTAssertGreaterThan(statistics.healthScore, 0)
        
        // Perform diagnostics
        let diagnostics = await accessibilityModule.performDiagnostics()
        XCTAssertNotNil(diagnostics.overallHealth)
        
        // Reset to defaults
        try await accessibilityModule.resetToDefaults()
        XCTAssertTrue(accessibilityModule.activeFeatures.isEmpty)
    }
    
    func testAccessibilityModuleFactoryIntegration() async throws {
        // Test factory with multiple modules
        let module1 = try await accessibilityModuleFactory.createModule(cacheKey: "module1")
        let module2 = try await accessibilityModuleFactory.createModule(cacheKey: "module2")
        
        XCTAssertNotNil(module1)
        XCTAssertNotNil(module2)
        XCTAssertFalse(module1 === module2)
        
        // Verify caching
        let cachedModule1 = accessibilityModuleFactory.getCachedModule(forKey: "module1")
        let cachedModule2 = accessibilityModuleFactory.getCachedModule(forKey: "module2")
        
        XCTAssertTrue(cachedModule1 === module1)
        XCTAssertTrue(cachedModule2 === module2)
        
        // Test factory statistics
        let statistics = accessibilityModuleFactory.getFactoryStatistics()
        XCTAssertEqual(statistics.createdModulesCount, 3)
        XCTAssertEqual(statistics.cachedModulesCount, 2)
        
        // Clear cache
        await accessibilityModuleFactory.clearCache()
        XCTAssertNil(accessibilityModuleFactory.getCachedModule(forKey: "module1"))
        XCTAssertNil(accessibilityModuleFactory.getCachedModule(forKey: "module2"))
    }
    
    // MARK: - Error Handling Tests
    
    func testAccessibilityModuleErrorHandling() async {
        // Test that module handles errors gracefully
        // This would require more complex error scenarios in a real implementation
        
        // For now, test that basic operations don't throw unexpected errors
        do {
            try await accessibilityModule.enableFeature(.voiceOver)
            XCTAssertTrue(accessibilityModule.isFeatureEnabled(.voiceOver))
        } catch {
            XCTFail("Unexpected error: \(error)")
        }
    }
    
    func testAccessibilityModuleFactoryErrorHandling() async {
        // Test factory error handling
        let validation = accessibilityModuleFactory.validateConfiguration()
        XCTAssertTrue(validation.isValid)
        
        // Test with invalid configuration
        accessibilityModuleFactory.configuration.maxCachedModules = 0
        let invalidValidation = accessibilityModuleFactory.validateConfiguration()
        XCTAssertFalse(invalidValidation.isValid)
        XCTAssertLessThan(invalidValidation.score, 100)
        XCTAssertFalse(invalidValidation.issues.isEmpty)
    }
    
    // MARK: - Performance Tests
    
    func testAccessibilityModulePerformance() async {
        let startTime = Date()
        
        // Perform multiple operations
        for feature in AccessibilityFeature.allCases.prefix(5) {
            try? await accessibilityModule.enableFeature(feature)
        }
        
        let endTime = Date()
        let duration = endTime.timeIntervalSince(startTime)
        
        // Should complete within reasonable time (adjust threshold as needed)
        XCTAssertLessThan(duration, 5.0, "Module operations should complete within 5 seconds")
    }
    
    func testAccessibilityModuleFactoryPerformance() async {
        let startTime = Date()
        
        // Create multiple modules
        var modules: [AccessibilityModuleInterface] = []
        for i in 0..<3 {
            let module = try? await accessibilityModuleFactory.createModule(cacheKey: "perf-test-\(i)")
            if let module = module {
                modules.append(module)
            }
        }
        
        let endTime = Date()
        let duration = endTime.timeIntervalSince(startTime)
        
        // Should complete within reasonable time
        XCTAssertLessThan(duration, 10.0, "Factory operations should complete within 10 seconds")
        XCTAssertEqual(modules.count, 3)
    }
}
