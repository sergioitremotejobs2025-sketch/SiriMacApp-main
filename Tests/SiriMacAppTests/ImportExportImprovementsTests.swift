import XCTest
@testable import SiriMacApp

/**
 * ImportExportImprovementsTests
 * 
 * Test-Driven Development (TDD) tests for improved import/export functionality.
 * Following the Red-Green-Refactor cycle.
 * 
 * Test Coverage:
 * - Multiple export formats (JSON, CSV, Markdown)
 * - Import validation with detailed error reporting
 * - Progress tracking for large operations
 * - Automatic backup before import
 * - Export filtering and customization
 * - Import conflict resolution
 */
@MainActor
final class ImportExportImprovementsTests: XCTestCase {
    
    var taskManager: TaskManager!
    var exportManager: TaskExportManager!
    var importManager: TaskImportManager!
    
    override func setUp() async throws {
        try await super.setUp()
        taskManager = TaskManager()
        exportManager = TaskExportManager()
        importManager = TaskImportManager()
    }
    
    override func tearDown() async throws {
        taskManager = nil
        exportManager = nil
        importManager = nil
        try await super.tearDown()
    }
    
    // MARK: - Export Format Tests
    
    func testExportToJSON() {
        // Given: Tasks in the system
        let task1 = taskManager.createTask(title: "Task 1", description: "Description 1", priority: .high)
        let task2 = taskManager.createTask(title: "Task 2", description: "Description 2", priority: .medium)
        
        // When: Exporting to JSON format
        // Note: Use SiriMacApp.ImprovedTaskExportFormat.json
        let result = exportManager.exportTasks(taskManager.tasks, format: SiriMacApp.ImprovedTaskExportFormat.json)
        
        // Then: Should return valid JSON data
        XCTAssertTrue(result.success, "Export should succeed")
        XCTAssertNotNil(result.data, "Export should return data")
        
        // Validate JSON structure
        let jsonData = result.data!
        XCTAssertTrue(isValidJSON(jsonData), "Data should be valid JSON")
        
        // Verify content
        if let tasks = try? JSONDecoder().decode([UserTask].self, from: jsonData) {
            XCTAssertEqual(tasks.count, 2, "Should export all tasks")
            XCTAssertEqual(tasks[0].title, "Task 1")
            XCTAssertEqual(tasks[1].title, "Task 2")
        } else {
            XCTFail("Should be able to decode exported JSON")
        }
    }
    
    func testExportToCSV() {
        // Given: Tasks in the system
        let task = taskManager.createTask(title: "CSV Task", description: "Test CSV", priority: .low)
        
        // When: Exporting to CSV format
        let result = exportManager.exportTasks(taskManager.tasks, format: SiriMacApp.ImprovedTaskExportFormat.csv)
        
        // Then: Should return valid CSV data
        XCTAssertTrue(result.success, "Export should succeed")
        XCTAssertNotNil(result.data, "Export should return data")
        
        // Validate CSV structure
        let csvString = String(data: result.data!, encoding: .utf8)!
        XCTAssertTrue(csvString.contains("Title,Description,Priority"), "CSV should have header")
        XCTAssertTrue(csvString.contains("CSV Task"), "CSV should contain task title")
        XCTAssertTrue(csvString.contains("Test CSV"), "CSV should contain task description")
    }
    
    func testExportToMarkdown() {
        // Given: Tasks with different priorities
        let highTask = taskManager.createTask(title: "High Priority", description: "Urgent", priority: .high)
        let medTask = taskManager.createTask(title: "Medium Priority", description: "Normal", priority: .medium)
        
        // When: Exporting to Markdown format
        let result = exportManager.exportTasks(taskManager.tasks, format: SiriMacApp.ImprovedTaskExportFormat.markdown)
        
        // Then: Should return valid Markdown data
        XCTAssertTrue(result.success, "Export should succeed")
        XCTAssertNotNil(result.data, "Export should return data")
        
        let markdown = String(data: result.data!, encoding: .utf8)!
        XCTAssertTrue(markdown.contains("# Tasks Export"), "Markdown should have header")
        XCTAssertTrue(markdown.contains("High Priority"), "Markdown should contain high priority task")
        XCTAssertTrue(markdown.contains("Medium Priority"), "Markdown should contain medium priority task")
    }
    
    func testExportWithFilter() {
        // Given: Mix of completed and incomplete tasks
        let task1 = taskManager.createTask(title: "Incomplete", description: "Not done", priority: .high)
        let task2 = taskManager.createTask(title: "Complete", description: "Done", priority: .low)
        _ = taskManager.completeTask(id: task2.id)
        
        // When: Exporting only incomplete tasks
        // Note: Use SiriMacApp.ImprovedTaskExportOptions to avoid conflict with test-local definition
        let options = SiriMacApp.ImprovedTaskExportOptions(includeCompleted: false, includeSubtasks: true)
        let result = exportManager.exportTasks(taskManager.tasks, format: SiriMacApp.ImprovedTaskExportFormat.json, options: options)
        
        // Then: Should only export incomplete tasks
        XCTAssertTrue(result.success)
        if let tasks = try? JSONDecoder().decode([UserTask].self, from: result.data!) {
            XCTAssertEqual(tasks.count, 1, "Should only export incomplete task")
            XCTAssertEqual(tasks[0].title, "Incomplete")
        } else {
            XCTFail("Should decode filtered tasks")
        }
    }
    
    // MARK: - Import Validation Tests
    
    func testImportWithValidationErrors() {
        // Given: Invalid JSON data
        let invalidJSON = "{ invalid json }".data(using: .utf8)!
        
        // When: Attempting to import
        let result = importManager.importTasks(from: invalidJSON, format: SiriMacApp.ImprovedTaskExportFormat.json)
        
        // Then: Should fail with validation errors
        XCTAssertFalse(result.success, "Import should fail")
        XCTAssertNotNil(result.validationErrors, "Should have validation errors")
        XCTAssertTrue(result.validationErrors!.count > 0, "Should report errors")
        XCTAssertTrue(result.validationErrors![0].contains("JSON"), "Error should mention JSON")
    }
    
    func testImportWithMissingRequiredFields() {
        // Given: JSON with missing required fields
        let incompleteJSON = """
        [{"description": "Missing title"}]
        """.data(using: .utf8)!
        
        // When: Attempting to import
        let result = importManager.importTasks(from: incompleteJSON, format: SiriMacApp.ImprovedTaskExportFormat.json)
        
        // Then: Should fail with field validation errors
        XCTAssertFalse(result.success, "Import should fail for missing fields")
        XCTAssertNotNil(result.validationErrors)
        XCTAssertTrue(result.validationErrors![0].contains("title"), "Error should mention missing title")
    }
    
    func testImportValidationWithDetailedErrors() {
        // Given: Multiple validation issues
        let badData = """
        [
            {"title": "", "priority": "invalid"},
            {"title": "Valid", "priority": "high"}
        ]
        """.data(using: .utf8)!
        
        // When: Validating import
        let validation = importManager.validateImportData(badData, format: SiriMacApp.ImprovedTaskExportFormat.json)
        
        // Then: Should report all errors with line numbers
        XCTAssertFalse(validation.isValid, "Validation should fail")
        XCTAssertGreaterThan(validation.errors.count, 0, "Should have multiple errors")
        XCTAssertTrue(validation.errors.contains { $0.contains("empty") }, "Should report empty title")
    }
    
    // MARK: - Progress Tracking Tests
    
    func testExportProgressTracking() {
        // Given: Large number of tasks
        for i in 1...100 {
            _ = taskManager.createTask(title: "Task \(i)", description: "Desc \(i)", priority: .medium)
        }
        
        // When: Exporting with progress tracking
        var progressUpdates: [Double] = []
        let result = exportManager.exportTasks(
            taskManager.tasks,
            format: SiriMacApp.ImprovedTaskExportFormat.json,
            progressHandler: { progress in
                progressUpdates.append(progress)
            }
        )
        
        // Then: Should provide progress updates
        XCTAssertTrue(result.success)
        XCTAssertGreaterThan(progressUpdates.count, 0, "Should report progress")
        // Note: progressUpdates.last is Double? - unwrap before comparison
        if let lastProgress = progressUpdates.last {
            XCTAssertEqual(lastProgress, 1.0, accuracy: 0.01, "Final progress should be 100%")
        } else {
            XCTFail("Should have at least one progress update")
        }
    }
    
    func testImportProgressTracking() {
        // Given: Data with multiple tasks
        let tasks = (1...50).map { i in
            UserTask(title: "Import \(i)", description: "Desc \(i)", priority: .medium)
        }
        let jsonData = try! JSONEncoder().encode(tasks)
        
        // When: Importing with progress tracking
        var progressUpdates: [Double] = []
        let result = importManager.importTasks(
            from: jsonData,
            format: SiriMacApp.ImprovedTaskExportFormat.json,
            progressHandler: { progress in
                progressUpdates.append(progress)
            }
        )
        
        // Then: Should provide progress updates
        XCTAssertTrue(result.success)
        XCTAssertGreaterThan(progressUpdates.count, 0, "Should report progress")
        // Note: progressUpdates.last is Double? - unwrap before comparison
        if let lastProgress = progressUpdates.last {
            XCTAssertEqual(lastProgress, 1.0, accuracy: 0.01, "Final progress should be 100%")
        } else {
            XCTFail("Should have at least one progress update")
        }
    }
    
    // MARK: - Backup Tests
    
    func testAutomaticBackupBeforeImport() {
        // Given: Existing tasks in system
        _ = taskManager.createTask(title: "Existing", description: "Before import", priority: .high)
        let existingCount = taskManager.tasks.count
        
        // When: Importing new tasks with auto-backup enabled
        let newTasks = [UserTask(title: "New", description: "Imported", priority: .low)]
        let jsonData = try! JSONEncoder().encode(newTasks)
        
        // Note: Use ImprovedTaskImportOptions instead of ImportOptions
        let options = SiriMacApp.ImprovedTaskImportOptions(createBackup: true)
        let result = importManager.importTasks(
            from: jsonData,
            format: SiriMacApp.ImprovedTaskExportFormat.json,
            options: options
        )
        
        // Then: Should create backup before import
        XCTAssertTrue(result.success)
        XCTAssertNotNil(result.backupPath, "Should have backup path")
        XCTAssertTrue(result.backupPath!.contains("backup"), "Backup path should be identifiable")
    }
    
    func testRestoreFromBackup() {
        // Given: A backup file exists
        let originalTask = taskManager.createTask(title: "Original", description: "Before", priority: .high)
        let backup = exportManager.createBackup(taskManager.tasks)
        
        // Clear tasks
        for task in taskManager.tasks {
            taskManager.deleteTask(task)
        }
        XCTAssertEqual(taskManager.tasks.count, 0, "Tasks should be cleared")
        
        // When: Restoring from backup
        let result = importManager.restoreFromBackup(backup.path!)
        
        // Then: Should restore original tasks
        XCTAssertTrue(result.success, "Restore should succeed")
        XCTAssertEqual(taskManager.tasks.count, 1, "Should restore task count")
        XCTAssertEqual(taskManager.tasks.first?.title, "Original")
    }
    
    // MARK: - Conflict Resolution Tests
    
    func testImportWithDuplicateDetection() {
        // Given: Existing task
        let existing = taskManager.createTask(title: "Duplicate", description: "Original", priority: .high)
        
        // When: Importing task with same title
        let duplicate = UserTask(title: "Duplicate", description: "Import attempt", priority: .medium)
        let jsonData = try! JSONEncoder().encode([duplicate])
        
        // Note: Use ImprovedTaskImportOptions instead of ImportOptions
        let options = SiriMacApp.ImprovedTaskImportOptions(detectDuplicates: true)
        let result = importManager.importTasks(
            from: jsonData,
            format: SiriMacApp.ImprovedTaskExportFormat.json,
            options: options
        )
        
        // Then: Should detect and report duplicates
        XCTAssertTrue(result.success)
        XCTAssertNotNil(result.duplicates, "Should report duplicates")
        XCTAssertEqual(result.duplicates!.count, 1, "Should find one duplicate")
    }
    
    func testImportWithMergeStrategy() {
        // Given: Existing task
        let existing = taskManager.createTask(title: "Merge Test", description: "Old", priority: .low)
        
        // When: Importing with merge strategy
        let updated = UserTask(title: "Merge Test", description: "New", priority: .high)
        let jsonData = try! JSONEncoder().encode([updated])
        
        // Note: Use ImprovedTaskImportOptions instead of ImportOptions
        let options = SiriMacApp.ImprovedTaskImportOptions(conflictStrategy: SiriMacApp.ImprovedTaskImportOptions.ConflictStrategy.merge)
        let result = importManager.importTasks(
            from: jsonData,
            format: SiriMacApp.ImprovedTaskExportFormat.json,
            options: options
        )
        
        // Then: Should merge/update existing task
        XCTAssertTrue(result.success)
        let mergedTask = taskManager.tasks.first { $0.title == "Merge Test" }
        XCTAssertNotNil(mergedTask)
        XCTAssertEqual(mergedTask?.description, "New", "Should update description")
        XCTAssertEqual(mergedTask?.priority, .high, "Should update priority")
    }
    
    // MARK: - Helper Methods
    
    private func isValidJSON(_ data: Data) -> Bool {
        do {
            _ = try JSONSerialization.jsonObject(with: data, options: [])
            return true
        } catch {
            return false
        }
    }
}

// MARK: - Test Support Types

// Note: Removed duplicate type definitions - use SiriMacApp.ImprovedTaskExportFormat and SiriMacApp.ImprovedTaskExportOptions instead
// These types are defined in TaskExportManager.swift and TaskImportManager.swift

