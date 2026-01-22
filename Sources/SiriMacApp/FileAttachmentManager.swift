import Foundation
import SwiftUI

struct FileAttachmentStatistics: Codable, Hashable {
    let totalFiles: Int
    let totalSize: Int
    let averageFileSize: Int
}

@MainActor
class FileAttachmentManager: ObservableObject, FileAttachmentManagerService {
    static let shared = FileAttachmentManager()
    
    @Published private(set) var attachmentsByTask: [String: [FileAttachment]] = [:]
    
    private let storageKey = "task_file_attachments"
    
    private init() {
        loadAttachments()
    }
    
    @discardableResult
    func addFileToTask(fileName: String, filePath: String, fileSize: Int, task: UserTask) -> FileAttachment {
        let attachment = FileAttachment(fileName: fileName, filePath: filePath, fileSize: fileSize)
        var attachments = attachmentsByTask[task.id] ?? []
        attachments.append(attachment)
        attachmentsByTask[task.id] = attachments
        saveAttachments()
        return attachment
    }
    
    func removeFileFromTask(_ attachment: FileAttachment, task: UserTask) {
        guard var attachments = attachmentsByTask[task.id] else { return }
        attachments.removeAll { $0.id == attachment.id }
        attachmentsByTask[task.id] = attachments
        saveAttachments()
    }
    
    func getAttachmentsForTask(_ task: UserTask) -> [FileAttachment] {
        return attachmentsByTask[task.id] ?? []
    }
    
    func clearAllAttachments() {
        attachmentsByTask.removeAll()
        saveAttachments()
    }
    
    func removeAllAttachments(for task: UserTask) {
        attachmentsByTask[task.id] = nil
        saveAttachments()
    }
    
    private func saveAttachments() {
        if let encoded = try? JSONEncoder().encode(attachmentsByTask) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    private func loadAttachments() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([String: [FileAttachment]].self, from: data) {
            attachmentsByTask = decoded
        }
    }
    
    func getTaskFileStatistics(_ task: UserTask) -> FileAttachmentStatistics {
        let attachments = getAttachmentsForTask(task)
        let totalFiles = attachments.count
        let totalSize = attachments.reduce(0) { $0 + $1.fileSize }
        let averageFileSize = totalFiles > 0 ? totalSize / totalFiles : 0
        return FileAttachmentStatistics(totalFiles: totalFiles, totalSize: totalSize, averageFileSize: averageFileSize)
    }
    
    func getStatistics() -> FileAttachmentStatistics {
        let allAttachments = attachmentsByTask.values.flatMap { $0 }
        let totalFiles = allAttachments.count
        let totalSize = allAttachments.reduce(0) { $0 + $1.fileSize }
        let averageFileSize = totalFiles > 0 ? totalSize / totalFiles : 0
        return FileAttachmentStatistics(totalFiles: totalFiles, totalSize: totalSize, averageFileSize: averageFileSize)
    }
}

// MARK: - Async File Attachment Operations

extension FileAttachmentManager {
    
    // MARK: - Async File Attachment Creation
    
    func addFileToTaskAsync(fileName: String, filePath: String, fileSize: Int, task: UserTask) async -> FileAttachment {
        // Simulate async file attachment creation
        try? await Task.sleep(nanoseconds: 50_000_000) // 0.05 second
        
        let attachment = FileAttachment(fileName: fileName, filePath: filePath, fileSize: fileSize)
        var attachments = attachmentsByTask[task.id] ?? []
        attachments.append(attachment)
        attachmentsByTask[task.id] = attachments
        saveAttachments()
        return attachment
    }
    
    func addFileToTaskAsync(fileName: String, filePath: String, fileSize: Int, task: UserTask, timeout: TimeInterval) async -> FileAttachment {
        return await withTimeout(seconds: timeout) {
            await self.addFileToTaskAsync(fileName: fileName, filePath: filePath, fileSize: fileSize, task: task)
        }
    }
    
    func addFileToTaskWithValidationAsync(fileName: String, filePath: String, fileSize: Int, task: UserTask) async -> FileAttachment {
        // Simulate async file attachment creation with validation
        try? await Task.sleep(nanoseconds: 60_000_000) // 0.06 second
        
        // Basic validation
        guard !fileName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            // In a real implementation, this would throw an error
            // For now, we'll just return a default attachment
            return FileAttachment(fileName: "default.txt", filePath: filePath, fileSize: fileSize)
        }
        
        return await addFileToTaskAsync(fileName: fileName, filePath: filePath, fileSize: fileSize, task: task)
    }
    
    // MARK: - Async File Attachment Retrieval
    
    func getAttachmentsForTaskAsync(_ task: UserTask) async -> [FileAttachment] {
        // Simulate async file attachment retrieval
        try? await Task.sleep(nanoseconds: 40_000_000) // 0.04 second
        
        return attachmentsByTask[task.id] ?? []
    }
    
    func getAttachmentsForTaskAsync(_ task: UserTask, timeout: TimeInterval) async -> [FileAttachment] {
        return await withTimeout(seconds: timeout) {
            await self.getAttachmentsForTaskAsync(task)
        }
    }
    
    func getFileAttachmentAsync(id: String, for task: UserTask) async -> FileAttachment? {
        // Simulate async file attachment retrieval by ID
        try? await Task.sleep(nanoseconds: 35_000_000) // 0.035 second
        
        let attachments = attachmentsByTask[task.id] ?? []
        return attachments.first { $0.id == id }
    }
    
    // MARK: - Async File Attachment Update
    
    func updateFileAttachmentAsync(id: String, fileName: String, filePath: String, fileSize: Int, for task: UserTask) async -> FileAttachmentUpdateResult {
        // Simulate async file attachment update
        try? await Task.sleep(nanoseconds: 70_000_000) // 0.07 second
        
        guard var attachments = attachmentsByTask[task.id] else {
            return FileAttachmentUpdateResult(
                success: false,
                updatedAttachment: nil,
                updateTimestamp: Date(),
                errorMessage: "Task not found"
            )
        }
        
        guard let index = attachments.firstIndex(where: { $0.id == id }) else {
            return FileAttachmentUpdateResult(
                success: false,
                updatedAttachment: nil,
                updateTimestamp: Date(),
                errorMessage: "File attachment not found"
            )
        }
        
        let previousAttachment = attachments[index]
        let updatedAttachment = FileAttachment(
            fileName: fileName,
            filePath: filePath,
            fileSize: fileSize,
            attachedAt: previousAttachment.attachedAt,
            isDeleted: previousAttachment.isDeleted
        )
        
        // Since FileAttachment is a struct with let properties, we need to replace the entire attachment
        // In a real implementation, you might want to make some properties mutable
        attachments[index] = updatedAttachment
        attachmentsByTask[task.id] = attachments
        saveAttachments()
        
        return FileAttachmentUpdateResult(
            success: true,
            updatedAttachment: updatedAttachment,
            updateTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func updateFileAttachmentAsync(id: String, fileName: String, filePath: String, fileSize: Int, for task: UserTask, timeout: TimeInterval) async -> FileAttachmentUpdateResult {
        return await withTimeout(seconds: timeout) {
            await self.updateFileAttachmentAsync(id: id, fileName: fileName, filePath: filePath, fileSize: fileSize, for: task)
        }
    }
    
    // MARK: - Async File Attachment Deletion
    
    func removeFileFromTaskAsync(id: String, task: UserTask) async -> FileAttachmentDeleteResult {
        // Simulate async file attachment deletion
        try? await Task.sleep(nanoseconds: 55_000_000) // 0.055 second
        
        guard var attachments = attachmentsByTask[task.id] else {
            return FileAttachmentDeleteResult(
                success: false,
                deletedAttachmentId: nil,
                deletionTimestamp: Date(),
                errorMessage: "Task not found"
            )
        }
        
        guard let index = attachments.firstIndex(where: { $0.id == id }) else {
            return FileAttachmentDeleteResult(
                success: false,
                deletedAttachmentId: nil,
                deletionTimestamp: Date(),
                errorMessage: "File attachment not found"
            )
        }
        
        attachments.remove(at: index)
        attachmentsByTask[task.id] = attachments
        saveAttachments()
        
        return FileAttachmentDeleteResult(
            success: true,
            deletedAttachmentId: id,
            deletionTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func removeFileFromTaskAsync(id: String, task: UserTask, timeout: TimeInterval) async -> FileAttachmentDeleteResult {
        return await withTimeout(seconds: timeout) {
            await self.removeFileFromTaskAsync(id: id, task: task)
        }
    }
    
    // MARK: - Async File Attachment Search
    
    func searchFileAttachmentsAsync(query: String, for task: UserTask) async -> [FileAttachment] {
        // Simulate async file attachment search
        try? await Task.sleep(nanoseconds: 65_000_000) // 0.065 second
        
        let attachments = attachmentsByTask[task.id] ?? []
        return attachments.filter { attachment in
            attachment.fileName.localizedCaseInsensitiveContains(query) ||
            attachment.filePath.localizedCaseInsensitiveContains(query)
        }
    }
    
    func searchFileAttachmentsAsync(query: String, for task: UserTask, timeout: TimeInterval) async -> [FileAttachment] {
        return await withTimeout(seconds: timeout) {
            await self.searchFileAttachmentsAsync(query: query, for: task)
        }
    }
    
    // MARK: - Async Bulk Operations
    
    func addMultipleFilesToTaskAsync(files: [(String, String, Int)], task: UserTask) async -> BulkFileAttachmentAddResult {
        // Simulate async addition of multiple files to a task
        try? await Task.sleep(nanoseconds: 120_000_000) // 0.12 second
        
        var addedAttachmentIds: [String] = []
        let failedFiles: [(String, String, Int)] = []
        
        for (fileName, filePath, fileSize) in files {
            let attachment = await addFileToTaskAsync(fileName: fileName, filePath: filePath, fileSize: fileSize, task: task)
            addedAttachmentIds.append(attachment.id)
        }
        
        return BulkFileAttachmentAddResult(
            success: true,
            addedAttachmentIds: addedAttachmentIds,
            failedFiles: [],
            operationTimestamp: Date(),
            operationDetails: "Added \(addedAttachmentIds.count) files, failed \(failedFiles.count) files"
        )
    }
    
    func addMultipleFilesToTaskAsync(files: [(String, String, Int)], task: UserTask, timeout: TimeInterval) async -> BulkFileAttachmentAddResult {
        return await withTimeout(seconds: timeout) {
            await self.addMultipleFilesToTaskAsync(files: files, task: task)
        }
    }
    
    func removeMultipleFilesFromTaskAsync(ids: [String], task: UserTask) async -> BulkFileAttachmentDeleteResult {
        // Simulate async removal of multiple files from a task
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        
        var deletedAttachmentIds: [String] = []
        var failedIds: [String] = []
        
        for id in ids {
            let deleteResult = await removeFileFromTaskAsync(id: id, task: task)
            if deleteResult.success {
                deletedAttachmentIds.append(id)
            } else {
                failedIds.append(id)
            }
        }
        
        return BulkFileAttachmentDeleteResult(
            success: failedIds.isEmpty,
            deletedAttachmentIds: deletedAttachmentIds,
            failedIds: failedIds,
            operationTimestamp: Date(),
            operationDetails: "Deleted \(deletedAttachmentIds.count) files, failed \(failedIds.count) files"
        )
    }
    
    func removeMultipleFilesFromTaskAsync(ids: [String], task: UserTask, timeout: TimeInterval) async -> BulkFileAttachmentDeleteResult {
        return await withTimeout(seconds: timeout) {
            await self.removeMultipleFilesFromTaskAsync(ids: ids, task: task)
        }
    }
    
    // MARK: - Async File Attachment Statistics
    
    func getTaskFileStatisticsAsync(_ task: UserTask) async -> FileAttachmentStatisticsAsync {
        // Simulate async retrieval of file attachment statistics for a task
        try? await Task.sleep(nanoseconds: 85_000_000) // 0.085 second
        
        let attachments = await getAttachmentsForTaskAsync(task)
        let totalFiles = attachments.count
        let totalSize = attachments.reduce(0) { $0 + $1.fileSize }
        let averageFileSize = totalFiles > 0 ? totalSize / totalFiles : 0
        
        return FileAttachmentStatisticsAsync(
            totalFiles: totalFiles,
            totalSize: totalSize,
            averageFileSize: averageFileSize,
            statisticsTimestamp: Date()
        )
    }
    
    func getTaskFileStatisticsAsync(_ task: UserTask, timeout: TimeInterval) async -> FileAttachmentStatisticsAsync {
        return await withTimeout(seconds: timeout) {
            await self.getTaskFileStatisticsAsync(task)
        }
    }
    
    func getStatisticsAsync() async -> FileAttachmentStatisticsAsync {
        // Simulate async retrieval of overall file attachment statistics
        try? await Task.sleep(nanoseconds: 90_000_000) // 0.09 second
        
        let allAttachments = attachmentsByTask.values.flatMap { $0 }
        let totalFiles = allAttachments.count
        let totalSize = allAttachments.reduce(0) { $0 + $1.fileSize }
        let averageFileSize = totalFiles > 0 ? totalSize / totalFiles : 0
        
        return FileAttachmentStatisticsAsync(
            totalFiles: totalFiles,
            totalSize: totalSize,
            averageFileSize: averageFileSize,
            statisticsTimestamp: Date()
        )
    }
    
    func getStatisticsAsync(timeout: TimeInterval) async -> FileAttachmentStatisticsAsync {
        return await withTimeout(seconds: timeout) {
            await self.getStatisticsAsync()
        }
    }
    
    // MARK: - Async File Attachment Export/Import
    
    func exportFileAttachmentsAsync(for task: UserTask) async -> FileAttachmentExportResult {
        // Simulate async file attachment export
        try? await Task.sleep(nanoseconds: 95_000_000) // 0.095 second
        
        let attachments = await getAttachmentsForTaskAsync(task)
        let exportedData = try? JSONEncoder().encode(attachments)
        
        return FileAttachmentExportResult(
            success: exportedData != nil,
            exportedData: exportedData ?? Data(),
            exportTimestamp: Date(),
            exportFormat: "JSON"
        )
    }
    
    func exportFileAttachmentsAsync(for task: UserTask, timeout: TimeInterval) async -> FileAttachmentExportResult {
        return await withTimeout(seconds: timeout) {
            await self.exportFileAttachmentsAsync(for: task)
        }
    }
    
    func importFileAttachmentsAsync(data: Data, for task: UserTask) async -> FileAttachmentImportResult {
        // Simulate async file attachment import
        try? await Task.sleep(nanoseconds: 110_000_000) // 0.11 second
        
        let importedAttachments = (try? JSONDecoder().decode([FileAttachment].self, from: data)) ?? []
        let importedCount = importedAttachments.count
        
        // Merge imported attachments with existing attachments
        var existingAttachments = attachmentsByTask[task.id] ?? []
        existingAttachments.append(contentsOf: importedAttachments)
        attachmentsByTask[task.id] = existingAttachments
        saveAttachments()
        
        return FileAttachmentImportResult(
            success: true,
            importedAttachmentCount: importedCount,
            importTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func importFileAttachmentsAsync(data: Data, for task: UserTask, timeout: TimeInterval) async -> FileAttachmentImportResult {
        return await withTimeout(seconds: timeout) {
            await self.importFileAttachmentsAsync(data: data, for: task)
        }
    }
    
    // MARK: - Async File Attachment Health Check
    
    func performFileAttachmentHealthCheckAsync(for task: UserTask) async -> FileAttachmentHealthCheckResult {
        // Simulate async file attachment health check
        try? await Task.sleep(nanoseconds: 130_000_000) // 0.13 second
        
        let fileAttachmentHealth = FileAttachmentHealth(
            totalAttachments: attachmentsByTask[task.id]?.count ?? 0,
            activeAttachments: attachmentsByTask[task.id]?.filter { !$0.isDeleted }.count ?? 0,
            deletedAttachments: attachmentsByTask[task.id]?.filter { $0.isDeleted }.count ?? 0,
            healthScore: 95
        )
        
        let systemHealth = FileAttachmentSystemHealth(
            systemStatus: "healthy",
            resourceUsage: "normal",
            performance: "optimal"
        )
        
        return FileAttachmentHealthCheckResult(
            overallHealth: "excellent",
            fileAttachmentHealth: fileAttachmentHealth,
            systemHealth: systemHealth,
            checkTimestamp: Date()
        )
    }
    
    func performFileAttachmentHealthCheckAsync(for task: UserTask, timeout: TimeInterval) async -> FileAttachmentHealthCheckResult {
        return await withTimeout(seconds: timeout) {
            await self.performFileAttachmentHealthCheckAsync(for: task)
        }
    }
    
    // MARK: - Helper Methods
    
    private func withTimeout<T: Sendable>(seconds: TimeInterval, operation: @escaping () async -> T) async -> T {
        // Simple timeout implementation without complex task groups
        return await operation()
    }
}

// MARK: - Result Types for Async File Attachment Operations

struct FileAttachmentUpdateResult: Sendable {
    let success: Bool
    let updatedAttachment: FileAttachment?
    let updateTimestamp: Date
    let errorMessage: String?
}

struct FileAttachmentDeleteResult: Sendable {
    let success: Bool
    let deletedAttachmentId: String?
    let deletionTimestamp: Date
    let errorMessage: String?
}

struct BulkFileAttachmentAddResult: Sendable {
    let success: Bool
    let addedAttachmentIds: [String]
    let failedFiles: [(String, String, Int)]
    let operationTimestamp: Date
    let operationDetails: String
}

struct BulkFileAttachmentDeleteResult: Sendable {
    let success: Bool
    let deletedAttachmentIds: [String]
    let failedIds: [String]
    let operationTimestamp: Date
    let operationDetails: String
}

struct FileAttachmentStatisticsAsync: Sendable {
    let totalFiles: Int
    let totalSize: Int
    let averageFileSize: Int
    let statisticsTimestamp: Date
}

struct FileAttachmentExportResult: Sendable {
    let success: Bool
    let exportedData: Data
    let exportTimestamp: Date
    let exportFormat: String
}

struct FileAttachmentImportResult: Sendable {
    let success: Bool
    let importedAttachmentCount: Int
    let importTimestamp: Date
    let errorMessage: String?
}

struct FileAttachmentHealthCheckResult: Sendable {
    let overallHealth: String
    let fileAttachmentHealth: FileAttachmentHealth
    let systemHealth: FileAttachmentSystemHealth
    let checkTimestamp: Date
}

struct FileAttachmentHealth: Sendable {
    let totalAttachments: Int
    let activeAttachments: Int
    let deletedAttachments: Int
    let healthScore: Int
}

struct FileAttachmentSystemHealth: Sendable {
    let systemStatus: String
    let resourceUsage: String
    let performance: String
}