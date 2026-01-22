import Foundation
import SwiftUI

// MARK: - Hotkey Persistence Manager

/// Real implementation of hotkey persistence manager
/// Handles saving, loading, and managing hotkey configurations with UserDefaults
@MainActor
public final class HotkeyPersistenceManager: ObservableObject, HotkeyPersistenceManagerProtocol {
    
    // MARK: - Properties
    
    /// Published property for manager status
    @Published public private(set) var isInitialized: Bool = false
    
    /// Published property for configuration count
    @Published public private(set) var savedConfigurationsCount: Int = 0
    
    /// Configuration for the persistence manager
    private var configuration: HotkeyPersistenceConfiguration
    
    /// UserDefaults key for storing hotkey configurations
    private let configurationsKey = "HotkeyConfigurations"
    
    /// UserDefaults key for backup configurations
    private let backupKey = "HotkeyConfigurationsBackup"
    
    /// Cache for loaded configurations (MainActor isolated)
    private var configurationCache: [HotkeyAction: HotkeyConfiguration] = [:]
    
    /// Auto-save timer (MainActor-isolated)
    private var autoSaveTimer: Timer?
    
    /// No explicit locks needed under @MainActor
    private let lock = NSLock()
    
    // MARK: - Initialization
    
    public init(configuration: HotkeyPersistenceConfiguration = HotkeyPersistenceConfiguration()) {
        self.configuration = configuration
    }
    
    // MARK: - HotkeyPersistenceManagerProtocol Implementation
    
    public func initialize() async throws {
        do {
            // Load existing configurations
            try await loadConfigurations()
            
            // Set up auto-save timer if enabled
            if configuration.enableAutoSave {
                setupAutoSaveTimer()
            }
            
            isInitialized = true
        } catch {
            isInitialized = false
            throw HotkeyPersistenceError.initializationFailed(error)
        }
    }
    
    public func save(_ configuration: HotkeyConfiguration) async throws {
        guard isInitialized else {
            throw HotkeyPersistenceError.managerNotInitialized
        }
        
        do {
            configurationCache[configuration.action] = configuration
            try await persistToStorage()
            savedConfigurationsCount = configurationCache.count
        } catch {
            throw HotkeyPersistenceError.saveFailed(error)
        }
    }
    
    public func load(for action: HotkeyAction) async -> HotkeyConfiguration? {
        guard isInitialized else { return nil }
        
        return configurationCache[action]
    }
    
    public func loadAll() async -> [HotkeyConfiguration] {
        guard isInitialized else { return [] }
        
        return Array(configurationCache.values)
    }
    
    public func remove(for action: HotkeyAction) async {
        guard isInitialized else { return }
        
        configurationCache.removeValue(forKey: action)
        
        do {
            try await persistToStorage()
            savedConfigurationsCount = configurationCache.count
        } catch {
            print("Failed to persist after removal: \(error)")
        }
    }
    
    public func getHealth() async -> HotkeyModuleHealth {
        if !isInitialized {
            return .unhealthy(HotkeyPersistenceError.managerNotInitialized)
        }
        
        // Check if we can read/write to UserDefaults
        let testKey = "HotkeyPersistenceHealthCheck"
        UserDefaults.standard.set("test", forKey: testKey)
        UserDefaults.standard.removeObject(forKey: testKey)
        return .healthy
    }
    
    public func updateConfiguration(_ config: HotkeyPersistenceConfiguration) async {
        self.configuration = config
        
        // Update auto-save timer based on new configuration
        autoSaveTimer?.invalidate()
        if config.enableAutoSave {
            setupAutoSaveTimer()
        }
    }
    
    // MARK: - Additional Public Methods
    
    /// Create backup of current configurations
    public func createBackup() async throws {
        guard isInitialized else {
            throw HotkeyPersistenceError.managerNotInitialized
        }
        
        if configuration.enableBackup {
            do {
                let configurations = await loadAll()
                let data = try JSONEncoder().encode(configurations)
                UserDefaults.standard.set(data, forKey: backupKey)
            } catch {
                throw HotkeyPersistenceError.backupFailed(error)
            }
        }
    }
    
    /// Restore configurations from backup
    public func restoreFromBackup() async throws {
        guard isInitialized else {
            throw HotkeyPersistenceError.managerNotInitialized
        }
        
        guard let data = UserDefaults.standard.data(forKey: backupKey) else {
            throw HotkeyPersistenceError.noBackupFound
        }
        
        do {
            let configurations = try JSONDecoder().decode([HotkeyConfiguration].self, from: data)
            configurationCache.removeAll()
            for config in configurations {
                configurationCache[config.action] = config
            }
            
            try await persistToStorage()
            savedConfigurationsCount = configurationCache.count
        } catch {
            throw HotkeyPersistenceError.restoreFailed(error)
        }
    }
    
    /// Clear all saved configurations
    public func clearAll() async throws {
        guard isInitialized else {
            throw HotkeyPersistenceError.managerNotInitialized
        }
        
        configurationCache.removeAll()
        
        UserDefaults.standard.removeObject(forKey: configurationsKey)
        savedConfigurationsCount = 0
    }
    
    /// Get statistics about saved configurations
    public func getStatistics() async -> HotkeyPersistenceStatistics {
        let configurations = await loadAll()
        
        return HotkeyPersistenceStatistics(
            totalConfigurations: configurations.count,
            enabledConfigurations: configurations.filter { $0.isEnabled }.count,
            disabledConfigurations: configurations.filter { !$0.isEnabled }.count,
            actionTypes: Set(configurations.map { $0.action }),
            averageConfigurationsPerAction: configurations.isEmpty ? 0 : Double(configurations.count) / Double(HotkeyAction.allCases.count),
            lastSaved: configurations.compactMap { $0.updatedAt }.max(),
            oldestConfiguration: configurations.compactMap { $0.createdAt }.min()
        )
    }
    
    // MARK: - Private Methods
    
    private func loadConfigurations() async throws {
        guard let data = UserDefaults.standard.data(forKey: configurationsKey) else {
            // No saved configurations yet - this is normal
            savedConfigurationsCount = 0
            return
        }
        
        do {
            let configurations = try JSONDecoder().decode([HotkeyConfiguration].self, from: data)
            configurationCache.removeAll()
            for config in configurations {
                configurationCache[config.action] = config
            }
            
            savedConfigurationsCount = configurations.count
        } catch {
            throw HotkeyPersistenceError.loadFailed(error)
        }
    }
    
    private func persistToStorage() async throws {
        let configurations = Array(configurationCache.values)
        
        // Enforce maximum saved configurations limit
        let limitedConfigurations = Array(configurations.prefix(configuration.maxSavedConfigurations))
        
        do {
            let data = try JSONEncoder().encode(limitedConfigurations)
            UserDefaults.standard.set(data, forKey: configurationsKey)
            
            // Create backup if enabled
            if configuration.enableBackup {
                try await createBackup()
            }
        } catch {
            throw HotkeyPersistenceError.persistFailed(error)
        }
    }
    
    private func setupAutoSaveTimer() {
        autoSaveTimer = Timer.scheduledTimer(withTimeInterval: configuration.autoSaveInterval, repeats: true) { [weak self] _ in
            Task {
                try? await self?.persistToStorage()
            }
        }
    }
    
    // Note: no deinit due to concurrency restrictions on non-Sendable Timer from nonisolated deinit
}

// MARK: - Supporting Types

/// Statistics about hotkey persistence
public struct HotkeyPersistenceStatistics {
    public let totalConfigurations: Int
    public let enabledConfigurations: Int
    public let disabledConfigurations: Int
    public let actionTypes: Set<HotkeyAction>
    public let averageConfigurationsPerAction: Double
    public let lastSaved: Date?
    public let oldestConfiguration: Date?
}

/// Errors that can occur in hotkey persistence
public enum HotkeyPersistenceError: Error, LocalizedError {
    case managerNotInitialized
    case initializationFailed(Error)
    case saveFailed(Error)
    case loadFailed(Error)
    case persistFailed(Error)
    case backupFailed(Error)
    case restoreFailed(Error)
    case noBackupFound
    
    public var errorDescription: String? {
        switch self {
        case .managerNotInitialized:
            return "Hotkey persistence manager is not initialized"
        case .initializationFailed(let error):
            return "Initialization failed: \(error.localizedDescription)"
        case .saveFailed(let error):
            return "Save operation failed: \(error.localizedDescription)"
        case .loadFailed(let error):
            return "Load operation failed: \(error.localizedDescription)"
        case .persistFailed(let error):
            return "Persist operation failed: \(error.localizedDescription)"
        case .backupFailed(let error):
            return "Backup operation failed: \(error.localizedDescription)"
        case .restoreFailed(let error):
            return "Restore operation failed: \(error.localizedDescription)"
        case .noBackupFound:
            return "No backup configuration found"
        }
    }
}
