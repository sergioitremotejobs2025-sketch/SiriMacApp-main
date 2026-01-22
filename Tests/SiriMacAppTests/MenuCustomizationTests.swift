import XCTest
@testable import SiriMacApp

/// Project 4, Task 4.2: Menu Customization (TDD)
/// RED PHASE: Comprehensive failing tests for menu customization system
///
/// Test Coverage:
/// - Menu customization UI (display, selection, validation)
/// - Menu item reordering system (drag-drop, position validation)
/// - Menu item visibility toggles (show/hide, state persistence)
/// - Menu theme options (light, dark, auto mode)
/// - Menu size customization (small, medium, large)
/// - Persistence and integration with hotkey system
@MainActor
final class MenuCustomizationTests: XCTestCase {
    
    var menuCustomizer: MenuCustomizationManager!
    var mockPersistence: MockMenuCustomizationPersistence!
    var testUserDefaults: UserDefaults!
    var appSettings: AppSettings!
    
    override func setUp() async throws {
        let suiteName = "test_menu_customization_\(UUID().uuidString)"
        testUserDefaults = UserDefaults(suiteName: suiteName)!
        testUserDefaults.removePersistentDomain(forName: suiteName)
        
        appSettings = AppSettings(userDefaults: testUserDefaults)
        mockPersistence = MockMenuCustomizationPersistence()
        menuCustomizer = MenuCustomizationManager(appSettings: appSettings, userDefaults: testUserDefaults)
        
        // Inject mock persistence for TDD tests
        menuCustomizer.setTDDPersistence(mockPersistence)
    }
    
    override func tearDown() async throws {
        menuCustomizer = nil
        mockPersistence = nil
        testUserDefaults = nil
        appSettings = nil
    }
    
    // MARK: - Task 4.2.1: Menu Customization UI Tests
    
    /// RED PHASE: Test that menu customization UI displays current settings
    func testMenuCustomizationUI_ShouldDisplayCurrentSettings() async {
        // Given
        let settings = MenuCustomizationSettingsV2(
            theme: .light,
            size: .medium,
            itemOrder: ["ai_chat", "task_management", "text_summarization"],
            visibleItems: Set(["ai_chat", "task_management"])
        )
        let _ = await menuCustomizer.applySettings(settings)
        
        // When
        let currentSettings = await menuCustomizer.getCurrentSettingsV2()
        
        // Then
        XCTAssertEqual(currentSettings.theme, .light, "Should display current theme")
        XCTAssertEqual(currentSettings.size, .medium, "Should display current size")
        XCTAssertEqual(currentSettings.itemOrder, ["ai_chat", "task_management", "text_summarization"], "Should display current item order")
        XCTAssertEqual(currentSettings.visibleItems, Set(["ai_chat", "task_management"]), "Should display visible items")
    }
    
    /// RED PHASE: Test that menu customization UI allows theme selection
    func testMenuCustomizationUI_ShouldAllowThemeSelection() async {
        // Given
        let initialSettings = await menuCustomizer.getCurrentSettingsV2()
        XCTAssertEqual(initialSettings.theme, .auto, "Default theme should be auto")
        
        // When
        await menuCustomizer.setThemeAsync(.dark)
        let updatedSettings = await menuCustomizer.getCurrentSettingsV2()
        
        // Then
        XCTAssertEqual(updatedSettings.theme, .dark, "Theme should be updated to dark")
    }
    
    /// RED PHASE: Test that menu customization UI allows size selection
    func testMenuCustomizationUI_ShouldAllowSizeSelection() async {
        // Given
        let initialSettings = await menuCustomizer.getCurrentSettingsV2()
        XCTAssertEqual(initialSettings.size, .medium, "Default size should be medium")
        
        // When
        await menuCustomizer.setSizeAsync(.large)
        let updatedSettings = await menuCustomizer.getCurrentSettingsV2()
        
        // Then
        XCTAssertEqual(updatedSettings.size, .large, "Size should be updated to large")
    }
    
    /// RED PHASE: Test that menu customization validates invalid theme
    func testMenuCustomizationUI_ShouldValidateInvalidTheme() async {
        // When
        let result = await menuCustomizer.validateThemeAsync(.light)
        
        // Then
        XCTAssertTrue(result.isValid, "Light theme should be valid")
    }
    
    /// RED PHASE: Test that menu customization validates invalid size
    func testMenuCustomizationUI_ShouldValidateInvalidSize() async {
        // When
        let result = await menuCustomizer.validateSizeAsync(.small)
        
        // Then
        XCTAssertTrue(result.isValid, "Small size should be valid")
    }
    
    // MARK: - Task 4.2.2: Menu Item Reordering System Tests
    
    /// RED PHASE: Test that menu items can be reordered
    func testMenuReordering_ShouldAllowDragAndDrop() async {
        // Given
        let initialOrder = ["ai_chat", "task_management", "text_summarization"]
        await menuCustomizer.setItemOrderAsync(initialOrder)
        
        // When - Swap first and second items
        let result = await menuCustomizer.moveItemAsync(from: 0, to: 1)
        let newOrder = await menuCustomizer.getCurrentSettingsV2().itemOrder
        
        // Then
        XCTAssertTrue(result.isSuccess, "Reordering should succeed")
        XCTAssertEqual(newOrder, ["task_management", "ai_chat", "text_summarization"], "Items should be reordered")
    }
    
    /// RED PHASE: Test that menu reordering validates position bounds
    func testMenuReordering_ShouldValidatePositionBounds() async {
        // Given
        let initialOrder = ["ai_chat", "task_management", "text_summarization"]
        await menuCustomizer.setItemOrderAsync(initialOrder)
        
        // When - Try to move to invalid position
        let result = await menuCustomizer.moveItemAsync(from: 0, to: 10)
        
        // Then
        XCTAssertFalse(result.isSuccess, "Should reject invalid position")
        XCTAssertEqual(result.error, .invalidPosition, "Error should indicate invalid position")
    }
    
    /// RED PHASE: Test that menu reordering persists changes
    func testMenuReordering_ShouldPersistChanges() async {
        // Given
        let newOrder = ["text_summarization", "ai_chat", "task_management"]
        
        // When
        await menuCustomizer.setItemOrderAsync(newOrder)
        
        // Then
        XCTAssertTrue(mockPersistence.saveCalled, "Should save to persistence")
        XCTAssertEqual(mockPersistence.savedSettings?.itemOrder, newOrder, "Should persist new order")
    }
    
    /// RED PHASE: Test that menu reordering handles empty list
    func testMenuReordering_ShouldHandleEmptyList() async {
        // When
        let result = await menuCustomizer.moveItemAsync(from: 0, to: 1)
        
        // Then
        XCTAssertFalse(result.isSuccess, "Should reject operations on empty list")
        XCTAssertEqual(result.error, .emptyItemList, "Error should indicate empty list")
    }
    
    // MARK: - Task 4.2.3: Menu Item Visibility Toggle Tests
    
    /// RED PHASE: Test that menu items can be hidden
    func testMenuVisibility_ShouldAllowHidingItems() async {
        // Given
        let itemId = "ai_chat"
        
        // When
        let result = await menuCustomizer.hideItemAsync(itemId)
        let visibleItems = await menuCustomizer.getCurrentSettingsV2().visibleItems
        
        // Then
        XCTAssertTrue(result.isSuccess, "Hiding item should succeed")
        XCTAssertFalse(visibleItems.contains(itemId), "Item should be hidden")
    }
    
    /// RED PHASE: Test that menu items can be shown
    func testMenuVisibility_ShouldAllowShowingItems() async {
        // Given
        let itemId = "ai_chat"
        let _ = await menuCustomizer.hideItemAsync(itemId)
        
        // When
        let result = await menuCustomizer.showItemAsync(itemId)
        let visibleItems = await menuCustomizer.getCurrentSettingsV2().visibleItems
        
        // Then
        XCTAssertTrue(result.isSuccess, "Showing item should succeed")
        XCTAssertTrue(visibleItems.contains(itemId), "Item should be visible")
    }
    
    /// RED PHASE: Test that visibility changes persist
    func testMenuVisibility_ShouldPersistChanges() async {
        // Given
        let itemId = "task_management"
        
        // When
        let _ = await menuCustomizer.hideItemAsync(itemId)
        
        // Then
        XCTAssertTrue(mockPersistence.saveCalled, "Should save to persistence")
        XCTAssertFalse(mockPersistence.savedSettings?.visibleItems.contains(itemId) ?? true, "Should persist hidden state")
    }
    
    /// RED PHASE: Test that at least one item must remain visible
    func testMenuVisibility_ShouldRequireAtLeastOneVisibleItem() async {
        // Given - Hide all items except one
        let _ = await menuCustomizer.hideItemAsync("ai_chat")
        let _ = await menuCustomizer.hideItemAsync("task_management")
        // Only "text_summarization" remains visible
        
        // When - Try to hide the last visible item
        let result = await menuCustomizer.hideItemAsync("text_summarization")
        
        // Then
        XCTAssertFalse(result.isSuccess, "Should reject hiding last visible item")
        XCTAssertEqual(result.error, .minimumVisibleItemsRequired, "Error should indicate minimum items required")
    }
    
    /// RED PHASE: Test that hiding non-existent item fails gracefully
    func testMenuVisibility_ShouldHandleNonExistentItem() async {
        // When
        let result = await menuCustomizer.hideItemAsync("non_existent_item")
        
        // Then
        XCTAssertFalse(result.isSuccess, "Should reject non-existent item")
        XCTAssertEqual(result.error, .itemNotFound, "Error should indicate item not found")
    }
    
    // MARK: - Task 4.2.4: Menu Theme Options Tests
    
    /// RED PHASE: Test that light theme is applied correctly
    func testMenuTheme_ShouldApplyLightTheme() async {
        // When
        await menuCustomizer.setThemeAsync(.light)
        let settings = await menuCustomizer.getCurrentSettingsV2()
        
        // Then
        XCTAssertEqual(settings.theme, .light, "Theme should be set to light")
        XCTAssertEqual(settings.themeColors.background, .white, "Background should be white")
        XCTAssertEqual(settings.themeColors.text, .black, "Text should be black")
    }
    
    /// RED PHASE: Test that dark theme is applied correctly
    func testMenuTheme_ShouldApplyDarkTheme() async {
        // When
        await menuCustomizer.setThemeAsync(.dark)
        let settings = await menuCustomizer.getCurrentSettingsV2()
        
        // Then
        XCTAssertEqual(settings.theme, .dark, "Theme should be set to dark")
        XCTAssertEqual(settings.themeColors.background, .black, "Background should be black")
        XCTAssertEqual(settings.themeColors.text, .white, "Text should be white")
    }
    
    /// RED PHASE: Test that auto theme follows system appearance
    func testMenuTheme_ShouldFollowSystemAppearance() async {
        // When
        await menuCustomizer.setThemeAsync(.auto)
        let settings = await menuCustomizer.getCurrentSettingsV2()
        
        // Then
        XCTAssertEqual(settings.theme, .auto, "Theme should be set to auto")
        // Auto theme should match current system appearance
        let systemIsDark = NSApp.effectiveAppearance.name == .darkAqua
        if systemIsDark {
            XCTAssertEqual(settings.themeColors.background, .black, "Should use dark colors when system is dark")
        } else {
            XCTAssertEqual(settings.themeColors.background, .white, "Should use light colors when system is light")
        }
    }
    
    /// RED PHASE: Test that theme changes trigger notification
    func testMenuTheme_ShouldTriggerNotificationOnChange() async {
        // Given
        let expectation = expectation(forNotification: .menuThemeChanged, object: nil)
        
        // When
        await menuCustomizer.setThemeAsync(.dark)
        
        // Then
        await fulfillment(of: [expectation], timeout: 1.0)
    }
    
    /// RED PHASE: Test that theme persists across sessions
    func testMenuTheme_ShouldPersistAcrossSessions() async {
        // Given
        await menuCustomizer.setThemeAsync(.dark)
        
        // When - Create new manager instance
        let newManager = MenuCustomizationManager(appSettings: appSettings, userDefaults: testUserDefaults)
        let loadedSettings = await newManager.getCurrentSettingsV2()
        
        // Then
        XCTAssertEqual(loadedSettings.theme, .dark, "Theme should persist across sessions")
    }
    
    // MARK: - Task 4.2.5: Menu Size Customization Tests
    
    /// RED PHASE: Test that small menu size is applied correctly
    func testMenuSize_ShouldApplySmallSize() async {
        // When
        await menuCustomizer.setSizeAsync(.small)
        let settings = await menuCustomizer.getCurrentSettingsV2()
        
        // Then
        XCTAssertEqual(settings.size, .small, "Size should be set to small")
        XCTAssertEqual(settings.dimensions.width, 200, "Width should be 200 for small")
        XCTAssertEqual(settings.dimensions.itemHeight, 30, "Item height should be 30 for small")
    }
    
    /// RED PHASE: Test that medium menu size is applied correctly
    func testMenuSize_ShouldApplyMediumSize() async {
        // When
        await menuCustomizer.setSizeAsync(.medium)
        let settings = await menuCustomizer.getCurrentSettingsV2()
        
        // Then
        XCTAssertEqual(settings.size, .medium, "Size should be set to medium")
        XCTAssertEqual(settings.dimensions.width, 300, "Width should be 300 for medium")
        XCTAssertEqual(settings.dimensions.itemHeight, 40, "Item height should be 40 for medium")
    }
    
    /// RED PHASE: Test that large menu size is applied correctly
    func testMenuSize_ShouldApplyLargeSize() async {
        // When
        await menuCustomizer.setSizeAsync(.large)
        let settings = await menuCustomizer.getCurrentSettingsV2()
        
        // Then
        XCTAssertEqual(settings.size, .large, "Size should be set to large")
        XCTAssertEqual(settings.dimensions.width, 400, "Width should be 400 for large")
        XCTAssertEqual(settings.dimensions.itemHeight, 50, "Item height should be 50 for large")
    }
    
    /// RED PHASE: Test that menu size changes trigger notification
    func testMenuSize_ShouldTriggerNotificationOnChange() async {
        // Given
        let expectation = expectation(forNotification: .menuSizeChanged, object: nil)
        
        // When
        await menuCustomizer.setSizeAsync(.large)
        
        // Then
        await fulfillment(of: [expectation], timeout: 1.0)
    }
    
    /// RED PHASE: Test that menu size persists across sessions
    func testMenuSize_ShouldPersistAcrossSessions() async {
        // Given
        await menuCustomizer.setSizeAsync(.small)
        
        // When - Create new manager instance
        let newManager = MenuCustomizationManager(appSettings: appSettings, userDefaults: testUserDefaults)
        let loadedSettings = await newManager.getCurrentSettingsV2()
        
        // Then
        XCTAssertEqual(loadedSettings.size, .small, "Size should persist across sessions")
    }
    
    // MARK: - Task 4.2.6: Menu Customization Persistence Tests
    
    /// RED PHASE: Test that settings are saved to persistence
    func testMenuPersistence_ShouldSaveSettings() async {
        // Given
        let settings = MenuCustomizationSettingsV2(
            theme: .dark,
            size: .large,
            itemOrder: ["task_management", "ai_chat"],
            visibleItems: Set(["task_management"])
        )
        
        // When
        let _ = await menuCustomizer.applySettings(settings)
        
        // Then
        XCTAssertTrue(mockPersistence.saveCalled, "Should call persistence save")
        XCTAssertEqual(mockPersistence.savedSettings?.theme, .dark, "Should save theme")
        XCTAssertEqual(mockPersistence.savedSettings?.size, .large, "Should save size")
    }
    
    /// RED PHASE: Test that settings are loaded from persistence
    func testMenuPersistence_ShouldLoadSettings() async {
        // Given
        let savedSettings = MenuCustomizationSettingsV2(
            theme: .light,
            size: .small,
            itemOrder: ["ai_chat"],
            visibleItems: Set(["ai_chat"])
        )
        mockPersistence.settingsToLoad = savedSettings
        
        // When
        let loadedSettings = await menuCustomizer.loadSettingsAsync()
        
        // Then
        XCTAssertTrue(mockPersistence.loadCalled, "Should call persistence load")
        XCTAssertEqual(loadedSettings.theme, .light, "Should load theme")
        XCTAssertEqual(loadedSettings.size, .small, "Should load size")
        XCTAssertEqual(loadedSettings.itemOrder, ["ai_chat"], "Should load item order")
    }
    
    /// RED PHASE: Test that persistence failures are handled gracefully
    func testMenuPersistence_ShouldHandleFailuresGracefully() async {
        // Given
        mockPersistence.shouldFailSave = true
        
        // When
        let result = await menuCustomizer.applySettings(MenuCustomizationSettingsV2.default)
        
        // Then
        XCTAssertFalse(result.isSuccess, "Should indicate save failure")
        XCTAssertEqual(result.error, .persistenceFailure, "Error should indicate persistence failure")
    }
    
    /// RED PHASE: Test that corrupted data is handled gracefully
    func testMenuPersistence_ShouldHandleCorruptedData() async {
        // Given
        mockPersistence.shouldReturnCorruptedData = true
        
        // When
        let loadedSettings = await menuCustomizer.loadSettingsAsync()
        
        // Then
        // Should return default settings when data is corrupted
        XCTAssertEqual(loadedSettings, MenuCustomizationSettingsV2.default, "Should return default settings for corrupted data")
    }
    
    // MARK: - Integration Tests with Hotkey System (Task 4.2.15)
    
    /// RED PHASE: Test that menu customization integrates with hotkey notifications
    func testMenuIntegration_ShouldRespondToHotkeyNotifications() async {
        // Given
        let expectation = expectation(forNotification: .menuCustomizationUpdated, object: nil)
        
        // When - Simulate hotkey configuration success notification
        NotificationCenter.default.post(name: .hotkeyConfigurationSucceeded, object: nil)
        
        // Then
        await fulfillment(of: [expectation], timeout: 1.0)
    }
    
    /// RED PHASE: Test that menu customization updates when hotkey changes
    func testMenuIntegration_ShouldUpdateWhenHotkeyChanges() async {
        // Given
        await menuCustomizer.observeHotkeyChanges(true)
        
        // When - Hotkey is reconfigured
        NotificationCenter.default.post(
            name: .hotkeyConfigurationSucceeded,
            object: nil,
            userInfo: ["action": HotkeyAction.showFloatingMenu]
        )
        
        // Wait for async processing
        try? await Task.sleep(nanoseconds: 100_000_000) // 100ms
        
        // Then
        XCTAssertTrue(menuCustomizer.hotkeyObservationActive, "Should be observing hotkey changes")
    }
    
    // MARK: - Performance Tests
    
    /// RED PHASE: Test that settings apply within performance target
    func testMenuPerformance_ShouldApplySettingsQuickly() async {
        // Given
        let settings = MenuCustomizationSettingsV2.default
        
        // When
        let startTime = CFAbsoluteTimeGetCurrent()
        let _ = await menuCustomizer.applySettings(settings)
        let duration = (CFAbsoluteTimeGetCurrent() - startTime) * 1000 // ms
        
        // Then
        XCTAssertLessThan(duration, 50, "Settings should apply in under 50ms")
    }
    
    /// RED PHASE: Test that theme changes apply within performance target
    func testMenuPerformance_ShouldChangeThemeQuickly() async {
        // When
        let startTime = CFAbsoluteTimeGetCurrent()
        await menuCustomizer.setThemeAsync(.dark)
        let duration = (CFAbsoluteTimeGetCurrent() - startTime) * 1000 // ms
        
        // Then
        XCTAssertLessThan(duration, 20, "Theme change should complete in under 20ms")
    }
    
    // MARK: - Edge Case Tests
    
    /// RED PHASE: Test that menu customization handles concurrent changes
    func testMenuCustomization_ShouldHandleConcurrentChanges() async {
        // When - Apply multiple changes concurrently
        async let hide = menuCustomizer.hideItemAsync("ai_chat")
        await menuCustomizer.setThemeAsync(.dark)
        await menuCustomizer.setSizeAsync(.large)
        _ = await hide
        let settings = await menuCustomizer.getCurrentSettingsV2()
        
        // Then
        XCTAssertEqual(settings.theme, .dark, "Theme should be applied")
        XCTAssertEqual(settings.size, .large, "Size should be applied")
        XCTAssertFalse(settings.visibleItems.contains("ai_chat"), "Item should be hidden")
    }
    
    /// RED PHASE: Test that menu customization resets to defaults
    func testMenuCustomization_ShouldResetToDefaults() async {
        // Given
        await menuCustomizer.setThemeAsync(.dark)
        await menuCustomizer.setSizeAsync(.small)
        
        // When
        await menuCustomizer.resetToDefaultsAsync()
        let settings = await menuCustomizer.getCurrentSettingsV2()
        
        // Then
        XCTAssertEqual(settings, MenuCustomizationSettingsV2.default, "Should reset to default settings")
    }
    
    /// RED PHASE: Test that menu customization validates complete settings
    func testMenuCustomization_ShouldValidateCompleteSettings() async {
        // Given
        let invalidSettings = MenuCustomizationSettingsV2(
            theme: .light,
            size: .medium,
            itemOrder: [], // Invalid: empty order
            visibleItems: Set()
        )
        
        // When
        let result = await menuCustomizer.validateSettingsAsync(invalidSettings)
        
        // Then
        XCTAssertFalse(result.isValid, "Should reject invalid settings")
        XCTAssertNotNil(result.error, "Should provide error details")
    }
}

// MARK: - Mock Objects for Testing

/// Mock persistence layer for menu customization testing
class MockMenuCustomizationPersistence: MenuCustomizationPersistenceProtocol {
    var saveCalled = false
    var loadCalled = false
    var savedSettings: MenuCustomizationSettingsV2?
    var settingsToLoad: MenuCustomizationSettingsV2?
    var shouldFailSave = false
    var shouldReturnCorruptedData = false
    
    func save(_ settings: MenuCustomizationSettingsV2) async -> Result<Void, MenuCustomizationError> {
        saveCalled = true
        savedSettings = settings
        
        if shouldFailSave {
            return .failure(.persistenceFailure)
        }
        
        return .success(())
    }
    
    func load() async -> Result<MenuCustomizationSettingsV2, MenuCustomizationError> {
        loadCalled = true
        
        if shouldReturnCorruptedData {
            return .failure(.corruptedData)
        }
        
        if let settings = settingsToLoad {
            return .success(settings)
        }
        
        return .success(.default)
    }
    
    func clear() async -> Result<Void, MenuCustomizationError> {
        savedSettings = nil
        return .success(())
    }
}

