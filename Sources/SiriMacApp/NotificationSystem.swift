import Foundation
import AppKit

// MARK: - Notification System

@MainActor
final class NotificationSystem: ObservableObject {
    
    // MARK: - Properties
    
    private let notificationCenter: NotificationCenterProtocol
    private let featureManager: FeatureManagerProtocol
    private var observers: [Any] = []
    
    @Published var lastError: Error?
    @Published var isInitialized = false
    
    // MARK: - Initialization
    
    init(notificationCenter: NotificationCenterProtocol? = nil,
         featureManager: FeatureManagerProtocol) {
        self.notificationCenter = notificationCenter ?? NotificationCenterWrapper()
        self.featureManager = featureManager
    }
    
    deinit {
        // Use weak self to avoid capture issues
        Task { [weak self] in
            await self?.cleanup()
        }
    }
    
    // MARK: - Public Methods
    
    func initialize() async {
        await setupObservers()
        isInitialized = true
    }
    
    func cleanup() async {
        for observer in observers {
            notificationCenter.removeObserver(observer)
        }
        observers.removeAll()
        isInitialized = false
    }
    
    func postFeatureActivationNotification(for feature: AppFeature, userInfo: [AnyHashable: Any]? = nil) async -> Bool {
        let notificationName = notificationName(for: feature)
        var finalUserInfo = userInfo ?? [:]
        finalUserInfo["timestamp"] = Date().timeIntervalSince1970
        finalUserInfo["feature"] = feature.rawValue
        
        notificationCenter.post(name: notificationName, object: nil, userInfo: finalUserInfo)
        lastError = nil
        return true
    }
    
    func activateFeature(_ feature: AppFeature) async -> Bool {
        let result = await featureManager.activateFeature(feature)
        if result {
            notificationCenter.post(name: .featureActivated, object: nil, userInfo: ["feature": feature.rawValue])
        }
        lastError = nil
        return result
    }
    
    func notificationName(for feature: AppFeature) -> Notification.Name {
        switch feature {
        case .projectManagement:
            return .showProjectManagement
        case .textSummarization:
            return .showTextSummarization
        case .chatGPT:
            return .showChatGPT
        case .floatingMenu:
            return .showFloatingMenu
        case .settings:
            return .showSettings
        case .globalAccessibility:
            return .toggleGlobalAccessibility
        case .aiChat:
            return .showAIFunctionality
        case .taskManagement:
            return .showTaskManagement

        case .fileManagement:
            return .showFileManagement
        case .notes:
            return .showNotes
        case .systemIntegration:
            return .showSystemIntegration
        case .invalid:
            return Notification.Name("invalid")
        }
    }
    
    // MARK: - Private Methods
    
    private func setupObservers() async {
        let features: [AppFeature] = [
            .projectManagement, 
            .textSummarization, 
            .chatGPT, 
            .floatingMenu, 
            .settings, 
            .globalAccessibility,
            .aiChat,
            .taskManagement,
    
            .fileManagement,
            .notes,
            .systemIntegration
        ]
        
        for feature in features {
            let observer = notificationCenter.addObserver(
                forName: notificationName(for: feature),
                object: nil as Any?,
                queue: OperationQueue.main
            ) { [weak self] notification in
                // Extract the data we need synchronously to avoid crossing actor domains with task-isolated 'notification'
                let featureString = (notification.userInfo?["feature"] as? String) ?? feature.rawValue
                Task { @MainActor in
                    await self?.handleFeatureActivation(featureString: featureString)
                }
            }
            observers.append(observer)
        }
    }
    
    private func handleFeatureActivation(featureString: String) async {
        guard let feature = AppFeature(rawValue: featureString) else { return }
        _ = await featureManager.activateFeature(feature)
    }
}

// MARK: - Real Feature Manager Implementation

@MainActor
class RealFeatureManager: FeatureManagerProtocol {
    
    private var activeFeatures: [AppFeature] = []
    private var lastError: Error?
    
    // MARK: - State-Modifying Operations (Main Actor Required)
    
    func activateFeature(_ feature: AppFeature) async -> Bool {
        guard await validateFeature(feature) else {
            lastError = FeatureError.invalidFeature(feature.rawValue)
            return false
        }
        
        if !activeFeatures.contains(feature) {
            activeFeatures.append(feature)
        }
        
        lastError = nil
        return true
    }
    
    func deactivateFeature(_ feature: AppFeature) async -> Bool {
        activeFeatures.removeAll { $0 == feature }
        lastError = nil
        return true
    }
    
    func setFeatureState(_ feature: AppFeature, state: FeatureState) async {
        switch state {
        case .active:
            if !activeFeatures.contains(feature) {
                activeFeatures.append(feature)
            }
        case .available, .unavailable, .loading, .error:
            activeFeatures.removeAll { $0 == feature }
        }
    }
    
    func clearErrors() async {
        lastError = nil
    }
    
    // MARK: - Read-Only Operations (Can Run on Background Actors)
    
    func isFeatureActive(_ feature: AppFeature) async -> Bool {
        return activeFeatures.contains(feature)
    }
    
    func getActiveFeatures() async -> [AppFeature] {
        return activeFeatures
    }
    
    func featureExists(_ feature: AppFeature) async -> Bool {
        return feature.isValid
    }
    
    func validateFeature(_ feature: AppFeature) async -> Bool {
        return feature != .invalid
    }
    
    func getFeatureState(_ feature: AppFeature) async -> FeatureState {
        if activeFeatures.contains(feature) {
            return .active
        } else if await featureExists(feature) {
            return .available
        } else {
            return .unavailable
        }
    }
    
    func getLastError() async -> Error? {
        return lastError
    }
    
    func getErrorCount() async -> Int {
        return lastError != nil ? 1 : 0
    }
    
    // MARK: - Legacy Support (Deprecated)
    
    func activateFeature(_ feature: AppFeature, completion: @escaping @Sendable (Bool) -> Void) async {
        let result = await activateFeature(feature)
        completion(result)
    }
}

// MARK: - Notification Errors

enum NotificationError: LocalizedError, Sendable {
    case invalidFeature(String)
    case noNotificationMapping(String)
    case postingFailed(String, Error)
    case activationFailed(String)
    case invalidNotificationData
    case concurrentAccess(String)
    
    var errorDescription: String? {
        switch self {
        case .invalidFeature(let feature):
            return "Invalid feature: \(feature)"
        case .noNotificationMapping(let feature):
            return "No notification mapping for feature: \(feature)"
        case .postingFailed(let feature, let error):
            return "Failed to post notification for feature \(feature): \(error.localizedDescription)"
        case .activationFailed(let feature):
            return "Failed to activate feature: \(feature)"
        case .invalidNotificationData:
            return "Invalid notification data received"
        case .concurrentAccess(let message):
            return "Concurrent access error: \(message)"
        }
    }
}

 