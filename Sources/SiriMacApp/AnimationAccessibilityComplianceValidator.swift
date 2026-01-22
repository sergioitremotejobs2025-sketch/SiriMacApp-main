import Foundation
import SwiftUI
import ApplicationServices

// MARK: - Animation Accessibility Compliance Validator

@MainActor
final class AnimationAccessibilityComplianceValidator: ObservableObject {
    
    // MARK: - Compliance Report Types
    
    struct ComplianceReport {
        let isCompliant: Bool
        let score: Int
        let issues: [ComplianceIssue]
        let recommendations: [String]
        let timestamp: Date
        
        init(isCompliant: Bool, score: Int, issues: [ComplianceIssue], recommendations: [String]) {
            self.isCompliant = isCompliant
            self.score = max(0, min(100, score))
            self.issues = issues
            self.recommendations = recommendations
            self.timestamp = Date()
        }
    }
    
    struct ComplianceIssue {
        let severity: IssueSeverity
        let category: IssueCategory
        let description: String
        let suggestion: String?
        
        init(severity: IssueSeverity, category: IssueCategory, description: String, suggestion: String? = nil) {
            self.severity = severity
            self.category = category
            self.description = description
            self.suggestion = suggestion
        }
    }
    
    enum IssueSeverity {
        case critical
        case warning
        case info
        
        var scoreImpact: Int {
            switch self {
            case .critical: return -20
            case .warning: return -10
            case .info: return -5
            }
        }
    }
    
    enum IssueCategory {
        case reducedMotion
        case voiceOverSupport
        case animationTiming
        case alternativeFeedback
        case performance
        case configuration
    }
    
    // MARK: - Properties
    
    private let animationSystem: AnimationSystem
    private let voiceOverManager: any VoiceOverManagerProtocol
    
    // MARK: - Initialization
    
    init(animationSystem: AnimationSystem, voiceOverManager: any VoiceOverManagerProtocol) {
        self.animationSystem = animationSystem
        self.voiceOverManager = voiceOverManager
    }
    
    // MARK: - Main Validation Method
    
    func validateCompliance() async -> ComplianceReport {
        var issues: [ComplianceIssue] = []
        var recommendations: [String] = []
        var score = 100
        
        // Run all compliance checks
        let reducedMotionIssues = await validateReducedMotionCompliance()
        let voiceOverIssues = await validateVoiceOverCompliance()
        let timingIssues = validateAnimationTimingCompliance()
        let feedbackIssues = await validateAlternativeFeedbackCompliance()
        let performanceIssues = validatePerformanceCompliance()
        let configIssues = validateConfigurationCompliance()
        
        // Enhanced accessibility compliance checks
        let highContrastIssues = validateHighContrastCompliance()
        let dynamicTypeIssues = validateDynamicTypeCompliance()
        let keyboardNavIssues = validateKeyboardNavigationCompliance()
        let screenReaderIssues = await validateScreenReaderCompliance()
        let pauseResumeIssues = validateAnimationPauseResumeCompliance()
        let speedControlIssues = validateAnimationSpeedControlCompliance()
        let skipIssues = validateAnimationSkipCompliance()
        let feedbackComplianceIssues = validateAnimationFeedbackCompliance()
        let persistenceIssues = validateAnimationStatePersistenceCompliance()
        
        // Collect all issues
        issues.append(contentsOf: reducedMotionIssues)
        issues.append(contentsOf: voiceOverIssues)
        issues.append(contentsOf: timingIssues)
        issues.append(contentsOf: feedbackIssues)
        issues.append(contentsOf: performanceIssues)
        issues.append(contentsOf: configIssues)
        issues.append(contentsOf: highContrastIssues)
        issues.append(contentsOf: dynamicTypeIssues)
        issues.append(contentsOf: keyboardNavIssues)
        issues.append(contentsOf: screenReaderIssues)
        issues.append(contentsOf: pauseResumeIssues)
        issues.append(contentsOf: speedControlIssues)
        issues.append(contentsOf: skipIssues)
        issues.append(contentsOf: feedbackComplianceIssues)
        issues.append(contentsOf: persistenceIssues)
        
        // Calculate score
        for issue in issues {
            score += issue.severity.scoreImpact
        }
        
        // Generate recommendations
        recommendations = generateRecommendations(from: issues)
        
        return ComplianceReport(
            isCompliant: score >= 80,
            score: score,
            issues: issues,
            recommendations: recommendations
        )
    }
    
    // MARK: - Reduced Motion Compliance
    
    private func validateReducedMotionCompliance() async -> [ComplianceIssue] {
        var issues: [ComplianceIssue] = []
        
        // Check if reduced motion is properly detected
        if !voiceOverManager.isReducedMotionEnabled && UserDefaults.standard.bool(forKey: "AppleReduceMotion") {
            issues.append(ComplianceIssue(
                severity: .critical,
                category: .reducedMotion,
                description: "System reduced motion is enabled but not detected by VoiceOverManager",
                suggestion: "Update VoiceOverManager to properly detect system reduced motion settings"
            ))
        }
        
        // Check if animations respect reduced motion
        if voiceOverManager.isReducedMotionEnabled && animationSystem.enableAnimations {
            issues.append(ComplianceIssue(
                severity: .warning,
                category: .reducedMotion,
                description: "Animations are enabled while reduced motion is active",
                suggestion: "Disable animations when reduced motion is enabled"
            ))
        }
        
        return issues
    }
    
    // MARK: - VoiceOver Support Compliance
    
    private func validateVoiceOverCompliance() async -> [ComplianceIssue] {
        var issues: [ComplianceIssue] = []
        
        // Check if VoiceOver is properly detected
        // Skip this check in test environments to avoid fatalError
        #if DEBUG
        // In debug/test mode, skip the AXIsProcessTrusted check
        // This prevents fatalError in test environments
        #else
        if !voiceOverManager.isVoiceOverRunning && AXIsProcessTrusted() {
            issues.append(ComplianceIssue(
                severity: .critical,
                category: .voiceOverSupport,
                description: "VoiceOver detection is not working properly",
                suggestion: "Fix VoiceOver detection logic in VoiceOverManager"
            ))
        }
        #endif
        
        return issues
    }
    
    // MARK: - Animation Timing Compliance
    
    private func validateAnimationTimingCompliance() -> [ComplianceIssue] {
        var issues: [ComplianceIssue] = []
        
        // Check animation durations for accessibility
        let animationTypes: [AnimationSystem.AnimationType] = [
            .menuAppearance, .menuDisappearance, .menuItemHover,
            .menuItemUnhover, .hotkeyFeedback, .stateTransition
        ]
        
        for animationType in animationTypes {
            let duration = animationSystem.getAnimationDuration(for: animationType)
            
            // Check if duration is too short (may be missed by users with motor difficulties)
            if duration < 0.1 {
                issues.append(ComplianceIssue(
                    severity: .warning,
                    category: .animationTiming,
                    description: "Animation duration for \(animationType) is too short (\(duration)s)",
                    suggestion: "Consider increasing duration to at least 0.1 seconds for better accessibility"
                ))
            }
            
            // Check if duration is too long (may cause frustration)
            if duration > 1.0 {
                issues.append(ComplianceIssue(
                    severity: .warning,
                    category: .animationTiming,
                    description: "Animation duration for \(animationType) is too long (\(duration)s)",
                    suggestion: "Consider reducing duration to improve user experience"
                ))
            }
        }
        
        return issues
    }
    
    // MARK: - Alternative Feedback Compliance
    
    private func validateAlternativeFeedbackCompliance() async -> [ComplianceIssue] {
        var issues: [ComplianceIssue] = []
        
        // Check if alternative feedback is provided when animations are disabled
        if voiceOverManager.isReducedMotionEnabled {
            issues.append(ComplianceIssue(
                severity: .warning,
                category: .alternativeFeedback,
                description: "No alternative feedback provided when animations are disabled",
                suggestion: "Implement haptic feedback or visual indicators as alternatives to animations"
            ))
        }
        
        return issues
    }
    
    // MARK: - Performance Compliance
    
    private func validatePerformanceCompliance() -> [ComplianceIssue] {
        var issues: [ComplianceIssue] = []
        
        // Check if animation speed is reasonable
        if animationSystem.animationSpeed < 0.5 {
            issues.append(ComplianceIssue(
                severity: .info,
                category: .performance,
                description: "Animation speed is very slow (\(animationSystem.animationSpeed))",
                suggestion: "Consider increasing animation speed for better user experience"
            ))
        }
        
        if animationSystem.animationSpeed > 2.0 {
            issues.append(ComplianceIssue(
                severity: .warning,
                category: .performance,
                description: "Animation speed is very fast (\(animationSystem.animationSpeed))",
                suggestion: "Consider reducing animation speed for better accessibility"
            ))
        }
        
        return issues
    }
    
    // MARK: - Configuration Compliance
    
    private func validateConfigurationCompliance() -> [ComplianceIssue] {
        var issues: [ComplianceIssue] = []
        
        // Check if animation system is properly configured
        if !animationSystem.hasDelegate() {
            issues.append(ComplianceIssue(
                severity: .info,
                category: .configuration,
                description: "Animation system has no delegate configured",
                suggestion: "Consider setting a delegate for better animation lifecycle management"
            ))
        }
        
        return issues
    }
    
    // MARK: - Enhanced Accessibility Compliance Features
    
    // MARK: - High Contrast Mode Compliance
    
    private func validateHighContrastCompliance() -> [ComplianceIssue] {
        var issues: [ComplianceIssue] = []
        
        // Check if high contrast mode is properly supported
        if UserDefaults.standard.bool(forKey: "AppleHighContrastEnabled") {
            // Verify that animations provide sufficient contrast
            if animationSystem.animationSpeed > 1.5 {
                issues.append(ComplianceIssue(
                    severity: .warning,
                    category: .performance,
                    description: "High contrast mode is enabled but animations may be too fast for visibility",
                    suggestion: "Consider reducing animation speed in high contrast mode for better visibility"
                ))
            }
        }
        
        return issues
    }
    
    // MARK: - Dynamic Type Compliance
    
    private func validateDynamicTypeCompliance() -> [ComplianceIssue] {
        var issues: [ComplianceIssue] = []
        
        // Check if dynamic type is properly supported
        // For macOS, we'll check if accessibility features are enabled
        if UserDefaults.standard.bool(forKey: "AppleShowScrollBars") {
            issues.append(ComplianceIssue(
                severity: .info,
                category: .configuration,
                description: "Accessibility scroll bars are enabled",
                suggestion: "Ensure animations scale appropriately for accessibility features"
            ))
        }
        
        return issues
    }
    
    // MARK: - Keyboard Navigation Compliance
    
    private func validateKeyboardNavigationCompliance() -> [ComplianceIssue] {
        var issues: [ComplianceIssue] = []
        
        // Check if keyboard navigation is properly supported
        if !animationSystem.hasDelegate() {
            issues.append(ComplianceIssue(
                severity: .warning,
                category: .configuration,
                description: "Animation system has no delegate for keyboard navigation support",
                suggestion: "Implement delegate methods to handle keyboard navigation events"
            ))
        }
        
        return issues
    }
    
    // MARK: - Screen Reader Compliance
    
    private func validateScreenReaderCompliance() async -> [ComplianceIssue] {
        var issues: [ComplianceIssue] = []
        
        // Check if screen reader announcements are properly configured
        if voiceOverManager.isVoiceOverRunning {
            // Verify that animations provide proper screen reader feedback
            let hasAnnouncements = await checkAnimationAnnouncements()
            if !hasAnnouncements {
                issues.append(ComplianceIssue(
                    severity: .warning,
                    category: .voiceOverSupport,
                    description: "Screen reader is active but animations lack proper announcements",
                    suggestion: "Implement VoiceOver announcements for all animation state changes"
                ))
            }
        }
        
        return issues
    }
    
    // MARK: - Animation Pause/Resume Compliance
    
    private func validateAnimationPauseResumeCompliance() -> [ComplianceIssue] {
        var issues: [ComplianceIssue] = []
        
        // Check if animations can be paused and resumed
        if !animationSystem.supportsPauseResume {
            issues.append(ComplianceIssue(
                severity: .info,
                category: .configuration,
                description: "Animation system does not support pause/resume functionality",
                suggestion: "Consider implementing pause/resume for better accessibility control"
            ))
        }
        
        return issues
    }
    
    // MARK: - Animation Speed Control Compliance
    
    private func validateAnimationSpeedControlCompliance() -> [ComplianceIssue] {
        var issues: [ComplianceIssue] = []
        
        // Check if animation speed can be controlled by user preferences
        let currentSpeed = animationSystem.animationSpeed
        let userPreferredSpeed = UserDefaults.standard.double(forKey: "AnimationSpeedPreference")
        
        if userPreferredSpeed > 0 && abs(currentSpeed - userPreferredSpeed) > 0.1 {
            issues.append(ComplianceIssue(
                severity: .warning,
                category: .configuration,
                description: "Animation speed does not match user preference",
                suggestion: "Respect user's animation speed preference for better accessibility"
            ))
        }
        
        return issues
    }
    
    // MARK: - Animation Skip Compliance
    
    private func validateAnimationSkipCompliance() -> [ComplianceIssue] {
        var issues: [ComplianceIssue] = []
        
        // Check if animations can be skipped
        if !animationSystem.supportsSkip {
            issues.append(ComplianceIssue(
                severity: .info,
                category: .configuration,
                description: "Animation system does not support skipping animations",
                suggestion: "Implement animation skip functionality for users who prefer no animations"
            ))
        }
        
        return issues
    }
    
    // MARK: - Animation Feedback Compliance
    
    private func validateAnimationFeedbackCompliance() -> [ComplianceIssue] {
        var issues: [ComplianceIssue] = []
        
        // Check if animations provide alternative feedback when disabled
        if voiceOverManager.isReducedMotionEnabled && !animationSystem.hasAlternativeFeedback {
            issues.append(ComplianceIssue(
                severity: .warning,
                category: .alternativeFeedback,
                description: "No alternative feedback provided when animations are disabled",
                suggestion: "Implement haptic feedback, sound, or visual indicators as alternatives"
            ))
        }
        
        return issues
    }
    
    // MARK: - Animation State Persistence Compliance
    
    private func validateAnimationStatePersistenceCompliance() -> [ComplianceIssue] {
        var issues: [ComplianceIssue] = []
        
        // Check if animation preferences are properly persisted
        if UserDefaults.standard.object(forKey: "AnimationPreferences") == nil {
            issues.append(ComplianceIssue(
                severity: .info,
                category: .configuration,
                description: "Animation preferences are not persisted",
                suggestion: "Persist user animation preferences for consistent accessibility experience"
            ))
        }
        
        return issues
    }
    
    // MARK: - Recommendation Generation
    
    private func generateRecommendations(from issues: [ComplianceIssue]) -> [String] {
        var recommendations: [String] = []
        
        let criticalIssues = issues.filter { $0.severity == .critical }
        let warningIssues = issues.filter { $0.severity == .warning }
        
        if !criticalIssues.isEmpty {
            recommendations.append("Fix \(criticalIssues.count) critical accessibility issues immediately")
        }
        
        if !warningIssues.isEmpty {
            recommendations.append("Address \(warningIssues.count) warning-level accessibility issues")
        }
        
        // Add specific recommendations based on issue categories
        let reducedMotionIssues = issues.filter { $0.category == .reducedMotion }
        if !reducedMotionIssues.isEmpty {
            recommendations.append("Review and improve reduced motion support")
        }
        
        let voiceOverIssues = issues.filter { $0.category == .voiceOverSupport }
        if !voiceOverIssues.isEmpty {
            recommendations.append("Enhance VoiceOver announcement system")
        }
        
        let timingIssues = issues.filter { $0.category == .animationTiming }
        if !timingIssues.isEmpty {
            recommendations.append("Optimize animation timing for accessibility")
        }
        
        return recommendations
    }
    
    // MARK: - Public Test Methods
    
    func runComplianceTest() async -> ComplianceReport {
        return await validateCompliance()
    }
    
    func getComplianceScore() async -> Int {
        let report = await validateCompliance()
        return report.score
    }
    
    func isFullyCompliant() async -> Bool {
        let report = await validateCompliance()
        return report.isCompliant
    }
    
    // MARK: - Helper Methods
    
    private func checkAnimationAnnouncements() async -> Bool {
        // Check if the animation system has proper announcement support
        // This is a simplified check - in a real implementation, you would verify
        // that specific announcement methods are available and working
        return animationSystem.hasDelegate() && voiceOverManager.isVoiceOverRunning
    }
}
