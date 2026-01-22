import XCTest
@testable import SiriMacApp

@MainActor
final class MarkdownImportUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() async throws {
        app = XCUIApplication()
        app.launch()
        
        // Navigate to the Tasks tab
        app.tabBars.buttons["Tasks"].tap()
    }
    
    override func tearDown() async throws {
        app.terminate()
    }
    
    // MARK: - Import Button Tests
    
    func testImportFromMarkdownButton_ShouldBeVisible() {
        // Given: User is on the Tasks tab
        // When: Looking at the task creation section
        // Then: Import from Markdown button should be visible
        XCTAssertTrue(app.buttons["ImportMarkdownButton"].exists)
        XCTAssertTrue(app.buttons["ImportMarkdownButton"].isEnabled)
    }
    
    func testExportToMarkdownButton_ShouldBeVisible() {
        // Given: User is on the Tasks tab
        // When: Looking at the task creation section
        // Then: Export to Markdown button should be visible
        XCTAssertTrue(app.buttons["ExportMarkdownButton"].exists)
        XCTAssertTrue(app.buttons["ExportMarkdownButton"].isEnabled)
    }
    
    func testImportFromMarkdownButton_ShouldOpenImportSheet() {
        // Given: User is on the Tasks tab
        // When: Tapping the Import from Markdown button
        app.buttons["ImportMarkdownButton"].tap()
        
        // Then: The import sheet should be visible
        XCTAssertTrue(app.sheets.firstMatch.exists)
        
        // And: The sheet should contain the import view elements
        let sheet = app.sheets.firstMatch
        XCTAssertTrue(sheet.buttons["ChooseFileButton"].exists)
        XCTAssertTrue(sheet.staticTexts["Markdown Import/Export"].exists)
    }
    
    func testExportToMarkdownButton_ShouldOpenExportSheet() {
        // Given: User is on the Tasks tab
        // When: Tapping the Export to Markdown button
        app.buttons["ExportMarkdownButton"].tap()
        
        // Then: The export sheet should be visible
        XCTAssertTrue(app.sheets.firstMatch.exists)
        
        // And: The sheet should contain the export view elements
        let sheet = app.sheets.firstMatch
        XCTAssertTrue(sheet.buttons["ExportButton"].exists)
        XCTAssertTrue(sheet.staticTexts["Export Tasks to Markdown"].exists)
    }
    
    // MARK: - Import Sheet Tests
    
    func testImportSheet_ShouldDisplayCorrectElements() {
        // Given: Import sheet is open
        app.buttons["ImportMarkdownButton"].tap()
        let sheet = app.sheets.firstMatch
        
        // Then: All expected elements should be visible
        XCTAssertTrue(sheet.staticTexts["Markdown Import/Export"].exists)
        XCTAssertTrue(sheet.staticTexts["Import Tasks"].exists)
        XCTAssertTrue(sheet.staticTexts["Export Tasks"].exists)
        XCTAssertTrue(sheet.buttons["ChooseFileButton"].exists)
        XCTAssertTrue(sheet.staticTexts["Supported Format:"].exists)
        XCTAssertTrue(sheet.staticTexts["• # [ ] Task Title"].exists)
        XCTAssertTrue(sheet.staticTexts["• ## [ ] Subtask Title"].exists)
        XCTAssertTrue(sheet.staticTexts["• Use [x] for completed tasks"].exists)
    }
    
    func testImportSheet_ShouldShowFilePickerWhenChooseFileTapped() {
        // Given: Import sheet is open
        app.buttons["ImportMarkdownButton"].tap()
        let sheet = app.sheets.firstMatch
        
        // When: Tapping the Choose File button
        sheet.buttons["ChooseFileButton"].tap()
        
        // Then: File picker should be presented
        // Note: We can't directly test the file picker in UI tests,
        // but we can verify the button action doesn't crash
        XCTAssertTrue(sheet.exists)
    }
    
    // MARK: - Export Sheet Tests
    
    func testExportSheet_ShouldDisplayCorrectElements() {
        // Given: Export sheet is open
        app.buttons["ExportMarkdownButton"].tap()
        let sheet = app.sheets.firstMatch
        
        // Then: All expected elements should be visible
        XCTAssertTrue(sheet.staticTexts["Export Tasks to Markdown"].exists)
        XCTAssertTrue(sheet.staticTexts["Export Options"].exists)
        XCTAssertTrue(sheet.staticTexts["Current Task Statistics"].exists)
        XCTAssertTrue(sheet.buttons["ExportButton"].exists)
        XCTAssertTrue(sheet.toggles["IncludeCompletedToggle"].exists)
        XCTAssertTrue(sheet.toggles["IncludeSubtasksToggle"].exists)
        XCTAssertTrue(sheet.toggles["SortByPriorityToggle"].exists)
    }
    
    func testExportSheet_ShouldShowTaskStatistics() {
        // Given: Export sheet is open
        app.buttons["ExportMarkdownButton"].tap()
        let sheet = app.sheets.firstMatch
        
        // Then: Task statistics should be displayed
        XCTAssertTrue(sheet.staticTexts["Total Tasks:"].exists)
        XCTAssertTrue(sheet.staticTexts["Completed Tasks:"].exists)
        XCTAssertTrue(sheet.staticTexts["Pending Tasks:"].exists)
        XCTAssertTrue(sheet.staticTexts["Total Subtasks:"].exists)
    }
    
    func testExportSheet_ShouldShowExportOptions() {
        // Given: Export sheet is open
        app.buttons["ExportMarkdownButton"].tap()
        let sheet = app.sheets.firstMatch
        
        // Then: Export option toggles should be visible and interactive
        let includeCompletedToggle = sheet.toggles["IncludeCompletedToggle"]
        let includeSubtasksToggle = sheet.toggles["IncludeSubtasksToggle"]
        let sortByPriorityToggle = sheet.toggles["SortByPriorityToggle"]
        
        XCTAssertTrue(includeCompletedToggle.exists)
        XCTAssertTrue(includeSubtasksToggle.exists)
        XCTAssertTrue(sortByPriorityToggle.exists)
        
        // And: Toggles should be interactive
        XCTAssertTrue(includeCompletedToggle.isEnabled)
        XCTAssertTrue(includeSubtasksToggle.isEnabled)
        XCTAssertTrue(sortByPriorityToggle.isEnabled)
    }
    
    // MARK: - Tab Navigation Tests
    
    func testMarkdownImportExportTab_ShouldBeVisible() {
        // Given: App is launched
        // When: Looking at the tab bar
        // Then: Import/Export tab should be visible
        XCTAssertTrue(app.tabBars.buttons["Import/Export"].exists)
    }
    
    func testMarkdownImportExportTab_ShouldNavigateCorrectly() {
        // Given: User is on the Tasks tab
        // When: Tapping the Import/Export tab
        app.tabBars.buttons["Import/Export"].tap()
        
        // Then: Should navigate to the Import/Export view
        XCTAssertTrue(app.staticTexts["Markdown Import/Export"].exists)
        XCTAssertTrue(app.buttons["ChooseFileButton"].exists)
    }
    
    // MARK: - Accessibility Tests
    
    func testImportButton_ShouldHaveCorrectAccessibilityLabel() {
        // Given: User is on the Tasks tab
        // When: Looking at the Import from Markdown button
        let importButton = app.buttons["ImportMarkdownButton"]
        
        // Then: Button should have correct accessibility identifier
        XCTAssertTrue(importButton.exists)
        XCTAssertEqual(importButton.identifier, "ImportMarkdownButton")
    }
    
    func testExportButton_ShouldHaveCorrectAccessibilityLabel() {
        // Given: User is on the Tasks tab
        // When: Looking at the Export to Markdown button
        let exportButton = app.buttons["ExportMarkdownButton"]
        
        // Then: Button should have correct accessibility identifier
        XCTAssertTrue(exportButton.exists)
        XCTAssertEqual(exportButton.identifier, "ExportMarkdownButton")
    }
    
    func testImportSheet_ShouldHaveCorrectAccessibilityElements() {
        // Given: Import sheet is open
        app.buttons["ImportMarkdownButton"].tap()
        let sheet = app.sheets.firstMatch
        
        // Then: Key elements should have accessibility identifiers
        XCTAssertTrue(sheet.buttons["ChooseFileButton"].exists)
        XCTAssertEqual(sheet.buttons["ChooseFileButton"].identifier, "ChooseFileButton")
    }
    
    func testExportSheet_ShouldHaveCorrectAccessibilityElements() {
        // Given: Export sheet is open
        app.buttons["ExportMarkdownButton"].tap()
        let sheet = app.sheets.firstMatch
        
        // Then: Key elements should have accessibility identifiers
        XCTAssertTrue(sheet.buttons["ExportButton"].exists)
        XCTAssertEqual(sheet.buttons["ExportButton"].identifier, "ExportButton")
        XCTAssertTrue(sheet.toggles["IncludeCompletedToggle"].exists)
        XCTAssertTrue(sheet.toggles["IncludeSubtasksToggle"].exists)
        XCTAssertTrue(sheet.toggles["SortByPriorityToggle"].exists)
    }
    
    // MARK: - Integration Tests
    
    func testImportAndExportFlow_ShouldWorkEndToEnd() {
        // Given: User wants to import and then export tasks
        
        // When: Opening the import sheet
        app.buttons["ImportMarkdownButton"].tap()
        let importSheet = app.sheets.firstMatch
        
        // Then: Import sheet should be visible
        XCTAssertTrue(importSheet.exists)
        
        // When: Closing import sheet and opening export sheet
        importSheet.buttons["Cancel"].tap()
        app.buttons["ExportMarkdownButton"].tap()
        let exportSheet = app.sheets.firstMatch
        
        // Then: Export sheet should be visible
        XCTAssertTrue(exportSheet.exists)
        
        // When: Closing export sheet
        exportSheet.buttons["Cancel"].tap()
        
        // Then: Should return to main task view
        XCTAssertTrue(app.buttons["ImportMarkdownButton"].exists)
        XCTAssertTrue(app.buttons["ExportMarkdownButton"].exists)
    }
    
    func testSheetDismissal_ShouldReturnToMainView() {
        // Given: Import sheet is open
        app.buttons["ImportMarkdownButton"].tap()
        let sheet = app.sheets.firstMatch
        
        // When: Dismissing the sheet
        sheet.buttons["Cancel"].tap()
        
        // Then: Should return to main task view
        XCTAssertFalse(app.sheets.firstMatch.exists)
        XCTAssertTrue(app.buttons["ImportMarkdownButton"].exists)
    }
}
