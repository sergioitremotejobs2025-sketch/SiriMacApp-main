import XCTest
@testable import SiriMacApp

/**
 * ImprovedImportExportUITests
 * 
 * Test-Driven Development (TDD) tests for improved import/export UI.
 * Following the Red-Green-Refactor cycle.
 * 
 * Test Coverage:
 * - Export format selection UI
 * - Export options configuration
 * - Import format detection
 * - Save/Open file dialogs
 * - Preview before import
 * - Export preview
 */
@MainActor
final class ImprovedImportExportUITests: XCTestCase {
    
    var viewModel: ImportExportViewModel!
    var taskManager: TaskManager!
    
    override func setUp() async throws {
        try await super.setUp()
        taskManager = TaskManager()
        viewModel = ImportExportViewModel()
    }
    
    override func tearDown() async throws {
        viewModel = nil
        taskManager = nil
        try await super.tearDown()
    }
    
    // MARK: - Export Format Selection Tests
    
    func testExportFormatDefaultsToJSON() {
        // Given: New view model
        // When: Checking default format
        // Then: Should default to JSON
        XCTAssertEqual(viewModel.selectedExportFormat, .json, "Should default to JSON format")
    }
    
    func testCanChangeExportFormat() {
        // Given: Default format is JSON
        XCTAssertEqual(viewModel.selectedExportFormat, .json)
        
        // When: Changing to CSV
        viewModel.selectedExportFormat = .csv
        
        // Then: Format should update
        XCTAssertEqual(viewModel.selectedExportFormat, .csv)
    }
    
    func testAllExportFormatsAvailable() {
        // Given: Export formats
        let formats = ImprovedTaskExportFormat.allCases
        
        // Then: Should have all three formats
        XCTAssertEqual(formats.count, 3, "Should have 3 export formats")
        XCTAssertTrue(formats.contains(.json))
        XCTAssertTrue(formats.contains(.csv))
        XCTAssertTrue(formats.contains(.markdown))
    }
    
    func testExportFormatDisplayNames() {
        // Given: Export formats
        // Then: Should have user-friendly names
        XCTAssertEqual(ImprovedTaskExportFormat.json.rawValue, "JSON")
        XCTAssertEqual(ImprovedTaskExportFormat.csv.rawValue, "CSV")
        XCTAssertEqual(ImprovedTaskExportFormat.markdown.rawValue, "Markdown")
    }
    
    func testExportFormatFileExtensions() {
        // Given: Export formats
        // Then: Should have correct file extensions
        XCTAssertEqual(ImprovedTaskExportFormat.json.fileExtension, "json")
        XCTAssertEqual(ImprovedTaskExportFormat.csv.fileExtension, "csv")
        XCTAssertEqual(ImprovedTaskExportFormat.markdown.fileExtension, "md")
    }
    
    // MARK: - Export Options Tests
    
    func testExportOptionsDefaults() {
        // Given: New view model
        // Then: Should have sensible defaults
        XCTAssertTrue(viewModel.includeCompletedTasks, "Should include completed by default")
        XCTAssertTrue(viewModel.includeSubtasks, "Should include subtasks by default")
        XCTAssertEqual(viewModel.sortBy, .createdDate, "Should sort by date by default")
    }
    
    func testCanToggleIncludeCompleted() {
        // Given: Default state
        XCTAssertTrue(viewModel.includeCompletedTasks)
        
        // When: Toggling
        viewModel.includeCompletedTasks = false
        
        // Then: Should update
        XCTAssertFalse(viewModel.includeCompletedTasks)
    }
    
    func testCanToggleIncludeSubtasks() {
        // Given: Default state
        XCTAssertTrue(viewModel.includeSubtasks)
        
        // When: Toggling
        viewModel.includeSubtasks = false
        
        // Then: Should update
        XCTAssertFalse(viewModel.includeSubtasks)
    }
    
    func testCanChangeSortOrder() {
        // Given: Default sort
        XCTAssertEqual(viewModel.sortBy, .createdDate)
        
        // When: Changing to priority
        viewModel.sortBy = .priority
        
        // Then: Should update
        XCTAssertEqual(viewModel.sortBy, .priority)
    }
    
    // MARK: - Export Preview Tests
    
    func testExportPreviewGeneration() {
        // Given: Tasks in system
        let task1 = taskManager.createTask(title: "Test Task 1", description: "Desc 1", priority: .high)
        let task2 = taskManager.createTask(title: "Test Task 2", description: "Desc 2", priority: .low)
        
        // When: Generating preview
        let preview = viewModel.generateExportPreview(tasks: [task1, task2], format: .json)
        
        // Then: Should show preview content
        XCTAssertFalse(preview.isEmpty, "Preview should not be empty")
        XCTAssertTrue(preview.contains("Test Task 1"), "Preview should contain task title")
    }
    
    func testJSONPreviewFormat() {
        // Given: Tasks
        let task = taskManager.createTask(title: "JSON Task", description: "Test", priority: .medium)
        
        // When: Generating JSON preview
        let preview = viewModel.generateExportPreview(tasks: [task], format: .json)
        
        // Then: Should look like JSON
        XCTAssertTrue(preview.contains("{"), "JSON preview should have braces")
        XCTAssertTrue(preview.contains("title"), "JSON preview should show fields")
    }
    
    func testCSVPreviewFormat() {
        // Given: Tasks
        let task = taskManager.createTask(title: "CSV Task", description: "Test", priority: .high)
        
        // When: Generating CSV preview
        let preview = viewModel.generateExportPreview(tasks: [task], format: .csv)
        
        // Then: Should look like CSV
        XCTAssertTrue(preview.contains("Title,Description"), "CSV should have header")
        XCTAssertTrue(preview.contains("CSV Task"), "CSV should contain task")
    }
    
    func testMarkdownPreviewFormat() {
        // Given: Tasks
        let task = taskManager.createTask(title: "MD Task", description: "Test", priority: .low)
        
        // When: Generating Markdown preview
        let preview = viewModel.generateExportPreview(tasks: [task], format: .markdown)
        
        // Then: Should look like Markdown
        XCTAssertTrue(preview.contains("#"), "Markdown should have headers")
        XCTAssertTrue(preview.contains("- [ ]") || preview.contains("- [x]"), "Markdown should have checkboxes")
    }
    
    // MARK: - File Dialog Tests
    
    func testExportFileNameGeneration() {
        // Given: Selected format
        viewModel.selectedExportFormat = .json
        
        // When: Getting suggested filename
        let filename = viewModel.suggestedExportFileName()
        
        // Then: Should have date and extension
        XCTAssertTrue(filename.contains("tasks_export"), "Filename should contain prefix")
        XCTAssertTrue(filename.hasSuffix(".json"), "Filename should have .json extension")
    }
    
    func testExportFileNameForCSV() {
        // Given: CSV format selected
        viewModel.selectedExportFormat = .csv
        
        // When: Getting filename
        let filename = viewModel.suggestedExportFileName()
        
        // Then: Should have .csv extension
        XCTAssertTrue(filename.hasSuffix(".csv"), "Filename should have .csv extension")
    }
    
    func testExportFileNameForMarkdown() {
        // Given: Markdown format selected
        viewModel.selectedExportFormat = .markdown
        
        // When: Getting filename
        let filename = viewModel.suggestedExportFileName()
        
        // Then: Should have .md extension
        XCTAssertTrue(filename.hasSuffix(".md"), "Filename should have .md extension")
    }
    
    // MARK: - Import Format Detection Tests
    
    func testDetectJSONFormat() {
        // Given: JSON data
        let jsonData = """
        [{"title": "Test", "priority": "high"}]
        """.data(using: .utf8)!
        
        // When: Detecting format
        let format = viewModel.detectImportFormat(from: jsonData, filename: "test.json")
        
        // Then: Should detect JSON
        XCTAssertEqual(format, .json, "Should detect JSON format")
    }
    
    func testDetectCSVFormat() {
        // Given: CSV data
        let csvData = """
        Title,Description,Priority
        Test Task,Description,high
        """.data(using: .utf8)!
        
        // When: Detecting format
        let format = viewModel.detectImportFormat(from: csvData, filename: "test.csv")
        
        // Then: Should detect CSV
        XCTAssertEqual(format, .csv, "Should detect CSV format")
    }
    
    func testDetectMarkdownFormat() {
        // Given: Markdown data
        let mdData = """
        # Tasks
        - [ ] Test task
        """.data(using: .utf8)!
        
        // When: Detecting format
        let format = viewModel.detectImportFormat(from: mdData, filename: "test.md")
        
        // Then: Should detect Markdown
        XCTAssertEqual(format, .markdown, "Should detect Markdown format")
    }
    
    func testDetectFormatFromExtension() {
        // Given: Unknown data but known extension
        let data = Data()
        
        // When: Detecting from .json file
        let jsonFormat = viewModel.detectImportFormat(from: data, filename: "tasks.json")
        
        // Then: Should detect from extension
        XCTAssertEqual(jsonFormat, .json, "Should detect JSON from extension")
    }
    
    // MARK: - Import Preview Tests
    
    func testImportPreviewBeforeImport() {
        // Given: Import data
        let tasks = [
            UserTask(title: "Import 1", description: "Test", priority: .high),
            UserTask(title: "Import 2", description: "Test", priority: .low)
        ]
        let jsonData = try! JSONEncoder().encode(tasks)
        
        // When: Generating import preview
        let preview = viewModel.generateImportPreview(from: jsonData, format: .json)
        
        // Then: Should show what will be imported
        XCTAssertTrue(preview.success, "Preview should succeed")
        XCTAssertEqual(preview.taskCount, 2, "Should show 2 tasks")
        XCTAssertTrue(preview.summary.contains("Import 1"), "Should show task titles")
    }
    
    func testImportPreviewShowsErrors() {
        // Given: Invalid data
        let badData = "invalid json".data(using: .utf8)!
        
        // When: Generating preview
        let preview = viewModel.generateImportPreview(from: badData, format: .json)
        
        // Then: Should show errors
        XCTAssertFalse(preview.success, "Preview should fail")
        XCTAssertNotNil(preview.errors, "Should have errors")
        XCTAssertGreaterThan(preview.errors!.count, 0, "Should show error messages")
    }
    
    // MARK: - Export State Tests
    
    func testExportInProgressState() {
        // Given: Not exporting
        XCTAssertFalse(viewModel.isExporting)
        
        // When: Starting export
        viewModel.isExporting = true
        
        // Then: Should be in progress
        XCTAssertTrue(viewModel.isExporting)
    }
    
    func testExportProgressTracking() {
        // Given: Starting export
        XCTAssertEqual(viewModel.exportProgress, 0.0)
        
        // When: Progress updates
        viewModel.exportProgress = 0.5
        
        // Then: Should track progress
        XCTAssertEqual(viewModel.exportProgress, 0.5)
    }
    
    // MARK: - Import State Tests
    
    func testImportInProgressState() {
        // Given: Not importing
        XCTAssertFalse(viewModel.isImporting)
        
        // When: Starting import
        viewModel.isImporting = true
        
        // Then: Should be in progress
        XCTAssertTrue(viewModel.isImporting)
    }
    
    func testImportProgressTracking() {
        // Given: Starting import
        XCTAssertEqual(viewModel.importProgress, 0.0)
        
        // When: Progress updates
        viewModel.importProgress = 0.75
        
        // Then: Should track progress
        XCTAssertEqual(viewModel.importProgress, 0.75)
    }
}

// MARK: - Supporting Types

struct ImportPreview {
    let success: Bool
    let taskCount: Int
    let summary: String
    let errors: [String]?
}

@MainActor
class ImportExportViewModel: ObservableObject {
    // Export settings
    @Published var selectedExportFormat: ImprovedTaskExportFormat = .json
    @Published var includeCompletedTasks: Bool = true
    @Published var includeSubtasks: Bool = true
    @Published var sortBy: ImprovedTaskExportOptions.SortOption = .createdDate
    
    // State
    @Published var isExporting: Bool = false
    @Published var exportProgress: Double = 0.0
    @Published var isImporting: Bool = false
    @Published var importProgress: Double = 0.0
    
    // RED PHASE: Stub implementations
    
    func generateExportPreview(tasks: [UserTask], format: ImprovedTaskExportFormat) -> String {
        return "" // To be implemented
    }
    
    func suggestedExportFileName() -> String {
        return "tasks_export.json" // To be implemented
    }
    
    func detectImportFormat(from data: Data, filename: String) -> ImprovedTaskExportFormat {
        return .json // To be implemented
    }
    
    func generateImportPreview(from data: Data, format: ImprovedTaskExportFormat) -> ImportPreview {
        return ImportPreview(success: false, taskCount: 0, summary: "", errors: ["Not implemented"])
    }
}

