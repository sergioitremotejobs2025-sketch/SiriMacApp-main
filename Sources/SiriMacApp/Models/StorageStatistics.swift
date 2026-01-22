// Shared model for storage statistics
import Foundation

public struct StorageStatistics: @unchecked Sendable {
    public let totalCapacity: Int?
    public let usedCapacity: Int?
    public let availableCapacity: Int?
    public let configurationCount: Int?
    public let totalFiles: Int?
    public let totalSize: Int?
    public let lastModified: Date?
    public let oldestFile: Date?
    public let newestFile: Date?
    
    public init(
        totalCapacity: Int? = nil,
        usedCapacity: Int? = nil,
        availableCapacity: Int? = nil,
        configurationCount: Int? = nil,
        totalFiles: Int? = nil,
        totalSize: Int? = nil,
        lastModified: Date? = nil,
        oldestFile: Date? = nil,
        newestFile: Date? = nil
    ) {
        self.totalCapacity = totalCapacity
        self.usedCapacity = usedCapacity
        self.availableCapacity = availableCapacity
        self.configurationCount = configurationCount
        self.totalFiles = totalFiles
        self.totalSize = totalSize
        self.lastModified = lastModified
        self.oldestFile = oldestFile
        self.newestFile = newestFile
    }
}

public extension StorageStatistics {
    static func empty() -> StorageStatistics {
        return StorageStatistics(
            totalCapacity: nil,
            usedCapacity: nil,
            availableCapacity: nil,
            configurationCount: nil,
            totalFiles: nil,
            totalSize: nil,
            lastModified: nil,
            oldestFile: nil,
            newestFile: nil
        )
    }
} 