import Foundation
import SwiftUI

// MARK: - App Settings Protocol

/// Protocol abstraction for app settings, enabling dependency injection and mocking for robust testing and TDD.
/// Conform both AppSettings and MockAppSettings to this protocol for flexible, isolated, and extensible configuration management.
@MainActor
protocol AppSettingsProtocol: AnyObject {
    // Published Properties for UI Binding
    var accessibilityPermissionStatus: PermissionStatus { get set }
    var showPermissionStatusInSettings: Bool { get set }
    var autoCheckPermissionsOnLaunch: Bool { get set }
    var permissionCheckInterval: TimeInterval { get set }
    var showPermissionNotifications: Bool { get set }
    var lastPermissionCheckDate: Date? { get set }
    var permissionRequestCount: Int { get set }
    var permissionDeniedCount: Int { get set }
    var permissionGrantedCount: Int { get set }
    var globalHotkeyEnabled: Bool { get set }
    var defaultHotkey: GlobalHotkey { get set }
    var floatingMenuEnabled: Bool { get set }
    var menuAnimationDuration: Double { get set }
    var menuAutoHideDelay: TimeInterval { get set }
    var theme: AppTheme { get set }
    var accentColor: AccentColor { get set }
    var showStatusBar: Bool { get set }
    var windowOpacity: Double { get set }
    var enableAnimations: Bool { get set }
    var allowAnalytics: Bool { get set }
    var allowCrashReporting: Bool { get set }
    var allowUsageStatistics: Bool { get set }
    // Core Methods
    func updatePermissionStatus(_ status: PermissionStatus)
    func incrementPermissionRequestCount()
    func resetPermissionStatistics()
    func getPermissionStatistics() -> PermissionStatistics
    func updatePermissionStatistics(_ statistics: PermissionStatistics)
    func saveSettings()
    func loadSettings()
    func resetToDefaults()
}

// MARK: - App Settings Manager

@MainActor
class AppSettings: ObservableObject, AppSettingsProtocol {
    static let shared = AppSettings()
    
    private let userDefaults: UserDefaults
    
    // MARK: - Validation Ranges
    private let minPermissionCheckInterval: TimeInterval = 1.0
    private let maxPermissionCheckInterval: TimeInterval = 30.0
    private let minMenuAnimationDuration: Double = 0.1
    private let maxMenuAnimationDuration: Double = 1.0
    private let minMenuAutoHideDelay: TimeInterval = 1.0
    private let maxMenuAutoHideDelay: TimeInterval = 10.0
    private let minWindowOpacity: Double = 0.5
    private let maxWindowOpacity: Double = 1.0
    
    // MARK: - Validation Helpers
    private func clampPermissionCheckInterval(_ value: TimeInterval) -> TimeInterval {
        return min(max(value, minPermissionCheckInterval), maxPermissionCheckInterval)
    }
    private func clampMenuAnimationDuration(_ value: Double) -> Double {
        return min(max(value, minMenuAnimationDuration), maxMenuAnimationDuration)
    }
    private func clampMenuAutoHideDelay(_ value: TimeInterval) -> TimeInterval {
        return min(max(value, minMenuAutoHideDelay), maxMenuAutoHideDelay)
    }
    private func clampWindowOpacity(_ value: Double) -> Double {
        return min(max(value, minWindowOpacity), maxWindowOpacity)
    }
    
    // MARK: - Published Properties for UI Binding
    
    @Published var accessibilityPermissionStatus: PermissionStatus = .notDetermined
    @Published var showPermissionStatusInSettings: Bool = true
    @Published var autoCheckPermissionsOnLaunch: Bool = true
    @Published var permissionCheckInterval: TimeInterval = 5.0 {
        didSet {
            let clamped = clampPermissionCheckInterval(permissionCheckInterval)
            if permissionCheckInterval != clamped {
                permissionCheckInterval = clamped
            } else if oldValue != permissionCheckInterval {
                NotificationCenter.default.post(name: .appSettingsChanged, object: self, userInfo: ["key": "permissionCheckInterval", "value": permissionCheckInterval])
            }
        }
    }
    @Published var showPermissionNotifications: Bool = true
    @Published var lastPermissionCheckDate: Date?
    @Published var permissionRequestCount: Int = 0
    @Published var permissionDeniedCount: Int = 0
    @Published var permissionGrantedCount: Int = 0
    
    // MARK: - Global Accessibility Settings
    
    @Published var globalHotkeyEnabled: Bool = true {
        didSet {
            if oldValue != globalHotkeyEnabled {
                NotificationCenter.default.post(name: .appSettingsChanged, object: self, userInfo: ["key": "globalHotkeyEnabled", "value": globalHotkeyEnabled])
            }
        }
    }
    @Published var defaultHotkey: GlobalHotkey = GlobalHotkey(keyCode: 49, modifierFlags: [.command, .shift], identifier: "CMD_SHIFT_SPACE") {
        didSet {
            if oldValue != defaultHotkey {
                NotificationCenter.default.post(name: .appSettingsChanged, object: self, userInfo: ["key": "defaultHotkey", "value": defaultHotkey])
            }
        }
    }
    @Published var floatingMenuEnabled: Bool = true
    @Published var menuAnimationDuration: Double = 0.2 {
        didSet {
            let clamped = clampMenuAnimationDuration(menuAnimationDuration)
            if menuAnimationDuration != clamped {
                menuAnimationDuration = clamped
            } else if oldValue != menuAnimationDuration {
                NotificationCenter.default.post(name: .appSettingsChanged, object: self, userInfo: ["key": "menuAnimationDuration", "value": menuAnimationDuration])
            }
        }
    }
    @Published var menuAutoHideDelay: TimeInterval = 3.0 {
        didSet {
            let clamped = clampMenuAutoHideDelay(menuAutoHideDelay)
            if menuAutoHideDelay != clamped {
                menuAutoHideDelay = clamped
            } else if oldValue != menuAutoHideDelay {
                NotificationCenter.default.post(name: .appSettingsChanged, object: self, userInfo: ["key": "menuAutoHideDelay", "value": menuAutoHideDelay])
            }
        }
    }
    
    // MARK: - UI Settings
    
    @Published var theme: AppTheme = .system
    @Published var accentColor: AccentColor = .blue
    @Published var showStatusBar: Bool = true
    @Published var windowOpacity: Double = 1.0 {
        didSet {
            let clamped = clampWindowOpacity(windowOpacity)
            if windowOpacity != clamped {
                windowOpacity = clamped
            } else if oldValue != windowOpacity {
                NotificationCenter.default.post(name: .appSettingsChanged, object: self, userInfo: ["key": "windowOpacity", "value": windowOpacity])
            }
        }
    }
    @Published var enableAnimations: Bool = true
    
    // MARK: - Privacy Settings
    
    @Published var allowAnalytics: Bool = false
    @Published var allowCrashReporting: Bool = false
    @Published var allowUsageStatistics: Bool = false
    
    // MARK: - Reduced Motion/Animation Preference Management
    
    @Published var reducedMotionEnabled: Bool {
        didSet {
            userDefaults.set(reducedMotionEnabled, forKey: StorageKeys.reducedMotionEnabled)
            if !followSystemReducedMotion {
                NotificationCenter.default.post(name: .reducedMotionPreferenceChanged, object: self)
            }
        }
    }
    @Published var followSystemReducedMotion: Bool {
        didSet {
            userDefaults.set(followSystemReducedMotion, forKey: StorageKeys.followSystemReducedMotion)
            NotificationCenter.default.post(name: .reducedMotionPreferenceChanged, object: self)
        }
    }
    private var systemReducedMotionEnabled: Bool = false
    
    var effectiveReducedMotionEnabled: Bool {
        if followSystemReducedMotion {
            return systemReducedMotionEnabled
        } else {
            return reducedMotionEnabled
        }
    }
    
    func setSystemReducedMotionEnabled(_ value: Bool) {
        systemReducedMotionEnabled = value
        if followSystemReducedMotion {
            NotificationCenter.default.post(name: .reducedMotionPreferenceChanged, object: self)
        }
    }
    
    var isReducedMotionAccessible: Bool {
        // For now, always true if reduced motion is enabled
        return effectiveReducedMotionEnabled
    }
    
    // MARK: - Storage Keys
    
    private enum StorageKeys {
        // Permission Settings
        static let accessibilityPermissionStatus = "accessibility_permission_status"
        static let showPermissionStatusInSettings = "show_permission_status_in_settings"
        static let autoCheckPermissionsOnLaunch = "auto_check_permissions_on_launch"
        static let permissionCheckInterval = "permission_check_interval"
        static let showPermissionNotifications = "show_permission_notifications"
        static let lastPermissionCheckDate = "last_permission_check_date"
        static let permissionRequestCount = "permission_request_count"
        static let permissionDeniedCount = "permission_denied_count"
        static let permissionGrantedCount = "permission_granted_count"
        
        // Global Accessibility Settings
        static let globalHotkeyEnabled = "global_hotkey_enabled"
        static let defaultHotkey = "default_hotkey"
        static let floatingMenuEnabled = "floating_menu_enabled"
        static let menuAnimationDuration = "menu_animation_duration"
        static let menuAutoHideDelay = "menu_auto_hide_delay"
        
        // UI Settings
        static let theme = "app_theme"
        static let accentColor = "accent_color"
        static let showStatusBar = "show_status_bar"
        static let windowOpacity = "window_opacity"
        static let enableAnimations = "enable_animations"
        
        // Privacy Settings
        static let allowAnalytics = "allow_analytics"
        static let allowCrashReporting = "allow_crash_reporting"
        static let allowUsageStatistics = "allow_usage_statistics"
        
        // Reduced Motion/Animation Preference Management
        static let reducedMotionEnabled = "reduced_motion_enabled"
        static let followSystemReducedMotion = "follow_system_reduced_motion"
    }
    
    // MARK: - Initialization
    
    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        self.reducedMotionEnabled = userDefaults.object(forKey: StorageKeys.reducedMotionEnabled) as? Bool ?? false
        self.followSystemReducedMotion = userDefaults.object(forKey: StorageKeys.followSystemReducedMotion) as? Bool ?? false
        loadSettings()
        setupPermissionStatusObserver()
    }
    
    // MARK: - Permission Status Management
    
    func updatePermissionStatus(_ status: PermissionStatus) {
        accessibilityPermissionStatus = status
        lastPermissionCheckDate = Date()
        
        switch status {
        case .granted:
            permissionGrantedCount += 1
        case .denied:
            permissionDeniedCount += 1
        default:
            break
        }
        
        saveSettings()
    }
    
    func incrementPermissionRequestCount() {
        permissionRequestCount += 1
        saveSettings()
    }
    
    func resetPermissionStatistics() {
        permissionRequestCount = 0
        permissionDeniedCount = 0
        permissionGrantedCount = 0
        saveSettings()
    }
    
    func getPermissionStatistics() -> PermissionStatistics {
        return PermissionStatistics(
            requestCount: permissionRequestCount,
            deniedCount: permissionDeniedCount,
            grantedCount: permissionGrantedCount,
            lastCheckDate: lastPermissionCheckDate,
            currentStatus: accessibilityPermissionStatus
        )
    }
    
    func updatePermissionStatistics(_ statistics: PermissionStatistics) {
        permissionRequestCount = statistics.requestCount
        permissionDeniedCount = statistics.deniedCount
        permissionGrantedCount = statistics.grantedCount
        lastPermissionCheckDate = statistics.lastCheckDate
        accessibilityPermissionStatus = statistics.currentStatus
        saveSettings()
    }
    
    // MARK: - Settings Persistence
    
    func saveSettings() {
        let defaults = userDefaults
        // Permission Settings
        defaults.set(accessibilityPermissionStatus.rawValue, forKey: StorageKeys.accessibilityPermissionStatus)
        defaults.set(showPermissionStatusInSettings, forKey: StorageKeys.showPermissionStatusInSettings)
        defaults.set(autoCheckPermissionsOnLaunch, forKey: StorageKeys.autoCheckPermissionsOnLaunch)
        defaults.set(permissionCheckInterval, forKey: StorageKeys.permissionCheckInterval)
        defaults.set(showPermissionNotifications, forKey: StorageKeys.showPermissionNotifications)
        defaults.set(lastPermissionCheckDate, forKey: StorageKeys.lastPermissionCheckDate)
        defaults.set(permissionRequestCount, forKey: StorageKeys.permissionRequestCount)
        defaults.set(permissionDeniedCount, forKey: StorageKeys.permissionDeniedCount)
        defaults.set(permissionGrantedCount, forKey: StorageKeys.permissionGrantedCount)
        
        // Global Accessibility Settings
        defaults.set(globalHotkeyEnabled, forKey: StorageKeys.globalHotkeyEnabled)
        if let hotkeyData = try? JSONEncoder().encode(defaultHotkey) {
            defaults.set(hotkeyData, forKey: StorageKeys.defaultHotkey)
        }
        defaults.set(floatingMenuEnabled, forKey: StorageKeys.floatingMenuEnabled)
        defaults.set(menuAnimationDuration, forKey: StorageKeys.menuAnimationDuration)
        defaults.set(menuAutoHideDelay, forKey: StorageKeys.menuAutoHideDelay)
        
        // UI Settings
        defaults.set(theme.rawValue, forKey: StorageKeys.theme)
        defaults.set(accentColor.rawValue, forKey: StorageKeys.accentColor)
        defaults.set(showStatusBar, forKey: StorageKeys.showStatusBar)
        defaults.set(windowOpacity, forKey: StorageKeys.windowOpacity)
        defaults.set(enableAnimations, forKey: StorageKeys.enableAnimations)
        
        // Privacy Settings
        defaults.set(allowAnalytics, forKey: StorageKeys.allowAnalytics)
        defaults.set(allowCrashReporting, forKey: StorageKeys.allowCrashReporting)
        defaults.set(allowUsageStatistics, forKey: StorageKeys.allowUsageStatistics)
        
        // Reduced Motion/Animation Preference Management
        defaults.set(reducedMotionEnabled, forKey: StorageKeys.reducedMotionEnabled)
        defaults.set(followSystemReducedMotion, forKey: StorageKeys.followSystemReducedMotion)
    }
    
    func loadSettings() {
        let defaults = userDefaults
        // Permission Settings
        self.accessibilityPermissionStatus = {
            if let statusRaw = defaults.string(forKey: StorageKeys.accessibilityPermissionStatus), let status = PermissionStatus(rawValue: statusRaw) {
                return status
            } else {
                return .notDetermined
            }
        }()
        self.showPermissionStatusInSettings = defaults.object(forKey: StorageKeys.showPermissionStatusInSettings) as? Bool ?? true
        self.autoCheckPermissionsOnLaunch = defaults.object(forKey: StorageKeys.autoCheckPermissionsOnLaunch) as? Bool ?? true
        self.permissionCheckInterval = clampPermissionCheckInterval(defaults.object(forKey: StorageKeys.permissionCheckInterval) as? TimeInterval ?? 5.0)
        self.showPermissionNotifications = defaults.object(forKey: StorageKeys.showPermissionNotifications) as? Bool ?? true
        self.lastPermissionCheckDate = defaults.object(forKey: StorageKeys.lastPermissionCheckDate) as? Date
        self.permissionRequestCount = defaults.object(forKey: StorageKeys.permissionRequestCount) as? Int ?? 0
        self.permissionDeniedCount = defaults.object(forKey: StorageKeys.permissionDeniedCount) as? Int ?? 0
        self.permissionGrantedCount = defaults.object(forKey: StorageKeys.permissionGrantedCount) as? Int ?? 0
        // Global Accessibility Settings
        self.globalHotkeyEnabled = defaults.object(forKey: StorageKeys.globalHotkeyEnabled) as? Bool ?? true
        if let hotkeyData = defaults.data(forKey: StorageKeys.defaultHotkey), let hotkey = try? JSONDecoder().decode(GlobalHotkey.self, from: hotkeyData) {
            self.defaultHotkey = hotkey
        } else {
            self.defaultHotkey = GlobalHotkey(keyCode: 49, modifierFlags: [.command, .shift], identifier: "CMD_SHIFT_SPACE")
        }
        self.floatingMenuEnabled = defaults.object(forKey: StorageKeys.floatingMenuEnabled) as? Bool ?? true
        self.menuAnimationDuration = clampMenuAnimationDuration(defaults.object(forKey: StorageKeys.menuAnimationDuration) as? Double ?? 0.2)
        self.menuAutoHideDelay = clampMenuAutoHideDelay(defaults.object(forKey: StorageKeys.menuAutoHideDelay) as? TimeInterval ?? 3.0)
        // UI Settings
        self.theme = {
            if let themeRaw = defaults.string(forKey: StorageKeys.theme), let theme = AppTheme(rawValue: themeRaw) {
                return theme
            } else {
                return .system
            }
        }()
        self.accentColor = {
            if let colorRaw = defaults.string(forKey: StorageKeys.accentColor), let color = AccentColor(rawValue: colorRaw) {
                return color
            } else {
                return .blue
            }
        }()
        self.showStatusBar = defaults.object(forKey: StorageKeys.showStatusBar) as? Bool ?? true
        self.windowOpacity = clampWindowOpacity(defaults.object(forKey: StorageKeys.windowOpacity) as? Double ?? 1.0)
        self.enableAnimations = defaults.object(forKey: StorageKeys.enableAnimations) as? Bool ?? true
        // Privacy Settings
        self.allowAnalytics = defaults.object(forKey: StorageKeys.allowAnalytics) as? Bool ?? false
        self.allowCrashReporting = defaults.object(forKey: StorageKeys.allowCrashReporting) as? Bool ?? false
        self.allowUsageStatistics = defaults.object(forKey: StorageKeys.allowUsageStatistics) as? Bool ?? false
        
        // Reduced Motion/Animation Preference Management
        self.reducedMotionEnabled = defaults.object(forKey: StorageKeys.reducedMotionEnabled) as? Bool ?? false
        self.followSystemReducedMotion = defaults.object(forKey: StorageKeys.followSystemReducedMotion) as? Bool ?? false
    }
    
    // MARK: - Settings Reset
    
    func resetToDefaults() {
        accessibilityPermissionStatus = .notDetermined
        showPermissionStatusInSettings = true
        autoCheckPermissionsOnLaunch = true
        permissionCheckInterval = 5.0
        showPermissionNotifications = true
        lastPermissionCheckDate = nil
        permissionRequestCount = 0
        permissionDeniedCount = 0
        permissionGrantedCount = 0
        
        globalHotkeyEnabled = true
        defaultHotkey = GlobalHotkey(keyCode: 49, modifierFlags: [.command, .shift], identifier: "CMD_SHIFT_SPACE")
        floatingMenuEnabled = true
        menuAnimationDuration = 0.2
        menuAutoHideDelay = 3.0
        
        theme = .system
        accentColor = .blue
        showStatusBar = true
        windowOpacity = 1.0
        enableAnimations = true
        
        allowAnalytics = false
        allowCrashReporting = false
        allowUsageStatistics = false
        
        reducedMotionEnabled = false
        followSystemReducedMotion = false
        
        saveSettings()
    }
    
    // MARK: - Permission Status Observer
    
    private func setupPermissionStatusObserver() {
        // This will be called when permission status changes from other parts of the app
        NotificationCenter.default.addObserver(
            forName: .accessibilityPermissionStatusChanged,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            if let status = notification.userInfo?["status"] as? PermissionStatus {
                Task { @MainActor in
                    self?.updatePermissionStatus(status)
                }
            }
        }
    }
}

// MARK: - Supporting Types

enum PermissionStatus: String, CaseIterable, Codable {
    case granted = "granted"
    case denied = "denied"
    case notDetermined = "notDetermined"
    case error = "error"
    
    var displayName: String {
        switch self {
        case .granted:
            return "Granted"
        case .denied:
            return "Denied"
        case .notDetermined:
            return "Not Determined"
        case .error:
            return "Error"
        }
    }
    
    var icon: String {
        switch self {
        case .granted:
            return "checkmark.shield.fill"
        case .denied:
            return "xmark.shield.fill"
        case .notDetermined:
            return "questionmark.shield"
        case .error:
            return "exclamationmark.shield.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .granted:
            return .green
        case .denied:
            return .red
        case .notDetermined:
            return .orange
        case .error:
            return .red
        }
    }
}

struct PermissionStatistics: Codable {
    let requestCount: Int
    let deniedCount: Int
    let grantedCount: Int
    let lastCheckDate: Date?
    let currentStatus: PermissionStatus
    
    var successRate: Double {
        guard requestCount > 0 else { return 0.0 }
        return Double(grantedCount) / Double(requestCount) * 100.0
    }
    
    var denialRate: Double {
        guard requestCount > 0 else { return 0.0 }
        return Double(deniedCount) / Double(requestCount) * 100.0
    }
}

enum AppTheme: String, CaseIterable, Codable {
    case light = "light"
    case dark = "dark"
    case system = "system"
    
    var displayName: String {
        switch self {
        case .light:
            return "Light"
        case .dark:
            return "Dark"
        case .system:
            return "System"
        }
    }
}

enum AccentColor: String, CaseIterable, Codable {
    case blue = "blue"
    case green = "green"
    case orange = "orange"
    case red = "red"
    case purple = "purple"
    case pink = "pink"
    
    var displayName: String {
        switch self {
        case .blue:
            return "Blue"
        case .green:
            return "Green"
        case .orange:
            return "Orange"
        case .red:
            return "Red"
        case .purple:
            return "Purple"
        case .pink:
            return "Pink"
        }
    }
    
    var color: Color {
        switch self {
        case .blue:
            return .blue
        case .green:
            return .green
        case .orange:
            return .orange
        case .red:
            return .red
        case .purple:
            return .purple
        case .pink:
            return .pink
        }
    }
}

// MARK: - Mock App Settings for Testing

/// Mock implementation of AppSettingsProtocol for use in unit tests and SwiftUI previews.
class MockAppSettings: AppSettingsProtocol {
    // Published Properties for UI Binding
    var accessibilityPermissionStatus: PermissionStatus = .notDetermined
    var showPermissionStatusInSettings: Bool = true
    var autoCheckPermissionsOnLaunch: Bool = true
    var permissionCheckInterval: TimeInterval = 5.0
    var showPermissionNotifications: Bool = true
    var lastPermissionCheckDate: Date? = nil
    var permissionRequestCount: Int = 0
    var permissionDeniedCount: Int = 0
    var permissionGrantedCount: Int = 0
    var globalHotkeyEnabled: Bool = true
    var defaultHotkey: GlobalHotkey = GlobalHotkey(keyCode: 49, modifierFlags: [.command, .shift], identifier: "CMD_SHIFT_SPACE")
    var floatingMenuEnabled: Bool = true
    var menuAnimationDuration: Double = 0.2
    var menuAutoHideDelay: TimeInterval = 3.0
    var theme: AppTheme = .system
    var accentColor: AccentColor = .blue
    var showStatusBar: Bool = true
    var windowOpacity: Double = 1.0
    var enableAnimations: Bool = true
    var allowAnalytics: Bool = false
    var allowCrashReporting: Bool = false
    var allowUsageStatistics: Bool = false
    // Core Methods
    func updatePermissionStatus(_ status: PermissionStatus) {
        accessibilityPermissionStatus = status
        lastPermissionCheckDate = Date()
    }
    func incrementPermissionRequestCount() {
        permissionRequestCount += 1
    }
    func resetPermissionStatistics() {
        permissionRequestCount = 0
        permissionDeniedCount = 0
        permissionGrantedCount = 0
    }
    func getPermissionStatistics() -> PermissionStatistics {
        return PermissionStatistics(
            requestCount: permissionRequestCount,
            deniedCount: permissionDeniedCount,
            grantedCount: permissionGrantedCount,
            lastCheckDate: lastPermissionCheckDate,
            currentStatus: accessibilityPermissionStatus
        )
    }
    
    func updatePermissionStatistics(_ statistics: PermissionStatistics) {
        permissionRequestCount = statistics.requestCount
        permissionDeniedCount = statistics.deniedCount
        permissionGrantedCount = statistics.grantedCount
        lastPermissionCheckDate = statistics.lastCheckDate
        accessibilityPermissionStatus = statistics.currentStatus
    }
    
    func saveSettings() {}
    func loadSettings() {}
    func resetToDefaults() {
        accessibilityPermissionStatus = .notDetermined
        showPermissionStatusInSettings = true
        autoCheckPermissionsOnLaunch = true
        permissionCheckInterval = 5.0
        showPermissionNotifications = true
        lastPermissionCheckDate = nil
        permissionRequestCount = 0
        permissionDeniedCount = 0
        permissionGrantedCount = 0
        globalHotkeyEnabled = true
        defaultHotkey = GlobalHotkey(keyCode: 49, modifierFlags: [.command, .shift], identifier: "CMD_SHIFT_SPACE")
        floatingMenuEnabled = true
        menuAnimationDuration = 0.2
        menuAutoHideDelay = 3.0
        theme = .system
        accentColor = .blue
        showStatusBar = true
        windowOpacity = 1.0
        enableAnimations = true
        allowAnalytics = false
        allowCrashReporting = false
        allowUsageStatistics = false
    }
} 