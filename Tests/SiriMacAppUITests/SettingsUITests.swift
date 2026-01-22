import XCTest

/// Project 4, Task 4.4: Settings UI (TDD)
/// RED PHASE: Comprehensive failing UI tests for settings interface
///
/// Test Coverage:
/// - Settings window design and navigation
/// - Hotkey configuration UI
/// - Menu customization UI
/// - User preferences UI
/// - Settings validation and persistence
/// - Settings search and filtering
final class SettingsUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    override func tearDownWithError() throws {
        app = nil
    }
    
    // MARK: - Task 4.4.1: Settings Window Design Tests
    
    /// RED PHASE: Test that settings window can be opened
    func testSettingsWindow_ShouldOpen() throws {
        // When - Open settings via menu or keyboard shortcut
        app.menuBars.menuBarItems["SiriMacApp"].click()
        app.menuBars.menuItems["Preferences..."].click()
        
        // Then
        let settingsWindow = app.windows["Settings"]
        XCTAssertTrue(settingsWindow.exists, "Settings window should exist")
        XCTAssertTrue(settingsWindow.isHittable, "Settings window should be visible")
    }
    
    /// RED PHASE: Test that settings window has sidebar navigation
    func testSettingsWindow_ShouldHaveSidebarNavigation() throws {
        // Given
        openSettingsWindow()
        
        // Then
        let sidebar = app.outlines["SettingsSidebar"]
        XCTAssertTrue(sidebar.exists, "Settings sidebar should exist")
        
        // Check for navigation items
        XCTAssertTrue(sidebar.outlineRows["General"].exists, "General section should exist")
        XCTAssertTrue(sidebar.outlineRows["Hotkeys"].exists, "Hotkeys section should exist")
        XCTAssertTrue(sidebar.outlineRows["Menu"].exists, "Menu section should exist")
        XCTAssertTrue(sidebar.outlineRows["Privacy"].exists, "Privacy section should exist")
        XCTAssertTrue(sidebar.outlineRows["Advanced"].exists, "Advanced section should exist")
    }
    
    /// RED PHASE: Test that settings window can be closed
    func testSettingsWindow_ShouldClose() throws {
        // Given
        openSettingsWindow()
        let settingsWindow = app.windows["Settings"]
        XCTAssertTrue(settingsWindow.exists)
        
        // When - Close via button or keyboard shortcut
        settingsWindow.buttons[XCUIIdentifierCloseWindow].click()
        
        // Then
        XCTAssertFalse(settingsWindow.exists, "Settings window should close")
    }
    
    // MARK: - Task 4.4.2: Settings Navigation Tests
    
    /// RED PHASE: Test navigation to General settings
    func testSettingsNavigation_ShouldShowGeneralSettings() throws {
        // Given
        openSettingsWindow()
        
        // When
        app.outlines["SettingsSidebar"].outlineRows["General"].click()
        
        // Then
        let generalView = app.scrollViews["GeneralSettingsView"]
        XCTAssertTrue(generalView.exists, "General settings view should be displayed")
        
        // Check for general setting controls
        XCTAssertTrue(app.checkBoxes["LaunchAtLogin"].exists, "Launch at login checkbox should exist")
        XCTAssertTrue(app.checkBoxes["ShowInMenuBar"].exists, "Show in menu bar checkbox should exist")
        XCTAssertTrue(app.checkBoxes["AutoCheckUpdates"].exists, "Auto check updates checkbox should exist")
    }
    
    /// RED PHASE: Test navigation to Hotkeys settings
    func testSettingsNavigation_ShouldShowHotkeySettings() throws {
        // Given
        openSettingsWindow()
        
        // When
        app.outlines["SettingsSidebar"].outlineRows["Hotkeys"].click()
        
        // Then
        let hotkeyView = app.scrollViews["HotkeySettingsView"]
        XCTAssertTrue(hotkeyView.exists, "Hotkey settings view should be displayed")
        
        // Check for hotkey configuration controls
        XCTAssertTrue(app.buttons["RecordHotkey"].exists, "Record hotkey button should exist")
        XCTAssertTrue(app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'Current Hotkey'")).element.exists,
                     "Current hotkey label should exist")
    }
    
    /// RED PHASE: Test navigation to Menu settings
    func testSettingsNavigation_ShouldShowMenuSettings() throws {
        // Given
        openSettingsWindow()
        
        // When
        app.outlines["SettingsSidebar"].outlineRows["Menu"].click()
        
        // Then
        let menuView = app.scrollViews["MenuSettingsView"]
        XCTAssertTrue(menuView.exists, "Menu settings view should be displayed")
        
        // Check for menu customization controls
        XCTAssertTrue(app.popUpButtons["ThemeSelector"].exists, "Theme selector should exist")
        XCTAssertTrue(app.popUpButtons["SizeSelector"].exists, "Size selector should exist")
        XCTAssertTrue(app.tables["MenuItemsTable"].exists, "Menu items table should exist")
    }
    
    /// RED PHASE: Test navigation to Privacy settings
    func testSettingsNavigation_ShouldShowPrivacySettings() throws {
        // Given
        openSettingsWindow()
        
        // When
        app.outlines["SettingsSidebar"].outlineRows["Privacy"].click()
        
        // Then
        let privacyView = app.scrollViews["PrivacySettingsView"]
        XCTAssertTrue(privacyView.exists, "Privacy settings view should be displayed")
        
        // Check for privacy controls
        XCTAssertTrue(app.checkBoxes["EnableAnalytics"].exists, "Enable analytics checkbox should exist")
        XCTAssertTrue(app.checkBoxes["EnableNotifications"].exists, "Enable notifications checkbox should exist")
        XCTAssertTrue(app.textFields["DataRetentionDays"].exists, "Data retention field should exist")
    }
    
    // MARK: - Task 4.4.3: Settings Validation Tests
    
    /// RED PHASE: Test that hotkey validation shows errors
    func testSettingsValidation_ShouldShowHotkeyErrors() throws {
        // Given
        openSettingsWindow()
        navigateToHotkeySettings()
        
        // When - Try to set invalid hotkey (no modifiers)
        let recordButton = app.buttons["RecordHotkey"]
        recordButton.click()
        
        // Simulate pressing a key without modifiers
        app.typeKey("a", modifierFlags: [])
        
        // Then
        let errorMessage = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'modifier'")).element
        XCTAssertTrue(errorMessage.exists, "Should show validation error for missing modifiers")
    }
    
    /// RED PHASE: Test that data retention validates numeric input
    func testSettingsValidation_ShouldValidateNumericInput() throws {
        // Given
        openSettingsWindow()
        navigateToPrivacySettings()
        
        // When - Enter invalid retention days
        let retentionField = app.textFields["DataRetentionDays"]
        retentionField.click()
        retentionField.typeText("-5")
        
        // Then
        let errorMessage = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'must be positive'")).element
        XCTAssertTrue(errorMessage.exists, "Should show validation error for negative value")
    }
    
    /// RED PHASE: Test that URL validation works
    func testSettingsValidation_ShouldValidateURLInput() throws {
        // Given
        openSettingsWindow()
        navigateToAdvancedSettings()
        
        // When - Enter invalid URL
        let urlField = app.textFields["CustomAPIEndpoint"]
        urlField.click()
        urlField.typeText("not a valid url")
        
        // Then
        let errorMessage = app.staticTexts.containing(NSPredicate(format: "label CONTAINS 'valid URL'")).element
        XCTAssertTrue(errorMessage.exists, "Should show validation error for invalid URL")
    }
    
    // MARK: - Task 4.4.4: Settings Persistence Tests
    
    /// RED PHASE: Test that settings changes are saved automatically
    func testSettingsPersistence_ShouldSaveAutomatically() throws {
        // Given
        openSettingsWindow()
        navigateToGeneralSettings()
        
        // When - Change a setting
        let launchAtLoginCheckbox = app.checkBoxes["LaunchAtLogin"]
        let initialState = launchAtLoginCheckbox.value as? Int == 1
        launchAtLoginCheckbox.click()
        
        // Close and reopen settings
        closeSettingsWindow()
        openSettingsWindow()
        navigateToGeneralSettings()
        
        // Then
        let newState = app.checkBoxes["LaunchAtLogin"].value as? Int == 1
        XCTAssertNotEqual(initialState, newState, "Setting should persist after reopening")
    }
    
    /// RED PHASE: Test that reset to defaults button works
    func testSettingsPersistence_ShouldResetToDefaults() throws {
        // Given
        openSettingsWindow()
        navigateToGeneralSettings()
        
        // Change multiple settings
        app.checkBoxes["LaunchAtLogin"].click()
        app.checkBoxes["ShowInMenuBar"].click()
        
        // When - Click reset button
        app.buttons["ResetToDefaults"].click()
        
        // Confirm reset dialog
        app.sheets.buttons["Reset"].click()
        
        // Then
        XCTAssertEqual(app.checkBoxes["LaunchAtLogin"].value as? Int, 0, "Should reset to default (unchecked)")
        XCTAssertEqual(app.checkBoxes["ShowInMenuBar"].value as? Int, 1, "Should reset to default (checked)")
    }
    
    // MARK: - Task 4.4.5: Settings Search Tests
    
    /// RED PHASE: Test that settings search works
    func testSettingsSearch_ShouldFilterSettings() throws {
        // Given
        openSettingsWindow()
        
        // When - Search for "hotkey"
        let searchField = app.searchFields["SettingsSearch"]
        searchField.click()
        searchField.typeText("hotkey")
        
        // Then
        let sidebar = app.outlines["SettingsSidebar"]
        XCTAssertTrue(sidebar.outlineRows["Hotkeys"].exists, "Hotkey section should be visible")
        XCTAssertFalse(sidebar.outlineRows["Privacy"].exists, "Unrelated sections should be hidden")
    }
    
    /// RED PHASE: Test that search highlights matching settings
    func testSettingsSearch_ShouldHighlightMatches() throws {
        // Given
        openSettingsWindow()
        navigateToGeneralSettings()
        
        // When - Search for "launch"
        let searchField = app.searchFields["SettingsSearch"]
        searchField.click()
        searchField.typeText("launch")
        
        // Then
        let launchCheckbox = app.checkBoxes["LaunchAtLogin"]
        // Highlighted elements should be emphasized (test via accessibility or visual state)
        XCTAssertTrue(launchCheckbox.exists, "Matching setting should be visible")
    }
    
    // MARK: - Task 4.4.6: Settings Export/Import Tests
    
    /// RED PHASE: Test that settings can be exported
    func testSettingsExport_ShouldExportToFile() throws {
        // Given
        openSettingsWindow()
        navigateToAdvancedSettings()
        
        // When - Click export button
        app.buttons["ExportSettings"].click()
        
        // Then
        let savePanel = app.dialogs["Export Settings"]
        XCTAssertTrue(savePanel.exists, "Save panel should appear")
        XCTAssertTrue(savePanel.popUpButtons["FileFormat"].exists, "Format selector should exist")
    }
    
    /// RED PHASE: Test that settings can be imported
    func testSettingsImport_ShouldImportFromFile() throws {
        // Given
        openSettingsWindow()
        navigateToAdvancedSettings()
        
        // When - Click import button
        app.buttons["ImportSettings"].click()
        
        // Then
        let openPanel = app.dialogs["Import Settings"]
        XCTAssertTrue(openPanel.exists, "Open panel should appear")
    }
    
    // MARK: - Helper Methods
    
    private func openSettingsWindow() {
        app.menuBars.menuBarItems["SiriMacApp"].click()
        app.menuBars.menuItems["Preferences..."].click()
        
        // Wait for window to appear
        let settingsWindow = app.windows["Settings"]
        _ = settingsWindow.waitForExistence(timeout: 2.0)
    }
    
    private func closeSettingsWindow() {
        let settingsWindow = app.windows["Settings"]
        settingsWindow.buttons[XCUIIdentifierCloseWindow].click()
    }
    
    private func navigateToGeneralSettings() {
        app.outlines["SettingsSidebar"].outlineRows["General"].click()
        sleep(1) // Wait for view transition
    }
    
    private func navigateToHotkeySettings() {
        app.outlines["SettingsSidebar"].outlineRows["Hotkeys"].click()
        sleep(1) // Wait for view transition
    }
    
    private func navigateToMenuSettings() {
        app.outlines["SettingsSidebar"].outlineRows["Menu"].click()
        sleep(1) // Wait for view transition
    }
    
    private func navigateToPrivacySettings() {
        app.outlines["SettingsSidebar"].outlineRows["Privacy"].click()
        sleep(1) // Wait for view transition
    }
    
    private func navigateToAdvancedSettings() {
        app.outlines["SettingsSidebar"].outlineRows["Advanced"].click()
        sleep(1) // Wait for view transition
    }
}

