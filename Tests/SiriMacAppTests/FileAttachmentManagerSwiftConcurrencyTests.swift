import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class FileAttachmentManagerSwiftConcurrencyTests: XCTestCase {
    
    var fileAttachmentManager: FileAttachmentManager!
    var taskManager: TaskManager!
    
    override func setUp() async throws {
        try await super.setUp()
        fileAttachmentManager = FileAttachmentManager.shared
        taskManager = TaskManager()
    }
    
    override func tearDown() async throws {
        fileAttachmentManager = nil
        taskManager = nil
        try await super.tearDown()
    }
    
    // MARK: - Async File Attachment Creation Tests
    
    func testAddFileToTaskAsync() async throws {
        // Test that file attachments can be created asynchronously
        let task = await taskManager.createTaskAsync(title: "Test Task", description: "Test Description", priority: .medium)
        let attachment = await fileAttachmentManager.addFileToTaskAsync(
            fileName: "test_file.txt",
            filePath: "/path/to/test_file.txt",
            fileSize: 1024,
            task: task
        )
        
        XCTAssertNotNil(attachment)
        XCTAssertEqual(attachment.fileName, "test_file.txt")
        XCTAssertEqual(attachment.filePath, "/path/to/test_file.txt")
        XCTAssertEqual(attachment.fileSize, 1024)
        XCTAssertNotNil(attachment.attachedAt)
        XCTAssertNotNil(attachment.id)
        XCTAssertFalse(attachment.isDeleted)
    }
    
    func testAddFileToTaskAsyncWithTimeout() async throws {
        // Test file attachment creation with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task Timeout", description: "Test Description Timeout", priority: .medium)
        let attachment = await fileAttachmentManager.addFileToTaskAsync(
            fileName: "test_file_timeout.txt",
            filePath: "/path/to/test_file_timeout.txt",
            fileSize: 2048,
            task: task,
            timeout: 5.0
        )
        
        XCTAssertNotNil(attachment)
        XCTAssertEqual(attachment.fileName, "test_file_timeout.txt")
        XCTAssertEqual(attachment.fileSize, 2048)
    }
    
    func testAddFileToTaskWithValidationAsync() async throws {
        // Test async file attachment creation with validation
        let task = await taskManager.createTaskAsync(title: "Test Task Validation", description: "Test Description Validation", priority: .medium)
        let attachment = await fileAttachmentManager.addFileToTaskWithValidationAsync(
            fileName: "valid_file.txt",
            filePath: "/path/to/valid_file.txt",
            fileSize: 512,
            task: task
        )
        
        XCTAssertNotNil(attachment)
        XCTAssertEqual(attachment.fileName, "valid_file.txt")
        XCTAssertEqual(attachment.fileSize, 512)
    }
    
    // MARK: - Async File Attachment Retrieval Tests
    
    func testGetAttachmentsForTaskAsync() async throws {
        // Test async file attachment retrieval
        let task = await taskManager.createTaskAsync(title: "Test Task for Retrieval", description: "Test Description for Retrieval", priority: .medium)
        let attachment1 = await fileAttachmentManager.addFileToTaskAsync(fileName: "file1.txt", filePath: "/path/to/file1.txt", fileSize: 1024, task: task)
        let attachment2 = await fileAttachmentManager.addFileToTaskAsync(fileName: "file2.txt", filePath: "/path/to/file2.txt", fileSize: 2048, task: task)
        
        let attachments = await fileAttachmentManager.getAttachmentsForTaskAsync(task)
        XCTAssertNotNil(attachments)
        XCTAssertEqual(attachments.count, 2)
        XCTAssertTrue(attachments.contains { $0.id == attachment1.id })
        XCTAssertTrue(attachments.contains { $0.id == attachment2.id })
    }
    
    func testGetAttachmentsForTaskAsyncWithTimeout() async throws {
        // Test async file attachment retrieval with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Timeout Retrieval", description: "Test Description for Timeout Retrieval", priority: .medium)
        let attachments = await fileAttachmentManager.getAttachmentsForTaskAsync(task, timeout: 2.0)
        XCTAssertNotNil(attachments)
    }
    
    func testGetFileAttachmentByIdAsync() async throws {
        // Test async file attachment retrieval by ID
        let task = await taskManager.createTaskAsync(title: "Test Task for ID Retrieval", description: "Test Description for ID Retrieval", priority: .medium)
        let attachment = await fileAttachmentManager.addFileToTaskAsync(fileName: "Test File for ID", filePath: "/path/to/test_file.txt", fileSize: 1024, task: task)
        
        let retrievedAttachment = await fileAttachmentManager.getFileAttachmentAsync(id: attachment.id, for: task)
        XCTAssertNotNil(retrievedAttachment)
        XCTAssertEqual(retrievedAttachment?.id, attachment.id)
        XCTAssertEqual(retrievedAttachment?.fileName, attachment.fileName)
    }
    
    // MARK: - Async File Attachment Update Tests
    
    func testUpdateFileAttachmentAsync() async throws {
        // Test async file attachment update
        let task = await taskManager.createTaskAsync(title: "Test Task for Update", description: "Test Description for Update", priority: .medium)
        let attachment = await fileAttachmentManager.addFileToTaskAsync(
            fileName: "Original File Name",
            filePath: "/path/to/original.txt",
            fileSize: 1024,
            task: task
        )
        
        let updateResult = await fileAttachmentManager.updateFileAttachmentAsync(
            id: attachment.id,
            fileName: "Updated File Name",
            filePath: "/path/to/updated.txt",
            fileSize: 2048,
            for: task
        )
        
        XCTAssertTrue(updateResult.success)
        XCTAssertNotNil(updateResult.updatedAttachment)
        XCTAssertEqual(updateResult.updatedAttachment?.fileName, "Updated File Name")
        XCTAssertEqual(updateResult.updatedAttachment?.filePath, "/path/to/updated.txt")
        XCTAssertEqual(updateResult.updatedAttachment?.fileSize, 2048)
        XCTAssertNotNil(updateResult.updateTimestamp)
    }
    
    func testUpdateFileAttachmentAsyncWithTimeout() async throws {
        // Test async file attachment update with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Update Timeout", description: "Test Description for Update Timeout", priority: .medium)
        let attachment = await fileAttachmentManager.addFileToTaskAsync(
            fileName: "Original File Name Timeout",
            filePath: "/path/to/original_timeout.txt",
            fileSize: 1024,
            task: task
        )
        
        let updateResult = await fileAttachmentManager.updateFileAttachmentAsync(
            id: attachment.id,
            fileName: "Updated File Name Timeout",
            filePath: "/path/to/updated_timeout.txt",
            fileSize: 2048,
            for: task,
            timeout: 2.0
        )
        
        XCTAssertTrue(updateResult.success)
        XCTAssertNotNil(updateResult.updatedAttachment)
    }
    
    // MARK: - Async File Attachment Deletion Tests
    
    func testRemoveFileFromTaskAsync() async throws {
        // Test async file attachment deletion
        let task = await taskManager.createTaskAsync(title: "Test Task for Deletion", description: "Test Description for Deletion", priority: .medium)
        let attachment = await fileAttachmentManager.addFileToTaskAsync(
            fileName: "File to Delete",
            filePath: "/path/to/file_to_delete.txt",
            fileSize: 1024,
            task: task
        )
        
        let deleteResult = await fileAttachmentManager.removeFileFromTaskAsync(id: attachment.id, task: task)
        XCTAssertTrue(deleteResult.success)
        XCTAssertNotNil(deleteResult.deletedAttachmentId)
        XCTAssertEqual(deleteResult.deletedAttachmentId, attachment.id)
        XCTAssertNotNil(deleteResult.deletionTimestamp)
    }
    
    func testRemoveFileFromTaskAsyncWithTimeout() async throws {
        // Test async file attachment deletion with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Deletion Timeout", description: "Test Description for Deletion Timeout", priority: .medium)
        let attachment = await fileAttachmentManager.addFileToTaskAsync(
            fileName: "File to Delete Timeout",
            filePath: "/path/to/file_to_delete_timeout.txt",
            fileSize: 1024,
            task: task
        )
        
        let deleteResult = await fileAttachmentManager.removeFileFromTaskAsync(id: attachment.id, task: task, timeout: 1.5)
        XCTAssertTrue(deleteResult.success)
        XCTAssertNotNil(deleteResult.deletedAttachmentId)
    }
    
    // MARK: - Async File Attachment Search Tests
    
    func testSearchFileAttachmentsAsync() async throws {
        // Test async file attachment search
        let task = await taskManager.createTaskAsync(title: "Test Task for Search", description: "Test Description for Search", priority: .medium)
        let attachment1 = await fileAttachmentManager.addFileToTaskAsync(fileName: "Important Document.pdf", filePath: "/path/to/important.pdf", fileSize: 1024, task: task)
        let attachment2 = await fileAttachmentManager.addFileToTaskAsync(fileName: "Regular Image.jpg", filePath: "/path/to/regular.jpg", fileSize: 2048, task: task)
        
        let searchResults = await fileAttachmentManager.searchFileAttachmentsAsync(query: "important", for: task)
        XCTAssertNotNil(searchResults)
        XCTAssertTrue(searchResults.contains { $0.id == attachment1.id })
        
        let imageResults = await fileAttachmentManager.searchFileAttachmentsAsync(query: "image", for: task)
        XCTAssertNotNil(imageResults)
        XCTAssertTrue(imageResults.contains { $0.id == attachment2.id })
    }
    
    func testSearchFileAttachmentsAsyncWithTimeout() async throws {
        // Test async file attachment search with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Search Timeout", description: "Test Description for Search Timeout", priority: .medium)
        let searchResults = await fileAttachmentManager.searchFileAttachmentsAsync(query: "test", for: task, timeout: 2.0)
        XCTAssertNotNil(searchResults)
    }
    
    // MARK: - Async File Attachment Bulk Operations Tests
    
    func testAddMultipleFilesToTaskAsync() async throws {
        // Test async addition of multiple files to a task
        let task = await taskManager.createTaskAsync(title: "Test Task for Bulk Addition", description: "Test Description for Bulk Addition", priority: .medium)
        let files = [
            ("file1.txt", "/path/to/file1.txt", 1024),
            ("file2.txt", "/path/to/file2.txt", 2048),
            ("file3.txt", "/path/to/file3.txt", 3072)
        ]
        
        let bulkResult = await fileAttachmentManager.addMultipleFilesToTaskAsync(files: files, task: task)
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.addedAttachmentIds)
        // Note: addedAttachmentIds is non-optional [String], remove optional chaining
        XCTAssertEqual(bulkResult.addedAttachmentIds.count, 3)
        XCTAssertNotNil(bulkResult.operationTimestamp)
    }
    
    func testAddMultipleFilesToTaskAsyncWithTimeout() async throws {
        // Test async addition of multiple files to a task with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Bulk Addition Timeout", description: "Test Description for Bulk Addition Timeout", priority: .medium)
        let files = [
            ("timeout_file1.txt", "/path/to/timeout_file1.txt", 1024),
            ("timeout_file2.txt", "/path/to/timeout_file2.txt", 2048)
        ]
        
        let bulkResult = await fileAttachmentManager.addMultipleFilesToTaskAsync(files: files, task: task, timeout: 3.0)
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.addedAttachmentIds)
    }
    
    func testRemoveMultipleFilesFromTaskAsync() async throws {
        // Test async removal of multiple files from a task
        let task = await taskManager.createTaskAsync(title: "Test Task for Bulk Deletion", description: "Test Description for Bulk Deletion", priority: .medium)
        let attachment1 = await fileAttachmentManager.addFileToTaskAsync(fileName: "Bulk File 1", filePath: "/path/to/bulk1.txt", fileSize: 1024, task: task)
        let attachment2 = await fileAttachmentManager.addFileToTaskAsync(fileName: "Bulk File 2", filePath: "/path/to/bulk2.txt", fileSize: 2048, task: task)
        
        let bulkResult = await fileAttachmentManager.removeMultipleFilesFromTaskAsync(ids: [attachment1.id, attachment2.id], task: task)
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.deletedAttachmentIds)
        // Note: deletedAttachmentIds is non-optional [String], remove optional chaining
        XCTAssertEqual(bulkResult.deletedAttachmentIds.count, 2)
    }
    
    func testRemoveMultipleFilesFromTaskAsyncWithTimeout() async throws {
        // Test async removal of multiple files from a task with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Bulk Deletion Timeout", description: "Test Description for Bulk Deletion Timeout", priority: .medium)
        let attachment1 = await fileAttachmentManager.addFileToTaskAsync(fileName: "Bulk Timeout File 1", filePath: "/path/to/bulk_timeout1.txt", fileSize: 1024, task: task)
        let attachment2 = await fileAttachmentManager.addFileToTaskAsync(fileName: "Bulk Timeout File 2", filePath: "/path/to/bulk_timeout2.txt", fileSize: 2048, task: task)
        
        let bulkResult = await fileAttachmentManager.removeMultipleFilesFromTaskAsync(ids: [attachment1.id, attachment2.id], task: task, timeout: 2.5)
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.deletedAttachmentIds)
    }
    
    // MARK: - Async File Attachment Statistics Tests
    
    func testGetTaskFileStatisticsAsync() async throws {
        // Test async retrieval of file attachment statistics for a task
        let task = await taskManager.createTaskAsync(title: "Test Task for Statistics", description: "Test Description for Statistics", priority: .medium)
        let attachment1 = await fileAttachmentManager.addFileToTaskAsync(fileName: "Statistics File 1", filePath: "/path/to/stats1.txt", fileSize: 1024, task: task)
        let attachment2 = await fileAttachmentManager.addFileToTaskAsync(fileName: "Statistics File 2", filePath: "/path/to/stats2.txt", fileSize: 2048, task: task)
        
        let statistics = await fileAttachmentManager.getTaskFileStatisticsAsync(task)
        XCTAssertNotNil(statistics)
        XCTAssertNotNil(statistics.totalFiles)
        XCTAssertNotNil(statistics.totalSize)
        XCTAssertNotNil(statistics.averageFileSize)
        XCTAssertNotNil(statistics.statisticsTimestamp)
    }
    
    func testGetTaskFileStatisticsAsyncWithTimeout() async throws {
        // Test async retrieval of file attachment statistics for a task with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Statistics Timeout", description: "Test Description for Statistics Timeout", priority: .medium)
        let statistics = await fileAttachmentManager.getTaskFileStatisticsAsync(task, timeout: 1.5)
        XCTAssertNotNil(statistics)
        XCTAssertNotNil(statistics.totalFiles)
    }
    
    func testGetStatisticsAsync() async throws {
        // Test async retrieval of overall file attachment statistics
        let statistics = await fileAttachmentManager.getStatisticsAsync()
        XCTAssertNotNil(statistics)
        XCTAssertNotNil(statistics.totalFiles)
        XCTAssertNotNil(statistics.totalSize)
        XCTAssertNotNil(statistics.averageFileSize)
        XCTAssertNotNil(statistics.statisticsTimestamp)
    }
    
    func testGetStatisticsAsyncWithTimeout() async throws {
        // Test async retrieval of overall file attachment statistics with timeout
        let statistics = await fileAttachmentManager.getStatisticsAsync(timeout: 2.0)
        XCTAssertNotNil(statistics)
        XCTAssertNotNil(statistics.totalFiles)
    }
    
    // MARK: - Async File Attachment Export/Import Tests
    
    func testExportFileAttachmentsAsync() async throws {
        // Test async file attachment export
        let task = await taskManager.createTaskAsync(title: "Test Task for Export", description: "Test Description for Export", priority: .medium)
        let exportResult = await fileAttachmentManager.exportFileAttachmentsAsync(for: task)
        XCTAssertTrue(exportResult.success)
        XCTAssertNotNil(exportResult.exportedData)
        XCTAssertNotNil(exportResult.exportTimestamp)
        XCTAssertNotNil(exportResult.exportFormat)
    }
    
    func testExportFileAttachmentsAsyncWithTimeout() async throws {
        // Test async file attachment export with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Export Timeout", description: "Test Description for Export Timeout", priority: .medium)
        let exportResult = await fileAttachmentManager.exportFileAttachmentsAsync(for: task, timeout: 2.0)
        XCTAssertTrue(exportResult.success)
        XCTAssertNotNil(exportResult.exportedData)
    }
    
    func testImportFileAttachmentsAsync() async throws {
        // Test async file attachment import
        let task = await taskManager.createTaskAsync(title: "Test Task for Import", description: "Test Description for Import", priority: .medium)
        let sampleData = Data("sample file attachment data".utf8)
        let importResult = await fileAttachmentManager.importFileAttachmentsAsync(data: sampleData, for: task)
        XCTAssertTrue(importResult.success)
        XCTAssertNotNil(importResult.importedAttachmentCount)
        XCTAssertNotNil(importResult.importTimestamp)
    }
    
    func testImportFileAttachmentsAsyncWithTimeout() async throws {
        // Test async file attachment import with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Import Timeout", description: "Test Description for Import Timeout", priority: .medium)
        let sampleData = Data("sample file attachment data timeout".utf8)
        let importResult = await fileAttachmentManager.importFileAttachmentsAsync(data: sampleData, for: task, timeout: 2.5)
        XCTAssertTrue(importResult.success)
        XCTAssertNotNil(importResult.importedAttachmentCount)
    }
    
    // MARK: - Async File Attachment Health Check Tests
    
    func testPerformFileAttachmentHealthCheckAsync() async throws {
        // Test async file attachment health check
        let task = await taskManager.createTaskAsync(title: "Test Task for Health Check", description: "Test Description for Health Check", priority: .medium)
        let healthCheck = await fileAttachmentManager.performFileAttachmentHealthCheckAsync(for: task)
        XCTAssertNotNil(healthCheck)
        XCTAssertNotNil(healthCheck.overallHealth)
        XCTAssertNotNil(healthCheck.fileAttachmentHealth)
        XCTAssertNotNil(healthCheck.systemHealth)
        XCTAssertNotNil(healthCheck.checkTimestamp)
    }
    
    func testPerformFileAttachmentHealthCheckAsyncWithTimeout() async throws {
        // Test async file attachment health check with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Health Check Timeout", description: "Test Description for Health Check Timeout", priority: .medium)
        let healthCheck = await fileAttachmentManager.performFileAttachmentHealthCheckAsync(for: task, timeout: 3.0)
        XCTAssertNotNil(healthCheck)
        XCTAssertNotNil(healthCheck.overallHealth)
    }
}
