import Foundation
import SwiftUI

// MARK: - Hotkey Module Interface

/// Interface protocol for the Hotkey Module
/// Defines the contract for hotkey module implementations
@MainActor
public protocol HotkeyModuleInterface: ObservableObject {
    
    // MARK: - Properties
    
    /// Module status
    var moduleStatus: HotkeyModuleStatus { get }
    
    /// Module health
    var moduleHealth: HotkeyModuleHealth { get }
    
    /// Active hotkey configurations
    var activeConfigurations: [HotkeyAction: HotkeyConfiguration] { get }
    
    /// Module configuration
    var configuration: HotkeyModuleConfiguration { get }
    
    // MARK: - Core Managers
    
    /// Hotkey manager
    var hotkeyManager: HotkeyManagerProtocol { get }
    
    /// Hotkey persistence manager
    var persistenceManager: HotkeyPersistenceManagerProtocol { get }
    
    /// Hotkey validation manager
    var validationManager: HotkeyValidationManagerProtocol { get }
    
    /// Hotkey input handler
    var inputHandler: HotkeyInputHandlerProtocol { get }
    
    /// Hotkey system manager
    var systemManager: HotkeySystemManagerProtocol { get }
    
    // MARK: - Module Lifecycle
    
    /// Initialize the hotkey module
    func initialize() async
    
    /// Start the hotkey module
    func start() async throws
    
    /// Stop the hotkey module
    func stop() async
    
    // MARK: - Hotkey Management
    
    /// Register a hotkey configuration
    func registerHotkey(_ configuration: HotkeyConfiguration) async throws -> Bool
    
    /// Unregister a hotkey configuration
    func unregisterHotkey(for action: HotkeyAction) async
    
    /// Get current hotkey configuration for action
    func getConfiguration(for action: HotkeyAction) -> HotkeyConfiguration?
    
    /// Get all active hotkey configurations
    func getAllConfigurations() -> [HotkeyConfiguration]
    
    // MARK: - Module Health
    
    /// Perform health check on the module
    func performHealthCheck() async -> HotkeyModuleHealthResult
    
    // MARK: - Configuration Management
    
    /// Update module configuration
    func updateConfiguration(_ newConfiguration: HotkeyModuleConfiguration) async throws
}

// MARK: - Supporting Protocols

/// Protocol for hotkey manager implementations
@MainActor
public protocol HotkeyManagerProtocol {
    func initialize() async throws
    func start() async throws
    func stop() async
    func register(_ configuration: HotkeyConfiguration) async throws -> Bool
    func unregister(for action: HotkeyAction) async
    func getHealth() async -> HotkeyModuleHealth
    func updateConfiguration(_ config: HotkeyManagerConfiguration) async
}

/// Protocol for hotkey persistence manager implementations
@MainActor
public protocol HotkeyPersistenceManagerProtocol {
    func initialize() async throws
    func save(_ configuration: HotkeyConfiguration) async throws
    func load(for action: HotkeyAction) async -> HotkeyConfiguration?
    func loadAll() async -> [HotkeyConfiguration]
    func remove(for action: HotkeyAction) async
    func getHealth() async -> HotkeyModuleHealth
    func updateConfiguration(_ config: HotkeyPersistenceConfiguration) async
}

/// Protocol for hotkey validation manager implementations
@MainActor
public protocol HotkeyValidationManagerProtocol {
    func initialize() async throws
    func validate(_ configuration: HotkeyConfiguration) async -> HotkeyValidationResult
    func validateBatch(_ configurations: [HotkeyConfiguration]) async -> [HotkeyValidationResult]
    func getHealth() async -> HotkeyModuleHealth
    func updateConfiguration(_ config: HotkeyValidationConfiguration) async
}

/// Protocol for hotkey input handler implementations
@MainActor
public protocol HotkeyInputHandlerProtocol {
    func initialize() async throws
    func startCapture(completion: @escaping (HotkeyInput) -> Void)
    func stopCapture()
    func keyCodeToString(_ keyCode: UInt16) -> String
    func hasAccessibilityPermission() -> Bool
    func requestAccessibilityPermission() -> Bool
    func getHealth() async -> HotkeyModuleHealth
    func updateConfiguration(_ config: HotkeyInputHandlerConfiguration) async
}

/// Protocol for hotkey system manager implementations
@MainActor
public protocol HotkeySystemManagerProtocol {
    func initialize() async throws
    func start() async throws
    func stop() async
    func triggerMenuToggle() async
    func triggerMenuShow() async
    func triggerMenuHide() async
    func getCurrentMenuState() -> String?
    func getHealth() async -> HotkeyModuleHealth
    func updateConfiguration(_ config: HotkeySystemConfiguration) async
}
