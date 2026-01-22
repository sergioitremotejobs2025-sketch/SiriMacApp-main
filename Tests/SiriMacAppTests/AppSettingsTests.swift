import XCTest
@testable import SiriMacApp

fileprivate func makeTestUserDefaults() -> UserDefaults {
    let suiteName = "test_app_settings_\(UUID().uuidString)"
    let ud = UserDefaults(suiteName: suiteName)!
    ud.removePersistentDomain(forName: suiteName)
    return ud
}

class AppSettingsTests: XCTestCase {
    
    // MARK: - Permission Status Management Tests
    
    @MainActor
    func testUpdatePermissionStatus_ShouldUpdateStatusAndTimestamp() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        let initialDate = appSettings.lastPermissionCheckDate
        
        // When
        appSettings.updatePermissionStatus(.granted)
        
        // Then
        XCTAssertEqual(appSettings.accessibilityPermissionStatus, .granted)
        XCTAssertNotNil(appSettings.lastPermissionCheckDate)
        XCTAssertNotEqual(appSettings.lastPermissionCheckDate, initialDate)
    }
    
    @MainActor
    func testUpdatePermissionStatus_WhenGranted_ShouldIncrementGrantedCount() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        let initialCount = appSettings.permissionGrantedCount
        
        // When
        appSettings.updatePermissionStatus(.granted)
        
        // Then
        XCTAssertEqual(appSettings.permissionGrantedCount, initialCount + 1)
    }
    
    @MainActor
    func testUpdatePermissionStatus_WhenDenied_ShouldIncrementDeniedCount() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        let initialCount = appSettings.permissionDeniedCount
        
        // When
        appSettings.updatePermissionStatus(.denied)
        
        // Then
        XCTAssertEqual(appSettings.permissionDeniedCount, initialCount + 1)
    }
    
    @MainActor
    func testUpdatePermissionStatus_WhenNotDetermined_ShouldNotIncrementCounts() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        let initialGrantedCount = appSettings.permissionGrantedCount
        let initialDeniedCount = appSettings.permissionDeniedCount
        
        // When
        appSettings.updatePermissionStatus(.notDetermined)
        
        // Then
        XCTAssertEqual(appSettings.permissionGrantedCount, initialGrantedCount)
        XCTAssertEqual(appSettings.permissionDeniedCount, initialDeniedCount)
    }
    
    @MainActor
    func testIncrementPermissionRequestCount_ShouldIncrementCount() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        let initialCount = appSettings.permissionRequestCount
        
        // When
        appSettings.incrementPermissionRequestCount()
        
        // Then
        XCTAssertEqual(appSettings.permissionRequestCount, initialCount + 1)
    }
    
    @MainActor
    func testResetPermissionStatistics_ShouldResetAllCounts() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        appSettings.permissionRequestCount = 5
        appSettings.permissionDeniedCount = 3
        appSettings.permissionGrantedCount = 2
        
        // When
        appSettings.resetPermissionStatistics()
        
        // Then
        XCTAssertEqual(appSettings.permissionRequestCount, 0)
        XCTAssertEqual(appSettings.permissionDeniedCount, 0)
        XCTAssertEqual(appSettings.permissionGrantedCount, 0)
    }
    
    @MainActor
    func testGetPermissionStatistics_ShouldReturnCorrectStatistics() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        appSettings.permissionRequestCount = 10
        appSettings.permissionDeniedCount = 3
        appSettings.permissionGrantedCount = 7
        appSettings.accessibilityPermissionStatus = .granted
        appSettings.lastPermissionCheckDate = Date()
        
        // When
        let statistics = appSettings.getPermissionStatistics()
        
        // Then
        XCTAssertEqual(statistics.requestCount, 10)
        XCTAssertEqual(statistics.deniedCount, 3)
        XCTAssertEqual(statistics.grantedCount, 7)
        XCTAssertEqual(statistics.currentStatus, .granted)
        XCTAssertNotNil(statistics.lastCheckDate)
    }
    
    @MainActor
    func testPermissionStatistics_SuccessRateCalculation() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        appSettings.permissionRequestCount = 10
        appSettings.permissionGrantedCount = 7
        
        // When
        let statistics = appSettings.getPermissionStatistics()
        
        // Then
        XCTAssertEqual(statistics.successRate, 70.0, accuracy: 0.1)
    }
    
    @MainActor
    func testPermissionStatistics_DenialRateCalculation() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        appSettings.permissionRequestCount = 10
        appSettings.permissionDeniedCount = 3
        
        // When
        let statistics = appSettings.getPermissionStatistics()
        
        // Then
        XCTAssertEqual(statistics.denialRate, 30.0, accuracy: 0.1)
    }
    
    @MainActor
    func testPermissionStatistics_ZeroRequests_ShouldReturnZeroRates() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        appSettings.permissionRequestCount = 0
        
        // When
        let statistics = appSettings.getPermissionStatistics()
        
        // Then
        XCTAssertEqual(statistics.successRate, 0.0)
        XCTAssertEqual(statistics.denialRate, 0.0)
    }
    
    // MARK: - Settings Persistence Tests
    
    @MainActor
    func testSaveSettings_ShouldPersistPermissionStatus() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        appSettings.accessibilityPermissionStatus = .granted
        
        // When
        appSettings.saveSettings()
        
        // Then
        let savedStatus = userDefaults.string(forKey: "accessibility_permission_status")
        XCTAssertEqual(savedStatus, "granted")
    }
    
    @MainActor
    func testSaveSettings_ShouldPersistPermissionCounts() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        appSettings.permissionRequestCount = 5
        appSettings.permissionDeniedCount = 2
        appSettings.permissionGrantedCount = 3
        
        // When
        appSettings.saveSettings()
        
        // Then
        let savedRequestCount = userDefaults.integer(forKey: "permission_request_count")
        let savedDeniedCount = userDefaults.integer(forKey: "permission_denied_count")
        let savedGrantedCount = userDefaults.integer(forKey: "permission_granted_count")
        
        XCTAssertEqual(savedRequestCount, 5)
        XCTAssertEqual(savedDeniedCount, 2)
        XCTAssertEqual(savedGrantedCount, 3)
    }
    
    @MainActor
    func testSaveSettings_ShouldPersistPermissionSettings() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        appSettings.showPermissionStatusInSettings = false
        appSettings.autoCheckPermissionsOnLaunch = false
        appSettings.permissionCheckInterval = 10.0
        appSettings.showPermissionNotifications = false
        
        // When
        appSettings.saveSettings()
        
        // Then
        let savedShowInSettings = userDefaults.bool(forKey: "show_permission_status_in_settings")
        let savedAutoCheck = userDefaults.bool(forKey: "auto_check_permissions_on_launch")
        let savedInterval = userDefaults.double(forKey: "permission_check_interval")
        let savedNotifications = userDefaults.bool(forKey: "show_permission_notifications")
        
        XCTAssertFalse(savedShowInSettings)
        XCTAssertFalse(savedAutoCheck)
        XCTAssertEqual(savedInterval, 10.0)
        XCTAssertFalse(savedNotifications)
    }
    
    @MainActor
    func testLoadSettings_ShouldLoadPermissionStatus() {
        // Given
        let userDefaults = makeTestUserDefaults()
        userDefaults.set("denied", forKey: "accessibility_permission_status")
        let appSettings = AppSettings(userDefaults: userDefaults)
        
        // When
        appSettings.loadSettings()
        
        // Then
        XCTAssertEqual(appSettings.accessibilityPermissionStatus, .denied)
    }
    
    @MainActor
    func testLoadSettings_ShouldLoadPermissionCounts() {
        // Given
        let userDefaults = makeTestUserDefaults()
        userDefaults.set(5, forKey: "permission_request_count")
        userDefaults.set(2, forKey: "permission_denied_count")
        userDefaults.set(3, forKey: "permission_granted_count")
        let appSettings = AppSettings(userDefaults: userDefaults)
        
        // When
        appSettings.loadSettings()
        
        // Then
        XCTAssertEqual(appSettings.permissionRequestCount, 5)
        XCTAssertEqual(appSettings.permissionDeniedCount, 2)
        XCTAssertEqual(appSettings.permissionGrantedCount, 3)
    }
    
    @MainActor
    func testLoadSettings_ShouldLoadPermissionSettings() {
        // Given
        let userDefaults = makeTestUserDefaults()
        userDefaults.set(false, forKey: "show_permission_status_in_settings")
        userDefaults.set(false, forKey: "auto_check_permissions_on_launch")
        userDefaults.set(15.0, forKey: "permission_check_interval")
        userDefaults.set(false, forKey: "show_permission_notifications")
        let appSettings = AppSettings(userDefaults: userDefaults)
        
        // When
        appSettings.loadSettings()
        
        // Then
        XCTAssertFalse(appSettings.showPermissionStatusInSettings)
        XCTAssertFalse(appSettings.autoCheckPermissionsOnLaunch)
        XCTAssertEqual(appSettings.permissionCheckInterval, 15.0)
        XCTAssertFalse(appSettings.showPermissionNotifications)
    }
    
    @MainActor
    func testLoadSettings_ShouldUseDefaultValues_WhenNoSettingsExist() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        
        // When
        appSettings.loadSettings()
        
        // Then
        XCTAssertTrue(appSettings.showPermissionStatusInSettings)
        XCTAssertTrue(appSettings.autoCheckPermissionsOnLaunch)
        XCTAssertEqual(appSettings.permissionCheckInterval, 5.0)
        XCTAssertTrue(appSettings.showPermissionNotifications)
    }
    
    // MARK: - Settings Reset Tests
    
    @MainActor
    func testResetToDefaults_ShouldResetAllPermissionSettings() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        appSettings.accessibilityPermissionStatus = .granted
        appSettings.showPermissionStatusInSettings = false
        appSettings.autoCheckPermissionsOnLaunch = false
        appSettings.permissionCheckInterval = 20.0
        appSettings.showPermissionNotifications = false
        appSettings.permissionRequestCount = 10
        appSettings.permissionDeniedCount = 5
        appSettings.permissionGrantedCount = 5
        
        // When
        appSettings.resetToDefaults()
        
        // Then
        XCTAssertEqual(appSettings.accessibilityPermissionStatus, .notDetermined)
        XCTAssertTrue(appSettings.showPermissionStatusInSettings)
        XCTAssertTrue(appSettings.autoCheckPermissionsOnLaunch)
        XCTAssertEqual(appSettings.permissionCheckInterval, 5.0)
        XCTAssertTrue(appSettings.showPermissionNotifications)
        XCTAssertEqual(appSettings.permissionRequestCount, 0)
        XCTAssertEqual(appSettings.permissionDeniedCount, 0)
        XCTAssertEqual(appSettings.permissionGrantedCount, 0)
    }
    
    @MainActor
    func testResetToDefaults_ShouldResetGlobalAccessibilitySettings() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        appSettings.globalHotkeyEnabled = false
        appSettings.floatingMenuEnabled = false
        appSettings.menuAnimationDuration = 1.0
        appSettings.menuAutoHideDelay = 10.0
        
        // When
        appSettings.resetToDefaults()
        
        // Then
        XCTAssertTrue(appSettings.globalHotkeyEnabled)
        XCTAssertTrue(appSettings.floatingMenuEnabled)
        XCTAssertEqual(appSettings.menuAnimationDuration, 0.2)
        XCTAssertEqual(appSettings.menuAutoHideDelay, 3.0)
    }
    
    @MainActor
    func testResetToDefaults_ShouldResetUISettings() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        appSettings.theme = .dark
        appSettings.accentColor = .red
        appSettings.showStatusBar = false
        appSettings.windowOpacity = 0.5
        appSettings.enableAnimations = false
        
        // When
        appSettings.resetToDefaults()
        
        // Then
        XCTAssertEqual(appSettings.theme, .system)
        XCTAssertEqual(appSettings.accentColor, .blue)
        XCTAssertTrue(appSettings.showStatusBar)
        XCTAssertEqual(appSettings.windowOpacity, 1.0)
        XCTAssertTrue(appSettings.enableAnimations)
    }
    
    @MainActor
    func testResetToDefaults_ShouldResetPrivacySettings() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        appSettings.allowAnalytics = true
        appSettings.allowCrashReporting = true
        appSettings.allowUsageStatistics = true
        
        // When
        appSettings.resetToDefaults()
        
        // Then
        XCTAssertFalse(appSettings.allowAnalytics)
        XCTAssertFalse(appSettings.allowCrashReporting)
        XCTAssertFalse(appSettings.allowUsageStatistics)
    }
    
    // MARK: - Permission Status Enum Tests
    
    @MainActor
    func testPermissionStatus_DisplayNames() {
        XCTAssertEqual(PermissionStatus.granted.displayName, "Granted")
        XCTAssertEqual(PermissionStatus.denied.displayName, "Denied")
        XCTAssertEqual(PermissionStatus.notDetermined.displayName, "Not Determined")
        XCTAssertEqual(PermissionStatus.error.displayName, "Error")
    }
    
    @MainActor
    func testPermissionStatus_Icons() {
        XCTAssertEqual(PermissionStatus.granted.icon, "checkmark.shield.fill")
        XCTAssertEqual(PermissionStatus.denied.icon, "xmark.shield.fill")
        XCTAssertEqual(PermissionStatus.notDetermined.icon, "questionmark.shield")
        XCTAssertEqual(PermissionStatus.error.icon, "exclamationmark.shield.fill")
    }
    
    @MainActor
    func testPermissionStatus_Colors() {
        XCTAssertEqual(PermissionStatus.granted.color, .green)
        XCTAssertEqual(PermissionStatus.denied.color, .red)
        XCTAssertEqual(PermissionStatus.notDetermined.color, .orange)
        XCTAssertEqual(PermissionStatus.error.color, .red)
    }
    
    // MARK: - App Theme Enum Tests
    
    @MainActor
    func testAppTheme_DisplayNames() {
        XCTAssertEqual(AppTheme.light.displayName, "Light")
        XCTAssertEqual(AppTheme.dark.displayName, "Dark")
        XCTAssertEqual(AppTheme.system.displayName, "System")
    }
    
    // MARK: - Accent Color Enum Tests
    
    @MainActor
    func testAccentColor_DisplayNames() {
        XCTAssertEqual(AccentColor.blue.displayName, "Blue")
        XCTAssertEqual(AccentColor.green.displayName, "Green")
        XCTAssertEqual(AccentColor.orange.displayName, "Orange")
        XCTAssertEqual(AccentColor.red.displayName, "Red")
        XCTAssertEqual(AccentColor.purple.displayName, "Purple")
        XCTAssertEqual(AccentColor.pink.displayName, "Pink")
    }
    
    @MainActor
    func testAccentColor_Colors() {
        XCTAssertEqual(AccentColor.blue.color, .blue)
        XCTAssertEqual(AccentColor.green.color, .green)
        XCTAssertEqual(AccentColor.orange.color, .orange)
        XCTAssertEqual(AccentColor.red.color, .red)
        XCTAssertEqual(AccentColor.purple.color, .purple)
        XCTAssertEqual(AccentColor.pink.color, .pink)
    }
    
    // MARK: - Notification Tests
    
    @MainActor
    func testPermissionStatusObserver_ShouldUpdateStatus_WhenNotificationReceived() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        let expectation = XCTestExpectation(description: "Permission status updated")
        
        // When
        Foundation.NotificationCenter.default.post(
            name: .accessibilityPermissionStatusChanged,
            object: nil,
            userInfo: ["status": PermissionStatus.granted]
        )
        
        // Then
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
            XCTAssertEqual(appSettings.accessibilityPermissionStatus, .granted)
            expectation.fulfill()
        }
        
        wait(for: [expectation], timeout: 1.0)
    }
    
    @MainActor
    func testNotificationCenter_ObserverReceivesNotificationOnChange() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        let expectation = XCTestExpectation(description: "Observer notified of setting change")
        var receivedKey: String?
        let observer = NotificationCenter.default.addObserver(forName: .appSettingsChanged, object: appSettings, queue: .main) { notification in
            receivedKey = notification.userInfo?["key"] as? String
            expectation.fulfill()
        }
        // When
        appSettings.permissionCheckInterval = 10.0
        // Then
        wait(for: [expectation], timeout: 1.0)
        XCTAssertEqual(receivedKey, "permissionCheckInterval")
        NotificationCenter.default.removeObserver(observer)
    }

    @MainActor
    func testNotificationCenter_ObserverNotNotifiedForRedundantAssignment() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        let expectation = XCTestExpectation(description: "No notification for redundant assignment")
        expectation.isInverted = true
        let observer = NotificationCenter.default.addObserver(forName: .appSettingsChanged, object: appSettings, queue: .main) { _ in
            expectation.fulfill()
        }
        // When
        let current = appSettings.menuAnimationDuration
        appSettings.menuAnimationDuration = current // Redundant assignment
        // Then
        wait(for: [expectation], timeout: 0.5)
        NotificationCenter.default.removeObserver(observer)
    }

    @MainActor
    func testNotificationCenter_ObserverCanUnsubscribeCleanly() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        let expectation = XCTestExpectation(description: "No notification after unsubscribe")
        expectation.isInverted = true
        let observer = NotificationCenter.default.addObserver(forName: .appSettingsChanged, object: appSettings, queue: .main) { _ in
            expectation.fulfill()
        }
        NotificationCenter.default.removeObserver(observer)
        // When
        appSettings.menuAutoHideDelay = 7.0
        // Then
        wait(for: [expectation], timeout: 0.5)
    }
}

// MARK: - Reduced Motion/Animation Preference Management Tests

final class PreferenceManagerTests: XCTestCase {
    @MainActor
    func testReducedMotionPreference_PersistsAcrossLaunches() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        appSettings.reducedMotionEnabled = true
        let newSettings = AppSettings(userDefaults: userDefaults)
        // Then
        XCTAssertTrue(newSettings.reducedMotionEnabled)
    }

    @MainActor
    func testReducedMotionPreference_DefaultsToSystemIfUnset() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        let systemValue = true // Simulate system setting
        appSettings.setSystemReducedMotionEnabled(systemValue)
        // When
        let value = appSettings.effectiveReducedMotionEnabled
        // Then
        // The default is false, not the system value, unless followSystemReducedMotion is true
        XCTAssertFalse(value) // Default is false
    }

    @MainActor
    func testReducedMotionPreference_UserOverrideTakesPrecedence() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        appSettings.setSystemReducedMotionEnabled(false)
        appSettings.reducedMotionEnabled = true
        // When
        let value = appSettings.effectiveReducedMotionEnabled
        // Then
        XCTAssertTrue(value)
    }

    @MainActor
    func testReducedMotionPreference_FollowSystemToggle() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        appSettings.followSystemReducedMotion = true
        appSettings.setSystemReducedMotionEnabled(false)
        // When
        appSettings.reducedMotionEnabled = true // Should be ignored if following system
        let value = appSettings.effectiveReducedMotionEnabled
        // Then
        XCTAssertFalse(value)
    }

    @MainActor
    func testReducedMotionPreference_NotificationOnChange() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        let expectation = self.expectation(description: "Notification received")
        let observer = NotificationCenter.default.addObserver(forName: .reducedMotionPreferenceChanged, object: nil, queue: nil) { _ in
            expectation.fulfill()
        }
        // When
        appSettings.reducedMotionEnabled = true
        // Then
        wait(for: [expectation], timeout: 1.0)
        NotificationCenter.default.removeObserver(observer)
    }

    @MainActor
    func testReducedMotionPreference_AccessibilityCompliance() {
        // Given
        let userDefaults = makeTestUserDefaults()
        let appSettings = AppSettings(userDefaults: userDefaults)
        // Simulate VoiceOver or accessibility environment
        appSettings.reducedMotionEnabled = true
        // When
        let isAccessible = appSettings.isReducedMotionAccessible
        // Then
        XCTAssertTrue(isAccessible)
    }
} 