import Foundation
import SwiftUI

// MARK: - Hotkey Module

/// Main implementation of the Hotkey Module
/// Provides centralized hotkey functionality in a modular way following TDD principles
@MainActor
public final class HotkeyModule: ObservableObject {
    
    // MARK: - Properties
    
    /// Published property for module status
    @Published public private(set) var moduleStatus: HotkeyModuleStatus = .initializing
    
    /// Published property for module health
    @Published public private(set) var moduleHealth: HotkeyModuleHealth = .unknown
    
    /// Published property for active hotkey configurations
    @Published public private(set) var activeConfigurations: [HotkeyAction: HotkeyConfiguration] = [:]
    
    /// Published property for module configuration
    @Published public private(set) var configuration: HotkeyModuleConfiguration
    
    // MARK: - Core Managers
    
    /// Hotkey manager
    public let hotkeyManager: HotkeyManagerProtocol
    
    /// Hotkey persistence manager
    public let persistenceManager: HotkeyPersistenceManagerProtocol
    
    /// Hotkey validation manager
    public let validationManager: HotkeyValidationManagerProtocol
    
    /// Hotkey input handler
    public let inputHandler: HotkeyInputHandlerProtocol
    
    /// Hotkey system manager
    public let systemManager: HotkeySystemManagerProtocol
    
    // MARK: - Initialization
    
    public init(
        configuration: HotkeyModuleConfiguration = HotkeyModuleConfiguration(),
        hotkeyManager: HotkeyManagerProtocol,
        persistenceManager: HotkeyPersistenceManagerProtocol,
        validationManager: HotkeyValidationManagerProtocol,
        inputHandler: HotkeyInputHandlerProtocol,
        systemManager: HotkeySystemManagerProtocol
    ) {
        self.configuration = configuration
        self.hotkeyManager = hotkeyManager
        self.persistenceManager = persistenceManager
        self.validationManager = validationManager
        self.inputHandler = inputHandler
        self.systemManager = systemManager
        
        Task {
            await initialize()
        }
    }
    
    // MARK: - Module Lifecycle
    
    /// Initialize the hotkey module
    public func initialize() async {
        moduleStatus = .initializing
        
        do {
            // Initialize all managers
            try await hotkeyManager.initialize()
            try await persistenceManager.initialize()
            try await validationManager.initialize()
            try await inputHandler.initialize()
            try await systemManager.initialize()
            
            // Load saved configurations
            await loadSavedConfigurations()
            
            moduleStatus = .initialized
            moduleHealth = .healthy
        } catch {
            moduleStatus = .failed(error)
            moduleHealth = .unhealthy(error)
        }
    }
    
    /// Start the hotkey module
    public func start() async throws {
        guard moduleStatus == .initialized else {
            throw HotkeyModuleError.moduleNotInitialized
        }
        
        moduleStatus = .starting
        
        try await hotkeyManager.start()
        try await systemManager.start()
        
        moduleStatus = .running
        moduleHealth = .healthy
    }
    
    /// Stop the hotkey module
    public func stop() async {
        moduleStatus = .stopping
        
        await hotkeyManager.stop()
        await systemManager.stop()
        
        moduleStatus = .stopped
    }
    
    // MARK: - Hotkey Management
    
    /// Register a hotkey configuration
    public func registerHotkey(_ configuration: HotkeyConfiguration) async throws -> Bool {
        guard moduleStatus == .running else {
            throw HotkeyModuleError.moduleNotRunning
        }
        
        // Validate configuration
        let validationResult = await validationManager.validate(configuration)
        guard validationResult.isValid else {
            let message = validationResult.details
            throw HotkeyModuleError.invalidConfiguration([message.isEmpty ? "Unknown validation error" : message])
        }
        
        // Register with manager
        let success = try await hotkeyManager.register(configuration)
        
        if success {
            activeConfigurations[configuration.action] = configuration
            
            // Persist configuration
            try await persistenceManager.save(configuration)
        }
        
        return success
    }
    
    /// Unregister a hotkey configuration
    public func unregisterHotkey(for action: HotkeyAction) async {
        await hotkeyManager.unregister(for: action)
        activeConfigurations.removeValue(forKey: action)
        
        // Remove from persistence
        await persistenceManager.remove(for: action)
    }
    
    /// Get current hotkey configuration for action
    public func getConfiguration(for action: HotkeyAction) -> HotkeyConfiguration? {
        return activeConfigurations[action]
    }
    
    /// Get all active hotkey configurations
    public func getAllConfigurations() -> [HotkeyConfiguration] {
        return Array(activeConfigurations.values)
    }
    
    // MARK: - Module Health
    
    /// Perform health check on the module
    public func performHealthCheck() async -> HotkeyModuleHealthResult {
        let managerHealth = await hotkeyManager.getHealth()
        let persistenceHealth = await persistenceManager.getHealth()
        let validationHealth = await validationManager.getHealth()
        let inputHealth = await inputHandler.getHealth()
        let systemHealth = await systemManager.getHealth()
        
        let overall = HotkeyModuleHealth.determineOverallHealth([
            managerHealth, persistenceHealth, validationHealth, inputHealth, systemHealth
        ])
        
        moduleHealth = overall
        
        return HotkeyModuleHealthResult(
            overall: overall,
            managerHealth: managerHealth,
            persistenceHealth: persistenceHealth,
            validationHealth: validationHealth,
            inputHealth: inputHealth,
            systemHealth: systemHealth
        )
    }
    
    // MARK: - Configuration Management
    
    /// Update module configuration
    public func updateConfiguration(_ newConfiguration: HotkeyModuleConfiguration) async throws {
        self.configuration = newConfiguration
        
        // Apply configuration to all managers
        await hotkeyManager.updateConfiguration(newConfiguration.hotkeyManagerConfig)
        await persistenceManager.updateConfiguration(newConfiguration.persistenceConfig)
        await validationManager.updateConfiguration(newConfiguration.validationConfig)
        await inputHandler.updateConfiguration(newConfiguration.inputHandlerConfig)
        await systemManager.updateConfiguration(newConfiguration.systemManagerConfig)
    }
    
    // MARK: - Private Methods
    
    private func loadSavedConfigurations() async {
        let savedConfigurations = await persistenceManager.loadAll()
        
        for configuration in savedConfigurations {
            do {
                _ = try await registerHotkey(configuration)
            } catch {
                print("Failed to restore hotkey configuration: \(error)")
            }
        }
    }
}

// MARK: - Module Error Types

public enum HotkeyModuleError: Error, LocalizedError {
    case moduleNotInitialized
    case moduleNotRunning
    case invalidConfiguration([String])
    case managerInitializationFailed(Error)
    case configurationSaveFailed(Error)
    case configurationLoadFailed(Error)
    
    public var errorDescription: String? {
        switch self {
        case .moduleNotInitialized:
            return "Hotkey module is not initialized"
        case .moduleNotRunning:
            return "Hotkey module is not running"
        case .invalidConfiguration(let errors):
            return "Invalid hotkey configuration: \(errors.joined(separator: ", "))"
        case .managerInitializationFailed(let error):
            return "Manager initialization failed: \(error.localizedDescription)"
        case .configurationSaveFailed(let error):
            return "Configuration save failed: \(error.localizedDescription)"
        case .configurationLoadFailed(let error):
            return "Configuration load failed: \(error.localizedDescription)"
        }
    }
}
