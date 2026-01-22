import XCTest

@MainActor
final class SpeechFilteringUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    func openSpeechSettings() {
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        let settingsButton = app.buttons["SpeechSettingsButton"]
        XCTAssertTrue(settingsButton.exists)
        settingsButton.click()
    }
    
    func testSpeechFiltering_ShouldShowFilterSection() throws {
        openSpeechSettings()
        let filterSection = app.staticTexts["FilterSectionTitle"]
        XCTAssertTrue(filterSection.exists)
        XCTAssertTrue(app.switches["FilterEnabledToggle"].exists)
    }
    
    func testSpeechFiltering_ShouldToggleFilterEnabled() throws {
        openSpeechSettings()
        let filterToggle = app.switches["FilterEnabledToggle"]
        XCTAssertTrue(filterToggle.exists)
        let initialValue = filterToggle.value as? String
        filterToggle.click()
        let newValue = filterToggle.value as? String
        XCTAssertNotEqual(initialValue, newValue)
    }
    
    func testSpeechFiltering_ShouldShowPriorityFilter() throws {
        openSpeechSettings()
        let prioritySection = app.staticTexts["PriorityFilterSection"]
        XCTAssertTrue(prioritySection.exists)
        XCTAssertTrue(app.checkBoxes["HighPriorityCheckbox"].exists)
        XCTAssertTrue(app.checkBoxes["MediumPriorityCheckbox"].exists)
        XCTAssertTrue(app.checkBoxes["LowPriorityCheckbox"].exists)
    }
    
    func testSpeechFiltering_ShouldTogglePriorityFilters() throws {
        openSpeechSettings()
        let highCheckbox = app.checkBoxes["HighPriorityCheckbox"]
        let mediumCheckbox = app.checkBoxes["MediumPriorityCheckbox"]
        
        XCTAssertTrue(highCheckbox.exists)
        XCTAssertTrue(mediumCheckbox.exists)
        
        highCheckbox.click()
        mediumCheckbox.click()
        
        // Verify checkboxes are toggled
        XCTAssertTrue(highCheckbox.isSelected)
        XCTAssertTrue(mediumCheckbox.isSelected)
    }
    
    func testSpeechFiltering_ShouldShowProjectFilter() throws {
        openSpeechSettings()
        let projectSection = app.staticTexts["ProjectFilterSection"]
        XCTAssertTrue(projectSection.exists)
        XCTAssertTrue(app.textFields["ProjectFilterTextField"].exists)
    }
    
    func testSpeechFiltering_ShouldAddProjectFilter() throws {
        openSpeechSettings()
        let projectField = app.textFields["ProjectFilterTextField"]
        XCTAssertTrue(projectField.exists)
        
        projectField.click()
        projectField.typeText("Work")
        app.buttons["AddProjectButton"].click()
        
        // Verify project was added to filter list
        XCTAssertTrue(app.staticTexts["Work"].exists)
    }
    
    func testSpeechFiltering_ShouldShowCompletionFilter() throws {
        openSpeechSettings()
        let completionSection = app.staticTexts["CompletionFilterSection"]
        XCTAssertTrue(completionSection.exists)
        XCTAssertTrue(app.checkBoxes["PendingCheckbox"].exists)
        XCTAssertTrue(app.checkBoxes["CompletedCheckbox"].exists)
    }
    
    func testSpeechFiltering_ShouldToggleCompletionFilters() throws {
        openSpeechSettings()
        let pendingCheckbox = app.checkBoxes["PendingCheckbox"]
        let completedCheckbox = app.checkBoxes["CompletedCheckbox"]
        
        XCTAssertTrue(pendingCheckbox.exists)
        XCTAssertTrue(completedCheckbox.exists)
        
        pendingCheckbox.click()
        
        XCTAssertTrue(pendingCheckbox.isSelected)
        XCTAssertFalse(completedCheckbox.isSelected)
    }
    
    func testSpeechFiltering_ShouldShowDateFilter() throws {
        openSpeechSettings()
        let dateSection = app.staticTexts["DateFilterSection"]
        XCTAssertTrue(dateSection.exists)
        XCTAssertTrue(app.pickers["DateFilterPicker"].exists)
    }
    
    func testSpeechFiltering_ShouldChangeDateFilter() throws {
        openSpeechSettings()
        let datePicker = app.pickers["DateFilterPicker"]
        XCTAssertTrue(datePicker.exists)
        
        datePicker.click()
        let menuItems = datePicker.menuItems.allElementsBoundByIndex
        if let todayOption = menuItems.first(where: { $0.title.contains("Today") }) {
            todayOption.click()
            let summary = app.staticTexts["FilterSummary"]
            XCTAssertTrue(summary.label.contains("Today"))
        }
    }
    
    func testSpeechFiltering_ShouldShowFilterSummary() throws {
        openSpeechSettings()
        let summary = app.staticTexts["FilterSummary"]
        XCTAssertTrue(summary.exists)
        XCTAssertTrue(summary.label.contains("All tasks"))
    }
    
    func testSpeechFiltering_ShouldResetFilters() throws {
        openSpeechSettings()
        
        // Set some filters
        app.checkBoxes["HighPriorityCheckbox"].click()
        app.textFields["ProjectFilterTextField"].click()
        app.textFields["ProjectFilterTextField"].typeText("Work")
        app.buttons["AddProjectButton"].click()
        
        // Reset
        let resetButton = app.buttons["ResetFiltersButton"]
        XCTAssertTrue(resetButton.exists)
        resetButton.click()
        
        // Verify filters are reset
        XCTAssertFalse(app.checkBoxes["HighPriorityCheckbox"].isSelected)
        XCTAssertFalse(app.staticTexts["Work"].exists)
    }
    
    func testSpeechFiltering_ShouldHaveAccessibilityIdentifiers() throws {
        openSpeechSettings()
        XCTAssertTrue(app.switches["FilterEnabledToggle"].exists)
        XCTAssertTrue(app.checkBoxes["HighPriorityCheckbox"].exists)
        XCTAssertTrue(app.checkBoxes["MediumPriorityCheckbox"].exists)
        XCTAssertTrue(app.checkBoxes["LowPriorityCheckbox"].exists)
        XCTAssertTrue(app.textFields["ProjectFilterTextField"].exists)
        XCTAssertTrue(app.buttons["AddProjectButton"].exists)
        XCTAssertTrue(app.checkBoxes["PendingCheckbox"].exists)
        XCTAssertTrue(app.checkBoxes["CompletedCheckbox"].exists)
        XCTAssertTrue(app.pickers["DateFilterPicker"].exists)
        XCTAssertTrue(app.buttons["ResetFiltersButton"].exists)
        XCTAssertTrue(app.staticTexts["FilterSummary"].exists)
    }
} 