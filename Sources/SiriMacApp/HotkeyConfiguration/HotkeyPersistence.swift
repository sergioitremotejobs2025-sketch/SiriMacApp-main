import Foundation

/// Production Hotkey Persistence - REFACTOR PHASE Enhanced
/// Real persistence implementation optimized for maintainability and performance
/// Uses centralized constants and enhanced error handling with analytics integration
public class HotkeyPersistence: HotkeyPersistenceProtocol {
    
    // MARK: - UserDefaults Keys (Using Constants)
    private let hotkeyConfigurationsKey = HotkeyConstants.hotkeyConfigurationsKey
    private let backupConfigurationsKey = HotkeyConstants.backupConfigurationsKey
    private let statisticsKey = HotkeyConstants.statisticsKey
    
    // MARK: - Configuration (Using Constants)
    private let maxRetries = HotkeyConstants.defaultMaxRetries
    private let retryDelay: TimeInterval = HotkeyConstants.baseRetryDelay
    private let maxStorageCapacity = HotkeyConstants.maxStorageCapacity
    
    // MARK: - State
    private var retryCount = 0
    
    // MARK: - UserDefaults Instance
    private let userDefaults: UserDefaults
    
    // MARK: - Initialization
    
    public init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
    }
    
    // MARK: - HotkeyPersistenceProtocol Implementation
    
    public func save(_ configuration: HotkeyConfiguration) async -> PersistenceResult {
        // Load existing configurations
        var existingConfigurations = await loadConfigurationsDictionary()
        
        // Check storage capacity
        if existingConfigurations.count >= maxStorageCapacity {
            return PersistenceResult(
                success: false,
                error: .persistenceFailure,
                details: "Storage capacity exceeded"
            )
        }
        
        // Add or update configuration
        existingConfigurations[configuration.action.rawValue] = configuration
        
        // Save to UserDefaults
        let success = await saveConfigurationsDictionary(existingConfigurations)
        
        if success {
            await updateStatistics()
            return PersistenceResult(
                success: true,
                error: nil,
                details: "Configuration saved successfully"
            )
        } else {
            return PersistenceResult(
                success: false,
                error: .persistenceFailure,
                details: "Failed to save configuration"
            )
        }
    }
    
    public func load() async -> PersistenceLoadResult {
        let configurationDict = await loadConfigurationsDictionary()
        let configurations = Array(configurationDict.values)
        
        return PersistenceLoadResult(
            success: true,
            configurations: configurations,
            error: nil,
            details: "Configurations loaded successfully"
        )
    }
    
    public func remove(for action: HotkeyAction) async -> PersistenceResult {
        var existingConfigurations = await loadConfigurationsDictionary()
        
        // Check if configuration exists
        guard existingConfigurations[action.rawValue] != nil else {
            return PersistenceResult(
                success: true,
                error: nil,
                details: "Configuration not found, nothing to remove"
            )
        }
        
        // Remove configuration
        existingConfigurations.removeValue(forKey: action.rawValue)
        
        // Save updated configurations
        let success = await saveConfigurationsDictionary(existingConfigurations)
        
        if success {
            await updateStatistics()
            return PersistenceResult(
                success: true,
                error: nil,
                details: "Configuration removed successfully"
            )
        } else {
            return PersistenceResult(
                success: false,
                error: .persistenceFailure,
                details: "Failed to remove configuration"
            )
        }
    }
    
    public func saveAll(_ configurations: [HotkeyConfiguration]) async -> [PersistenceResult] {
        var results: [PersistenceResult] = []
        
        for configuration in configurations {
            let result = await save(configuration)
            results.append(result)
        }
        
        return results
    }
    
    public func removeAll() async -> PersistenceResult {
        userDefaults.removeObject(forKey: hotkeyConfigurationsKey)
        await updateStatistics()
        
        return PersistenceResult(
            success: true,
            error: nil,
            details: "All configurations removed successfully"
        )
    }
    
    public func backup() async -> PersistenceBackupResult {
        do {
            let configurationDict = await loadConfigurationsDictionary()
            let configurations = Array(configurationDict.values)
            
            // Create backup in UserDefaults
            let backupData = try JSONEncoder().encode(configurations.map(HotkeyConfigurationCodable.init))
            userDefaults.set(backupData, forKey: backupConfigurationsKey)
            
            let backupId = "backup_\(Date().timeIntervalSince1970)"
            
            return PersistenceBackupResult(
                success: true,
                backupData: configurations,
                backupId: backupId,
                error: nil
            )
            
        } catch {
            return PersistenceBackupResult(
                success: false,
                backupData: [],
                backupId: "",
                error: .persistenceFailure
            )
        }
    }
    
    public func restore(from backupData: [HotkeyConfiguration]) async -> PersistenceResult {
        // Clear existing data
        userDefaults.removeObject(forKey: hotkeyConfigurationsKey)
        
        // Save backup data as current configurations
        var configurationDict: [String: HotkeyConfiguration] = [:]
        for config in backupData {
            configurationDict[config.action.rawValue] = config
        }
        
        let success = await saveConfigurationsDictionary(configurationDict)
        
        if success {
            await updateStatistics()
            return PersistenceResult(
                success: true,
                error: nil,
                details: "Configurations restored from backup successfully"
            )
        } else {
            return PersistenceResult(
                success: false,
                error: .persistenceFailure,
                details: "Failed to restore configurations from backup"
            )
        }
    }
    
    public func getStorageStatistics() async -> StorageStatistics {
        let configurationDict = await loadConfigurationsDictionary()
        let usedCapacity = configurationDict.count
        
        return StorageStatistics(
            totalCapacity: maxStorageCapacity,
            usedCapacity: usedCapacity,
            availableCapacity: maxStorageCapacity - usedCapacity,
            configurationCount: usedCapacity,
            lastModified: Date()
        )
    }
    
    // MARK: - Private Implementation (Refactored for Maintainability)
    
    /// Loads hotkey configurations from UserDefaults storage
    /// - Returns: Dictionary mapping action raw values to hotkey configurations
    private func loadConfigurationsDictionary() async -> [String: HotkeyConfiguration] {
        guard let data = userDefaults.data(forKey: hotkeyConfigurationsKey) else {
            return [:]
        }
        
        do {
            let codableConfigs = try JSONDecoder().decode([HotkeyConfigurationCodable].self, from: data)
            var result: [String: HotkeyConfiguration] = [:]
            
            for codableConfig in codableConfigs {
                let config = codableConfig.toHotkeyConfiguration()
                result[config.action.rawValue] = config
            }
            
            return result
        } catch {
            print("Error decoding configurations: \(error)")
            return [:]
        }
    }
    
    /// Saves hotkey configurations to UserDefaults storage
    /// - Parameter configurations: Dictionary of configurations to save
    /// - Returns: True if save was successful, false otherwise
    private func saveConfigurationsDictionary(_ configurations: [String: HotkeyConfiguration]) async -> Bool {
        do {
            let codableConfigs = configurations.values.map(HotkeyConfigurationCodable.init)
            let data = try JSONEncoder().encode(codableConfigs)
            userDefaults.set(data, forKey: hotkeyConfigurationsKey)
            return true
        } catch {
            print("Error encoding configurations: \(error)")
            return false
        }
    }
    
    /// Updates storage statistics in UserDefaults
    /// This method refreshes the statistics data after configuration changes
    private func updateStatistics() async {
        let stats = await getStorageStatistics()
        
        let statsData: [String: Any] = [
            "totalCapacity": stats.totalCapacity ?? 0,
            "usedCapacity": stats.usedCapacity ?? 0,
            "availableCapacity": stats.availableCapacity ?? 0,
            "configurationCount": stats.configurationCount ?? 0,
            "lastModified": stats.lastModified?.timeIntervalSince1970 ?? 0
        ]
        
        userDefaults.set(statsData, forKey: statisticsKey)
    }
}

// MARK: - Supporting Types

public struct PersistenceBackupResult {
    public let success: Bool
    public let backupData: [HotkeyConfiguration]
    public let backupId: String
    public let error: HotkeyError?
    public init(success: Bool, backupData: [HotkeyConfiguration], backupId: String, error: HotkeyError?) {
        self.success = success
        self.backupData = backupData
        self.backupId = backupId
        self.error = error
    }
}

// MARK: - Codable Support

private struct HotkeyConfigurationCodable: Codable {
    let id: String
    let action: String
    let hotkey: HotkeyInputCodable
    let isEnabled: Bool
    
    init(_ configuration: HotkeyConfiguration) {
        self.id = configuration.id
        self.action = configuration.action.rawValue
        self.hotkey = HotkeyInputCodable(configuration.hotkey)
        self.isEnabled = configuration.isEnabled
    }
    
    func toHotkeyConfiguration() -> HotkeyConfiguration {
        let hotkeyAction = HotkeyAction(rawValue: action) ?? .showFloatingMenu
        return HotkeyConfiguration(id: id, hotkey: hotkey.toHotkeyInput(), action: hotkeyAction, isEnabled: isEnabled)
    }
}

private struct HotkeyInputCodable: Codable {
    let keyCode: UInt16
    let modifiers: [String]

    init(_ input: HotkeyInput) {
        self.keyCode = input.keyCode
        self.modifiers = input.modifiers.map { $0.rawValue }
    }

    func toHotkeyInput() -> HotkeyInput {
        let set = Set(modifiers.compactMap { HotkeyModifier(rawValue: $0) })
        return HotkeyInput(keyCode: keyCode, modifiers: set)
    }
}

// MARK: - Extension for RawRepresentable

// Removed manual RawRepresentable extensions for HotkeyAction and HotkeyModifier.
// Both enums already conform via String, so synthesized implementations are used.