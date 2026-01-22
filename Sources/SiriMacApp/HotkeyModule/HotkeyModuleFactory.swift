import Foundation
import SwiftUI

// MARK: - Hotkey Module Factory

/// Factory for creating and configuring hotkey module instances
@MainActor
public final class HotkeyModuleFactory: ObservableObject {
    
    // MARK: - Properties
    
    /// Published property for factory status
    @Published public private(set) var factoryStatus: HotkeyModuleFactoryStatus = .idle
    
    /// Published property for created modules count
    @Published public private(set) var createdModulesCount: Int = 0
    
    /// Published property for active modules count
    @Published public private(set) var activeModulesCount: Int = 0
    
    /// Configuration for the factory
    public var configuration: HotkeyModuleFactoryConfiguration
    
    /// Cache for created modules
    private var moduleCache: [String: HotkeyModule] = [:]
    
    /// Lock removed; factory is @MainActor so accesses are serialized
    // private let lock = NSLock()
    
    // MARK: - Initialization
    
    public init(configuration: HotkeyModuleFactoryConfiguration = HotkeyModuleFactoryConfiguration()) {
        self.configuration = configuration
    }
    
    // MARK: - Module Creation
    
    /// Create a new hotkey module instance
    public func createModule(
        withConfiguration config: HotkeyModuleConfiguration? = nil,
        cacheKey: String? = nil
    ) async throws -> HotkeyModule {
        
        factoryStatus = .creating
        
        // Check cache if key provided
        if let cacheKey = cacheKey {
            if let cachedModule = moduleCache[cacheKey] {
                factoryStatus = .idle
                return cachedModule
            }
        }
        
        do {
            let moduleConfig = config ?? HotkeyModuleConfiguration()
            
            // Create managers based on configuration
            let hotkeyManager = try await createHotkeyManager(config: moduleConfig.hotkeyManagerConfig)
            let persistenceManager = try await createPersistenceManager(config: moduleConfig.persistenceConfig)
            let validationManager = try await createValidationManager(config: moduleConfig.validationConfig)
            let inputHandler = try await createInputHandler(config: moduleConfig.inputHandlerConfig)
            let systemManager = try await createSystemManager(config: moduleConfig.systemManagerConfig)
            
            // Create the module
            let module = HotkeyModule(
                configuration: moduleConfig,
                hotkeyManager: hotkeyManager,
                persistenceManager: persistenceManager,
                validationManager: validationManager,
                inputHandler: inputHandler,
                systemManager: systemManager
            )
            
            // Cache if key provided
            if let cacheKey = cacheKey {
                moduleCache[cacheKey] = module
            }
            
            createdModulesCount += 1
            activeModulesCount += 1
            factoryStatus = .idle
            
            return module
            
        } catch {
            factoryStatus = .failed(error)
            throw HotkeyModuleFactoryError.moduleCreationFailed(error)
        }
    }
    
    /// Create mock module for testing
    public func createMockModule(
        withConfiguration config: HotkeyModuleConfiguration? = nil
    ) async throws -> HotkeyModule {
        
        let moduleConfig = config ?? HotkeyModuleConfiguration()
        
        // Create mock managers
        let hotkeyManager = MockHotkeyManager()
        let persistenceManager = MockHotkeyPersistenceManager()
        let validationManager = MockHotkeyValidationManager()
        let inputHandler = MockHotkeyInputHandler()
        let systemManager = MockHotkeySystemManager()
        
        // Create the module with mocks
        let module = HotkeyModule(
            configuration: moduleConfig,
            hotkeyManager: hotkeyManager,
            persistenceManager: persistenceManager,
            validationManager: validationManager,
            inputHandler: inputHandler,
            systemManager: systemManager
        )
        
        createdModulesCount += 1
        activeModulesCount += 1
        
        return module
    }
    
    // MARK: - Module Management
    
    /// Remove module from cache
    public func removeModuleFromCache(_ cacheKey: String) {
        
        if moduleCache.removeValue(forKey: cacheKey) != nil {
            activeModulesCount = max(0, activeModulesCount - 1)
        }
    }
    
    /// Clear all cached modules
    public func clearCache() {
        
        moduleCache.removeAll()
        activeModulesCount = 0
    }
    
    /// Get cached module by key
    public func getCachedModule(_ cacheKey: String) -> HotkeyModule? {
        
        return moduleCache[cacheKey]
    }
    
    // MARK: - Factory Health
    
    /// Perform factory health check
    public func performHealthCheck() async -> HotkeyModuleFactoryHealthResult {
        let startTime = Date()
        
        var healthyModules = 0
        var unhealthyModules = 0
        
        let modulesToCheck = Array(moduleCache.values)
        
        for module in modulesToCheck {
            let healthResult = await module.performHealthCheck()
            if healthResult.overall == .healthy {
                healthyModules += 1
            } else {
                unhealthyModules += 1
            }
        }
        
        let overallHealth: HotkeyModuleFactoryHealth
        if unhealthyModules == 0 {
            overallHealth = .healthy
        } else if healthyModules > unhealthyModules {
            overallHealth = .degraded("Some modules are unhealthy")
        } else {
            overallHealth = .unhealthy("Most modules are unhealthy")
        }
        
        return HotkeyModuleFactoryHealthResult(
            overallHealth: overallHealth,
            healthyModulesCount: healthyModules,
            unhealthyModulesCount: unhealthyModules,
            totalModulesCount: modulesToCheck.count,
            checkDuration: Date().timeIntervalSince(startTime)
        )
    }
    
    // MARK: - Private Manager Creation Methods
    
    private func createHotkeyManager(config: HotkeyManagerConfiguration) async throws -> HotkeyManagerProtocol {
        if configuration.useMockManagers {
            return MockHotkeyManager()
        } else {
            return RealHotkeyManager(configuration: config)
        }
    }
    
    private func createPersistenceManager(config: HotkeyPersistenceConfiguration) async throws -> HotkeyPersistenceManagerProtocol {
        if configuration.useMockManagers {
            return MockHotkeyPersistenceManager()
        } else {
            return HotkeyPersistenceManager(configuration: config)
        }
    }
    
    private func createValidationManager(config: HotkeyValidationConfiguration) async throws -> HotkeyValidationManagerProtocol {
        if configuration.useMockManagers {
            return MockHotkeyValidationManager()
        } else {
            return RealHotkeyValidationManager(configuration: config)
        }
    }
    
    private func createInputHandler(config: HotkeyInputHandlerConfiguration) async throws -> HotkeyInputHandlerProtocol {
        if configuration.useMockManagers {
            return MockHotkeyInputHandler()
        } else {
            return RealHotkeyInputHandler(configuration: config)
        }
    }
    
    private func createSystemManager(config: HotkeySystemConfiguration) async throws -> HotkeySystemManagerProtocol {
        if configuration.useMockManagers {
            return MockHotkeySystemManager()
        } else {
            return RealHotkeySystemManager(configuration: config)
        }
    }
}

// MARK: - Factory Configuration

/// Configuration for the hotkey module factory
public struct HotkeyModuleFactoryConfiguration {
    public let useMockManagers: Bool
    public let enableCaching: Bool
    public let maxCachedModules: Int
    public let enableHealthChecking: Bool
    
    public init(
        useMockManagers: Bool = false,
        enableCaching: Bool = true,
        maxCachedModules: Int = 10,
        enableHealthChecking: Bool = true
    ) {
        self.useMockManagers = useMockManagers
        self.enableCaching = enableCaching
        self.maxCachedModules = maxCachedModules
        self.enableHealthChecking = enableHealthChecking
    }
}

// MARK: - Factory Status

/// Status of the hotkey module factory
public enum HotkeyModuleFactoryStatus: Equatable {
    case idle
    case creating
    case failed(Error)
    
    public static func == (lhs: HotkeyModuleFactoryStatus, rhs: HotkeyModuleFactoryStatus) -> Bool {
        switch (lhs, rhs) {
        case (.idle, .idle), (.creating, .creating):
            return true
        case (.failed, .failed):
            return true
        default:
            return false
        }
    }
}

// MARK: - Factory Health

/// Health status of the hotkey module factory
public enum HotkeyModuleFactoryHealth {
    case healthy
    case degraded(String)
    case unhealthy(String)
}

/// Result of factory health check
public struct HotkeyModuleFactoryHealthResult {
    public let overallHealth: HotkeyModuleFactoryHealth
    public let healthyModulesCount: Int
    public let unhealthyModulesCount: Int
    public let totalModulesCount: Int
    public let checkDuration: TimeInterval
    public let timestamp: Date
    
    public init(
        overallHealth: HotkeyModuleFactoryHealth,
        healthyModulesCount: Int,
        unhealthyModulesCount: Int,
        totalModulesCount: Int,
        checkDuration: TimeInterval
    ) {
        self.overallHealth = overallHealth
        self.healthyModulesCount = healthyModulesCount
        self.unhealthyModulesCount = unhealthyModulesCount
        self.totalModulesCount = totalModulesCount
        self.checkDuration = checkDuration
        self.timestamp = Date()
    }
}

// MARK: - Factory Errors

/// Errors that can occur in the hotkey module factory
public enum HotkeyModuleFactoryError: Error, LocalizedError {
    case moduleCreationFailed(Error)
    case configurationInvalid(String)
    case cacheOperationFailed(String)
    case healthCheckFailed(Error)
    
    public var errorDescription: String? {
        switch self {
        case .moduleCreationFailed(let error):
            return "Module creation failed: \(error.localizedDescription)"
        case .configurationInvalid(let reason):
            return "Configuration invalid: \(reason)"
        case .cacheOperationFailed(let reason):
            return "Cache operation failed: \(reason)"
        case .healthCheckFailed(let error):
            return "Health check failed: \(error.localizedDescription)"
        }
    }
}

// MARK: - Mock Implementations (for Red phase)

/// Mock hotkey manager for testing
@MainActor
final class MockHotkeyManager: HotkeyManagerProtocol {
    func initialize() async throws {}
    func start() async throws {}
    func stop() async {}
    func register(_ configuration: HotkeyConfiguration) async throws -> Bool { return true }
    func unregister(for action: HotkeyAction) async {}
    func getHealth() async -> HotkeyModuleHealth { return .healthy }
    func updateConfiguration(_ config: HotkeyManagerConfiguration) async {}
}

/// Mock persistence manager for testing
@MainActor
final class MockHotkeyPersistenceManager: HotkeyPersistenceManagerProtocol {
    func initialize() async throws {}
    func save(_ configuration: HotkeyConfiguration) async throws {}
    func load(for action: HotkeyAction) async -> HotkeyConfiguration? { return nil }
    func loadAll() async -> [HotkeyConfiguration] { return [] }
    func remove(for action: HotkeyAction) async {}
    func getHealth() async -> HotkeyModuleHealth { return .healthy }
    func updateConfiguration(_ config: HotkeyPersistenceConfiguration) async {}
}

/// Mock validation manager for testing
@MainActor
final class MockHotkeyValidationManager: HotkeyValidationManagerProtocol {
    func initialize() async throws {}
    func validate(_ configuration: HotkeyConfiguration) async -> HotkeyValidationResult {
        return HotkeyValidationResult(isValid: true, error: nil, details: "OK")
    }
    func validateBatch(_ configurations: [HotkeyConfiguration]) async -> [HotkeyValidationResult] {
        return configurations.map { _ in HotkeyValidationResult(isValid: true, error: nil, details: "OK") }
    }
    func getHealth() async -> HotkeyModuleHealth { return .healthy }
    func updateConfiguration(_ config: HotkeyValidationConfiguration) async {}
}

/// Mock input handler for testing
@MainActor
final class MockHotkeyInputHandler: HotkeyInputHandlerProtocol {
    func initialize() async throws {}
    func startCapture(completion: @escaping (HotkeyInput) -> Void) {}
    func stopCapture() {}
    func keyCodeToString(_ keyCode: UInt16) -> String { return "MockKey" }
    func hasAccessibilityPermission() -> Bool { return true }
    func requestAccessibilityPermission() -> Bool { return true }
    func getHealth() async -> HotkeyModuleHealth { return .healthy }
    func updateConfiguration(_ config: HotkeyInputHandlerConfiguration) async {}
}

/// Mock system manager for testing
@MainActor
final class MockHotkeySystemManager: HotkeySystemManagerProtocol {
    func initialize() async throws {}
    func start() async throws {}
    func stop() async {}
    func triggerMenuToggle() async {}
    func triggerMenuShow() async {}
    func triggerMenuHide() async {}
    func getCurrentMenuState() -> String? { return "hidden" }
    func getHealth() async -> HotkeyModuleHealth { return .healthy }
    func updateConfiguration(_ config: HotkeySystemConfiguration) async {}
}
