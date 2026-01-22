import Foundation
import CoreGraphics

// MARK: - Gesture Types

enum GestureType: Equatable {
    case swipeUp
    case swipeDown
    case swipeLeft
    case swipeRight
    case doubleTap
    case longPress
    case custom(String)
    
    var description: String {
        switch self {
        case .swipeUp:
            return "swipe up"
        case .swipeDown:
            return "swipe down"
        case .swipeLeft:
            return "swipe left"
        case .swipeRight:
            return "swipe right"
        case .doubleTap:
            return "double tap"
        case .longPress:
            return "long press"
        case .custom(let name):
            return "\(name) gesture"
        }
    }
}

// MARK: - Accessibility Actions

enum AccessibilityAction: Equatable {
    case none
    case showMenu
    case hideMenu
    case activateCurrentElement
    case showContextMenu
    case openSettings
    case openHelp
    case navigateNext
    case navigatePrevious
    case custom(String)
    
    var description: String {
        switch self {
        case .none:
            return "no action"
        case .showMenu:
            return "show menu"
        case .hideMenu:
            return "hide menu"
        case .activateCurrentElement:
            return "activate current element"
        case .showContextMenu:
            return "show context menu"
        case .openSettings:
            return "open settings"
        case .openHelp:
            return "open help"
        case .navigateNext:
            return "navigate next"
        case .navigatePrevious:
            return "navigate previous"
        case .custom(let name):
            return name
        }
    }
}

// MARK: - Accessibility Gesture

struct AccessibilityGesture: Equatable {
    let type: GestureType
    let location: CGPoint
    let timestamp: Date
    
    init(type: GestureType, location: CGPoint, timestamp: Date = Date()) {
        self.type = type
        self.location = location
        self.timestamp = timestamp
    }
}

// MARK: - Gesture Recognition Result

struct GestureRecognitionResult: Equatable {
    let isRecognized: Bool
    let gestureType: GestureType
    let action: AccessibilityAction
    let hapticFeedbackProvided: Bool
    let voiceOverAnnounced: Bool
    let confidence: Double
    
    init(
        isRecognized: Bool = false,
        gestureType: GestureType = .custom("unknown"),
        action: AccessibilityAction = .none,
        hapticFeedbackProvided: Bool = false,
        voiceOverAnnounced: Bool = false,
        confidence: Double = 0.0
    ) {
        self.isRecognized = isRecognized
        self.gestureType = gestureType
        self.action = action
        self.hapticFeedbackProvided = hapticFeedbackProvided
        self.voiceOverAnnounced = voiceOverAnnounced
        self.confidence = confidence
    }
}

// MARK: - Haptic Feedback Manager

@MainActor
protocol HapticFeedbackManaging {
    func provideFeedback(for gestureType: GestureType)
    func provideSuccessFeedback()
    func provideErrorFeedback()
}

@MainActor
final class HapticFeedbackManager: HapticFeedbackManaging {
    
    func provideFeedback(for gestureType: GestureType) {
        // Simulate haptic feedback for testing
        print("🔊 Haptic feedback provided for \(gestureType.description)")
    }
    
    func provideSuccessFeedback() {
        // Simulate success haptic feedback
        print("🔊 Success haptic feedback provided")
    }
    
    func provideErrorFeedback() {
        // Simulate error haptic feedback
        print("🔊 Error haptic feedback provided")
    }
} 