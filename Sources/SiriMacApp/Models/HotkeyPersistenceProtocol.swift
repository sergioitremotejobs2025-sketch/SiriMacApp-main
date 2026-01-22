import Foundation

/// Protocol for hotkey persistence operations
public protocol HotkeyPersistenceProtocol {
    func save(_ configuration: HotkeyConfiguration) async -> PersistenceResult
    func load() async -> PersistenceLoadResult
    func remove(for action: HotkeyAction) async -> PersistenceResult
    func saveAll(_ configurations: [HotkeyConfiguration]) async -> [PersistenceResult]
    func removeAll() async -> PersistenceResult
    func backup() async -> PersistenceBackupResult
    func restore(from backupData: [HotkeyConfiguration]) async -> PersistenceResult
} 