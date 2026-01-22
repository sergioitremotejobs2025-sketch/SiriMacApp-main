import Foundation

// MARK: - Notification Posting Protocol

/// Protocol for posting notifications. Can be called from any thread safely.
/// This protocol is designed for non-UI operations that need to post notifications.
protocol NotificationPostingProtocol {
    func post(name: Notification.Name, object: Any?, userInfo: [AnyHashable: Any]?)
}

// MARK: - Notification Observing Protocol

/// Protocol for observing notifications. Requires actor isolation for UI safety.
/// This protocol is designed for UI components that need to observe notifications.
@MainActor
protocol NotificationObservingProtocol {
    func addObserver(forName name: Notification.Name?, object: Any?, queue: OperationQueue?, using block: @escaping @Sendable (Notification) -> Void) -> Any
    func removeObserver(_ observer: Any)
    func removeObserver(_ observer: Any, name: Notification.Name?, object: Any?)
}

// MARK: - Combined Notification Center Protocol

/// Combined protocol for full notification center operations.
/// Maintains backward compatibility while providing improved concurrency safety.
@MainActor
protocol NotificationCenterProtocol: NotificationObservingProtocol {
    // Inherits all methods from NotificationObservingProtocol
    // Add posting capability with proper actor isolation
    func post(name: Notification.Name, object: Any?, userInfo: [AnyHashable: Any]?)
}

// MARK: - Feature Manager Protocol

/// Protocol for feature management with improved concurrency design.
/// Read-only operations can run on background actors, state modifications require main actor.
protocol FeatureManagerProtocol: Sendable {
    // MARK: - State-Modifying Operations (Main Actor Required)
    
    /// Activates a feature. Must be called on main actor for UI safety.
    @MainActor
    func activateFeature(_ feature: AppFeature) async -> Bool
    
    /// Deactivates a feature. Must be called on main actor for UI safety.
    @MainActor
    func deactivateFeature(_ feature: AppFeature) async -> Bool
    
    /// Sets feature state. Must be called on main actor for UI safety.
    @MainActor
    func setFeatureState(_ feature: AppFeature, state: FeatureState) async
    
    /// Clears error state. Must be called on main actor for UI safety.
    @MainActor
    func clearErrors() async
    
    // MARK: - Read-Only Operations (Can Run on Background Actors)
    
    /// Checks if a feature is active. Can run on background actors.
    func isFeatureActive(_ feature: AppFeature) async -> Bool
    
    /// Gets all active features. Can run on background actors.
    func getActiveFeatures() async -> [AppFeature]
    
    /// Checks if a feature exists. Can run on background actors.
    func featureExists(_ feature: AppFeature) async -> Bool
    
    /// Validates a feature. Can run on background actors.
    func validateFeature(_ feature: AppFeature) async -> Bool
    
    /// Gets feature state. Can run on background actors.
    func getFeatureState(_ feature: AppFeature) async -> FeatureState
    
    /// Gets last error. Can run on background actors.
    func getLastError() async -> Error?
    
    /// Gets error count. Can run on background actors.
    func getErrorCount() async -> Int
    
    // MARK: - Legacy Support (Deprecated)
    
    /// Legacy completion-based activation. Deprecated in favor of async/await.
    @available(*, deprecated, message: "Use activateFeature(_:) async -> Bool instead")
    @MainActor
    func activateFeature(_ feature: AppFeature, completion: @escaping @Sendable (Bool) -> Void) async
}

// MARK: - Feature State

enum FeatureState: String, CaseIterable, Sendable {
    case available
    case active
    case unavailable
    case loading
    case error
    
    var displayName: String {
        switch self {
        case .available:
            return "Available"
        case .active:
            return "Active"
        case .unavailable:
            return "Unavailable"
        case .loading:
            return "Loading"
        case .error:
            return "Error"
        }
    }
}

// MARK: - Feature Error

enum FeatureError: LocalizedError, Sendable {
    case featureNotFound(String)
    case activationFailed(String)
    case invalidFeature(String)
    case systemError(String)
    case concurrentAccess(String)
    
    var errorDescription: String? {
        switch self {
        case .featureNotFound(let feature):
            return "Feature '\(feature)' not found"
        case .activationFailed(let feature):
            return "Failed to activate feature '\(feature)'"
        case .invalidFeature(let feature):
            return "Invalid feature '\(feature)" 
        case .systemError(let message):
            return "System error: \(message)"
        case .concurrentAccess(let message):
            return "Concurrent access error: \(message)"
        }
    }
}

// MARK: - Notification Center Wrapper

/// Thread-safe wrapper for NotificationCenter with improved concurrency handling.
@MainActor
final class NotificationCenterWrapper: NotificationCenterProtocol {
    private let notificationCenter: NotificationCenter
    
    init(notificationCenter: NotificationCenter = .default) {
        self.notificationCenter = notificationCenter
    }
    
    // MARK: - NotificationCenterProtocol
    
    func post(name: Notification.Name, object: Any?, userInfo: [AnyHashable: Any]?) {
        // Post notifications directly since we're already on main actor
        notificationCenter.post(name: name, object: object, userInfo: userInfo)
    }
    
    // MARK: - NotificationObservingProtocol
    
    func addObserver(forName name: Notification.Name?, object obj: Any?, queue: OperationQueue?, using block: @escaping @Sendable (Notification) -> Void) -> Any {
        return notificationCenter.addObserver(forName: name, object: obj, queue: queue, using: block)
    }
    
    func removeObserver(_ observer: Any) {
        notificationCenter.removeObserver(observer)
    }
    
    func removeObserver(_ observer: Any, name: Notification.Name?, object: Any?) {
        notificationCenter.removeObserver(observer, name: name, object: object)
    }
}

// MARK: - Background Notification Center Wrapper

/// Specialized wrapper for background notification posting operations.
/// This wrapper is optimized for non-UI operations that need to post notifications.
final class BackgroundNotificationCenterWrapper: NotificationPostingProtocol, Sendable {
    private let notificationCenter: NotificationCenter
    private let backgroundQueue: DispatchQueue
    
    init(notificationCenter: NotificationCenter = .default, backgroundQueue: DispatchQueue = DispatchQueue.global(qos: .utility)) {
        self.notificationCenter = notificationCenter
        self.backgroundQueue = backgroundQueue
    }
    
    func post(name: Notification.Name, object: Any?, userInfo: [AnyHashable: Any]?) {
        // Post notifications on background queue for performance
        backgroundQueue.async { [notificationCenter] in
            notificationCenter.post(name: name, object: nil, userInfo: nil)
        }
    }
} 