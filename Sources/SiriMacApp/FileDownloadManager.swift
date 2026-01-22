import Foundation
import SwiftUI

// MARK: - FileDownloadResult Model

struct FileDownloadResult: Codable, Hashable {
    let isSuccess: Bool
    let fileName: String
    let fileSize: Int
    let downloadPath: String?
    let error: FileDownloadError?
    let downloadedAt: Date
    let isDeleted: Bool
    
    init(isSuccess: Bool, fileName: String, fileSize: Int, downloadPath: String? = nil, error: FileDownloadError? = nil, downloadedAt: Date = Date(), isDeleted: Bool = false) {
        self.isSuccess = isSuccess
        self.fileName = fileName
        self.fileSize = fileSize
        self.downloadPath = downloadPath
        self.error = error
        self.downloadedAt = downloadedAt
        self.isDeleted = isDeleted
    }
}

// MARK: - FileDownloadError Enum

enum FileDownloadError: Error, LocalizedError, Codable {
    case fileNotFound
    case attachmentDeleted
    case invalidFilePath
    case permissionDenied
    case insufficientDiskSpace
    case networkError
    case unknownError
    
    var errorDescription: String? {
        switch self {
        case .fileNotFound:
            return "File not found at the specified path"
        case .attachmentDeleted:
            return "File attachment has been deleted"
        case .invalidFilePath:
            return "Invalid file path provided"
        case .permissionDenied:
            return "Permission denied to access the file"
        case .insufficientDiskSpace:
            return "Insufficient disk space to download the file"
        case .networkError:
            return "Network error occurred during download"
        case .unknownError:
            return "An unknown error occurred during download"
        }
    }
}

// MARK: - FileDownloadStatistics Model

struct FileDownloadStatistics: Codable, Hashable {
    let totalDownloads: Int
    let totalSizeDownloaded: Int
    let averageFileSize: Int
    let successfulDownloads: Int
    let failedDownloads: Int
    
    init(totalDownloads: Int, totalSizeDownloaded: Int, averageFileSize: Int, successfulDownloads: Int, failedDownloads: Int) {
        self.totalDownloads = totalDownloads
        self.totalSizeDownloaded = totalSizeDownloaded
        self.averageFileSize = averageFileSize
        self.successfulDownloads = successfulDownloads
        self.failedDownloads = failedDownloads
    }
}

// MARK: - FileDownloadManager

@MainActor
class FileDownloadManager: ObservableObject {
    static let shared = FileDownloadManager()
    
    @Published private(set) var downloadHistoryByTask: [String: [FileDownloadResult]] = [:]
    
    private let storageKey = "task_file_downloads"
    private let downloadsDirectory = "TaskDownloads"
    
    private init() {
        loadDownloadHistory()
    }
    
    // MARK: - Public Methods
    
    func downloadFile(_ attachment: FileAttachment, for task: UserTask, progressHandler: (@Sendable (Double) -> Void)? = nil) async throws -> FileDownloadResult {
        // Validate attachment
        guard !attachment.isDeleted else {
            let result = FileDownloadResult(
                isSuccess: false,
                fileName: attachment.fileName,
                fileSize: attachment.fileSize,
                error: .attachmentDeleted,
                isDeleted: true
            )
            addToDownloadHistory(result, for: task)
            throw FileDownloadError.attachmentDeleted
        }
        
        guard !attachment.filePath.isEmpty else {
            let result = FileDownloadResult(
                isSuccess: false,
                fileName: attachment.fileName,
                fileSize: attachment.fileSize,
                error: .invalidFilePath
            )
            addToDownloadHistory(result, for: task)
            throw FileDownloadError.invalidFilePath
        }
        
        // Check if file exists
        guard FileManager.default.fileExists(atPath: attachment.filePath) else {
            let result = FileDownloadResult(
                isSuccess: false,
                fileName: attachment.fileName,
                fileSize: attachment.fileSize,
                error: .fileNotFound
            )
            addToDownloadHistory(result, for: task)
            throw FileDownloadError.fileNotFound
        }
        
        // Create download path
        let downloadPath = createDownloadPath(for: attachment, task: task)
        
        do {
            // Check available disk space
            try checkDiskSpace(for: attachment.fileSize, at: downloadPath)
            
            // Copy file to download location
            try await copyFile(from: attachment.filePath, to: downloadPath, progressHandler: progressHandler)
            
            // Create successful result
            let result = FileDownloadResult(
                isSuccess: true,
                fileName: attachment.fileName,
                fileSize: attachment.fileSize,
                downloadPath: downloadPath
            )
            
            addToDownloadHistory(result, for: task)
            return result
            
        } catch {
            let downloadError: FileDownloadError
            if error is FileDownloadError {
                downloadError = error as! FileDownloadError
            } else {
                downloadError = .unknownError
            }
            
            let result = FileDownloadResult(
                isSuccess: false,
                fileName: attachment.fileName,
                fileSize: attachment.fileSize,
                error: downloadError
            )
            
            addToDownloadHistory(result, for: task)
            throw downloadError
        }
    }
    
    func downloadAllFiles(for task: UserTask, progressHandler: (@Sendable (Double) -> Void)? = nil) async throws -> [FileDownloadResult] {
        let attachments = FileAttachmentManager.shared.getAttachmentsForTask(task)
        var results: [FileDownloadResult] = []
        
        for attachment in attachments {
            do {
                let result = try await downloadFile(attachment, for: task, progressHandler: progressHandler)
                results.append(result)
            } catch {
                // Error is already handled in downloadFile method
                // We continue with other files
            }
        }
        
        return results
    }
    
    func getDownloadHistory(for task: UserTask) -> [FileDownloadResult] {
        return downloadHistoryByTask[task.id] ?? []
    }
    
    func getDownloadStatistics(for task: UserTask) -> FileDownloadStatistics {
        let history = getDownloadHistory(for: task)
        let totalDownloads = history.count
        let successfulDownloads = history.filter { $0.isSuccess }.count
        let failedDownloads = totalDownloads - successfulDownloads
        let totalSizeDownloaded = history.filter { $0.isSuccess }.reduce(0) { $0 + $1.fileSize }
        let averageFileSize = successfulDownloads > 0 ? totalSizeDownloaded / successfulDownloads : 0
        
        return FileDownloadStatistics(
            totalDownloads: totalDownloads,
            totalSizeDownloaded: totalSizeDownloaded,
            averageFileSize: averageFileSize,
            successfulDownloads: successfulDownloads,
            failedDownloads: failedDownloads
        )
    }
    
    func clearDownloadHistory(for task: UserTask) {
        downloadHistoryByTask[task.id] = nil
        saveDownloadHistory()
    }
    
    func clearAllDownloads() {
        downloadHistoryByTask.removeAll()
        saveDownloadHistory()
    }
    
    // MARK: - Private Methods
    
    private func createDownloadPath(for attachment: FileAttachment, task: UserTask) -> String {
        let downloadsURL = getDownloadsDirectory()
        
        // Create unique filename to avoid conflicts
        let fileName = attachment.fileName
        let fileExtension = (fileName as NSString).pathExtension
        let baseName = (fileName as NSString).deletingPathExtension
        let uniqueFileName = "\(baseName)_\(Date().timeIntervalSince1970).\(fileExtension)"
        
        return downloadsURL.appendingPathComponent(uniqueFileName).path
    }
    
    private func getDownloadsDirectory() -> URL {
        let documentsPath = FileManager.default.urls(for: .downloadsDirectory, in: .userDomainMask).first!
        return documentsPath
    }
    
    private func checkDiskSpace(for fileSize: Int, at path: String) throws {
        let fileURL = URL(fileURLWithPath: path)
        let volumeURL = fileURL.deletingLastPathComponent()
        
        do {
            let values = try volumeURL.resourceValues(forKeys: [.volumeAvailableCapacityKey])
            let availableSpace = values.volumeAvailableCapacity ?? 0
            
            if availableSpace < fileSize {
                throw FileDownloadError.insufficientDiskSpace
            }
        } catch {
            throw FileDownloadError.unknownError
        }
    }
    
    private func copyFile(from sourcePath: String, to destinationPath: String, progressHandler: (@Sendable (Double) -> Void)? = nil) async throws {
        let sourceURL = URL(fileURLWithPath: sourcePath)
        let destinationURL = URL(fileURLWithPath: destinationPath)
        
        do {
            // Get file size for progress calculation
            let attributes = try FileManager.default.attributesOfItem(atPath: sourcePath)
            _ = attributes[.size] as? Int64 ?? 0
            
            // Copy file with progress
            try await withCheckedThrowingContinuation { continuation in
                DispatchQueue.global(qos: .userInitiated).async {
                    do {
                        // Simple file copy for now (could be enhanced with progress reporting)
                        try FileManager.default.copyItem(at: sourceURL, to: destinationURL)
                        
                        // Report completion
                        progressHandler?(1.0)
                        continuation.resume()
                    } catch {
                        continuation.resume(throwing: error)
                    }
                }
            }
        } catch {
            throw FileDownloadError.unknownError
        }
    }
    
    private func addToDownloadHistory(_ result: FileDownloadResult, for task: UserTask) {
        var history = downloadHistoryByTask[task.id] ?? []
        history.append(result)
        downloadHistoryByTask[task.id] = history
        saveDownloadHistory()
    }
    
    private func saveDownloadHistory() {
        if let encoded = try? JSONEncoder().encode(downloadHistoryByTask) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    private func loadDownloadHistory() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([String: [FileDownloadResult]].self, from: data) {
            downloadHistoryByTask = decoded
        }
    }
} 