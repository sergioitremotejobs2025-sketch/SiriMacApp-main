import Foundation
import SwiftUI

// MARK: - Accessibility Gesture Manager Protocol

@MainActor
protocol AccessibilityGestureManaging: ObservableObject {
    func recognizeGesture(_ gesture: AccessibilityGesture) async -> GestureRecognitionResult
    func addCustomGestureMapping(gesture: AccessibilityGesture, action: AccessibilityAction) async -> Bool
    func removeCustomGestureMapping(for gesture: AccessibilityGesture) async -> Bool
    func enableGestureRecognition() async
    func disableGestureRecognition() async
    func isGestureRecognitionEnabled() async -> Bool
}

// MARK: - Accessibility Gesture Manager

@MainActor
final class AccessibilityGestureManager: AccessibilityGestureManaging, ObservableObject, AccessibilityGestureManagerProtocol {
    
    // MARK: - Properties
    
    private let voiceOverManager: VoiceOverManager
    private let hapticManager: HapticFeedbackManaging
    
    @Published private(set) var isEnabled = true
    @Published private(set) var customMappings: [String: AccessibilityAction] = [:]
    
    private var lastAnnouncement: String = ""
    
    // MARK: - Initialization
    
    init(
        voiceOverManager: VoiceOverManager,
        hapticManager: HapticFeedbackManaging? = nil
    ) {
        self.voiceOverManager = voiceOverManager
        self.hapticManager = hapticManager ?? HapticFeedbackManager()
        
        // Enable by default, especially for testing
        self.isEnabled = true
        
        setupDefaultMappings()
    }
    
    // MARK: - Public Methods
    
    /// Recognizes a gesture and returns the result, including action, haptic feedback, and VoiceOver announcement.
    func recognizeGesture(_ gesture: AccessibilityGesture) async -> GestureRecognitionResult {
        guard isEnabled else {
            return GestureRecognitionResult()
        }
        
        // Check for custom gesture mapping first
        if let customAction = customMappings[gesture.type.description] {
            return await processRecognizedGesture(gesture, action: customAction)
        }
        
        // Check for built-in gesture mappings
        let action = getBuiltInAction(for: gesture.type)
        if action != .none {
            return await processRecognizedGesture(gesture, action: action)
        }
        
        // Gesture not recognized - return default result with the original gesture type
        return GestureRecognitionResult(
            isRecognized: false,
            gestureType: gesture.type,
            action: .none,
            hapticFeedbackProvided: false,
            voiceOverAnnounced: false,
            confidence: 0.0
        )
    }
    
    // TODO: If user preferences for enabling/disabling gesture recognition are required, consider adding dependency injection or a configuration parameter for testability.

    func addCustomGestureMapping(gesture: AccessibilityGesture, action: AccessibilityAction) async -> Bool {
        guard isEnabled else { return false }
        
        customMappings[gesture.type.description] = action
        return true
    }
    
    func removeCustomGestureMapping(for gesture: AccessibilityGesture) async -> Bool {
        guard isEnabled else { return false }
        
        let removed = customMappings.removeValue(forKey: gesture.type.description) != nil
        return removed
    }
    
    func enableGestureRecognition() async {
        isEnabled = true
        UserDefaults.standard.set(true, forKey: "AccessibilityGestureRecognitionEnabled")
    }
    
    func disableGestureRecognition() async {
        isEnabled = false
        UserDefaults.standard.set(false, forKey: "AccessibilityGestureRecognitionEnabled")
    }
    
    func isGestureRecognitionEnabled() async -> Bool {
        return isEnabled
    }
    
    // MARK: - Private Methods
    
    private func setupDefaultMappings() {
        // Built-in mappings are handled in getBuiltInAction method
    }
    
    private func getBuiltInAction(for gestureType: GestureType) -> AccessibilityAction {
        switch gestureType {
        case .swipeUp:
            return .showMenu
        case .swipeDown:
            return .hideMenu
        case .doubleTap:
            return .activateCurrentElement
        case .longPress:
            return .showContextMenu
        case .swipeLeft:
            return .navigatePrevious
        case .swipeRight:
            return .navigateNext
        case .custom:
            return .none
        }
    }
    
    private func processRecognizedGesture(_ gesture: AccessibilityGesture, action: AccessibilityAction) async -> GestureRecognitionResult {
        // Provide haptic feedback
        hapticManager.provideFeedback(for: gesture.type)
        
        // Announce via VoiceOver if enabled
        var voiceOverAnnounced = false
        if voiceOverManager.isVoiceOverRunning {
            await announceGestureRecognition(gesture, action: action)
            voiceOverAnnounced = true
        }
        
        return GestureRecognitionResult(
            isRecognized: true,
            gestureType: gesture.type,
            action: action,
            hapticFeedbackProvided: true,
            voiceOverAnnounced: voiceOverAnnounced,
            confidence: 1.0
        )
    }
    
    private func announceGestureRecognition(_ gesture: AccessibilityGesture, action: AccessibilityAction) async {
        let announcement = "\(gesture.type.description), \(action.description)"
        lastAnnouncement = announcement
        voiceOverManager.announce(announcement)
    }
    
    // MARK: - Test Support Methods
    
    func getLastAnnouncement() async -> String {
        return lastAnnouncement
    }
    
    // MARK: - AccessibilityGestureManagerProtocol Implementation
    
    func initialize() async throws {
        // Initialize the gesture manager
        await MainActor.run {
            self.isEnabled = UserDefaults.standard.bool(forKey: "AccessibilityGestureRecognitionEnabled")
        }
    }
    
    func resetToDefaults() async throws {
        await MainActor.run {
            self.customMappings.removeAll()
            self.setupDefaultMappings()
        }
    }
    
    func performDiagnostics() async -> AccessibilityDiagnostics {
        let healthScore = self.isEnabled ? 100 : 0
        let issues = self.isEnabled ? [] : ["Gesture recognition is disabled"]
        let recommendations = self.isEnabled ? [] : ["Enable gesture recognition"]
        
        return AccessibilityDiagnostics(
            healthScore: healthScore,
            issues: issues,
            recommendations: recommendations
        )
    }
} 