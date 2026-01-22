import Foundation
import SwiftUI
import XCTest
import AppKit
@testable import SiriMacApp

// MARK: - Test Utilities Framework

/// Comprehensive test utilities framework for SiriMacApp tests
public struct TestUtilities {
    
    // MARK: - Performance Testing Utilities
    
    /// Measure performance of an operation and assert it meets threshold
    public static func measurePerformance<T>(
        _ operation: () throws -> T,
        threshold: TimeInterval = 1.0,
        file: StaticString = #filePath,
        line: UInt = #line
    ) rethrows -> T {
        let startTime = CFAbsoluteTimeGetCurrent()
        let result = try operation()
        let endTime = CFAbsoluteTimeGetCurrent()
        let duration = endTime - startTime
        
        print("Performance measurement: \(duration)s")
        XCTAssertLessThan(duration, threshold, "Operation should complete within \(threshold)s", file: file, line: line)
        
        return result
    }
    
    /// Measure async performance of an operation
    public static func measureAsyncPerformance<T>(
        _ operation: () async throws -> T,
        threshold: TimeInterval = 1.0,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async rethrows -> T {
        let startTime = CFAbsoluteTimeGetCurrent()
        let result = try await operation()
        let endTime = CFAbsoluteTimeGetCurrent()
        let duration = endTime - startTime
        
        print("Async performance measurement: \(duration)s")
        XCTAssertLessThan(duration, threshold, "Async operation should complete within \(threshold)s", file: file, line: line)
        
        return result
    }
    
    // MARK: - Memory Testing Utilities
    
    /// Get current memory usage in bytes
    public static func getMemoryUsage() -> UInt64 {
        var info = mach_task_basic_info()
        var count = mach_msg_type_number_t(MemoryLayout<mach_task_basic_info>.size)/4
        
        let kerr: kern_return_t = withUnsafeMutablePointer(to: &info) {
            $0.withMemoryRebound(to: integer_t.self, capacity: 1) {
                task_info(mach_task_self_,
                         task_flavor_t(MACH_TASK_BASIC_INFO),
                         $0,
                         &count)
            }
        }
        
        if kerr == KERN_SUCCESS {
            return UInt64(info.resident_size)
        } else {
            return 0
        }
    }
    
    /// Assert memory usage is within acceptable bounds
    public static func assertMemoryUsage(
        maxUsage: UInt64 = 100 * 1024 * 1024, // 100MB default
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let usage = getMemoryUsage()
        XCTAssertLessThan(usage, maxUsage, "Memory usage should be less than \(maxUsage) bytes", file: file, line: line)
    }
    
    // MARK: - Async Testing Utilities
    
    /// Wait for a condition to be true with timeout
    public static func waitForCondition(
        _ condition: @escaping () -> Bool,
        timeout: TimeInterval = 5.0,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async {
        let startTime = CFAbsoluteTimeGetCurrent()
        
        while !condition() {
            if CFAbsoluteTimeGetCurrent() - startTime > timeout {
                XCTFail("Condition not met within \(timeout)s timeout", file: file, line: line)
                return
            }
            try? await Task.sleep(nanoseconds: 10_000_000) // 10ms
        }
    }
    
    /// Retry an operation until it succeeds or times out
    public static func retryOperation<T>(
        _ operation: () throws -> T,
        maxAttempts: Int = 3,
        delay: TimeInterval = 0.1,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async throws -> T {
        var lastError: Error?
        
        for attempt in 1...maxAttempts {
            do {
                return try operation()
            } catch {
                lastError = error
                if attempt < maxAttempts {
                    try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
                }
            }
        }
        
        XCTFail("Operation failed after \(maxAttempts) attempts. Last error: \(String(describing: lastError))", file: file, line: line)
        throw lastError!
    }
    
    // MARK: - Mock Creation Utilities
    
    /// Create a mock VoiceOverManager for testing
    @MainActor
    static func createMockVoiceOverManager(
        shouldFail: Bool = false,
        announcements: [String] = []
    ) -> MockVoiceOverManager {
        let manager = MockVoiceOverManager()
        // Note: MockVoiceOverManager doesn't have shouldFail property
        // The announcements are handled internally
        return manager
    }
    
    /// Create a mock AnimationDelegate for testing
    @MainActor
    static func createMockAnimationDelegate(
        shouldFail: Bool = false,
        onAnimationCompleted: ((AnimationSystem.AnimationType) -> Void)? = nil
    ) -> Any {
        // TODO: Implement MockAnimationDelegate when needed
        // For now, return a placeholder
        return "MockAnimationDelegate placeholder"
    }
    
    /// Create a mock AccessibilityEnhancementManager for testing
    @MainActor
    static func createMockAccessibilityEnhancementManager(
        voiceOverEnabled: Bool = false,
        highContrastEnabled: Bool = false,
        reducedMotionEnabled: Bool = false
    ) -> MockAccessibilityEnhancementManager {
        let mock = MockAccessibilityEnhancementManager()
        mock.voiceOverEnabled = voiceOverEnabled
        mock.highContrastEnabled = highContrastEnabled
        mock.reducedMotionEnabled = reducedMotionEnabled
        return mock
    }
    
    // MARK: - Test Data Factories
    
    /// Create test animation configurations
    public static func createTestAnimationConfigurations() -> [AnimationConfiguration] {
        return [
            AnimationConfiguration(type: .menuItemHover, duration: 0.3, easing: .easeInOut),
            AnimationConfiguration(type: .menuAppearance, duration: 0.5, easing: .easeInOut),
            AnimationConfiguration(type: .hotkeyFeedback, duration: 0.2, easing: .easeOut),
            AnimationConfiguration(type: .stateTransition, duration: 1.0, easing: .easeInOut)
        ]
    }
    
    /// Create test user preferences
    static func createMockUserPreferences(
        launchAtLogin: Bool = false,
        showInMenuBar: Bool = true,
        autoCheckUpdates: Bool = true,
        defaultAIProvider: AIProvider = .openAI,
        language: Language = .english,
        enableAnalytics: Bool = false,
        enableNotifications: Bool = true,
        dataRetentionDays: Int = 30,
        customAPIEndpoint: String? = nil,
        version: String = "2.0",
        lastModified: Date = Date()
    ) -> UserPreferences {
        return UserPreferences(
            launchAtLogin: launchAtLogin,
            showInMenuBar: showInMenuBar,
            autoCheckUpdates: autoCheckUpdates,
            defaultAIProvider: defaultAIProvider,
            language: language,
            enableAnalytics: enableAnalytics,
            enableNotifications: enableNotifications,
            dataRetentionDays: dataRetentionDays,
            customAPIEndpoint: customAPIEndpoint,
            version: version,
            lastModified: lastModified
        )
    }
    
    /// Create test accessibility configurations
    static func createTestAccessibilityConfigurations() -> [AccessibilityTestConfiguration] {
        return [
            AccessibilityTestConfiguration.default,
            AccessibilityTestConfiguration(
                enableVoiceOver: true,
                enableHighContrast: false,
                enableReducedMotion: true,
                enableKeyboardNavigation: true
            ),
            AccessibilityTestConfiguration(
                enableVoiceOver: false,
                enableHighContrast: true,
                enableReducedMotion: false,
                enableKeyboardNavigation: true
            )
        ]
    }
    
    // MARK: - Test Configuration Management
    
    /// Test configuration for different scenarios
    public struct TestConfiguration: Sendable {
        public let enablePerformanceTesting: Bool
        public let enableMemoryTesting: Bool
        public let enableAccessibilityTesting: Bool
        public let maxExecutionTime: TimeInterval
        public let maxMemoryUsage: UInt64
        
        public init(
            enablePerformanceTesting: Bool,
            enableMemoryTesting: Bool,
            enableAccessibilityTesting: Bool,
            maxExecutionTime: TimeInterval,
            maxMemoryUsage: UInt64
        ) {
            self.enablePerformanceTesting = enablePerformanceTesting
            self.enableMemoryTesting = enableMemoryTesting
            self.enableAccessibilityTesting = enableAccessibilityTesting
            self.maxExecutionTime = maxExecutionTime
            self.maxMemoryUsage = maxMemoryUsage
        }
        
        @MainActor
        public static let `default` = TestConfiguration(
            enablePerformanceTesting: true,
            enableMemoryTesting: true,
            enableAccessibilityTesting: true,
            maxExecutionTime: 30.0,
            maxMemoryUsage: 100 * 1024 * 1024 // 100MB
        )
        
        @MainActor
        public static let fast = TestConfiguration(
            enablePerformanceTesting: false,
            enableMemoryTesting: false,
            enableAccessibilityTesting: true,
            maxExecutionTime: 10.0,
            maxMemoryUsage: 50 * 1024 * 1024 // 50MB
        )
        
        @MainActor
        public static let comprehensive = TestConfiguration(
            enablePerformanceTesting: true,
            enableMemoryTesting: true,
            enableAccessibilityTesting: true,
            maxExecutionTime: 60.0,
            maxMemoryUsage: 200 * 1024 * 1024 // 200MB
        )
    }
    
    // MARK: - Test Documentation Templates
    
    /// Generate test documentation template
    public static func generateTestDocumentation(
        testName: String,
        description: String,
        given: String,
        when: String,
        then: String,
        tags: [String] = []
    ) -> String {
        return """
        # \(testName)
        
        **Description**: \(description)
        
        **Tags**: \(tags.joined(separator: ", "))
        
        ## Test Structure
        
        **Given**: \(given)
        
        **When**: \(when)
        
        **Then**: \(then)
        
        ## Implementation Notes
        
        - Test follows TDD principles
        - Uses standardized test utilities
        - Includes performance and memory validation
        - Supports accessibility testing
        
        ## Related Tests
        
        - Similar functionality tests
        - Performance regression tests
        - Accessibility compliance tests
        """
    }
    
    // MARK: - Test Validation Utilities
    
    /// Validate test results and generate report
    public static func validateTestResults(
        testName: String,
        performance: TimeInterval? = nil,
        memoryUsage: UInt64? = nil,
        accessibilityCompliant: Bool? = nil,
        asyncOperations: Int = 0
    ) -> TestValidationReport {
        var issues: [String] = []
        var recommendations: [String] = []
        
        // Performance validation
        if let performance = performance {
            if performance > 1.0 {
                issues.append("Performance exceeds 1 second threshold: \(performance)s")
                recommendations.append("Consider optimizing the operation")
            }
        }
        
        // Memory validation
        if let memoryUsage = memoryUsage {
            if memoryUsage > 100 * 1024 * 1024 { // 100MB
                issues.append("Memory usage exceeds 100MB threshold: \(memoryUsage) bytes")
                recommendations.append("Check for memory leaks")
            }
        }
        
        // Accessibility validation
        if let accessibilityCompliant = accessibilityCompliant {
            if !accessibilityCompliant {
                issues.append("Accessibility compliance failed")
                recommendations.append("Review accessibility implementation")
            }
        }
        
        // Async operations validation
        if asyncOperations > 10 {
            issues.append("High number of async operations: \(asyncOperations)")
            recommendations.append("Consider batching operations")
        }
        
        return TestValidationReport(
            testName: testName,
            passed: issues.isEmpty,
            issues: issues,
            recommendations: recommendations,
            performance: performance,
            memoryUsage: memoryUsage,
            accessibilityCompliant: accessibilityCompliant,
            asyncOperations: asyncOperations
        )
    }
}

// MARK: - Supporting Types

/// Report for test validation results
public struct TestValidationReport {
    public let testName: String
    public let passed: Bool
    public let issues: [String]
    public let recommendations: [String]
    public let performance: TimeInterval?
    public let memoryUsage: UInt64?
    public let accessibilityCompliant: Bool?
    public let asyncOperations: Int
    
    public var summary: String {
        if passed {
            return "✅ \(testName) - All validations passed"
        } else {
            return "❌ \(testName) - \(issues.count) issues found"
        }
    }
}

/// Mock AccessibilityEnhancementManager for testing
@MainActor
public class MockAccessibilityEnhancementManager: ObservableObject {
    public var voiceOverEnabled: Bool = false
    public var highContrastEnabled: Bool = false
    public var reducedMotionEnabled: Bool = false
    public var announcements: [String] = []
    public var focusChanges: [String] = []
    
    public func announce(_ message: String) {
        announcements.append(message)
    }
    
    public func setFocus(to element: String) {
        focusChanges.append(element)
    }
    
    public func reset() {
        announcements.removeAll()
        focusChanges.removeAll()
    }
}

// MARK: - XCTestCase Extensions

/// Extended test utilities for XCTestCase
extension XCTestCase {
    
    /// Assert performance meets threshold
    public func assertPerformance(
        _ operation: () throws -> Void,
        threshold: TimeInterval = 1.0,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        _ = try! TestUtilities.measurePerformance(operation, threshold: threshold, file: file, line: line)
    }
    
    /// Assert async performance meets threshold
    public func assertAsyncPerformance(
        _ operation: () async throws -> Void,
        threshold: TimeInterval = 1.0,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async {
        _ = try! await TestUtilities.measureAsyncPerformance(operation, threshold: threshold, file: file, line: line)
    }
    
    /// Assert memory usage is within bounds
    public func assertMemoryUsage(
        maxUsage: UInt64 = 100 * 1024 * 1024,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        TestUtilities.assertMemoryUsage(maxUsage: maxUsage, file: file, line: line)
    }
    
    /// Wait for condition with timeout
    public func waitForCondition(
        _ condition: @escaping () -> Bool,
        timeout: TimeInterval = 5.0,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async {
        await TestUtilities.waitForCondition(condition, timeout: timeout, file: file, line: line)
    }
    
    /// Retry operation until success
    public func retryOperation<T>(
        _ operation: () throws -> T,
        maxAttempts: Int = 3,
        delay: TimeInterval = 0.1,
        file: StaticString = #filePath,
        line: UInt = #line
    ) async throws -> T {
        return try await TestUtilities.retryOperation(operation, maxAttempts: maxAttempts, delay: delay, file: file, line: line)
    }
    
    /// Create test validation report
    public func validateTest(
        testName: String,
        performance: TimeInterval? = nil,
        memoryUsage: UInt64? = nil,
        accessibilityCompliant: Bool? = nil,
        asyncOperations: Int = 0
    ) -> TestValidationReport {
        return TestUtilities.validateTestResults(
            testName: testName,
            performance: performance,
            memoryUsage: memoryUsage,
            accessibilityCompliant: accessibilityCompliant,
            asyncOperations: asyncOperations
        )
    }
} 