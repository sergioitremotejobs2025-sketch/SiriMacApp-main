import XCTest
@testable import SiriMacApp

/// Project 4, Task 4.3: User Preferences (TDD)
/// RED PHASE: Comprehensive failing tests for user preferences system
///
/// Test Coverage:
/// - User preferences model (all preference types and defaults)
/// - Persistence (save/load/migrate preferences)
/// - Migration (version upgrades and data migration)
/// - Validation (preference value validation)
/// - Integration (with app settings and configuration)
@MainActor
final class UserPreferencesTests: XCTestCase {
    
    var preferencesManager: UserPreferencesManager!
    var mockPersistence: MockUserPreferencesPersistence!
    var testUserDefaults: UserDefaults!
    
    override func setUp() async throws {
        let suiteName = "test_user_preferences_\(UUID().uuidString)"
        testUserDefaults = UserDefaults(suiteName: suiteName)!
        testUserDefaults.removePersistentDomain(forName: suiteName)
        
        mockPersistence = MockUserPreferencesPersistence()
        preferencesManager = UserPreferencesManager(persistence: mockPersistence)
    }
    
    override func tearDown() async throws {
        preferencesManager = nil
        mockPersistence = nil
        testUserDefaults = nil
    }
    
    // MARK: - Task 4.3.1: User Preferences Model Tests
    
    /// RED PHASE: Test that default preferences are correctly initialized
    func testUserPreferences_ShouldHaveCorrectDefaults() async {
        // When
        let preferences = await preferencesManager.getPreferences()
        
        // Then
        XCTAssertEqual(preferences.launchAtLogin, false, "Launch at login should default to false")
        XCTAssertEqual(preferences.showInMenuBar, true, "Show in menu bar should default to true")
        XCTAssertEqual(preferences.autoCheckUpdates, true, "Auto check updates should default to true")
        XCTAssertEqual(preferences.enableAnalytics, false, "Enable analytics should default to false")
        XCTAssertEqual(preferences.enableNotifications, true, "Enable notifications should default to true")
        XCTAssertEqual(preferences.defaultAIProvider, .openAI, "Default AI provider should be OpenAI")
        XCTAssertEqual(preferences.language, .english, "Default language should be English")
        XCTAssertEqual(preferences.dataRetentionDays, 30, "Data retention should default to 30 days")
    }
    
    /// RED PHASE: Test that preferences can be updated individually
    func testUserPreferences_ShouldAllowIndividualUpdates() async {
        // When
        let setResult = await preferencesManager.setPreference(.launchAtLogin, value: true)
        XCTAssertTrue(setResult.isSuccess, "Setting preference should succeed")
        let preferences = await preferencesManager.getPreferences()
        
        // Then
        XCTAssertTrue(preferences.launchAtLogin, "Launch at login should be updated")
    }
    
    /// RED PHASE: Test that preference updates trigger notifications
    func testUserPreferences_ShouldTriggerNotificationOnUpdate() async {
        // Given
        let expectation = expectation(forNotification: .userPreferenceChanged, object: nil)
        
        // When
        let setResult = await preferencesManager.setPreference(.showInMenuBar, value: false)
        XCTAssertTrue(setResult.isSuccess, "Setting preference should succeed")
        
        // Then
        await fulfillment(of: [expectation], timeout: 1.0)
    }
    
    /// RED PHASE: Test that preferences support bulk updates
    func testUserPreferences_ShouldSupportBulkUpdates() async {
        // Given
        var updates: [PreferenceKey: Any] = [:]
        updates[.launchAtLogin] = true
        updates[.showInMenuBar] = false
        updates[.defaultAIProvider] = AIProvider.anthropic
        
        // When
        let result = await preferencesManager.updatePreferences(updates)
        let preferences = await preferencesManager.getPreferences()
        
        // Then
        XCTAssertTrue(result.isSuccess, "Bulk update should succeed")
        XCTAssertTrue(preferences.launchAtLogin, "Launch at login should be updated")
        XCTAssertFalse(preferences.showInMenuBar, "Show in menu bar should be updated")
        XCTAssertEqual(preferences.defaultAIProvider, .anthropic, "AI provider should be updated")
    }
    
    /// RED PHASE: Test that invalid preference values are rejected
    func testUserPreferences_ShouldRejectInvalidValues() async {
        // When
        let result = await preferencesManager.setPreference(.dataRetentionDays, value: -5)
        
        // Then
        XCTAssertFalse(result.isSuccess, "Should reject negative retention days")
        XCTAssertEqual(result.error, .invalidValue, "Error should indicate invalid value")
    }
    
    // MARK: - Task 4.3.2: Preference Persistence Tests
    
    /// RED PHASE: Test that preferences are saved to persistence
    func testPreferencePersistence_ShouldSavePreferences() async {
        // Given
        let setResult = await preferencesManager.setPreference(.launchAtLogin, value: true)
        XCTAssertTrue(setResult.isSuccess, "Setting preference should succeed")
        
        // When
        let result = await preferencesManager.savePreferences()
        
        // Then
        XCTAssertTrue(result.isSuccess, "Save should succeed")
        XCTAssertTrue(mockPersistence.saveCalled, "Should call persistence save")
        XCTAssertNotNil(mockPersistence.savedPreferences, "Should save preferences")
    }
    
    /// RED PHASE: Test that preferences are loaded from persistence
    func testPreferencePersistence_ShouldLoadPreferences() async {
        // Given
        var savedPrefs = UserPreferences.default
        savedPrefs.launchAtLogin = true
        savedPrefs.defaultAIProvider = .anthropic
        mockPersistence.preferencesToLoad = savedPrefs
        
        // When
        let loadedPreferences = await preferencesManager.loadPreferences()
        
        // Then
        XCTAssertTrue(mockPersistence.loadCalled, "Should call persistence load")
        XCTAssertTrue(loadedPreferences.launchAtLogin, "Should load launch at login preference")
        XCTAssertEqual(loadedPreferences.defaultAIProvider, .anthropic, "Should load AI provider preference")
    }
    
    /// RED PHASE: Test that persistence failures are handled gracefully
    func testPreferencePersistence_ShouldHandleFailures() async {
        // Given
        mockPersistence.shouldFailSave = true
        
        // When
        let result = await preferencesManager.savePreferences()
        
        // Then
        XCTAssertFalse(result.isSuccess, "Should indicate save failure")
        XCTAssertEqual(result.error, .persistenceFailure, "Error should indicate persistence failure")
    }
    
    /// RED PHASE: Test that corrupted preference data is handled gracefully
    func testPreferencePersistence_ShouldHandleCorruptedData() async {
        // Given
        mockPersistence.shouldReturnCorruptedData = true
        
        // When
        let loadedPreferences = await preferencesManager.loadPreferences()
        
        // Then
        XCTAssertEqual(loadedPreferences, UserPreferences.default, "Should return default preferences for corrupted data")
    }
    
    /// RED PHASE: Test that preferences persist across sessions
    func testPreferencePersistence_ShouldPersistAcrossSessions() async {
        // Given
        let setResult = await preferencesManager.setPreference(.enableNotifications, value: false)
        XCTAssertTrue(setResult.isSuccess, "Setting preference should succeed")
        let saveResult = await preferencesManager.savePreferences()
        XCTAssertTrue(saveResult.isSuccess, "Saving preferences should succeed")
        
        // When - Create new manager instance
        let newManager = UserPreferencesManager(persistence: mockPersistence)
        let loadedPreferences = await newManager.loadPreferences()
        
        // Then
        XCTAssertFalse(loadedPreferences.enableNotifications, "Preferences should persist across sessions")
    }
    
    // MARK: - Task 4.3.3: Preference Migration Tests
    
    /// RED PHASE: Test that preferences migrate from version 1.0 to 2.0
    func testPreferenceMigration_ShouldMigrateFromV1ToV2() async {
        // Given - Old format preferences (version 1.0)
        mockPersistence.savedPreferencesVersion = "1.0"
        mockPersistence.shouldRequireMigration = true
        
        // When
        let migrationResult = await preferencesManager.migratePreferences()
        
        // Then
        XCTAssertTrue(migrationResult.isSuccess, "Migration should succeed")
        XCTAssertEqual(migrationResult.migratedVersion, "2.0", "Should migrate to version 2.0")
    }
    
    /// RED PHASE: Test that new preferences are added during migration
    func testPreferenceMigration_ShouldAddNewPreferences() async {
        // Given - Old preferences missing new fields
        let oldPrefs = UserPreferences.default
        mockPersistence.preferencesToLoad = oldPrefs
        mockPersistence.savedPreferencesVersion = "1.0"
        
        // When
        let _ = await preferencesManager.migratePreferences()
        let migratedPrefs = await preferencesManager.getPreferences()
        
        // Then
        // New fields should have default values
        XCTAssertEqual(migratedPrefs.enableAnalytics, false, "New preference should have default value")
    }
    
    /// RED PHASE: Test that migration preserves existing preferences
    func testPreferenceMigration_ShouldPreserveExistingPreferences() async {
        // Given
        var oldPrefs = UserPreferences.default
        oldPrefs.launchAtLogin = true
        oldPrefs.language = .spanish
        mockPersistence.preferencesToLoad = oldPrefs
        mockPersistence.savedPreferencesVersion = "1.0"
        
        // When
        let _ = await preferencesManager.migratePreferences()
        let migratedPrefs = await preferencesManager.getPreferences()
        
        // Then
        XCTAssertTrue(migratedPrefs.launchAtLogin, "Existing preference should be preserved")
        XCTAssertEqual(migratedPrefs.language, .spanish, "Existing preference should be preserved")
    }
    
    /// RED PHASE: Test that migration handles incompatible data gracefully
    func testPreferenceMigration_ShouldHandleIncompatibleData() async {
        // Given
        mockPersistence.shouldReturnIncompatibleData = true
        
        // When
        let migrationResult = await preferencesManager.migratePreferences()
        
        // Then
        XCTAssertFalse(migrationResult.isSuccess, "Migration should fail for incompatible data")
        XCTAssertEqual(migrationResult.error, .migrationFailure, "Error should indicate migration failure")
    }
    
    /// RED PHASE: Test that migration tracks version history
    func testPreferenceMigration_ShouldTrackVersionHistory() async {
        // Given
        mockPersistence.savedPreferencesVersion = "1.0"
        
        // When
        let _ = await preferencesManager.migratePreferences()
        let history = await preferencesManager.getMigrationHistory()
        
        // Then
        XCTAssertEqual(history.count, 1, "Should have one migration record")
        XCTAssertEqual(history.first?.fromVersion, "1.0", "Should record source version")
        XCTAssertEqual(history.first?.toVersion, "2.0", "Should record target version")
    }
    
    // MARK: - Task 4.3.4: Preference Validation Tests
    
    /// RED PHASE: Test that boolean preferences are validated
    func testPreferenceValidation_ShouldValidateBooleanPreferences() async {
        // When
        let validResult = await preferencesManager.validatePreference(.launchAtLogin, value: true)
        let invalidResult = await preferencesManager.validatePreference(.launchAtLogin, value: "invalid")
        
        // Then
        XCTAssertTrue(validResult.isValid, "Valid boolean should be accepted")
        XCTAssertFalse(invalidResult.isValid, "Invalid type should be rejected")
    }
    
    /// RED PHASE: Test that enum preferences are validated
    func testPreferenceValidation_ShouldValidateEnumPreferences() async {
        // When
        let validResult = await preferencesManager.validatePreference(.defaultAIProvider, value: AIProvider.openAI)
        let invalidResult = await preferencesManager.validatePreference(.defaultAIProvider, value: "invalid_provider")
        
        // Then
        XCTAssertTrue(validResult.isValid, "Valid enum value should be accepted")
        XCTAssertFalse(invalidResult.isValid, "Invalid enum value should be rejected")
    }
    
    /// RED PHASE: Test that numeric preferences are validated with ranges
    func testPreferenceValidation_ShouldValidateNumericRanges() async {
        // When
        let validResult = await preferencesManager.validatePreference(.dataRetentionDays, value: 30)
        let tooLowResult = await preferencesManager.validatePreference(.dataRetentionDays, value: -1)
        let tooHighResult = await preferencesManager.validatePreference(.dataRetentionDays, value: 10000)
        
        // Then
        XCTAssertTrue(validResult.isValid, "Valid range should be accepted")
        XCTAssertFalse(tooLowResult.isValid, "Negative value should be rejected")
        XCTAssertFalse(tooHighResult.isValid, "Excessive value should be rejected")
    }
    
    /// RED PHASE: Test that string preferences are validated
    func testPreferenceValidation_ShouldValidateStringPreferences() async {
        // When
        let validResult = await preferencesManager.validatePreference(.customAPIEndpoint, value: "https://api.example.com")
        let invalidResult = await preferencesManager.validatePreference(.customAPIEndpoint, value: "not a url")
        
        // Then
        XCTAssertTrue(validResult.isValid, "Valid URL should be accepted")
        XCTAssertFalse(invalidResult.isValid, "Invalid URL should be rejected")
    }
    
    // MARK: - Task 4.3.5: Preference Categories Tests
    
    /// RED PHASE: Test that preferences are organized by category
    func testPreferenceCategories_ShouldOrganizePreferences() async {
        // When
        let categories = await preferencesManager.getPreferenceCategories()
        
        // Then
        XCTAssertTrue(categories.contains(.general), "Should have general category")
        XCTAssertTrue(categories.contains(.appearance), "Should have appearance category")
        XCTAssertTrue(categories.contains(.privacy), "Should have privacy category")
        XCTAssertTrue(categories.contains(.advanced), "Should have advanced category")
    }
    
    /// RED PHASE: Test that preferences can be retrieved by category
    func testPreferenceCategories_ShouldRetrieveByCategory() async {
        // When
        let generalPrefs = await preferencesManager.getPreferences(forCategory: .general)
        
        // Then
        XCTAssertTrue(generalPrefs.contains(.launchAtLogin), "General should contain launch at login")
        XCTAssertTrue(generalPrefs.contains(.showInMenuBar), "General should contain show in menu bar")
        XCTAssertTrue(generalPrefs.contains(.autoCheckUpdates), "General should contain auto check updates")
    }
    
    /// RED PHASE: Test that category changes trigger notifications
    func testPreferenceCategories_ShouldTriggerCategoryNotifications() async {
        // Given
        let expectation = expectation(forNotification: .userPreferenceCategoryChanged, object: nil)
        
        // When
        let setResult = await preferencesManager.setPreference(.launchAtLogin, value: true)
        XCTAssertTrue(setResult.isSuccess, "Setting preference should succeed")
        
        // Then
        await fulfillment(of: [expectation], timeout: 1.0)
    }
    
    // MARK: - Task 4.3.6: Preference Export/Import Tests
    
    /// RED PHASE: Test that preferences can be exported to JSON
    func testPreferenceExport_ShouldExportToJSON() async {
        // Given
        let setResult1 = await preferencesManager.setPreference(.launchAtLogin, value: true)
        XCTAssertTrue(setResult1.isSuccess, "Setting preference should succeed")
        let setResult2 = await preferencesManager.setPreference(.language, value: Language.spanish)
        XCTAssertTrue(setResult2.isSuccess, "Setting preference should succeed")
        
        // When
        let exportResult = await preferencesManager.exportPreferences(format: .json)
        
        // Then
        XCTAssertTrue(exportResult.isSuccess, "Export should succeed")
        XCTAssertNotNil(exportResult.data, "Should have export data")
        
        // Verify JSON structure
        if let data = exportResult.data,
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] {
            XCTAssertEqual(json["launchAtLogin"] as? Bool, true, "Should export launch at login")
            XCTAssertEqual(json["language"] as? String, "spanish", "Should export language")
        } else {
            XCTFail("Export should produce valid JSON")
        }
    }
    
    /// RED PHASE: Test that preferences can be imported from JSON
    func testPreferenceImport_ShouldImportFromJSON() async {
        // Given
        let jsonString = """
        {
            "launchAtLogin": true,
            "showInMenuBar": false,
            "language": "french",
            "dataRetentionDays": 60
        }
        """
        let jsonData = jsonString.data(using: .utf8)!
        
        // When
        let importResult = await preferencesManager.importPreferences(from: jsonData, format: .json)
        let preferences = await preferencesManager.getPreferences()
        
        // Then
        XCTAssertTrue(importResult.isSuccess, "Import should succeed")
        XCTAssertTrue(preferences.launchAtLogin, "Should import launch at login")
        XCTAssertFalse(preferences.showInMenuBar, "Should import show in menu bar")
        XCTAssertEqual(preferences.language, .french, "Should import language")
        XCTAssertEqual(preferences.dataRetentionDays, 60, "Should import data retention")
    }
    
    /// RED PHASE: Test that invalid import data is rejected
    func testPreferenceImport_ShouldRejectInvalidData() async {
        // Given
        let invalidData = "not valid json".data(using: .utf8)!
        
        // When
        let importResult = await preferencesManager.importPreferences(from: invalidData, format: .json)
        
        // Then
        XCTAssertFalse(importResult.isSuccess, "Should reject invalid data")
        XCTAssertEqual(importResult.error, .invalidImportData, "Error should indicate invalid import data")
    }
    
    /// RED PHASE: Test that import validates preference values
    func testPreferenceImport_ShouldValidateImportedValues() async {
        // Given - JSON with invalid value
        let jsonString = """
        {
            "launchAtLogin": true,
            "dataRetentionDays": -100
        }
        """
        let jsonData = jsonString.data(using: .utf8)!
        
        // When
        let importResult = await preferencesManager.importPreferences(from: jsonData, format: .json)
        
        // Then
        XCTAssertFalse(importResult.isSuccess, "Should reject invalid values in import")
        XCTAssertEqual(importResult.error, .invalidValue, "Error should indicate invalid value")
    }
    
    // MARK: - Task 4.3.7: Preference Reset Tests
    
    /// RED PHASE: Test that preferences can be reset to defaults
    func testPreferenceReset_ShouldResetToDefaults() async {
        // Given - Change some preferences
        let setResult1 = await preferencesManager.setPreference(.launchAtLogin, value: true)
        XCTAssertTrue(setResult1.isSuccess, "Setting preference should succeed")
        let setResult2 = await preferencesManager.setPreference(.language, value: Language.german)
        XCTAssertTrue(setResult2.isSuccess, "Setting preference should succeed")
        
        // When
        await preferencesManager.resetToDefaults()
        let preferences = await preferencesManager.getPreferences()
        
        // Then
        XCTAssertEqual(preferences, UserPreferences.default, "Should reset to default preferences")
    }
    
    /// RED PHASE: Test that individual preferences can be reset
    func testPreferenceReset_ShouldResetIndividualPreference() async {
        // Given
        let setResult = await preferencesManager.setPreference(.launchAtLogin, value: true)
        XCTAssertTrue(setResult.isSuccess, "Setting preference should succeed")
        
        // When
        await preferencesManager.resetPreference(.launchAtLogin)
        let preferences = await preferencesManager.getPreferences()
        
        // Then
        XCTAssertFalse(preferences.launchAtLogin, "Should reset to default value")
    }
    
    /// RED PHASE: Test that category can be reset
    func testPreferenceReset_ShouldResetCategory() async {
        // Given - Change general preferences
        let setResult1 = await preferencesManager.setPreference(.launchAtLogin, value: true)
        XCTAssertTrue(setResult1.isSuccess, "Setting preference should succeed")
        let setResult2 = await preferencesManager.setPreference(.showInMenuBar, value: false)
        XCTAssertTrue(setResult2.isSuccess, "Setting preference should succeed")
        
        // When
        await preferencesManager.resetCategory(.general)
        let preferences = await preferencesManager.getPreferences()
        
        // Then
        XCTAssertFalse(preferences.launchAtLogin, "General preference should be reset")
        XCTAssertTrue(preferences.showInMenuBar, "General preference should be reset")
    }
    
    // MARK: - Performance Tests
    
    /// RED PHASE: Test that preference retrieval is fast
    func testPreferencePerformance_ShouldRetrieveQuickly() async {
        // When
        let startTime = CFAbsoluteTimeGetCurrent()
        let _ = await preferencesManager.getPreferences()
        let duration = (CFAbsoluteTimeGetCurrent() - startTime) * 1000 // ms
        
        // Then
        XCTAssertLessThan(duration, 10, "Preference retrieval should complete in under 10ms")
    }
    
    /// RED PHASE: Test that preference updates are fast
    func testPreferencePerformance_ShouldUpdateQuickly() async {
        // When
        let startTime = CFAbsoluteTimeGetCurrent()
        let setResult = await preferencesManager.setPreference(.launchAtLogin, value: true)
        XCTAssertTrue(setResult.isSuccess, "Setting preference should succeed")
        let duration = (CFAbsoluteTimeGetCurrent() - startTime) * 1000 // ms
        
        // Then
        XCTAssertLessThan(duration, 20, "Preference update should complete in under 20ms")
    }
    
    // MARK: - Integration Tests
    
    /// RED PHASE: Test that preferences integrate with app settings
    func testPreferenceIntegration_ShouldIntegrateWithAppSettings() async {
        // Given
        let setResult = await preferencesManager.setPreference(.launchAtLogin, value: true)
        XCTAssertTrue(setResult.isSuccess, "Setting preference should succeed")
        
        // When
        let appSettingsUpdated = await preferencesManager.syncWithAppSettings()
        
        // Then
        XCTAssertTrue(appSettingsUpdated, "Should sync with app settings")
    }
    
    /// RED PHASE: Test that preference changes trigger app-wide updates
    func testPreferenceIntegration_ShouldTriggerAppWideUpdates() async {
        // Given
        let expectation = expectation(forNotification: .appSettingsChanged, object: nil)
        
        // When
        let setResult = await preferencesManager.setPreference(.enableNotifications, value: false)
        XCTAssertTrue(setResult.isSuccess, "Setting preference should succeed")
        
        // Then
        await fulfillment(of: [expectation], timeout: 1.0)
    }
}

// MARK: - Mock Objects

/// Mock persistence for user preferences testing
final class MockUserPreferencesPersistence: @unchecked Sendable, UserPreferencesPersistenceProtocol {
    var saveCalled = false
    var loadCalled = false
    var savedPreferences: UserPreferences?
    var preferencesToLoad: UserPreferences?
    var shouldFailSave = false
    var shouldReturnCorruptedData = false
    var shouldRequireMigration = false
    var shouldReturnIncompatibleData = false
    var savedPreferencesVersion = "2.0"
    
    func save(_ preferences: UserPreferences) async -> Result<Void, UserPreferencesError> {
        saveCalled = true
        savedPreferences = preferences
        
        if shouldFailSave {
            return .failure(.persistenceFailure)
        }
        
        return .success(())
    }
    
    func load() async -> Result<UserPreferences, UserPreferencesError> {
        loadCalled = true
        
        if shouldReturnCorruptedData {
            return .failure(.corruptedData)
        }
        
        if shouldReturnIncompatibleData {
            return .failure(.incompatibleData)
        }
        
        if let preferences = preferencesToLoad {
            return .success(preferences)
        }
        
        return .success(.default)
    }
    
    func getVersion() async -> String {
        return savedPreferencesVersion
    }
    
    func clear() async -> Result<Void, UserPreferencesError> {
        savedPreferences = nil
        return .success(())
    }
}
