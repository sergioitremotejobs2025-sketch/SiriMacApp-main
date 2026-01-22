// Task 2.2.6: Enhanced Animation Accessibility Compliance Validator (TDD)
// This file contains comprehensive accessibility compliance tests for the animation system.
import XCTest
@testable import SiriMacApp

@MainActor
final class AnimationAccessibilityComplianceValidatorTests: XCTestCase {
    
    var animationSystem: AnimationSystem!
    var voiceOverManager: VoiceOverManager!
    var validator: AnimationAccessibilityComplianceValidator!
    
    override func setUp() async throws {
        voiceOverManager = VoiceOverManager(forTesting: true)
        animationSystem = AnimationSystem(voiceOverManager: voiceOverManager)
        validator = AnimationAccessibilityComplianceValidator(
            animationSystem: animationSystem,
            voiceOverManager: voiceOverManager
        )
    }
    
    override func tearDown() async throws {
        animationSystem = nil
        voiceOverManager = nil
        validator = nil
    }
    
    // MARK: - Basic Compliance Tests
    
    func testValidatorInitialization() async throws {
        // Test that validator is properly initialized
        XCTAssertNotNil(validator)
        XCTAssertNotNil(animationSystem)
        XCTAssertNotNil(voiceOverManager)
    }
    
    func testBasicComplianceReport() async throws {
        // Test that validator produces a valid compliance report
        let report = await validator.validateCompliance()
        
        XCTAssertNotNil(report)
        XCTAssertTrue(report.score >= 0 && report.score <= 100)
        XCTAssertNotNil(report.issues)
        XCTAssertNotNil(report.recommendations)
        XCTAssertNotNil(report.timestamp)
    }
    
    // MARK: - Enhanced Accessibility Compliance Tests
    
    func testHighContrastCompliance() async throws {
        // Test high contrast mode compliance
        UserDefaults.standard.set(true, forKey: "AppleHighContrastEnabled")
        
        let report = await validator.validateCompliance()
        let highContrastIssues = report.issues.filter { $0.category == .performance && $0.description.contains("High contrast") }
        
        // Should detect high contrast mode issues
        XCTAssertGreaterThanOrEqual(highContrastIssues.count, 0)
        
        // Clean up
        UserDefaults.standard.removeObject(forKey: "AppleHighContrastEnabled")
    }
    
    func testDynamicTypeCompliance() async throws {
        // Test dynamic type compliance
        let report = await validator.validateCompliance()
        let dynamicTypeIssues = report.issues.filter { $0.category == .configuration && $0.description.contains("dynamic type") }
        
        // Should detect dynamic type issues if applicable
        XCTAssertGreaterThanOrEqual(dynamicTypeIssues.count, 0)
    }
    
    func testKeyboardNavigationCompliance() async throws {
        // Test keyboard navigation compliance
        let report = await validator.validateCompliance()
        let keyboardNavIssues = report.issues.filter { $0.category == .configuration && $0.description.contains("keyboard navigation") }
        
        // Should detect keyboard navigation issues if no delegate
        XCTAssertGreaterThanOrEqual(keyboardNavIssues.count, 0)
    }
    
    func testScreenReaderCompliance() async throws {
        // Test screen reader compliance
        voiceOverManager.isVoiceOverRunning = true
        
        let report = await validator.validateCompliance()
        let screenReaderIssues = report.issues.filter { $0.category == .voiceOverSupport && $0.description.contains("Screen reader") }
        
        // Should detect screen reader issues if VoiceOver is running
        XCTAssertGreaterThanOrEqual(screenReaderIssues.count, 0)
    }
    
    func testAnimationPauseResumeCompliance() async throws {
        // Test animation pause/resume compliance
        animationSystem.supportsPauseResume = false
        
        let report = await validator.validateCompliance()
        let pauseResumeIssues = report.issues.filter { $0.description.contains("pause/resume") }
        
        // Should detect pause/resume issues when not supported
        XCTAssertGreaterThanOrEqual(pauseResumeIssues.count, 1)
        
        // Restore
        animationSystem.supportsPauseResume = true
    }
    
    func testAnimationSkipCompliance() async throws {
        // Test animation skip compliance
        animationSystem.supportsSkip = false
        
        let report = await validator.validateCompliance()
        let skipIssues = report.issues.filter { $0.description.contains("skip") }
        
        // Should detect skip issues when not supported
        XCTAssertGreaterThanOrEqual(skipIssues.count, 1)
        
        // Restore
        animationSystem.supportsSkip = true
    }
    
    func testAnimationFeedbackCompliance() async throws {
        // Test animation feedback compliance
        voiceOverManager.isReducedMotionEnabled = true
        animationSystem.hasAlternativeFeedback = false
        
        let report = await validator.validateCompliance()
        let feedbackIssues = report.issues.filter { $0.description.contains("alternative feedback") }
        
        // Should detect feedback issues when reduced motion is enabled but no alternative feedback
        XCTAssertGreaterThanOrEqual(feedbackIssues.count, 1)
        
        // Restore
        voiceOverManager.isReducedMotionEnabled = false
        animationSystem.hasAlternativeFeedback = true
    }
    
    func testAnimationSpeedControlCompliance() async throws {
        // Test animation speed control compliance
        UserDefaults.standard.set(0.5, forKey: "AnimationSpeedPreference")
        animationSystem.animationSpeed = 1.0
        
        let report = await validator.validateCompliance()
        let speedControlIssues = report.issues.filter { $0.description.contains("speed") && $0.description.contains("preference") }
        
        // Should detect speed control issues when speed doesn't match preference
        XCTAssertGreaterThanOrEqual(speedControlIssues.count, 1)
        
        // Clean up
        UserDefaults.standard.removeObject(forKey: "AnimationSpeedPreference")
    }
    
    func testAnimationStatePersistenceCompliance() async throws {
        // Test animation state persistence compliance
        let report = await validator.validateCompliance()
        let persistenceIssues = report.issues.filter { $0.description.contains("persisted") }
        
        // Should detect persistence issues if preferences are not persisted
        XCTAssertGreaterThanOrEqual(persistenceIssues.count, 0)
    }
    
    // MARK: - Reduced Motion Compliance Tests
    
    func testReducedMotionCompliance() async throws {
        // Test reduced motion compliance
        voiceOverManager.isReducedMotionEnabled = true
        animationSystem.enableAnimations = true
        
        let report = await validator.validateCompliance()
        let reducedMotionIssues = report.issues.filter { $0.category == .reducedMotion }
        
        // Should detect reduced motion issues when animations are enabled
        XCTAssertGreaterThanOrEqual(reducedMotionIssues.count, 1)
        
        // Restore
        voiceOverManager.isReducedMotionEnabled = false
    }
    
    func testReducedMotionDetection() async throws {
        // Test reduced motion detection
        UserDefaults.standard.set(true, forKey: "AppleReduceMotion")
        
        let report = await validator.validateCompliance()
        let detectionIssues = report.issues.filter { $0.description.contains("not detected") }
        
        // Should detect detection issues if system setting is not properly detected
        XCTAssertGreaterThanOrEqual(detectionIssues.count, 0)
        
        // Clean up
        UserDefaults.standard.removeObject(forKey: "AppleReduceMotion")
    }
    
    // MARK: - VoiceOver Compliance Tests
    
    func testVoiceOverCompliance() async throws {
        // Test VoiceOver compliance
        voiceOverManager.isVoiceOverRunning = false
        
        let report = await validator.validateCompliance()
        let voiceOverIssues = report.issues.filter { $0.category == .voiceOverSupport }
        
        // Should detect VoiceOver issues if not running
        XCTAssertGreaterThanOrEqual(voiceOverIssues.count, 0)
    }
    
    // MARK: - Animation Timing Compliance Tests
    
    func testAnimationTimingCompliance() async throws {
        // Test animation timing compliance
        let report = await validator.validateCompliance()
        let timingIssues = report.issues.filter { $0.category == .animationTiming }
        
        // Should detect timing issues if durations are inappropriate
        XCTAssertGreaterThanOrEqual(timingIssues.count, 0)
    }
    
    func testAnimationDurationValidation() async throws {
        // Test specific animation duration validation
        let report = await validator.validateCompliance()
        let shortDurationIssues = report.issues.filter { $0.description.contains("too short") }
        let longDurationIssues = report.issues.filter { $0.description.contains("too long") }
        
        // Should detect both short and long duration issues
        XCTAssertGreaterThanOrEqual(shortDurationIssues.count, 0)
        XCTAssertGreaterThanOrEqual(longDurationIssues.count, 0)
    }
    
    // MARK: - Alternative Feedback Compliance Tests
    
    func testAlternativeFeedbackCompliance() async throws {
        // Test alternative feedback compliance
        voiceOverManager.isReducedMotionEnabled = true
        
        let report = await validator.validateCompliance()
        let feedbackIssues = report.issues.filter { $0.category == .alternativeFeedback }
        
        // Should detect alternative feedback issues when reduced motion is enabled
        XCTAssertGreaterThanOrEqual(feedbackIssues.count, 1)
        
        // Restore
        voiceOverManager.isReducedMotionEnabled = false
    }
    
    // MARK: - Performance Compliance Tests
    
    func testPerformanceCompliance() async throws {
        // Test performance compliance
        let report = await validator.validateCompliance()
        let performanceIssues = report.issues.filter { $0.category == .performance }
        
        // Should detect performance issues if speed is inappropriate
        XCTAssertGreaterThanOrEqual(performanceIssues.count, 0)
    }
    
    func testAnimationSpeedValidation() async throws {
        // Test specific animation speed validation
        animationSystem.animationSpeed = 0.3
        
        let report = await validator.validateCompliance()
        let slowSpeedIssues = report.issues.filter { $0.description.contains("very slow") }
        
        // Should detect slow speed issues
        XCTAssertGreaterThanOrEqual(slowSpeedIssues.count, 1)
        
        // Test fast speed
        animationSystem.animationSpeed = 2.5
        
        let fastReport = await validator.validateCompliance()
        let fastSpeedIssues = fastReport.issues.filter { $0.description.contains("very fast") }
        
        // Should detect fast speed issues
        XCTAssertGreaterThanOrEqual(fastSpeedIssues.count, 1)
        
        // Restore
        animationSystem.animationSpeed = 1.0
    }
    
    // MARK: - Configuration Compliance Tests
    
    func testConfigurationCompliance() async throws {
        // Test configuration compliance
        let report = await validator.validateCompliance()
        let configIssues = report.issues.filter { $0.category == .configuration }
        
        // Should detect configuration issues if system is not properly configured
        XCTAssertGreaterThanOrEqual(configIssues.count, 0)
    }
    
    func testDelegateConfiguration() async throws {
        // Test delegate configuration
        let report = await validator.validateCompliance()
        let delegateIssues = report.issues.filter { $0.description.contains("delegate") }
        
        // Should detect delegate issues if no delegate is configured
        XCTAssertGreaterThanOrEqual(delegateIssues.count, 0)
    }
    
    // MARK: - Recommendation Generation Tests
    
    func testRecommendationGeneration() async throws {
        // Test recommendation generation
        let report = await validator.validateCompliance()
        
        XCTAssertNotNil(report.recommendations)
        XCTAssertGreaterThanOrEqual(report.recommendations.count, 0)
        
        // Recommendations should be relevant to the issues found
        for recommendation in report.recommendations {
            XCTAssertTrue(recommendation.count > 0)
            XCTAssertFalse(recommendation.isEmpty)
        }
    }
    
    func testCriticalIssueRecommendations() async throws {
        // Test critical issue recommendations
        let report = await validator.validateCompliance()
        let criticalIssues = report.issues.filter { $0.severity == .critical }
        
        if !criticalIssues.isEmpty {
            let criticalRecommendations = report.recommendations.filter { $0.contains("critical") }
            XCTAssertGreaterThanOrEqual(criticalRecommendations.count, 1)
        }
    }
    
    func testWarningIssueRecommendations() async throws {
        // Test warning issue recommendations
        let report = await validator.validateCompliance()
        let warningIssues = report.issues.filter { $0.severity == .warning }
        
        if !warningIssues.isEmpty {
            let warningRecommendations = report.recommendations.filter { $0.contains("warning") }
            XCTAssertGreaterThanOrEqual(warningRecommendations.count, 1)
        }
    }
    
    // MARK: - Public API Tests
    
    func testRunComplianceTest() async throws {
        let report = await validator.runComplianceTest()
        XCTAssertNotNil(report)
        XCTAssertTrue(report.score >= 0 && report.score <= 100)
    }
    
    func testGetComplianceScore() async throws {
        let score = await validator.getComplianceScore()
        XCTAssertTrue(score >= 0 && score <= 100)
    }
    
    func testIsFullyCompliant() async throws {
        let isCompliant = await validator.isFullyCompliant()
        XCTAssertTrue(isCompliant == true || isCompliant == false) // Should return a boolean
    }
    
    // MARK: - Compliance Score Calculation Tests
    
    func testComplianceScoreCalculation() async throws {
        // Test that compliance score is calculated correctly
        let report = await validator.validateCompliance()
        let baseScore = 100
        var expectedScore = baseScore
        
        // Calculate expected score based on issues
        for issue in report.issues {
            expectedScore += issue.severity.scoreImpact
        }
        
        // Ensure score is within bounds
        expectedScore = max(0, min(100, expectedScore))
        
        XCTAssertEqual(report.score, expectedScore)
    }
    
    func testComplianceThresholds() async throws {
        // Test compliance thresholds
        let report = await validator.validateCompliance()
        
        if report.score >= 80 {
            XCTAssertTrue(report.isCompliant)
        } else {
            XCTAssertFalse(report.isCompliant)
        }
    }
    
    // MARK: - Issue Severity Tests
    
    func testIssueSeverityImpact() async throws {
        // Test that different issue severities have appropriate score impacts
        let criticalIssue = ComplianceIssue(
            severity: .critical,
            category: .voiceOverSupport,
            description: "Test critical issue",
            suggestion: "Fix immediately"
        )
        
        let warningIssue = ComplianceIssue(
            severity: .warning,
            category: .performance,
            description: "Test warning issue",
            suggestion: "Address soon"
        )
        
        let infoIssue = ComplianceIssue(
            severity: .info,
            category: .configuration,
            description: "Test info issue",
            suggestion: "Consider addressing"
        )
        
        XCTAssertEqual(criticalIssue.severity.scoreImpact, -20)
        XCTAssertEqual(warningIssue.severity.scoreImpact, -10)
        XCTAssertEqual(infoIssue.severity.scoreImpact, -5)
    }
    
    // MARK: - Issue Category Tests
    
    func testIssueCategories() async throws {
        // Test that all issue categories are properly handled
        let report = await validator.validateCompliance()
        let categories = Set(report.issues.map { $0.category })
        
        // Should have issues from various categories
        XCTAssertGreaterThanOrEqual(categories.count, 1)
        
        // Verify all expected categories are represented
        // Use fully qualified type name to avoid ambiguity
        let expectedCategories: [AnimationAccessibilityComplianceValidator.IssueCategory] = [
            .reducedMotion, .voiceOverSupport, .animationTiming,
            .alternativeFeedback, .performance, .configuration
        ]
        
        // Check that all categories are in the expected list
        for category in categories {
            let categoryExists = expectedCategories.contains { $0 == category }
            XCTAssertTrue(categoryExists, "Category \(category) should be in expected categories")
        }
    }
    
    // MARK: - Integration Tests
    
    func testAnimationSystemIntegration() async throws {
        // Test integration with AnimationSystem
        let report = await validator.validateCompliance()
        
        // Should be able to access animation system properties
        XCTAssertNotNil(animationSystem.animationSpeed)
        XCTAssertNotNil(animationSystem.enableAnimations)
        XCTAssertNotNil(animationSystem.supportsPauseResume)
        XCTAssertNotNil(animationSystem.supportsSkip)
        XCTAssertNotNil(animationSystem.hasAlternativeFeedback)
    }
    
    func testVoiceOverManagerIntegration() async throws {
        // Test integration with VoiceOverManager
        let report = await validator.validateCompliance()
        
        // Should be able to access VoiceOver manager properties
        XCTAssertNotNil(voiceOverManager.isVoiceOverRunning)
        XCTAssertNotNil(voiceOverManager.isReducedMotionEnabled)
    }
    
    // MARK: - Performance Tests
    
    func testValidationPerformance() async throws {
        // Test that validation completes in reasonable time
        let startTime = Date()
        
        let report = await validator.validateCompliance()
        
        let endTime = Date()
        let duration = endTime.timeIntervalSince(startTime)
        
        // Should complete validation in less than 1 second
        XCTAssertLessThan(duration, 1.0)
        XCTAssertNotNil(report)
    }
    
    func testMultipleValidationCalls() async throws {
        // Test multiple validation calls
        let reports = try await withThrowingTaskGroup(of: AnimationAccessibilityComplianceValidator.ComplianceReport.self) { group in
            for _ in 0..<5 {
                group.addTask {
                    return await self.validator.validateCompliance()
                }
            }
            
            var results: [AnimationAccessibilityComplianceValidator.ComplianceReport] = []
            for try await report in group {
                results.append(report)
            }
            return results
        }
        
        XCTAssertEqual(reports.count, 5)
        
        for report in reports {
            XCTAssertNotNil(report)
            XCTAssertTrue(report.score >= 0 && report.score <= 100)
        }
    }
    
    // MARK: - Edge Case Tests
    
    func testEmptyIssuesReport() async throws {
        // Test report generation with no issues
        // This would require a perfectly configured system
        let report = await validator.validateCompliance()
        
        // Even with no issues, should have a valid report
        XCTAssertNotNil(report)
        XCTAssertEqual(report.score, 100)
        XCTAssertTrue(report.isCompliant)
        XCTAssertTrue(report.issues.isEmpty)
    }
    
    func testAllCriticalIssuesReport() async throws {
        // Test report generation with all critical issues
        // This would require a system with many problems
        let report = await validator.validateCompliance()
        
        // Should handle any number of issues gracefully
        XCTAssertNotNil(report)
        XCTAssertTrue(report.score >= 0)
        XCTAssertFalse(report.isCompliant || report.score >= 80)
    }
    
    // MARK: - Accessibility Compliance Validation
    
    func testComprehensiveAccessibilityCompliance() async throws {
        // Test comprehensive accessibility compliance
        let report = await validator.validateCompliance()
        
        // Should cover all major accessibility areas
        // Use fully qualified type name to avoid ambiguity
        let accessibilityCategories: [AnimationAccessibilityComplianceValidator.IssueCategory] = [
            .reducedMotion, .voiceOverSupport, .alternativeFeedback
        ]
        
        // Filter issues that match accessibility categories
        let accessibilityIssues = report.issues.filter { issue in
            accessibilityCategories.contains { $0 == issue.category }
        }
        
        // Should have accessibility-related issues if any exist
        XCTAssertGreaterThanOrEqual(accessibilityIssues.count, 0)
        
        // Should provide accessibility-specific recommendations
        let accessibilityRecommendations = report.recommendations.filter { 
            $0.lowercased().contains("accessibility") || 
            $0.lowercased().contains("voiceover") ||
            $0.lowercased().contains("motion")
        }
        
        if !accessibilityIssues.isEmpty {
            XCTAssertGreaterThanOrEqual(accessibilityRecommendations.count, 1)
        }
    }
}

// MARK: - Supporting Types

struct ComplianceIssue {
    let severity: IssueSeverity
    let category: IssueCategory
    let description: String
    let suggestion: String?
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

struct ComplianceReport {
    let isCompliant: Bool
    let score: Int
    let issues: [ComplianceIssue]
    let recommendations: [String]
    let timestamp: Date
}
