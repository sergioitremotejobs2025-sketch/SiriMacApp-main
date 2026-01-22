import Foundation

// MARK: - Centralized Notification Names

extension Notification.Name {
    static let showAIFunctionality = Notification.Name("showAIFunctionality")
    static let showTaskManagement = Notification.Name("showTaskManagement")
    static let showTextSummarization = Notification.Name("showTextSummarization")

    static let showFileManagement = Notification.Name("showFileManagement")
    static let showProjectManagement = Notification.Name("showProjectManagement")
    static let showNotes = Notification.Name("showNotes")
    static let showSystemIntegration = Notification.Name("showSystemIntegration")
    static let showChatGPT = Notification.Name("showChatGPT")
    static let showFloatingMenu = Notification.Name("showFloatingMenu")
    static let showSettings = Notification.Name("showSettings")
    static let toggleGlobalAccessibility = Notification.Name("toggleGlobalAccessibility")
    static let featureActivated = Notification.Name("featureActivated")
    static let featureDeactivated = Notification.Name("featureDeactivated")
    static let accessibilityPermissionStatusChanged = Notification.Name("accessibilityPermissionStatusChanged")
    static let accessibilityStatusChanged = Notification.Name("accessibilityStatusChanged")
    static let appSettingsChanged = Notification.Name("appSettingsChanged")
    static let reducedMotionPreferenceChanged = Notification.Name("reducedMotionPreferenceChanged")
    
    // Animation System Notifications
    static let animationStarted = Notification.Name("animationStarted")
    static let animationCompleted = Notification.Name("animationCompleted")
    static let animationError = Notification.Name("animationError")
    
    // Hotkey Configuration Notifications
    static let hotkeyConfigurationSucceeded = Notification.Name("hotkeyConfigurationSucceeded")
} 