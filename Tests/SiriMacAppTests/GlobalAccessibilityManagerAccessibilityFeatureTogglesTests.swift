import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class GlobalAccessibilityManagerAccessibilityFeatureTogglesTests: XCTestCase {
    
    var accessibilityManager: GlobalAccessibilityManager!
    fileprivate var mockEventTap: MockEventTap!
    
    override func setUp() async throws {
        try await super.setUp()
        mockEventTap = MockEventTap()
        accessibilityManager = GlobalAccessibilityManager(eventTap: mockEventTap)
    }
    
    override func tearDown() async throws {
        accessibilityManager = nil
        mockEventTap = nil
        try await super.tearDown()
    }
    
    // MARK: - VoiceOver Feature Toggle Tests
    
    func testToggleVoiceOverFeature() async {
        // Given: VoiceOver is initially disabled
        XCTAssertFalse(accessibilityManager.isVoiceOverEnabled())
        
        // When: Toggle VoiceOver feature
        await accessibilityManager.toggleVoiceOverFeature()
        
        // Then: VoiceOver should be enabled
        XCTAssertTrue(accessibilityManager.isVoiceOverEnabled())
        
        // When: Toggle again
        await accessibilityManager.toggleVoiceOverFeature()
        
        // Then: VoiceOver should be disabled
        XCTAssertFalse(accessibilityManager.isVoiceOverEnabled())
    }
    
    func testEnableVoiceOverFeature() async {
        // Given: VoiceOver is initially disabled
        XCTAssertFalse(accessibilityManager.isVoiceOverEnabled())
        
        // When: Enable VoiceOver feature
        await accessibilityManager.enableVoiceOverFeature()
        
        // Then: VoiceOver should be enabled
        XCTAssertTrue(accessibilityManager.isVoiceOverEnabled())
        
        // And: VoiceOver announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "VoiceOver enabled")
    }
    
    func testDisableVoiceOverFeature() async {
        // Given: VoiceOver is initially enabled
        await accessibilityManager.enableVoiceOverFeature()
        XCTAssertTrue(accessibilityManager.isVoiceOverEnabled())
        
        // When: Disable VoiceOver feature
        await accessibilityManager.disableVoiceOverFeature()
        
        // Then: VoiceOver should be disabled
        XCTAssertFalse(accessibilityManager.isVoiceOverEnabled())
        
        // And: VoiceOver announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "VoiceOver disabled")
    }
    
    func testVoiceOverFeatureStatePersistence() async {
        // Given: VoiceOver is enabled
        await accessibilityManager.enableVoiceOverFeature()
        XCTAssertTrue(accessibilityManager.isVoiceOverEnabled())
        
        // When: Create new instance
        let newManager = GlobalAccessibilityManager(eventTap: mockEventTap)
        
        // Then: VoiceOver state should be restored
        XCTAssertTrue(newManager.isVoiceOverEnabled())
    }
    
    // MARK: - High Contrast Feature Toggle Tests
    
    func testToggleHighContrastFeature() async {
        // Given: High contrast is initially disabled
        XCTAssertFalse(accessibilityManager.isHighContrastFeatureEnabled())
        
        // When: Toggle high contrast feature
        await accessibilityManager.toggleHighContrastFeature()
        
        // Then: High contrast should be enabled
        XCTAssertTrue(accessibilityManager.isHighContrastFeatureEnabled())
        
        // When: Toggle again
        await accessibilityManager.toggleHighContrastFeature()
        
        // Then: High contrast should be disabled
        XCTAssertFalse(accessibilityManager.isHighContrastFeatureEnabled())
    }
    
    func testEnableHighContrastFeature() async {
        // Given: High contrast is initially disabled
        XCTAssertFalse(accessibilityManager.isHighContrastFeatureEnabled())
        
        // When: Enable high contrast feature
        await accessibilityManager.enableHighContrastFeature()
        
        // Then: High contrast should be enabled
        XCTAssertTrue(accessibilityManager.isHighContrastFeatureEnabled())
        
        // And: High contrast announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "High contrast feature enabled")
    }
    
    func testDisableHighContrastFeature() async {
        // Given: High contrast is initially enabled
        await accessibilityManager.enableHighContrastFeature()
        XCTAssertTrue(accessibilityManager.isHighContrastFeatureEnabled())
        
        // When: Disable high contrast feature
        await accessibilityManager.disableHighContrastFeature()
        
        // Then: High contrast should be disabled
        XCTAssertFalse(accessibilityManager.isHighContrastFeatureEnabled())
        
        // And: High contrast announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "High contrast feature disabled")
    }
    
    // MARK: - Reduced Motion Feature Toggle Tests
    
    func testToggleReducedMotionFeature() async {
        // Given: Reduced motion is initially disabled
        XCTAssertFalse(accessibilityManager.isReducedMotionFeatureEnabled())
        
        // When: Toggle reduced motion feature
        await accessibilityManager.toggleReducedMotionFeature()
        
        // Then: Reduced motion should be enabled
        XCTAssertTrue(accessibilityManager.isReducedMotionFeatureEnabled())
        
        // When: Toggle again
        await accessibilityManager.toggleReducedMotionFeature()
        
        // Then: Reduced motion should be disabled
        XCTAssertFalse(accessibilityManager.isReducedMotionFeatureEnabled())
    }
    
    func testEnableReducedMotionFeature() async {
        // Given: Reduced motion is initially disabled
        XCTAssertFalse(accessibilityManager.isReducedMotionFeatureEnabled())
        
        // When: Enable reduced motion feature
        await accessibilityManager.enableReducedMotionFeature()
        
        // Then: Reduced motion should be enabled
        XCTAssertTrue(accessibilityManager.isReducedMotionFeatureEnabled())
        
        // And: Reduced motion announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "Reduced motion feature enabled")
    }
    
    func testDisableReducedMotionFeature() async {
        // Given: Reduced motion is initially enabled
        await accessibilityManager.enableReducedMotionFeature()
        XCTAssertTrue(accessibilityManager.isReducedMotionFeatureEnabled())
        
        // When: Disable reduced motion feature
        await accessibilityManager.disableReducedMotionFeature()
        
        // Then: Reduced motion should be disabled
        XCTAssertFalse(accessibilityManager.isReducedMotionFeatureEnabled())
        
        // And: Reduced motion announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "Reduced motion feature disabled")
    }
    
    // MARK: - Dynamic Type Feature Toggle Tests
    
    func testToggleDynamicTypeFeature() async {
        // Given: Dynamic type is initially disabled
        XCTAssertFalse(accessibilityManager.isDynamicTypeFeatureEnabled())
        
        // When: Toggle dynamic type feature
        await accessibilityManager.toggleDynamicTypeFeature()
        
        // Then: Dynamic type should be enabled
        XCTAssertTrue(accessibilityManager.isDynamicTypeFeatureEnabled())
        
        // When: Toggle again
        await accessibilityManager.toggleDynamicTypeFeature()
        
        // Then: Dynamic type should be disabled
        XCTAssertFalse(accessibilityManager.isDynamicTypeFeatureEnabled())
    }
    
    func testEnableDynamicTypeFeature() async {
        // Given: Dynamic type is initially disabled
        XCTAssertFalse(accessibilityManager.isDynamicTypeFeatureEnabled())
        
        // When: Enable dynamic type feature
        await accessibilityManager.enableDynamicTypeFeature()
        
        // Then: Dynamic type should be enabled
        XCTAssertTrue(accessibilityManager.isDynamicTypeFeatureEnabled())
        
        // And: Dynamic type announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "Dynamic type feature enabled")
    }
    
    func testDisableDynamicTypeFeature() async {
        // Given: Dynamic type is initially enabled
        await accessibilityManager.enableDynamicTypeFeature()
        XCTAssertTrue(accessibilityManager.isDynamicTypeFeatureEnabled())
        
        // When: Disable dynamic type feature
        await accessibilityManager.disableDynamicTypeFeature()
        
        // Then: Dynamic type should be disabled
        XCTAssertFalse(accessibilityManager.isDynamicTypeFeatureEnabled())
        
        // And: Dynamic type announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "Dynamic type feature disabled")
    }
    
    // MARK: - Haptic Feedback Feature Toggle Tests
    
    func testToggleHapticFeedbackFeature() async {
        // Given: Haptic feedback is initially disabled
        XCTAssertFalse(accessibilityManager.isHapticFeedbackFeatureEnabled())
        
        // When: Toggle haptic feedback feature
        await accessibilityManager.toggleHapticFeedbackFeature()
        
        // Then: Haptic feedback should be enabled
        XCTAssertTrue(accessibilityManager.isHapticFeedbackFeatureEnabled())
        
        // When: Toggle again
        await accessibilityManager.toggleHapticFeedbackFeature()
        
        // Then: Haptic feedback should be disabled
        XCTAssertFalse(accessibilityManager.isHapticFeedbackFeatureEnabled())
    }
    
    func testEnableHapticFeedbackFeature() async {
        // Given: Haptic feedback is initially disabled
        XCTAssertFalse(accessibilityManager.isHapticFeedbackFeatureEnabled())
        
        // When: Enable haptic feedback feature
        await accessibilityManager.enableHapticFeedbackFeature()
        
        // Then: Haptic feedback should be enabled
        XCTAssertTrue(accessibilityManager.isHapticFeedbackFeatureEnabled())
        
        // And: Haptic feedback announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "Haptic feedback feature enabled")
    }
    
    func testDisableHapticFeedbackFeature() async {
        // Given: Haptic feedback is initially enabled
        await accessibilityManager.enableHapticFeedbackFeature()
        XCTAssertTrue(accessibilityManager.isHapticFeedbackFeatureEnabled())
        
        // When: Disable haptic feedback feature
        await accessibilityManager.disableHapticFeedbackFeature()
        
        // Then: Haptic feedback should be disabled
        XCTAssertFalse(accessibilityManager.isHapticFeedbackFeatureEnabled())
        
        // And: Haptic feedback announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "Haptic feedback feature disabled")
    }
    
    // MARK: - Color Accessibility Feature Toggle Tests
    
    func testToggleColorAccessibilityFeature() async {
        // Given: Color accessibility is initially disabled
        XCTAssertFalse(accessibilityManager.isColorAccessibilityFeatureEnabled())
        
        // When: Toggle color accessibility feature
        await accessibilityManager.toggleColorAccessibilityFeature()
        
        // Then: Color accessibility should be enabled
        XCTAssertTrue(accessibilityManager.isColorAccessibilityFeatureEnabled())
        
        // When: Toggle again
        await accessibilityManager.toggleColorAccessibilityFeature()
        
        // Then: Color accessibility should be disabled
        XCTAssertFalse(accessibilityManager.isColorAccessibilityFeatureEnabled())
    }
    
    func testEnableColorAccessibilityFeature() async {
        // Given: Color accessibility is initially disabled
        XCTAssertFalse(accessibilityManager.isColorAccessibilityFeatureEnabled())
        
        // When: Enable color accessibility feature
        await accessibilityManager.enableColorAccessibilityFeature()
        
        // Then: Color accessibility should be enabled
        XCTAssertTrue(accessibilityManager.isColorAccessibilityFeatureEnabled())
        
        // And: Color accessibility announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "Color accessibility feature enabled")
    }
    
    func testDisableColorAccessibilityFeature() async {
        // Given: Color accessibility is initially enabled
        await accessibilityManager.enableColorAccessibilityFeature()
        XCTAssertTrue(accessibilityManager.isColorAccessibilityFeatureEnabled())
        
        // When: Disable color accessibility feature
        await accessibilityManager.disableColorAccessibilityFeature()
        
        // Then: Color accessibility should be disabled
        XCTAssertFalse(accessibilityManager.isColorAccessibilityFeatureEnabled())
        
        // And: Color accessibility announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "Color accessibility feature disabled")
    }
    
    // MARK: - Focus Enhancement Feature Toggle Tests
    
    func testToggleFocusEnhancementFeature() async {
        // Given: Focus enhancement is initially disabled
        XCTAssertFalse(accessibilityManager.isFocusEnhancementFeatureEnabled())
        
        // When: Toggle focus enhancement feature
        await accessibilityManager.toggleFocusEnhancementFeature()
        
        // Then: Focus enhancement should be enabled
        XCTAssertTrue(accessibilityManager.isFocusEnhancementFeatureEnabled())
        
        // When: Toggle again
        await accessibilityManager.toggleFocusEnhancementFeature()
        
        // Then: Focus enhancement should be disabled
        XCTAssertFalse(accessibilityManager.isFocusEnhancementFeatureEnabled())
    }
    
    func testEnableFocusEnhancementFeature() async {
        // Given: Focus enhancement is initially disabled
        XCTAssertFalse(accessibilityManager.isFocusEnhancementFeatureEnabled())
        
        // When: Enable focus enhancement feature
        await accessibilityManager.enableFocusEnhancementFeature()
        
        // Then: Focus enhancement should be enabled
        XCTAssertTrue(accessibilityManager.isFocusEnhancementFeatureEnabled())
        
        // And: Focus enhancement announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "Focus enhancement feature enabled")
    }
    
    func testDisableFocusEnhancementFeature() async {
        // Given: Focus enhancement is initially enabled
        await accessibilityManager.enableFocusEnhancementFeature()
        XCTAssertTrue(accessibilityManager.isFocusEnhancementFeatureEnabled())
        
        // When: Disable focus enhancement feature
        await accessibilityManager.disableFocusEnhancementFeature()
        
        // Then: Focus enhancement should be disabled
        XCTAssertFalse(accessibilityManager.isFocusEnhancementFeatureEnabled())
        
        // And: Focus enhancement announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "Focus enhancement feature disabled")
    }
    
    // MARK: - Audio Enhancement Feature Toggle Tests
    
    func testToggleAudioEnhancementFeature() async {
        // Given: Audio enhancement is initially disabled
        XCTAssertFalse(accessibilityManager.isAudioEnhancementFeatureEnabled())
        
        // When: Toggle audio enhancement feature
        await accessibilityManager.toggleAudioEnhancementFeature()
        
        // Then: Audio enhancement should be enabled
        XCTAssertTrue(accessibilityManager.isAudioEnhancementFeatureEnabled())
        
        // When: Toggle again
        await accessibilityManager.toggleAudioEnhancementFeature()
        
        // Then: Audio enhancement should be disabled
        XCTAssertFalse(accessibilityManager.isAudioEnhancementFeatureEnabled())
    }
    
    func testEnableAudioEnhancementFeature() async {
        // Given: Audio enhancement is initially disabled
        XCTAssertFalse(accessibilityManager.isAudioEnhancementFeatureEnabled())
        
        // When: Enable audio enhancement feature
        await accessibilityManager.enableAudioEnhancementFeature()
        
        // Then: Audio enhancement should be enabled
        XCTAssertTrue(accessibilityManager.isAudioEnhancementFeatureEnabled())
        
        // And: Audio enhancement announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "Audio enhancement feature enabled")
    }
    
    func testDisableAudioEnhancementFeature() async {
        // Given: Audio enhancement is initially enabled
        await accessibilityManager.enableAudioEnhancementFeature()
        XCTAssertTrue(accessibilityManager.isAudioEnhancementFeatureEnabled())
        
        // When: Disable audio enhancement feature
        await accessibilityManager.disableAudioEnhancementFeature()
        
        // Then: Audio enhancement should be disabled
        XCTAssertFalse(accessibilityManager.isAudioEnhancementFeatureEnabled())
        
        // And: Audio enhancement announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "Audio enhancement feature disabled")
    }
    
    // MARK: - Gesture Recognition Feature Toggle Tests
    
    func testToggleGestureRecognitionFeature() async {
        // Given: Gesture recognition is initially disabled
        XCTAssertFalse(accessibilityManager.isGestureRecognitionFeatureEnabled())
        
        // When: Toggle gesture recognition feature
        await accessibilityManager.toggleGestureRecognitionFeature()
        
        // Then: Gesture recognition should be enabled
        XCTAssertTrue(accessibilityManager.isGestureRecognitionFeatureEnabled())
        
        // When: Toggle again
        await accessibilityManager.toggleGestureRecognitionFeature()
        
        // Then: Gesture recognition should be disabled
        XCTAssertFalse(accessibilityManager.isGestureRecognitionFeatureEnabled())
    }
    
    func testEnableGestureRecognitionFeature() async {
        // Given: Gesture recognition is initially disabled
        XCTAssertFalse(accessibilityManager.isGestureRecognitionFeatureEnabled())
        
        // When: Enable gesture recognition feature
        await accessibilityManager.enableGestureRecognitionFeature()
        
        // Then: Gesture recognition should be enabled
        XCTAssertTrue(accessibilityManager.isGestureRecognitionFeatureEnabled())
        
        // And: Gesture recognition announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "Gesture recognition feature enabled")
    }
    
    func testDisableGestureRecognitionFeature() async {
        // Given: Gesture recognition is initially enabled
        await accessibilityManager.enableGestureRecognitionFeature()
        XCTAssertTrue(accessibilityManager.isGestureRecognitionFeatureEnabled())
        
        // When: Disable gesture recognition feature
        await accessibilityManager.disableGestureRecognitionFeature()
        
        // Then: Gesture recognition should be disabled
        XCTAssertFalse(accessibilityManager.isGestureRecognitionFeatureEnabled())
        
        // And: Gesture recognition announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "Gesture recognition feature disabled")
    }
    
    // MARK: - Voice Control Feature Toggle Tests
    
    func testToggleVoiceControlFeature() async {
        // Given: Voice control is initially disabled
        XCTAssertFalse(accessibilityManager.isVoiceControlFeatureEnabled())
        
        // When: Toggle voice control feature
        await accessibilityManager.toggleVoiceControlFeature()
        
        // Then: Voice control should be enabled
        XCTAssertTrue(accessibilityManager.isVoiceControlFeatureEnabled())
        
        // When: Toggle again
        await accessibilityManager.toggleVoiceControlFeature()
        
        // Then: Voice control should be disabled
        XCTAssertFalse(accessibilityManager.isVoiceControlFeatureEnabled())
    }
    
    func testEnableVoiceControlFeature() async {
        // Given: Voice control is initially disabled
        XCTAssertFalse(accessibilityManager.isVoiceControlFeatureEnabled())
        
        // When: Enable voice control feature
        await accessibilityManager.enableVoiceControlFeature()
        
        // Then: Voice control should be enabled
        XCTAssertTrue(accessibilityManager.isVoiceControlFeatureEnabled())
        
        // And: Voice control announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "Voice control feature enabled")
    }
    
    func testDisableVoiceControlFeature() async {
        // Given: Voice control is initially enabled
        await accessibilityManager.enableVoiceControlFeature()
        XCTAssertTrue(accessibilityManager.isVoiceControlFeatureEnabled())
        
        // When: Disable voice control feature
        await accessibilityManager.disableVoiceControlFeature()
        
        // Then: Voice control should be disabled
        XCTAssertFalse(accessibilityManager.isVoiceControlFeatureEnabled())
        
        // And: Voice control announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "Voice control feature disabled")
    }
    
    // MARK: - Bulk Feature Toggle Tests
    
    func testEnableAllAccessibilityFeatures() async {
        // Given: All features are initially disabled
        XCTAssertFalse(accessibilityManager.isVoiceOverEnabled())
        XCTAssertFalse(accessibilityManager.isHighContrastFeatureEnabled())
        XCTAssertFalse(accessibilityManager.isReducedMotionFeatureEnabled())
        XCTAssertFalse(accessibilityManager.isDynamicTypeFeatureEnabled())
        XCTAssertFalse(accessibilityManager.isHapticFeedbackFeatureEnabled())
        
        // When: Enable all accessibility features
        await accessibilityManager.enableAllAccessibilityFeatures()
        
        // Then: All features should be enabled
        XCTAssertTrue(accessibilityManager.isVoiceOverEnabled())
        XCTAssertTrue(accessibilityManager.isHighContrastFeatureEnabled())
        XCTAssertTrue(accessibilityManager.isReducedMotionFeatureEnabled())
        XCTAssertTrue(accessibilityManager.isDynamicTypeFeatureEnabled())
        XCTAssertTrue(accessibilityManager.isHapticFeedbackFeatureEnabled())
        
        // And: Announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "All accessibility features enabled")
    }
    
    func testDisableAllAccessibilityFeatures() async {
        // Given: All features are initially enabled
        await accessibilityManager.enableAllAccessibilityFeatures()
        XCTAssertTrue(accessibilityManager.isVoiceOverEnabled())
        XCTAssertTrue(accessibilityManager.isHighContrastFeatureEnabled())
        
        // When: Disable all accessibility features
        await accessibilityManager.disableAllAccessibilityFeatures()
        
        // Then: All features should be disabled
        XCTAssertFalse(accessibilityManager.isVoiceOverEnabled())
        XCTAssertFalse(accessibilityManager.isHighContrastFeatureEnabled())
        XCTAssertFalse(accessibilityManager.isReducedMotionFeatureEnabled())
        XCTAssertFalse(accessibilityManager.isDynamicTypeFeatureEnabled())
        XCTAssertFalse(accessibilityManager.isHapticFeedbackFeatureEnabled())
        
        // And: Announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "All accessibility features disabled")
    }
    
    func testResetAccessibilityFeaturesToDefaults() async {
        // Given: Some features are enabled
        await accessibilityManager.enableVoiceOverFeature()
        await accessibilityManager.enableHighContrastFeature()
        XCTAssertTrue(accessibilityManager.isVoiceOverEnabled())
        XCTAssertTrue(accessibilityManager.isHighContrastFeatureEnabled())
        
        // When: Reset to defaults
        await accessibilityManager.resetAccessibilityFeaturesToDefaults()
        
        // Then: Features should be reset to default state
        XCTAssertFalse(accessibilityManager.isVoiceOverEnabled())
        XCTAssertFalse(accessibilityManager.isHighContrastFeatureEnabled())
        XCTAssertFalse(accessibilityManager.isReducedMotionFeatureEnabled())
        XCTAssertFalse(accessibilityManager.isDynamicTypeFeatureEnabled())
        XCTAssertFalse(accessibilityManager.isHapticFeedbackFeatureEnabled())
        
        // And: Announcement should be made
        XCTAssertEqual(accessibilityManager.lastAnnouncement, "Accessibility features reset to defaults")
    }
    
    // MARK: - Feature State Query Tests
    
    func testGetAccessibilityFeatureStates() async {
        // Given: Some features are enabled
        await accessibilityManager.enableVoiceOverFeature()
        await accessibilityManager.enableHighContrastFeature()
        
        // When: Get feature states
        let states = await accessibilityManager.getAccessibilityFeatureStates()
        
        // Then: Should return correct states
        XCTAssertTrue(states.voiceOver)
        XCTAssertTrue(states.highContrast)
        XCTAssertFalse(states.reducedMotion)
        XCTAssertFalse(states.dynamicType)
        XCTAssertFalse(states.hapticFeedback)
    }
    
    func testGetEnabledAccessibilityFeatures() async {
        // Given: Some features are enabled
        await accessibilityManager.enableVoiceOverFeature()
        await accessibilityManager.enableHighContrastFeature()
        
        // When: Get enabled features
        let enabledFeatures = await accessibilityManager.getEnabledAccessibilityFeatures()
        
        // Then: Should return correct enabled features
        XCTAssertEqual(enabledFeatures.count, 2)
        XCTAssertTrue(enabledFeatures.contains("VoiceOver"))
        XCTAssertTrue(enabledFeatures.contains("High Contrast"))
        XCTAssertFalse(enabledFeatures.contains("Reduced Motion"))
    }
    
    func testGetDisabledAccessibilityFeatures() async {
        // Given: Some features are enabled
        await accessibilityManager.enableVoiceOverFeature()
        await accessibilityManager.enableHighContrastFeature()
        
        // When: Get disabled features
        let disabledFeatures = await accessibilityManager.getDisabledAccessibilityFeatures()
        
        // Then: Should return correct disabled features
        XCTAssertTrue(disabledFeatures.contains("Reduced Motion"))
        XCTAssertTrue(disabledFeatures.contains("Dynamic Type"))
        XCTAssertTrue(disabledFeatures.contains("Haptic Feedback"))
        XCTAssertFalse(disabledFeatures.contains("VoiceOver"))
        XCTAssertFalse(disabledFeatures.contains("High Contrast"))
    }
    
    // MARK: - Feature Validation Tests
    
    func testValidateAccessibilityFeatureConfiguration() async {
        // Given: Some features are enabled
        await accessibilityManager.enableVoiceOverFeature()
        await accessibilityManager.enableHighContrastFeature()
        
        // When: Validate configuration
        let validation = await accessibilityManager.validateAccessibilityFeatureConfiguration()
        
        // Then: Should return validation result
        XCTAssertTrue(validation.isValid)
        XCTAssertEqual(validation.enabledFeatures.count, 2)
        XCTAssertEqual(validation.disabledFeatures.count, 8)
        XCTAssertEqual(validation.totalFeatures, 10)
    }
    
    func testCheckAccessibilityFeatureConflicts() async {
        // Given: Some features are enabled
        await accessibilityManager.enableVoiceOverFeature()
        await accessibilityManager.enableHighContrastFeature()
        
        // When: Check for conflicts
        let conflicts = await accessibilityManager.checkAccessibilityFeatureConflicts()
        
        // Then: Should return conflict analysis
        XCTAssertEqual(conflicts.count, 0) // No conflicts expected in this configuration
    }
    
    // MARK: - Feature Performance Tests
    
    func testAccessibilityFeatureTogglePerformance() async {
        // Given: Performance measurement setup
        let iterations = 100
        
        // When: Measure toggle performance
        let startTime = CFAbsoluteTimeGetCurrent()
        
        for _ in 0..<iterations {
            await accessibilityManager.toggleVoiceOverFeature()
        }
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let totalTime = endTime - startTime
        let averageTime = totalTime / Double(iterations)
        
        // Then: Performance should be acceptable
        XCTAssertLessThan(averageTime, 0.01) // Less than 10ms per toggle
        XCTAssertLessThan(totalTime, 1.0) // Less than 1 second total
    }
    
    func testBulkFeatureTogglePerformance() async {
        // Given: Performance measurement setup
        let iterations = 10
        
        // When: Measure bulk toggle performance
        let startTime = CFAbsoluteTimeGetCurrent()
        
        for _ in 0..<iterations {
            await accessibilityManager.enableAllAccessibilityFeatures()
            await accessibilityManager.disableAllAccessibilityFeatures()
        }
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let totalTime = endTime - startTime
        let averageTime = totalTime / Double(iterations)
        
        // Then: Performance should be acceptable
        XCTAssertLessThan(averageTime, 0.1) // Less than 100ms per bulk operation
        XCTAssertLessThan(totalTime, 2.0) // Less than 2 seconds total
    }
}

// MARK: - Mock Event Tap for Testing

fileprivate class MockEventTap: EventTapProtocol {
    var lastError: EventTapError?
    var registeredHotkey: GlobalHotkey?
    
    func enable() throws {}
    func disable() {}
    func registerHotkey(_ hotkey: GlobalHotkey) throws {}
    func registerHotkey(_ hotkey: GlobalHotkey) async -> Bool { return true }
    func unregisterHotkey(_ hotkey: GlobalHotkey) {}
    func unregisterHotkey() async {}
    func isHotkeyRegistered() -> Bool { return false }
    func getRegisteredHotkey() -> GlobalHotkey? { return nil }
    func canRegisterHotkey(_ hotkey: GlobalHotkey) -> Bool { return true }
    func validateHotkey(_ hotkey: GlobalHotkey) -> EventTapError? { return nil }
    func setHotkeyCallback(_ callback: @escaping (GlobalHotkey) -> Void) {}
    func clearHotkeyCallback() {}
    func simulateHotkeyEvent(_ hotkey: GlobalHotkey) {}
    func clearError() {}
    func enhancedCleanup() {}
    func getMemoryUsage() -> UInt64 { return 1024 * 1024 }
    func getPeakMemoryUsage() -> UInt64? { return 2 * 1024 * 1024 }
}
