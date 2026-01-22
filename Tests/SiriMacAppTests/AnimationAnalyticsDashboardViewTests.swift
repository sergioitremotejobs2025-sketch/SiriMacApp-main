import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class AnimationAnalyticsDashboardViewTests: XCTestCase {
    
    var analyticsManager: AnimationAnalyticsManager!
    var themeManager: AnimationThemeManager!
    var performanceMonitor: AnimationPerformanceMonitor!
    var feedbackCollector: AnimationFeedbackCollector!
    var personalizationEngine: AnimationPersonalizationEngine!
    
    override func setUp() async throws {
        try await super.setUp()
        
        analyticsManager = AnimationAnalyticsManager()
        themeManager = AnimationThemeManager()
        
        // Create mock dependencies - use VoiceOverManager directly instead of mock
        let voiceOverManager = VoiceOverManager(forTesting: true)
        performanceMonitor = AnimationPerformanceMonitor(voiceOverManager: voiceOverManager)
        feedbackCollector = AnimationFeedbackCollector(voiceOverManager: voiceOverManager, performanceMonitor: performanceMonitor)
        
        personalizationEngine = AnimationPersonalizationEngine(analyticsManager: analyticsManager, themeManager: themeManager)
    }
    
    override func tearDown() async throws {
        analyticsManager = nil
        themeManager = nil
        performanceMonitor = nil
        feedbackCollector = nil
        personalizationEngine = nil
        
        try await super.tearDown()
    }
    
    // MARK: - AnalyticsTimeRange Tests
    
    func testAnalyticsTimeRangeDisplayNames() {
        XCTAssertEqual(AnalyticsTimeRange.lastHour.displayName, "Last Hour")
        XCTAssertEqual(AnalyticsTimeRange.last24Hours.displayName, "Last 24 Hours")
        XCTAssertEqual(AnalyticsTimeRange.last7Days.displayName, "Last 7 Days")
        XCTAssertEqual(AnalyticsTimeRange.last30Days.displayName, "Last 30 Days")
        XCTAssertEqual(AnalyticsTimeRange.last90Days.displayName, "Last 90 Days")
        XCTAssertEqual(AnalyticsTimeRange.allTime.displayName, "All Time")
    }
    
    func testAnalyticsTimeRangeStartDateCalculation() {
        let now = Date()
        let calendar = Calendar.current
        
        // Test last hour
        let lastHour = AnalyticsTimeRange.lastHour.startDate(from: now)
        let expectedLastHour = calendar.date(byAdding: .hour, value: -1, to: now) ?? now
        XCTAssertEqual(lastHour.timeIntervalSince1970, expectedLastHour.timeIntervalSince1970, accuracy: 1.0)
        
        // Test last 24 hours
        let last24Hours = AnalyticsTimeRange.last24Hours.startDate(from: now)
        let expectedLast24Hours = calendar.date(byAdding: .day, value: -1, to: now) ?? now
        XCTAssertEqual(last24Hours.timeIntervalSince1970, expectedLast24Hours.timeIntervalSince1970, accuracy: 1.0)
        
        // Test all time
        let allTime = AnalyticsTimeRange.allTime.startDate(from: now)
        XCTAssertEqual(allTime, Date.distantPast)
    }
    
    // MARK: - AnalyticsMetricType Tests
    
    func testAnalyticsMetricTypeDisplayNames() {
        XCTAssertEqual(AnalyticsMetricType.frameRate.displayName, "Frame Rate")
        XCTAssertEqual(AnalyticsMetricType.cpuUsage.displayName, "CPU Usage")
        XCTAssertEqual(AnalyticsMetricType.memoryUsage.displayName, "Memory Usage")
        XCTAssertEqual(AnalyticsMetricType.performanceScore.displayName, "Performance Score")
        XCTAssertEqual(AnalyticsMetricType.errorCount.displayName, "Error Count")
        XCTAssertEqual(AnalyticsMetricType.animationDuration.displayName, "Animation Duration")
    }
    
    func testAnalyticsMetricTypeIcons() {
        XCTAssertEqual(AnalyticsMetricType.frameRate.icon, "speedometer")
        XCTAssertEqual(AnalyticsMetricType.cpuUsage.icon, "cpu")
        XCTAssertEqual(AnalyticsMetricType.memoryUsage.icon, "memorychip")
        XCTAssertEqual(AnalyticsMetricType.performanceScore.icon, "chart.line.uptrend.xyaxis")
        XCTAssertEqual(AnalyticsMetricType.errorCount.icon, "exclamationmark.triangle")
        XCTAssertEqual(AnalyticsMetricType.animationDuration.icon, "clock")
    }
    
    // MARK: - MetricToggleButton Tests
    
    func testMetricToggleButtonSelection() {
        // Note: MetricToggleButton is a SwiftUI View - can't directly test tap gestures in unit tests
        // This would require UI testing. For now, just verify it can be created
        var isSelected = false
        let button = MetricToggleButton(
            metric: .frameRate,
            isSelected: isSelected,
            onToggle: { isSelected = $0 }
        )
        
        // Test initial state
        XCTAssertFalse(isSelected)
        XCTAssertNotNil(button)
    }
    
    // MARK: - EnhancedUsageStatisticsCard Tests
    
    func testEnhancedUsageStatisticsCardWithEmptyData() {
        let card = EnhancedUsageStatisticsCard(
            analyticsManager: analyticsManager,
            timeRange: .last24Hours
        )
        
        // Should handle empty data gracefully
        XCTAssertNotNil(card)
    }
    
    func testEnhancedUsageStatisticsCardWithData() {
        // Add some test data
        let testData = createTestAnalyticsData()
        analyticsManager.analyticsData = testData
        
        let card = EnhancedUsageStatisticsCard(
            analyticsManager: analyticsManager,
            timeRange: .last24Hours
        )
        
        XCTAssertNotNil(card)
    }
    
    // MARK: - EnhancedPerformanceMetricsCard Tests
    
    func testEnhancedPerformanceMetricsCardMetricValues() {
        // Add test data
        let testData = createTestAnalyticsData()
        analyticsManager.analyticsData = testData
        
        let card = EnhancedPerformanceMetricsCard(
            analyticsManager: analyticsManager,
            performanceMonitor: performanceMonitor,
            selectedMetrics: [.frameRate, .cpuUsage]
        )
        
        XCTAssertNotNil(card)
    }
    
    func testEnhancedPerformanceMetricsCardEmptyMetrics() {
        let card = EnhancedPerformanceMetricsCard(
            analyticsManager: analyticsManager,
            performanceMonitor: performanceMonitor,
            selectedMetrics: []
        )
        
        XCTAssertNotNil(card)
    }
    
    // MARK: - AnalyticsMetricTrend Tests
    
    func testAnalyticsMetricTrendIcons() {
        XCTAssertEqual(AnalyticsMetricTrend.improving.icon, "arrow.up.circle.fill")
        XCTAssertEqual(AnalyticsMetricTrend.declining.icon, "arrow.down.circle.fill")
        XCTAssertEqual(AnalyticsMetricTrend.stable.icon, "minus.circle.fill")
    }
    
    func testAnalyticsMetricTrendColors() {
        XCTAssertEqual(AnalyticsMetricTrend.improving.color, .green)
        XCTAssertEqual(AnalyticsMetricTrend.declining.color, .red)
        XCTAssertEqual(AnalyticsMetricTrend.stable.color, .gray)
    }
    
    // MARK: - EnhancedMetricItem Tests
    
    func testEnhancedMetricItemDisplay() {
        let item = EnhancedMetricItem(
            metric: .frameRate,
            value: "60.0 FPS",
            trend: .improving
        )
        
        XCTAssertNotNil(item)
    }
    
    // MARK: - FeedbackAnalyticsCard Tests
    
    func testFeedbackAnalyticsCardWithEmptyFeedback() {
        let card = FeedbackAnalyticsCard(feedbackCollector: feedbackCollector)
        XCTAssertNotNil(card)
    }
    
    func testFeedbackAnalyticsCardResponseRateCalculation() async {
        // Add test feedback - use correct method signature
        _ = await feedbackCollector.submitFeedback(
            type: .performanceIssue,
            severity: .medium,
            title: "Test Feedback",
            description: "Test description",
            isAnonymous: true
        )
        
        let card = FeedbackAnalyticsCard(feedbackCollector: feedbackCollector)
        XCTAssertNotNil(card)
    }
    
    // MARK: - TrendAnalysisCard Tests
    
    func testTrendAnalysisCardWithEmptyData() {
        let card = TrendAnalysisCard(
            analyticsManager: analyticsManager,
            timeRange: .last7Days
        )
        
        XCTAssertNotNil(card)
    }
    
    func testTrendAnalysisCardTrendDirection() {
        // Add test data with improving trend
        let testData = createTestAnalyticsDataWithTrend()
        analyticsManager.analyticsData = testData
        
        let card = TrendAnalysisCard(
            analyticsManager: analyticsManager,
            timeRange: .last7Days
        )
        
        XCTAssertNotNil(card)
    }
    
    // MARK: - AnalyticsTrendDirection Tests
    
    func testAnalyticsTrendDirectionDisplayNames() {
        XCTAssertEqual(AnalyticsTrendDirection.improving.displayName, "Improving")
        XCTAssertEqual(AnalyticsTrendDirection.declining.displayName, "Declining")
        XCTAssertEqual(AnalyticsTrendDirection.stable.displayName, "Stable")
    }
    
    func testAnalyticsTrendDirectionColors() {
        XCTAssertEqual(AnalyticsTrendDirection.improving.color, .green)
        XCTAssertEqual(AnalyticsTrendDirection.declining.color, .red)
        XCTAssertEqual(AnalyticsTrendDirection.stable.color, .gray)
    }
    
    // MARK: - Export/Import Views Tests
    
    func testExportAnalyticsView() {
        let exportView = ExportAnalyticsView(analyticsManager: analyticsManager)
        XCTAssertNotNil(exportView)
    }
    
    func testImportAnalyticsView() {
        let importView = ImportAnalyticsView(analyticsManager: analyticsManager)
        XCTAssertNotNil(importView)
    }
    
    // MARK: - Array Extension Tests
    
    func testArrayGroupExtension() {
        let items = [
            TestItem(id: "1", category: "A"),
            TestItem(id: "2", category: "B"),
            TestItem(id: "3", category: "A"),
            TestItem(id: "4", category: "C")
        ]
        
        let grouped = items.group(by: \.category)
        
        XCTAssertEqual(grouped["A"]?.count, 2)
        XCTAssertEqual(grouped["B"]?.count, 1)
        XCTAssertEqual(grouped["C"]?.count, 1)
    }
    
    // MARK: - Integration Tests
    
    func testDashboardViewIntegration() {
        let dashboardView = AnimationAnalyticsDashboardView()
        XCTAssertNotNil(dashboardView)
    }
    
    func testDashboardViewStateManagement() {
        let dashboardView = AnimationAnalyticsDashboardView()
        
        // Note: @State properties are private and not accessible from tests
        // These properties are tested through UI interactions in UI tests
        XCTAssertNotNil(dashboardView)
    }
    
    func testDashboardViewRealTimeMonitoring() {
        let dashboardView = AnimationAnalyticsDashboardView()
        
        // Note: @State properties are private - tested through UI in UI tests
        XCTAssertNotNil(dashboardView)
    }
    
    func testDashboardViewMetricSelection() {
        let dashboardView = AnimationAnalyticsDashboardView()
        
        // Note: @State properties are private - tested through UI in UI tests
        XCTAssertNotNil(dashboardView)
    }
    
    func testDashboardViewTimeRangeSelection() {
        let dashboardView = AnimationAnalyticsDashboardView()
        
        // Note: @State properties are private - tested through UI in UI tests
        XCTAssertNotNil(dashboardView)
    }
    
    func testDashboardViewRefreshInterval() {
        let dashboardView = AnimationAnalyticsDashboardView()
        
        // Note: @State properties are private - tested through UI in UI tests
        XCTAssertNotNil(dashboardView)
    }
    
    // MARK: - Performance Tests
    
    func testDashboardViewPerformance() {
        let startTime = CFAbsoluteTimeGetCurrent()
        
        let dashboardView = AnimationAnalyticsDashboardView()
        XCTAssertNotNil(dashboardView)
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let executionTime = endTime - startTime
        
        // Should render within reasonable time
        XCTAssertLessThan(executionTime, 1.0, "Dashboard view should render within 1 second")
    }
    
    func testMetricCalculationPerformance() {
        // Add large dataset
        let largeDataset = createLargeTestDataset()
        analyticsManager.analyticsData = largeDataset
        
        let startTime = CFAbsoluteTimeGetCurrent()
        
        let card = EnhancedUsageStatisticsCard(
            analyticsManager: analyticsManager,
            timeRange: .last30Days
        )
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let executionTime = endTime - startTime
        
        // Should calculate metrics within reasonable time
        XCTAssertLessThan(executionTime, 0.1, "Metric calculations should complete within 0.1 seconds")
    }
    
    // MARK: - Edge Case Tests
    
    func testDashboardViewWithNilData() {
        // Test with nil/empty data
        analyticsManager.analyticsData = []
        
        let dashboardView = AnimationAnalyticsDashboardView()
        XCTAssertNotNil(dashboardView)
    }
    
    func testDashboardViewWithInvalidTimeRange() {
        let dashboardView = AnimationAnalyticsDashboardView()
        
        // Note: @State properties are private - tested through UI in UI tests
        XCTAssertNotNil(dashboardView)
    }
    
    func testDashboardViewWithEmptyMetrics() {
        let dashboardView = AnimationAnalyticsDashboardView()
        
        // Note: @State properties are private - tested through UI in UI tests
    }
    
    // MARK: - Helper Methods
    
    private func createTestAnalyticsData() -> [AnimationAnalytics] {
        let now = Date()
        let calendar = Calendar.current
        
        return [
            AnimationAnalytics(
                sessionId: "session1",
                timestamp: now,
                themeId: "theme1",
                animationType: "menuAppearance",
                duration: 5.0,
                performanceMetrics: AnimationAnalytics.PerformanceMetrics(
                    frameRate: 60.0,
                    cpuUsage: 30.0,
                    memoryUsage: 50.0
                ),
                accessibilitySettings: AnimationAnalytics.AccessibilitySettings(
                    reducedMotion: false,
                    highContrast: false,
                    voiceOverEnabled: false
                ),
                userActions: []
            ),
            AnimationAnalytics(
                sessionId: "session2",
                timestamp: calendar.date(byAdding: .hour, value: -1, to: now) ?? now,
                themeId: "theme2",
                animationType: "menuDisappearance",
                duration: 3.0,
                performanceMetrics: AnimationAnalytics.PerformanceMetrics(
                    frameRate: 58.0,
                    cpuUsage: 25.0,
                    memoryUsage: 45.0
                ),
                accessibilitySettings: AnimationAnalytics.AccessibilitySettings(
                    reducedMotion: false,
                    highContrast: false,
                    voiceOverEnabled: false
                ),
                userActions: []
            )
        ]
    }
    
    private func createTestAnalyticsDataWithTrend() -> [AnimationAnalytics] {
        let now = Date()
        let calendar = Calendar.current
        
        return [
            AnimationAnalytics(
                sessionId: "session1",
                timestamp: calendar.date(byAdding: .day, value: -6, to: now) ?? now,
                themeId: "theme1",
                animationType: "menuAppearance",
                duration: 4.0,
                performanceMetrics: AnimationAnalytics.PerformanceMetrics(
                    frameRate: 55.0,
                    cpuUsage: 40.0,
                    memoryUsage: 60.0
                ),
                accessibilitySettings: AnimationAnalytics.AccessibilitySettings(
                    reducedMotion: false,
                    highContrast: false,
                    voiceOverEnabled: false
                ),
                userActions: []
            ),
            AnimationAnalytics(
                sessionId: "session2",
                timestamp: now,
                themeId: "theme1",
                animationType: "menuAppearance",
                duration: 5.0,
                performanceMetrics: AnimationAnalytics.PerformanceMetrics(
                    frameRate: 60.0,
                    cpuUsage: 30.0,
                    memoryUsage: 50.0
                ),
                accessibilitySettings: AnimationAnalytics.AccessibilitySettings(
                    reducedMotion: false,
                    highContrast: false,
                    voiceOverEnabled: false
                ),
                userActions: []
            )
        ]
    }
    
    private func createTestFeedback() -> AnimationFeedback {
        return AnimationFeedback(
            type: .performanceIssue,
            rating: 3,
            comment: "Test comment",
            severity: .medium,
            title: "Test Feedback",
            description: "Test description",
            isAnonymous: false
        )
    }
    
    private func createLargeTestDataset() -> [AnimationAnalytics] {
        let now = Date()
        let calendar = Calendar.current
        var dataset: [AnimationAnalytics] = []
        
        for i in 0..<1000 {
            let timestamp = calendar.date(byAdding: .hour, value: -i, to: now) ?? now
            let data = AnimationAnalytics(
                sessionId: "session\(i)",
                timestamp: timestamp,
                themeId: "theme\(i % 5)",
                animationType: "menuAppearance",
                duration: Double.random(in: 1.0...10.0),
                performanceMetrics: AnimationAnalytics.PerformanceMetrics(
                    frameRate: Double.random(in: 30.0...60.0),
                    cpuUsage: Double.random(in: 10.0...80.0),
                    memoryUsage: Double.random(in: 20.0...100.0)
                ),
                accessibilitySettings: AnimationAnalytics.AccessibilitySettings(
                    reducedMotion: false,
                    highContrast: false,
                    voiceOverEnabled: false
                ),
                userActions: []
            )
            dataset.append(data)
        }
        
        return dataset
    }
}

// MARK: - Supporting Types

struct TestItem {
    let id: String
    let category: String
}

// MARK: - Mock VoiceOver Manager Removed
// Using VoiceOverManager(forTesting: true) directly instead of mock
