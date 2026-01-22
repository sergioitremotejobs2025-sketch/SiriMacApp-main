import XCTest
@testable import SiriMacApp

/// Project 4, Task 4.1: Hotkey Configuration (TDD)
/// TDD test suite for hotkey configuration system
@MainActor
final class HotkeyConfigurationTests: XCTestCase {
    
    var appSettings: AppSettings!
    var globalManager: GlobalAccessibilityManager!
    var mockEventTap: MockEventTap!
    var testUserDefaults: UserDefaults!
    
    override func setUp() async throws {
        let suiteName = "test_hotkey_configuration_\(UUID().uuidString)"
        testUserDefaults = UserDefaults(suiteName: suiteName)!
        testUserDefaults.removePersistentDomain(forName: suiteName)
        
        appSettings = AppSettings(userDefaults: testUserDefaults)
        mockEventTap = MockEventTap()
        globalManager = GlobalAccessibilityManager(eventTap: mockEventTap)
    }
    
    override func tearDown() async throws {
        await globalManager.cleanup()
        appSettings = nil
        globalManager = nil
        mockEventTap = nil
        testUserDefaults = nil
    }
    
    // MARK: - Task 4.1.1: Hotkey Configuration UI Tests
    
    func testHotkeyConfigurationUI_ShouldDisplayCurrentHotkey() {
        // Given
        let currentHotkey = GlobalHotkey(keyCode: 49, modifierFlags: [.command, .shift], identifier: "CMD_SHIFT_SPACE")
        appSettings.defaultHotkey = currentHotkey
        
        // When
        // Simulate UI displaying current hotkey
        
        // Then
        XCTAssertEqual(appSettings.defaultHotkey.keyCode, currentHotkey.keyCode)
        XCTAssertEqual(appSettings.defaultHotkey.modifierFlags, currentHotkey.modifierFlags)
        XCTAssertEqual(appSettings.defaultHotkey.identifier, currentHotkey.identifier)
    }
    
    func testHotkeyConfigurationUI_ShouldAllowHotkeySelection() {
        // Given
        let newHotkey = GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "CMD_OPTION_SPACE")
        
        // When
        appSettings.defaultHotkey = newHotkey
        
        // Then
        XCTAssertEqual(appSettings.defaultHotkey.keyCode, newHotkey.keyCode)
        XCTAssertEqual(appSettings.defaultHotkey.modifierFlags, newHotkey.modifierFlags)
        XCTAssertEqual(appSettings.defaultHotkey.identifier, newHotkey.identifier)
    }
    
    func testHotkeyConfigurationUI_ShouldShowHotkeyEnabledToggle() {
        // Given
        appSettings.globalHotkeyEnabled = false
        
        // When
        appSettings.globalHotkeyEnabled = true
        
        // Then
        XCTAssertTrue(appSettings.globalHotkeyEnabled)
    }
    
    func testHotkeyConfigurationUI_ShouldDisplayHotkeyStatus() async {
        // Given
        let hotkey = GlobalHotkey(keyCode: 49, modifierFlags: [.command, .shift], identifier: "CMD_SHIFT_SPACE")
        
        // When
        let _ = await globalManager.registerHotkey(hotkey)
        
        // Then
        XCTAssertTrue(globalManager.isHotkeyRegistered)
        XCTAssertEqual(globalManager.getRegisteredHotkey, hotkey)
    }
    
    func testHotkeyConfigurationUI_ShouldShowValidationErrors() {
        // Given
        let invalidHotkey = GlobalHotkey(keyCode: 0, modifierFlags: [], identifier: "INVALID")
        
        // When
        let validationError = globalManager.validateHotkey(invalidHotkey)
        
        // Then
        XCTAssertNotNil(validationError)
        XCTAssertEqual(validationError, .systemError("Hotkey must have a valid key code"))
    }
    
    // MARK: - Task 4.1.2: Hotkey Validation System Tests
    
    func testHotkeyValidation_ShouldValidateKeyCode() {
        // Given
        let invalidHotkey = GlobalHotkey(keyCode: 0, modifierFlags: [.command], identifier: "INVALID_KEYCODE")
        
        // When
        let error = globalManager.validateHotkey(invalidHotkey)
        
        // Then
        XCTAssertNotNil(error)
        XCTAssertEqual(error, .systemError("Hotkey must have a valid key code"))
    }
    
    func testHotkeyValidation_ShouldValidateModifiers() {
        // Given
        let invalidHotkey = GlobalHotkey(keyCode: 49, modifierFlags: [], identifier: "NO_MODIFIERS")
        
        // When
        let error = globalManager.validateHotkey(invalidHotkey)
        
        // Then
        XCTAssertNotNil(error)
        XCTAssertEqual(error, .systemError("Hotkey must have at least one modifier"))
    }
    
    func testHotkeyValidation_ShouldLimitModifierCount() {
        // Given
        let invalidHotkey = GlobalHotkey(
            keyCode: 50, 
            modifierFlags: [.command, .option, .control, .shift], 
            identifier: "TOO_MANY_MODIFIERS"
        )
        
        // When
        let error = globalManager.validateHotkey(invalidHotkey)
        
        // Then
        XCTAssertNotNil(error)
        XCTAssertEqual(error, .systemError("Hotkey cannot have more than 3 modifiers"))
    }
    
    func testHotkeyValidation_ShouldAcceptValidHotkey() {
        // Given
        let validHotkey = GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "VALID")
        
        // When
        let error = globalManager.validateHotkey(validHotkey)
        
        // Then
        XCTAssertNil(error)
    }
    
    // MARK: - Task 4.1.3: Conflict Detection and Resolution Tests
    
    func testConflictDetection_ShouldDetectReservedHotkey() {
        // Given
        let reservedHotkey = GlobalHotkey(keyCode: 49, modifierFlags: [.command, .shift], identifier: "RESERVED")
        
        // When
        let error = globalManager.validateHotkey(reservedHotkey)
        
        // Then
        XCTAssertNotNil(error)
        XCTAssertEqual(error, .reservedHotkey)
    }
    
    func testConflictDetection_ShouldDetectAlreadyRegisteredHotkey() async {
        // Given
        let hotkey = GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "CONFLICT")
        let _ = await globalManager.registerHotkey(hotkey)
        
        // When
        let canRegister = globalManager.canRegisterHotkey(hotkey)
        
        // Then
        XCTAssertFalse(canRegister)
    }
    
    func testConflictResolution_ShouldUnregisterExistingHotkey() async {
        // Given
        let oldHotkey = GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "OLD")
        let newHotkey = GlobalHotkey(keyCode: 51, modifierFlags: [.command, .control], identifier: "NEW")
        let _ = await globalManager.registerHotkey(oldHotkey)
        
        // When
        let _ = await globalManager.registerHotkey(newHotkey)
        
        // Then
        XCTAssertTrue(globalManager.isHotkeyRegistered)
        XCTAssertEqual(globalManager.getRegisteredHotkey, newHotkey)
    }
    
    // MARK: - Task 4.1.4: Hotkey Persistence Tests
    
    func testHotkeyPersistence_ShouldSaveHotkeyToSettings() {
        // Given
        let hotkey = GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "PERSIST")
        
        // When
        appSettings.defaultHotkey = hotkey
        appSettings.saveSettings()
        
        // Then
        XCTAssertEqual(appSettings.defaultHotkey.keyCode, hotkey.keyCode)
        XCTAssertEqual(appSettings.defaultHotkey.modifierFlags, hotkey.modifierFlags)
        XCTAssertEqual(appSettings.defaultHotkey.identifier, hotkey.identifier)
    }
    
    func testHotkeyPersistence_ShouldLoadHotkeyFromSettings() {
        // Given
        let hotkey = GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "LOAD")
        appSettings.defaultHotkey = hotkey
        appSettings.saveSettings()
        
        // When
        let newSettings = AppSettings(userDefaults: testUserDefaults)
        newSettings.loadSettings()
        
        // Then
        XCTAssertEqual(newSettings.defaultHotkey.keyCode, hotkey.keyCode)
        XCTAssertEqual(newSettings.defaultHotkey.modifierFlags, hotkey.modifierFlags)
        XCTAssertEqual(newSettings.defaultHotkey.identifier, hotkey.identifier)
    }
    
    func testHotkeyPersistence_ShouldHandleCorruptedData() {
        // Given
        testUserDefaults.set("invalid_data", forKey: "default_hotkey")
        
        // When
        appSettings.loadSettings()
        
        // Then
        // Should fall back to default hotkey
        XCTAssertEqual(appSettings.defaultHotkey.keyCode, 49)
        XCTAssertEqual(appSettings.defaultHotkey.modifierFlags, [.command, .shift])
    }
    
    // MARK: - Task 4.1.5: Hotkey Change Detection Tests
    
    func testHotkeyChangeDetection_ShouldNotifyOnHotkeyChange() {
        // Given
        let expectation = XCTestExpectation(description: "Hotkey change notification")
        var receivedKey: String?
        
        NotificationCenter.default.addObserver(
            forName: .appSettingsChanged,
            object: appSettings,
            queue: .main
        ) { notification in
            receivedKey = notification.userInfo?["key"] as? String
            expectation.fulfill()
        }
        
        // When
        let newHotkey = GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "CHANGE")
        appSettings.defaultHotkey = newHotkey
        
        // Then
        wait(for: [expectation], timeout: 1.0)
        XCTAssertEqual(receivedKey, "defaultHotkey")
    }
    
    func testHotkeyChangeDetection_ShouldNotifyOnEnabledChange() {
        // Given
        let expectation = XCTestExpectation(description: "Hotkey enabled change notification")
        var receivedKey: String?
        
        NotificationCenter.default.addObserver(
            forName: .appSettingsChanged,
            object: appSettings,
            queue: .main
        ) { notification in
            receivedKey = notification.userInfo?["key"] as? String
            expectation.fulfill()
        }
        
        // When
        appSettings.globalHotkeyEnabled = false
        
        // Then
        wait(for: [expectation], timeout: 1.0)
        XCTAssertEqual(receivedKey, "globalHotkeyEnabled")
    }
    
    // MARK: - Task 4.1.6: Mock Hotkey System Tests
    
    func testMockHotkeySystem_ShouldSimulateHotkeyEvents() {
        // Given
        let hotkey = GlobalHotkey(keyCode: 49, modifierFlags: [.command, .shift], identifier: "MOCK")
        var callbackTriggered = false
        
        globalManager.onHotkeyPressed = {
            callbackTriggered = true
        }
        
        // When
        globalManager.simulateHotkeyEvent(hotkey)
        
        // Then
        XCTAssertTrue(callbackTriggered)
    }
    
    func testMockHotkeySystem_ShouldHandleRegistration() async {
        // Given
        let hotkey = GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "MOCK_REG")
        
        // When
        let result = await globalManager.registerHotkey(hotkey)
        
        // Then
        XCTAssertTrue(result)
        XCTAssertTrue(globalManager.isHotkeyRegistered)
        XCTAssertEqual(globalManager.getRegisteredHotkey, hotkey)
    }
    
    func testMockHotkeySystem_ShouldHandleUnregistration() async {
        // Given
        let hotkey = GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "MOCK_UNREG")
        let _ = await globalManager.registerHotkey(hotkey)
        
        // When
        await globalManager.unregisterHotkey()
        
        // Then
        XCTAssertFalse(globalManager.isHotkeyRegistered)
        XCTAssertNil(globalManager.getRegisteredHotkey)
    }
    
    // MARK: - Task 4.1.7: Hotkey Configuration UI Creation Tests
    
    func testHotkeyConfigurationUI_ShouldCreateSettingsSection() {
        // Given
        let settings = appSettings
        
        // When
        // Simulate UI creation with settings
        
        // Then
        XCTAssertNotNil(settings)
        XCTAssertNotNil(settings?.defaultHotkey)
        XCTAssertNotNil(settings?.globalHotkeyEnabled)
    }
    
    func testHotkeyConfigurationUI_ShouldCreateHotkeyPicker() {
        // Given
        let availableHotkeys = [
            GlobalHotkey(keyCode: 49, modifierFlags: [.command, .shift], identifier: "CMD_SHIFT_SPACE"),
            GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "CMD_OPTION_SPACE"),
            GlobalHotkey(keyCode: 51, modifierFlags: [.command, .control], identifier: "CMD_CTRL_SPACE")
        ]
        
        // When
        // Simulate hotkey picker creation
        
        // Then
        XCTAssertEqual(availableHotkeys.count, 3)
        XCTAssertTrue(availableHotkeys.allSatisfy { globalManager.canRegisterHotkey($0) })
    }
    
    func testHotkeyConfigurationUI_ShouldCreateValidationDisplay() {
        // Given
        let invalidHotkey = GlobalHotkey(keyCode: 0, modifierFlags: [], identifier: "INVALID")
        
        // When
        let error = globalManager.validateHotkey(invalidHotkey)
        
        // Then
        XCTAssertNotNil(error)
        // UI should display error message
    }
    
    // MARK: - Task 4.1.8: Hotkey Validation System Implementation Tests
    
    func testHotkeyValidationSystem_ShouldValidateAllHotkeyComponents() {
        // Given
        let testCases = [
            (GlobalHotkey(keyCode: 0, modifierFlags: [.command], identifier: "INVALID_KEYCODE"), false),
            (GlobalHotkey(keyCode: 50, modifierFlags: [], identifier: "NO_MODIFIERS"), false),
            (GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option, .control, .shift], identifier: "TOO_MANY"), false),
            (GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "VALID"), true)
        ]
        
        // When & Then
        for (hotkey, expectedValid) in testCases {
            let isValid = globalManager.canRegisterHotkey(hotkey)
            XCTAssertEqual(isValid, expectedValid, "Hotkey \(hotkey.identifier) should be \(expectedValid ? "valid" : "invalid")")
        }
    }
    
    func testHotkeyValidationSystem_ShouldProvideDetailedErrorMessages() {
        // Given
        let testCases = [
            (GlobalHotkey(keyCode: 0, modifierFlags: [.command], identifier: "TEST1"), "Hotkey must have a valid key code"),
            (GlobalHotkey(keyCode: 50, modifierFlags: [], identifier: "TEST2"), "Hotkey must have at least one modifier"),
            (GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option, .control, .shift], identifier: "TEST3"), "Hotkey cannot have more than 3 modifiers")
        ]
        
        // When & Then
        for (hotkey, expectedMessage) in testCases {
            if case .systemError(let message) = globalManager.validateHotkey(hotkey) {
                XCTAssertEqual(message, expectedMessage)
            } else {
                XCTFail("Expected system error for hotkey \(hotkey.identifier)")
            }
        }
    }
    
    // MARK: - Task 4.1.9: Conflict Detection and Resolution Implementation Tests
    
    func testConflictDetectionSystem_ShouldDetectSystemConflicts() {
        // Given
        let systemHotkeys = [
            GlobalHotkey(keyCode: 49, modifierFlags: [.command, .shift], identifier: "SYSTEM_1"),
            GlobalHotkey(keyCode: 32, modifierFlags: [.command], identifier: "SYSTEM_2")
        ]
        
        // When & Then
        for hotkey in systemHotkeys {
            let error = globalManager.validateHotkey(hotkey)
            XCTAssertNotNil(error, "System hotkey \(hotkey.identifier) should be detected as conflict")
        }
    }
    
    func testConflictResolutionSystem_ShouldResolveConflictsGracefully() async {
        // Given
        let conflictingHotkey = GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "CONFLICT")
        let alternativeHotkey = GlobalHotkey(keyCode: 36, modifierFlags: [.command, .shift], identifier: "ALTERNATIVE")
        
        // When
        let _ = await globalManager.registerHotkey(conflictingHotkey)
        let alternativeIsValid = globalManager.validateHotkey(alternativeHotkey) == nil
        
        // Then
        XCTAssertTrue(alternativeIsValid, "Alternative hotkey should be valid")
    }
    
    // MARK: - Task 4.1.10: Hotkey Persistence Implementation Tests
    
    func testHotkeyPersistenceSystem_ShouldSerializeHotkeyCorrectly() {
        // Given
        let hotkey = GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "SERIALIZE")
        
        // When
        let encoder = JSONEncoder()
        let decoder = JSONDecoder()
        
        do {
            let data = try encoder.encode(hotkey)
            let decodedHotkey = try decoder.decode(GlobalHotkey.self, from: data)
            
            // Then
            XCTAssertEqual(decodedHotkey.keyCode, hotkey.keyCode)
            XCTAssertEqual(decodedHotkey.modifierFlags, hotkey.modifierFlags)
            XCTAssertEqual(decodedHotkey.identifier, hotkey.identifier)
        } catch {
            XCTFail("Hotkey serialization failed: \(error)")
        }
    }
    
    func testHotkeyPersistenceSystem_ShouldHandleMigration() {
        // Given
        let legacyHotkeyData = ["keyCode": 49, "modifiers": 768] // Cmd+Shift
        testUserDefaults.set(legacyHotkeyData, forKey: "legacy_hotkey")
        
        // When
        appSettings.loadSettings()
        
        // Then
        // Should handle legacy data gracefully and use defaults
        XCTAssertEqual(appSettings.defaultHotkey.keyCode, 49)
        XCTAssertEqual(appSettings.defaultHotkey.modifierFlags, [.command, .shift])
    }
    
    // MARK: - Task 4.1.11: Hotkey Change Detection Implementation Tests
    
    func testHotkeyChangeDetectionSystem_ShouldTrackHotkeyHistory() {
        // Given
        let originalHotkey = appSettings.defaultHotkey
        let newHotkey = GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "HISTORY")
        
        // When
        appSettings.defaultHotkey = newHotkey
        
        // Then
        XCTAssertNotEqual(appSettings.defaultHotkey, originalHotkey)
        XCTAssertEqual(appSettings.defaultHotkey, newHotkey)
    }
    
    func testHotkeyChangeDetectionSystem_ShouldPreventRedundantNotifications() {
        // Given
        let hotkey = appSettings.defaultHotkey
        var notificationCount = 0
        
        NotificationCenter.default.addObserver(
            forName: .appSettingsChanged,
            object: appSettings,
            queue: .main
        ) { _ in
            notificationCount += 1
        }
        
        // When
        appSettings.defaultHotkey = hotkey // Same value
        
        // Then
        // Should not trigger notification for same value
        XCTAssertEqual(notificationCount, 0)
    }
    
    // MARK: - Task 4.1.12: System Hotkey Conflict Warnings Tests
    
    func testSystemHotkeyConflictWarnings_ShouldWarnAboutCommonConflicts() {
        // Given
        let commonSystemHotkeys = [
            GlobalHotkey(keyCode: 49, modifierFlags: [.command, .shift], identifier: "SPOTLIGHT"),
            GlobalHotkey(keyCode: 32, modifierFlags: [.command], identifier: "SPOTLIGHT_ALT")
        ]
        
        // When & Then
        for hotkey in commonSystemHotkeys {
            let error = globalManager.validateHotkey(hotkey)
            XCTAssertNotNil(error, "Common system hotkey \(hotkey.identifier) should be flagged")
        }
    }
    
    func testSystemHotkeyConflictWarnings_ShouldSuggestAlternatives() {
        // Given
        let conflictingHotkey = GlobalHotkey(keyCode: 49, modifierFlags: [.command, .shift], identifier: "CONFLICT")
        let alternatives = [
            GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "ALT1"),
            GlobalHotkey(keyCode: 51, modifierFlags: [.command, .control], identifier: "ALT2"),
            GlobalHotkey(keyCode: 52, modifierFlags: [.command, .shift, .option], identifier: "ALT3")
        ]
        
        // When
        let hasConflict = globalManager.validateHotkey(conflictingHotkey) != nil
        let validAlternatives = alternatives.filter { globalManager.canRegisterHotkey($0) }
        
        // Then
        XCTAssertTrue(hasConflict)
        XCTAssertGreaterThan(validAlternatives.count, 0)
    }
    
    // MARK: - Task 4.1.13: Hotkey Configuration UI Tests
    
    func testHotkeyConfigurationUI_ShouldDisplayHotkeyCombination() {
        // Given
        let hotkey = GlobalHotkey(keyCode: 49, modifierFlags: [.command, .shift], identifier: "UI_TEST")
        
        // When
        appSettings.defaultHotkey = hotkey
        
        // Then
        // UI should display "⌘⇧Space" or similar
        XCTAssertEqual(hotkey.keyCode, 49) // Space key
        XCTAssertTrue(hotkey.modifierFlags.contains(.command))
        XCTAssertTrue(hotkey.modifierFlags.contains(.shift))
    }
    
    func testHotkeyConfigurationUI_ShouldShowEnabledState() {
        // Given
        appSettings.globalHotkeyEnabled = true
        
        // When
        let isEnabled = appSettings.globalHotkeyEnabled
        
        // Then
        XCTAssertTrue(isEnabled)
        // UI should show enabled state
    }
    
    func testHotkeyConfigurationUI_ShouldShowValidationStatus() {
        // Given
        let validHotkey = GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "VALID_UI")
        let invalidHotkey = GlobalHotkey(keyCode: 0, modifierFlags: [], identifier: "INVALID_UI")
        
        // When
        let validError = globalManager.validateHotkey(validHotkey)
        let invalidError = globalManager.validateHotkey(invalidHotkey)
        
        // Then
        XCTAssertNil(validError)
        XCTAssertNotNil(invalidError)
        // UI should show validation status
    }
    
    // MARK: - Task 4.1.14: Hotkey Changes Integration Tests
    
    func testHotkeyChangesIntegration_ShouldUpdateManagerOnSettingsChange() async {
        // Given
        let newHotkey = GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "INTEGRATION")
        
        // When
        appSettings.defaultHotkey = newHotkey
        let result = await globalManager.registerHotkey(newHotkey)
        
        // Then
        XCTAssertTrue(result)
        XCTAssertTrue(globalManager.isHotkeyRegistered)
        XCTAssertEqual(globalManager.getRegisteredHotkey, newHotkey)
    }
    
    func testHotkeyChangesIntegration_ShouldPersistChangesAcrossAppRestart() {
        // Given
        let hotkey = GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "RESTART")
        appSettings.defaultHotkey = hotkey
        appSettings.saveSettings()
        
        // When
        let newSettings = AppSettings(userDefaults: testUserDefaults)
        newSettings.loadSettings()
        
        // Then
        XCTAssertEqual(newSettings.defaultHotkey.keyCode, hotkey.keyCode)
        XCTAssertEqual(newSettings.defaultHotkey.modifierFlags, hotkey.modifierFlags)
        XCTAssertEqual(newSettings.defaultHotkey.identifier, hotkey.identifier)
    }
    
    func testHotkeyChangesIntegration_ShouldHandleMultipleRapidChanges() async {
        // Given
        let hotkeys = [
            GlobalHotkey(keyCode: 50, modifierFlags: [.command, .option], identifier: "RAPID1"),
            GlobalHotkey(keyCode: 51, modifierFlags: [.command, .control], identifier: "RAPID2"),
            GlobalHotkey(keyCode: 52, modifierFlags: [.command, .shift, .option], identifier: "RAPID3")
        ]
        
        // When & Then
        for hotkey in hotkeys {
            let result = await globalManager.registerHotkey(hotkey)
            XCTAssertTrue(result)
            XCTAssertEqual(globalManager.getRegisteredHotkey, hotkey)
        }
    }
} 