import Foundation
import SwiftUI

// MARK: - Accessibility Module Factory

/// Factory for creating and configuring accessibility module instances
@MainActor
public final class AccessibilityModuleFactory: ObservableObject {
    
    // MARK: - Properties
    
    /// Published property for factory status
    @Published public private(set) var factoryStatus: AccessibilityModuleFactoryStatus = .idle
    
    /// Published property for created modules count
    @Published public private(set) var createdModulesCount: Int = 0
    
    /// Published property for active modules count
    @Published public private(set) var activeModulesCount: Int = 0
    
    /// Configuration for the factory
    public var configuration: AccessibilityModuleFactoryConfiguration
    
    /// Cache for created modules
    private var moduleCache: [String: AccessibilityModuleInterface] = [:]
    
    /// Lock for thread-safe access to moduleCache
    private let lock = NSLock()
    
    // MARK: - Initialization
    
    public init(configuration: AccessibilityModuleFactoryConfiguration = AccessibilityModuleFactoryConfiguration()) {
        self.configuration = configuration
    }
    
    // MARK: - Module Creation
    
    /// Create a new accessibility module instance
    public func createModule(
        withConfiguration config: AccessibilityModuleConfiguration? = nil,
        cacheKey: String? = nil
    ) async throws -> AccessibilityModuleInterface {
        
        factoryStatus = .creating
        
        do {
            // Create managers
            let permissionManager = try await createPermissionManager()
            let complianceManager = try await createComplianceManager()
            let enhancementManager = try await createEnhancementManager()
            let gestureManager = try await createGestureManager()
            let traitManager = try await createTraitManager()
            let voiceOverManager = try await createVoiceOverManager()
            let globalAccessibilityManager = try await createGlobalAccessibilityManager()
            
            // Create module interface
            let module = AccessibilityModuleInterface(
                permissionManager: permissionManager,
                complianceManager: complianceManager,
                enhancementManager: enhancementManager,
                gestureManager: gestureManager,
                traitManager: traitManager,
                voiceOverManager: voiceOverManager,
                globalAccessibilityManager: globalAccessibilityManager,
                configuration: config ?? configuration.defaultModuleConfiguration
            )
            
            // Cache if requested
            if let key = cacheKey {
                lock.withLock {
                    moduleCache[key] = module
                }
            }
            
            // Update statistics
            await MainActor.run {
                self.createdModulesCount += 1
                self.activeModulesCount += 1
                self.factoryStatus = .idle
            }
            
            return module
            
        } catch {
            await MainActor.run {
                self.factoryStatus = .error
            }
            throw AccessibilityModuleFactoryError.creationFailed(error)
        }
    }
    
    /// Create a cached module instance
    public func getCachedModule(forKey key: String) -> AccessibilityModuleInterface? {
        return lock.withLock { moduleCache[key] }
    }
    
    /// Remove a module from cache
    public func removeCachedModule(forKey key: String) {
        lock.withLock {
            if let module = moduleCache.removeValue(forKey: key) {
                Task {
                    await self.deactivateModule(module)
                }
            }
        }
    }
    
    /// Clear all cached modules
    public func clearCache() async {
        let modules = lock.withLock { Array(moduleCache.values) }
        moduleCache.removeAll()
        
        for module in modules {
            await deactivateModule(module)
        }
        
        await MainActor.run {
            self.activeModulesCount = 0
        }
    }
    
    // MARK: - Manager Creation
    
    /// Create permission manager
    private func createPermissionManager() async throws -> AccessibilityPermissionManagerProtocol {
        if configuration.useMockManagers {
            return MockAccessibilityPermissionManager()
        } else {
            // Use existing AccessibilityPermissionManager
            return try await createRealPermissionManager()
        }
    }
    
    /// Create compliance manager
    private func createComplianceManager() async throws -> AccessibilityComplianceManagerProtocol {
        if configuration.useMockManagers {
            return MockAccessibilityComplianceManager()
        } else {
            // Use existing AccessibilityComplianceManager
            return try await createRealComplianceManager()
        }
    }
    
    /// Create enhancement manager
    private func createEnhancementManager() async throws -> AccessibilityEnhancementManagerProtocol {
        if configuration.useMockManagers {
            return MockAccessibilityEnhancementManager()
        } else {
            // Use existing AccessibilityEnhancementManager
            return try await createRealEnhancementManager()
        }
    }
    
    /// Create gesture manager
    private func createGestureManager() async throws -> AccessibilityGestureManagerProtocol {
        if configuration.useMockManagers {
            return MockAccessibilityGestureManager()
        } else {
            // Use existing AccessibilityGestureManager
            return try await createRealGestureManager()
        }
    }
    
    /// Create trait manager
    private func createTraitManager() async throws -> AccessibilityTraitManagerProtocol {
        if configuration.useMockManagers {
            return MockAccessibilityTraitManager()
        } else {
            // Use existing AccessibilityTraitManager
            return try await createRealTraitManager()
        }
    }
    
    /// Create VoiceOver manager
    private func createVoiceOverManager() async throws -> AccessibilityVoiceOverManagerProtocol {
        if configuration.useMockManagers {
            return MockAccessibilityVoiceOverManager()
        } else {
            // Use existing VoiceOverManager
            return try await createRealVoiceOverManager()
        }
    }
    
    /// Create global accessibility manager
    private func createGlobalAccessibilityManager() async throws -> GlobalAccessibilityManagerProtocol {
        if configuration.useMockManagers {
            return MockGlobalAccessibilityManager()
        } else {
            // Use existing GlobalAccessibilityManager
            return try await createRealGlobalAccessibilityManager()
        }
    }
    
    // MARK: - Real Manager Creation
    
    /// Create real permission manager
    private func createRealPermissionManager() async throws -> AccessibilityPermissionManagerProtocol {
        return AccessibilityPermissionManager()
    }
    
    /// Create real compliance manager
    private func createRealComplianceManager() async throws -> AccessibilityComplianceManagerProtocol {
        let voiceOverManager = VoiceOverManager.shared
        return AccessibilityComplianceManager(voiceOverManager: voiceOverManager)
    }
    
    /// Create real enhancement manager
    private func createRealEnhancementManager() async throws -> AccessibilityEnhancementManagerProtocol {
        return AccessibilityEnhancementManager()
    }
    
    /// Create real gesture manager
    private func createRealGestureManager() async throws -> AccessibilityGestureManagerProtocol {
        let voiceOverManager = VoiceOverManager.shared
        let hapticManager = HapticFeedbackManager()
        return AccessibilityGestureManager(voiceOverManager: voiceOverManager, hapticManager: hapticManager)
    }
    
    /// Create real trait manager
    private func createRealTraitManager() async throws -> AccessibilityTraitManagerProtocol {
        let voiceOverManager = VoiceOverManager.shared
        return AccessibilityTraitManager(voiceOverManager: voiceOverManager)
    }
    
    /// Create real VoiceOver manager
    private func createRealVoiceOverManager() async throws -> AccessibilityVoiceOverManagerProtocol {
        return VoiceOverManager.shared
    }
    
    /// Create real global accessibility manager
    private func createRealGlobalAccessibilityManager() async throws -> GlobalAccessibilityManagerProtocol {
        return GlobalAccessibilityManager()
    }
    
    // MARK: - Module Management
    
    /// Deactivate a module
    private func deactivateModule(_ module: AccessibilityModuleInterface) async {
        // Perform cleanup if needed
        // For now, just update the count
        await MainActor.run {
            self.activeModulesCount = max(0, self.activeModulesCount - 1)
        }
    }
    
    /// Get factory statistics
    public func getFactoryStatistics() -> AccessibilityModuleFactoryStatistics {
        return AccessibilityModuleFactoryStatistics(
            factoryStatus: factoryStatus,
            createdModulesCount: createdModulesCount,
            activeModulesCount: activeModulesCount,
            cachedModulesCount: lock.withLock { moduleCache.count },
            configuration: configuration,
            timestamp: Date()
        )
    }
    
    /// Validate factory configuration
    public func validateConfiguration() -> AccessibilityModuleFactoryValidationResult {
        var issues: [String] = []
        var recommendations: [String] = []
        
        // Check configuration validity
        if configuration.maxCachedModules < 1 {
            issues.append("Maximum cached modules must be at least 1")
            recommendations.append("Set maxCachedModules to a value >= 1")
        }
        
        if configuration.defaultModuleConfiguration.healthCheckInterval < 1.0 {
            issues.append("Health check interval must be at least 1 second")
            recommendations.append("Set healthCheckInterval to a value >= 1.0")
        }
        
        let isValid = issues.isEmpty
        let score = isValid ? 100 : max(0, 100 - (issues.count * 20))
        
        return AccessibilityModuleFactoryValidationResult(
            isValid: isValid,
            score: score,
            issues: issues,
            recommendations: recommendations,
            timestamp: Date()
        )
    }
    
    /// Reset factory to default state
    public func resetToDefaults() async {
        await clearCache()
        
        configuration = AccessibilityModuleFactoryConfiguration()
        createdModulesCount = 0
        activeModulesCount = 0
        factoryStatus = .idle
    }
}

// MARK: - Supporting Types

/// Accessibility module factory status
public enum AccessibilityModuleFactoryStatus: String, CaseIterable, Codable {
    case idle = "idle"
    case creating = "creating"
    case error = "error"
    case maintenance = "maintenance"
}

/// Accessibility module factory configuration
public struct AccessibilityModuleFactoryConfiguration: Codable, Equatable {
    public var useMockManagers: Bool
    public var maxCachedModules: Int
    public var enableModuleValidation: Bool
    public var enablePerformanceMonitoring: Bool
    public var enableErrorReporting: Bool
    public var defaultModuleConfiguration: AccessibilityModuleConfiguration
    
    public init(
        useMockManagers: Bool = false,
        maxCachedModules: Int = 10,
        enableModuleValidation: Bool = true,
        enablePerformanceMonitoring: Bool = true,
        enableErrorReporting: Bool = true,
        defaultModuleConfiguration: AccessibilityModuleConfiguration = AccessibilityModuleConfiguration()
    ) {
        self.useMockManagers = useMockManagers
        self.maxCachedModules = maxCachedModules
        self.enableModuleValidation = enableModuleValidation
        self.enablePerformanceMonitoring = enablePerformanceMonitoring
        self.enableErrorReporting = enableErrorReporting
        self.defaultModuleConfiguration = defaultModuleConfiguration
    }
}

/// Accessibility module factory statistics
public struct AccessibilityModuleFactoryStatistics: Codable, Equatable {
    public let factoryStatus: AccessibilityModuleFactoryStatus
    public let createdModulesCount: Int
    public let activeModulesCount: Int
    public let cachedModulesCount: Int
    public let configuration: AccessibilityModuleFactoryConfiguration
    public let timestamp: Date
    
    public var cacheUtilizationPercentage: Double {
        guard configuration.maxCachedModules > 0 else { return 0.0 }
        return Double(cachedModulesCount) / Double(configuration.maxCachedModules) * 100.0
    }
}

/// Accessibility module factory validation result
public struct AccessibilityModuleFactoryValidationResult: Codable, Equatable {
    public let isValid: Bool
    public let score: Int
    public let issues: [String]
    public let recommendations: [String]
    public let timestamp: Date
}

/// Accessibility module factory error
public enum AccessibilityModuleFactoryError: LocalizedError {
    case creationFailed(Error)
    case configurationInvalid(String)
    case managerCreationFailed(String)
    case moduleInitializationFailed(String)
    
    public var errorDescription: String? {
        switch self {
        case .creationFailed(let error):
            return "Failed to create accessibility module: \(error.localizedDescription)"
        case .configurationInvalid(let reason):
            return "Invalid configuration: \(reason)"
        case .managerCreationFailed(let manager):
            return "Failed to create manager: \(manager)"
        case .moduleInitializationFailed(let reason):
            return "Module initialization failed: \(reason)"
        }
    }
}

// MARK: - Mock Managers

/// Mock accessibility permission manager
private class MockAccessibilityPermissionManager: AccessibilityPermissionManagerProtocol {
    func initialize() async throws {
        // Simulate initialization delay
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
    }
    
    func hasRequiredPermissions() async -> Bool {
        return true
    }
    
    func performDiagnostics() async -> AccessibilityDiagnostics {
        return AccessibilityDiagnostics(
            healthScore: 95,
            issues: [],
            recommendations: ["All permissions are properly configured"]
        )
    }
}

/// Mock accessibility compliance manager
private class MockAccessibilityComplianceManager: AccessibilityComplianceManagerProtocol {
    func initialize() async throws {
        // Simulate initialization delay
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
    }
    
    func getComplianceStatus() async -> AccessibilityComplianceStatus {
        return AccessibilityComplianceStatus(
            score: 85,
            level: .aa,
            issues: ["Minor contrast issues detected"],
            recommendations: ["Improve contrast ratios for better accessibility"]
        )
    }
    
    func performDiagnostics() async -> AccessibilityDiagnostics {
        return AccessibilityDiagnostics(
            healthScore: 85,
            issues: ["Minor contrast issues detected"],
            recommendations: ["Improve contrast ratios for better accessibility"]
        )
    }
}

/// Mock accessibility enhancement manager
private class MockAccessibilityEnhancementManager: AccessibilityEnhancementManagerProtocol {
    func initialize() async throws {
        // Simulate initialization delay
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
    }
    
    func getEnhancementStatus() async -> AccessibilityEnhancementStatus {
        return AccessibilityEnhancementStatus(
            isEnabled: true,
            activeEnhancements: ["Dynamic Type", "High Contrast", "Reduced Motion"],
            performanceMetrics: AccessibilityPerformanceMetrics(
                responseTime: 0.05,
                memoryUsage: 1024 * 1024, // 1MB
                cpuUsage: 2.5,
                batteryImpact: .low
            )
        )
    }
    
    func enableFeature(_ feature: AccessibilityFeature) async throws {
        // Simulate feature enablement
        try await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
    }
    
    func disableFeature(_ feature: AccessibilityFeature) async throws {
        // Simulate feature disablement
        try await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
    }
    
    func resetToDefaults() async throws {
        // Simulate reset
        try await Task.sleep(nanoseconds: 200_000_000) // 0.2 seconds
    }
    
    func performDiagnostics() async -> AccessibilityDiagnostics {
        return AccessibilityDiagnostics(
            healthScore: 90,
            issues: [],
            recommendations: ["Enhancements are working optimally"]
        )
    }
}

/// Mock accessibility gesture manager
private class MockAccessibilityGestureManager: AccessibilityGestureManagerProtocol {
    func initialize() async throws {
        // Simulate initialization delay
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
    }
    
    func resetToDefaults() async throws {
        // Simulate reset
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
    }
    
    func performDiagnostics() async -> AccessibilityDiagnostics {
        return AccessibilityDiagnostics(
            healthScore: 88,
            issues: [],
            recommendations: ["Gesture recognition is working well"]
        )
    }
}

/// Mock accessibility trait manager
private class MockAccessibilityTraitManager: AccessibilityTraitManagerProtocol {
    func initialize() async throws {
        // Simulate initialization delay
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
    }
    
    func resetToDefaults() async throws {
        // Simulate reset
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
    }
    
    func performDiagnostics() async -> AccessibilityDiagnostics {
        return AccessibilityDiagnostics(
            healthScore: 92,
            issues: [],
            recommendations: ["Traits are properly configured"]
        )
    }
}



/// Mock VoiceOver manager
private class MockAccessibilityVoiceOverManager: AccessibilityVoiceOverManagerProtocol {
    func initialize() async throws {
        // Simulate initialization delay
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
    }
    
    func getVoiceOverStatus() async -> VoiceOverStatus {
        return VoiceOverStatus(
            isEnabled: true,
            isRunning: true,
            currentFocus: "Main Content Area",
            lastAnnouncement: "Page loaded successfully"
        )
    }
    
    func resetToDefaults() async throws {
        // Simulate reset
        try await Task.sleep(nanoseconds: 150_000_000) // 0.15 seconds
    }
    
    func performDiagnostics() async -> AccessibilityDiagnostics {
        return AccessibilityDiagnostics(
            healthScore: 95,
            issues: [],
            recommendations: ["VoiceOver is functioning optimally"]
        )
    }
}

/// Mock global accessibility manager
private class MockGlobalAccessibilityManager: GlobalAccessibilityManagerProtocol {
    func initialize() async throws {
        // Simulate initialization delay
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
    }
    
    func resetToDefaults() async throws {
        // Simulate reset
        try await Task.sleep(nanoseconds: 300_000_000) // 0.3 seconds
    }
    
    func performDiagnostics() async -> AccessibilityDiagnostics {
        return AccessibilityDiagnostics(
            healthScore: 87,
            issues: ["Some global settings need attention"],
            recommendations: ["Review global accessibility preferences"]
        )
    }
}
