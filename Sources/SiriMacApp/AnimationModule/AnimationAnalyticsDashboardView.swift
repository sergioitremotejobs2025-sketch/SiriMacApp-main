// Project 3 Task 3.0.5: Animation System User Analytics and Personalization
// Task 2.2.8: Enhanced Animation Analytics Dashboard with Swift Concurrency
// This file provides the analytics dashboard UI for users and developers.

import SwiftUI
import Charts

@MainActor
struct AnimationAnalyticsDashboardView: View {
    @StateObject private var analyticsManager = AnimationAnalyticsManager()
    @StateObject private var themeManager = AnimationThemeManager()
    @StateObject private var personalizationEngine: AnimationPersonalizationEngine
    @StateObject private var performanceMonitor: AnimationPerformanceMonitor
    @StateObject private var feedbackCollector: AnimationFeedbackCollector
    
    // Enhanced state management
    @State private var selectedTimeRange: AnalyticsTimeRange = .last24Hours
    @State private var isRealTimeMonitoringEnabled = false
    @State private var selectedMetrics: Set<AnalyticsMetricType> = [.frameRate, .cpuUsage, .memoryUsage]
    @State private var showingExportSheet = false
    @State private var showingImportSheet = false
    @State private var refreshInterval: TimeInterval = 5.0
    
    init() {
        let analytics = AnimationAnalyticsManager()
        let theme = AnimationThemeManager()
        let voiceOverManager = AnimationMockVoiceOverManager()
        let performance = AnimationPerformanceMonitor(voiceOverManager: voiceOverManager)
        let feedback = AnimationFeedbackCollector(voiceOverManager: voiceOverManager, performanceMonitor: performance)
        
        _analyticsManager = StateObject(wrappedValue: analytics)
        _themeManager = StateObject(wrappedValue: theme)
        _performanceMonitor = StateObject(wrappedValue: performance)
        _feedbackCollector = StateObject(wrappedValue: feedback)
        _personalizationEngine = StateObject(wrappedValue: AnimationPersonalizationEngine(analyticsManager: analytics, themeManager: theme))
    }
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    // Enhanced Header with Controls
                    DashboardHeaderCard(
                        selectedTimeRange: $selectedTimeRange,
                        isRealTimeMonitoringEnabled: $isRealTimeMonitoringEnabled,
                        selectedMetrics: $selectedMetrics,
                        refreshInterval: $refreshInterval,
                        onExport: { showingExportSheet = true },
                        onImport: { showingImportSheet = true }
                    )
                    
                    // Privacy Settings
                    PrivacySettingsCard(analyticsManager: analyticsManager)
                    
                    // Real-time Performance Monitoring
                    if isRealTimeMonitoringEnabled {
                        RealTimePerformanceCard(performanceMonitor: performanceMonitor)
                    }
                    
                    // Enhanced Usage Statistics
                    EnhancedUsageStatisticsCard(
                        analyticsManager: analyticsManager,
                        timeRange: selectedTimeRange
                    )
                    
                    // Theme Usage Chart
                    ThemeUsageChartCard(analyticsManager: analyticsManager, themeManager: themeManager)
                    
                    // Enhanced Performance Metrics
                    EnhancedPerformanceMetricsCard(
                        analyticsManager: analyticsManager,
                        performanceMonitor: performanceMonitor,
                        selectedMetrics: selectedMetrics
                    )
                    
                    // Feedback Analytics
                    FeedbackAnalyticsCard(feedbackCollector: feedbackCollector)
                    
                    // Trend Analysis
                    TrendAnalysisCard(analyticsManager: analyticsManager, timeRange: selectedTimeRange)
                    
                    // Personalization Recommendations
                    EnhancedRecommendationsCard(personalizationEngine: personalizationEngine)
                }
                .padding()
            }
            .navigationTitle("Animation Analytics Dashboard")
            .onAppear {
                personalizationEngine.generateRecommendations()
                startRealTimeMonitoring()
            }
            .onDisappear {
                stopRealTimeMonitoring()
            }
            .sheet(isPresented: $showingExportSheet) {
                ExportAnalyticsView(analyticsManager: analyticsManager)
            }
            .sheet(isPresented: $showingImportSheet) {
                ImportAnalyticsView(analyticsManager: analyticsManager)
            }
        }
    }
    
    // MARK: - Real-time Monitoring
    
    private func startRealTimeMonitoring() {
        guard isRealTimeMonitoringEnabled else { return }
        
        Task {
            do {
                try await performanceMonitor.startAdvancedMonitoring()
            } catch {
                print("Failed to start real-time monitoring: \(error)")
            }
        }
    }
    
    private func stopRealTimeMonitoring() {
        Task {
            await performanceMonitor.stopAdvancedMonitoring()
        }
    }
}

// MARK: - Supporting Types

enum AnalyticsTimeRange: CaseIterable {
    case lastHour
    case last24Hours
    case last7Days
    case last30Days
    case last90Days
    case allTime
    
    var displayName: String {
        switch self {
        case .lastHour: return "Last Hour"
        case .last24Hours: return "Last 24 Hours"
        case .last7Days: return "Last 7 Days"
        case .last30Days: return "Last 30 Days"
        case .last90Days: return "Last 90 Days"
        case .allTime: return "All Time"
        }
    }
    
    func startDate(from currentDate: Date) -> Date {
        let calendar = Calendar.current
        switch self {
        case .lastHour:
            return calendar.date(byAdding: .hour, value: -1, to: currentDate) ?? currentDate
        case .last24Hours:
            return calendar.date(byAdding: .day, value: -1, to: currentDate) ?? currentDate
        case .last7Days:
            return calendar.date(byAdding: .day, value: -7, to: currentDate) ?? currentDate
        case .last30Days:
            return calendar.date(byAdding: .day, value: -30, to: currentDate) ?? currentDate
        case .last90Days:
            return calendar.date(byAdding: .day, value: -90, to: currentDate) ?? currentDate
        case .allTime:
            return Date.distantPast
        }
    }
}

enum AnalyticsMetricType: CaseIterable {
    case frameRate
    case cpuUsage
    case memoryUsage
    case performanceScore
    case errorCount
    case animationDuration
    
    var displayName: String {
        switch self {
        case .frameRate: return "Frame Rate"
        case .cpuUsage: return "CPU Usage"
        case .memoryUsage: return "Memory Usage"
        case .performanceScore: return "Performance Score"
        case .errorCount: return "Error Count"
        case .animationDuration: return "Animation Duration"
        }
    }
    
    var icon: String {
        switch self {
        case .frameRate: return "speedometer"
        case .cpuUsage: return "cpu"
        case .memoryUsage: return "memorychip"
        case .performanceScore: return "chart.line.uptrend.xyaxis"
        case .errorCount: return "exclamationmark.triangle"
        case .animationDuration: return "clock"
        }
    }
}

struct MetricToggleButton: View {
    let metric: AnalyticsMetricType
    let isSelected: Bool
    let onToggle: (Bool) -> Void
    
    var body: some View {
        Button(action: {
            onToggle(!isSelected)
        }) {
            HStack(spacing: 6) {
                Image(systemName: metric.icon)
                    .font(.caption)
                Text(metric.displayName)
                    .font(.caption)
            }
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(isSelected ? Color.accentColor : Color(NSColor.controlBackgroundColor))
            .foregroundColor(isSelected ? .white : .primary)
            .cornerRadius(6)
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Enhanced Dashboard Components

struct DashboardHeaderCard: View {
    @Binding var selectedTimeRange: AnalyticsTimeRange
    @Binding var isRealTimeMonitoringEnabled: Bool
    @Binding var selectedMetrics: Set<AnalyticsMetricType>
    @Binding var refreshInterval: TimeInterval
    let onExport: () -> Void
    let onImport: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Dashboard Controls")
                .font(.headline)
                .fontWeight(.semibold)
            
            // Time Range Selection
            HStack {
                Text("Time Range:")
                Picker("Time Range", selection: $selectedTimeRange) {
                    ForEach(AnalyticsTimeRange.allCases, id: \.self) { range in
                        Text(range.displayName).tag(range)
                    }
                }
                .pickerStyle(.menu)
                
                Spacer()
                
                // Real-time Monitoring Toggle
                Toggle("Real-time Monitoring", isOn: $isRealTimeMonitoringEnabled)
                    .toggleStyle(.switch)
            }
            
            // Metrics Selection
            VStack(alignment: .leading, spacing: 8) {
                Text("Metrics to Display:")
                LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
                    ForEach(AnalyticsMetricType.allCases, id: \.self) { metric in
                        MetricToggleButton(
                            metric: metric,
                            isSelected: selectedMetrics.contains(metric),
                            onToggle: { isSelected in
                                if isSelected {
                                    selectedMetrics.insert(metric)
                                } else {
                                    selectedMetrics.remove(metric)
                                }
                            }
                        )
                    }
                }
            }
            
            // Refresh Interval
            HStack {
                Text("Refresh Interval:")
                Picker("Refresh Interval", selection: $refreshInterval) {
                    Text("1 second").tag(1.0)
                    Text("5 seconds").tag(5.0)
                    Text("10 seconds").tag(10.0)
                    Text("30 seconds").tag(30.0)
                }
                .pickerStyle(.menu)
                
                Spacer()
                
                // Export/Import Buttons
                HStack(spacing: 12) {
                    Button("Export Data") {
                        onExport()
                    }
                    .buttonStyle(.borderedProminent)
                    
                    Button("Import Data") {
                        onImport()
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(8)
    }
}

struct RealTimePerformanceCard: View {
    @ObservedObject var performanceMonitor: AnimationPerformanceMonitor
    @State private var currentMetrics: AnimationPerformanceMetrics?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Text("Real-time Performance")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                Spacer()
                
                // Live indicator
                HStack(spacing: 4) {
                    Circle()
                        .fill(Color.green)
                        .frame(width: 8, height: 8)
                    Text("LIVE")
                        .font(.caption)
                        .foregroundColor(.green)
                        .fontWeight(.semibold)
                }
            }
            
            if let metrics = currentMetrics {
                HStack {
                    RealTimeMetricItem(
                        title: "Frame Rate",
                        value: String(format: "%.1f FPS", metrics.frameRate),
                        color: metrics.frameRate >= 55.0 ? .green : .orange
                    )
                    
                    Spacer()
                    
                    RealTimeMetricItem(
                        title: "CPU Usage",
                        value: String(format: "%.1f%%", metrics.cpuUsage),
                        color: metrics.cpuUsage < 80.0 ? .green : .red
                    )
                    
                    Spacer()
                    
                    RealTimeMetricItem(
                        title: "Memory",
                        value: String(format: "%.1f MB", metrics.memoryUsage),
                        color: metrics.memoryUsage < 85.0 ? .green : .orange
                    )
                    
                    Spacer()
                    
                    RealTimeMetricItem(
                        title: "Performance Score",
                        value: String(format: "%.0f%%", metrics.performanceScore * 100),
                        color: metrics.performanceScore >= 0.7 ? .green : .red
                    )
                }
            } else {
                Text("Collecting performance data...")
                    .foregroundColor(.secondary)
                    .italic()
            }
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(8)
        .onAppear {
            startMetricsCollection()
        }
    }
    
    private func startMetricsCollection() {
        Task {
            while true {
                currentMetrics = performanceMonitor.getCurrentMetrics()
                try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
            }
        }
    }
}

struct RealTimeMetricItem: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
                .foregroundColor(color)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

struct EnhancedUsageStatisticsCard: View {
    @ObservedObject var analyticsManager: AnimationAnalyticsManager
    let timeRange: AnalyticsTimeRange
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Usage Statistics (\(timeRange.displayName))")
                .font(.headline)
                .fontWeight(.semibold)
            
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 16) {
                EnhancedStatItem(
                    title: "Total Sessions",
                    value: "\(filteredAnalyticsData.count)",
                    icon: "chart.bar.fill",
                    color: .blue
                )
                
                EnhancedStatItem(
                    title: "Active Days",
                    value: "\(uniqueDays)",
                    icon: "calendar",
                    color: .green
                )
                
                EnhancedStatItem(
                    title: "Avg. Duration",
                    value: String(format: "%.1fs", averageDuration),
                    icon: "clock.fill",
                    color: .orange
                )
                
                EnhancedStatItem(
                    title: "Total Themes Used",
                    value: "\(uniqueThemes)",
                    icon: "paintbrush.fill",
                    color: .purple
                )
            }
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(8)
    }
    
    private var filteredAnalyticsData: [AnimationAnalytics] {
        let now = Date()
        let startDate = timeRange.startDate(from: now)
        return analyticsManager.analyticsData.filter { $0.timestamp >= startDate }
    }
    
    private var uniqueDays: Int {
        let calendar = Calendar.current
        let uniqueDates = Set(filteredAnalyticsData.map { calendar.startOfDay(for: $0.timestamp) })
        return uniqueDates.count
    }
    
    private var averageDuration: Double {
        let durations = filteredAnalyticsData.map { $0.duration }
        return durations.isEmpty ? 0 : durations.reduce(0, +) / Double(durations.count)
    }
    
    private var uniqueThemes: Int {
        let themeIds = Set(filteredAnalyticsData.map { $0.themeId })
        return themeIds.count
    }
}

struct EnhancedStatItem: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(6)
    }
}

// MARK: - Enhanced Performance Metrics Card

struct EnhancedPerformanceMetricsCard: View {
    @ObservedObject var analyticsManager: AnimationAnalyticsManager
    @ObservedObject var performanceMonitor: AnimationPerformanceMonitor
    let selectedMetrics: Set<AnalyticsMetricType>
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Performance Metrics")
                .font(.headline)
                .fontWeight(.semibold)
            
            // Selected metrics display
            LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 2), spacing: 12) {
                ForEach(Array(selectedMetrics), id: \.self) { metric in
                    EnhancedMetricItem(
                        metric: metric,
                        value: getMetricValue(for: metric),
                        trend: getMetricTrend(for: metric)
                    )
                }
            }
            
            // Performance alerts
            if !performanceAlerts.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Performance Alerts")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    ForEach(performanceAlerts.prefix(3), id: \.self) { alert in
                        HStack {
                            Image(systemName: "exclamationmark.triangle.fill")
                                .foregroundColor(.orange)
                            Text(alert)
                                .font(.caption)
                            Spacer()
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color.orange.opacity(0.1))
                        .cornerRadius(4)
                    }
                }
            }
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(8)
    }
    
    private var performanceAlerts: [String] {
        // Get performance alerts from the monitor
        return [] // Placeholder - will be implemented with actual alerts
    }
    
    private func getMetricValue(for metric: AnalyticsMetricType) -> String {
        switch metric {
        case .frameRate:
            let avg = averageFrameRate
            return String(format: "%.1f FPS", avg)
        case .cpuUsage:
            let avg = averageCPUUsage
            return String(format: "%.1f%%", avg)
        case .memoryUsage:
            let avg = averageMemoryUsage
            return String(format: "%.1f MB", avg)
        case .performanceScore:
            let avg = averagePerformanceScore
            return String(format: "%.0f%%", avg * 100)
        case .errorCount:
            let count = totalErrorCount
            return "\(count)"
        case .animationDuration:
            let avg = averageAnimationDuration
            return String(format: "%.2fs", avg)
        }
    }
    
    private func getMetricTrend(for metric: AnalyticsMetricType) -> AnalyticsMetricTrend {
        // Placeholder - will be implemented with actual trend analysis
        return .stable
    }
    
    private var averageFrameRate: Double {
        let frameRates = analyticsManager.analyticsData.map { $0.performanceMetrics.frameRate }
        return frameRates.isEmpty ? 0 : frameRates.reduce(0, +) / Double(frameRates.count)
    }
    
    private var averageCPUUsage: Double {
        let cpuUsage = analyticsManager.analyticsData.map { $0.performanceMetrics.cpuUsage }
        return cpuUsage.isEmpty ? 0 : cpuUsage.reduce(0, +) / Double(cpuUsage.count)
    }
    
    private var averageMemoryUsage: Double {
        let memoryUsage = analyticsManager.analyticsData.map { $0.performanceMetrics.memoryUsage }
        return memoryUsage.isEmpty ? 0 : memoryUsage.reduce(0, +) / Double(memoryUsage.count)
    }
    
    private var averagePerformanceScore: Double {
        let scores = analyticsManager.analyticsData.map { $0.performanceMetrics.frameRate / 60.0 } // Use frame rate as proxy for performance
        return scores.isEmpty ? 0 : scores.reduce(0, +) / Double(scores.count)
    }
    
    private var totalErrorCount: Int {
        // Placeholder - will be implemented with actual error counting
        return 0
    }
    
    private var averageAnimationDuration: Double {
        let durations = analyticsManager.analyticsData.map { $0.duration }
        return durations.isEmpty ? 0 : durations.reduce(0, +) / Double(durations.count)
    }
}

enum AnalyticsMetricTrend {
    case improving
    case declining
    case stable
    
    var icon: String {
        switch self {
        case .improving: return "arrow.up.circle.fill"
        case .declining: return "arrow.down.circle.fill"
        case .stable: return "minus.circle.fill"
        }
    }
    
    var color: Color {
        switch self {
        case .improving: return .green
        case .declining: return .red
        case .stable: return .gray
        }
    }
}

struct EnhancedMetricItem: View {
    let metric: AnalyticsMetricType
    let value: String
    let trend: AnalyticsMetricTrend
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: metric.icon)
                    .foregroundColor(.accentColor)
                Text(metric.displayName)
                    .font(.subheadline)
                    .fontWeight(.medium)
                Spacer()
                Image(systemName: trend.icon)
                    .foregroundColor(trend.color)
            }
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(6)
    }
}

// MARK: - Feedback Analytics Card

struct FeedbackAnalyticsCard: View {
    @ObservedObject var feedbackCollector: AnimationFeedbackCollector
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Feedback Analytics")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack {
                FeedbackStatItem(
                    title: "Total Feedback",
                    value: "\(feedbackCollector.getFeedbackCount())",
                    icon: "message.fill",
                    color: .blue
                )
                
                Spacer()
                
                FeedbackStatItem(
                    title: "Response Rate",
                    value: String(format: "%.1f%%", responseRate),
                    icon: "arrow.up.right.circle.fill",
                    color: .green
                )
                
                Spacer()
                
                FeedbackStatItem(
                    title: "Avg. Response Time",
                    value: String(format: "%.1fh", averageResponseTime),
                    icon: "clock.fill",
                    color: .orange
                )
            }
            
            // Feedback type distribution
            if !feedbackTypeDistribution.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Feedback Types")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    ForEach(Array(feedbackTypeDistribution.enumerated().prefix(3)), id: \.offset) { index, item in
                        HStack {
                            Text(item.key.description)
                                .font(.caption)
                            Spacer()
                            Text("\(item.value)")
                                .font(.caption)
                                .fontWeight(.semibold)
                        }
                        .padding(.horizontal, 8)
                        .padding(.vertical, 4)
                        .background(Color(NSColor.controlBackgroundColor))
                        .cornerRadius(4)
                    }
                }
            }
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(8)
    }
    
    private var responseRate: Double {
        let allFeedback = feedbackCollector.getFeedbackHistory()
        let responses = feedbackCollector.getFeedbackResponses(for: UUID()) // Placeholder - need to get all responses
        
        guard !allFeedback.isEmpty else { return 0 }
        return Double(responses.count) / Double(allFeedback.count) * 100
    }
    
    private var averageResponseTime: Double {
        let responses = feedbackCollector.getFeedbackResponses(for: UUID()) // Placeholder - need to get all responses
        guard !responses.isEmpty else { return 0 }
        
        let totalTime = responses.reduce(into: 0.0) { total, response in
            total += response.timestamp.timeIntervalSince(Date().addingTimeInterval(-3600)) // Use current time as placeholder
        }
        return totalTime / Double(responses.count) / 3600 // Convert to hours
    }
    
    private var feedbackTypeDistribution: [(key: FeedbackType, value: Int)] {
        let allFeedback = feedbackCollector.getFeedbackHistory()
        let grouped = Dictionary(grouping: allFeedback, by: { $0.type })
        let distribution = grouped.mapValues { $0.count }
        
        return distribution.sorted { $0.value > $1.value }
    }
}

struct FeedbackStatItem: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Image(systemName: icon)
                .foregroundColor(color)
                .font(.title2)
            
            Text(value)
                .font(.title3)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

// MARK: - Trend Analysis Card

struct TrendAnalysisCard: View {
    @ObservedObject var analyticsManager: AnimationAnalyticsManager
    let timeRange: AnalyticsTimeRange
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Trend Analysis (\(timeRange.displayName))")
                .font(.headline)
                .fontWeight(.semibold)
            
            if #available(macOS 13.0, *) {
                Chart(trendData, id: \.date) { item in
                    LineMark(
                        x: .value("Date", item.date),
                        y: .value("Performance", item.performanceScore)
                    )
                    .foregroundStyle(.blue)
                    
                    AreaMark(
                        x: .value("Date", item.date),
                        y: .value("Performance", item.performanceScore)
                    )
                    .foregroundStyle(.blue.opacity(0.1))
                }
                .frame(height: 150)
            } else {
                // Fallback for older macOS versions
                VStack {
                    ForEach(trendData.prefix(5), id: \.date) { item in
                        HStack {
                            Text(item.date, style: .date)
                            Spacer()
                            Text(String(format: "%.2f", item.performanceScore))
                                .fontWeight(.semibold)
                        }
                    }
                }
            }
            
            // Trend summary
            HStack {
                TrendSummaryItem(
                    title: "Trend",
                    value: trendDirection.displayName,
                    color: trendDirection.color
                )
                
                Spacer()
                
                TrendSummaryItem(
                    title: "Change",
                    value: String(format: "%.1f%%", trendChange),
                    color: trendChange >= 0 ? .green : .red
                )
            }
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(8)
    }
    
    private var trendData: [AnalyticsTrendDataPoint] {
        let now = Date()
        let startDate = timeRange.startDate(from: now)
        let filteredData = analyticsManager.analyticsData.filter { $0.timestamp >= startDate }
        
        // Group by day and calculate average performance score
        let calendar = Calendar.current
        let grouped = Dictionary(grouping: filteredData) { data in
            calendar.startOfDay(for: data.timestamp)
        }
        
        var result: [AnalyticsTrendDataPoint] = []
        for (date, data) in grouped {
            let frameRates = data.map { $0.performanceMetrics.frameRate }
            let avgScore = frameRates.isEmpty ? 0 : frameRates.reduce(0, +) / Double(frameRates.count) / 60.0
            result.append(AnalyticsTrendDataPoint(date: date, performanceScore: avgScore))
        }
        
        return result.sorted { $0.date < $1.date }
    }
    
    private var trendDirection: AnalyticsTrendDirection {
        guard trendData.count >= 2 else { return .stable }
        
        let firstScore = trendData.first?.performanceScore ?? 0
        let lastScore = trendData.last?.performanceScore ?? 0
        let change = lastScore - firstScore
        
        if change > 0.05 {
            return .improving
        } else if change < -0.05 {
            return .declining
        } else {
            return .stable
        }
    }
    
    private var trendChange: Double {
        guard trendData.count >= 2 else { return 0 }
        
        let firstScore = trendData.first?.performanceScore ?? 0
        let lastScore = trendData.last?.performanceScore ?? 0
        
        guard firstScore > 0 else { return 0 }
        return ((lastScore - firstScore) / firstScore) * 100
    }
}

struct AnalyticsTrendDataPoint {
    let date: Date
    let performanceScore: Double
}

enum AnalyticsTrendDirection {
    case improving
    case declining
    case stable
    
    var displayName: String {
        switch self {
        case .improving: return "Improving"
        case .declining: return "Declining"
        case .stable: return "Stable"
        }
    }
    
    var color: Color {
        switch self {
        case .improving: return .green
        case .declining: return .red
        case .stable: return .gray
        }
    }
}

struct TrendSummaryItem: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(color)
        }
    }
}

// MARK: - Enhanced Recommendations Card

struct EnhancedRecommendationsCard: View {
    @ObservedObject var personalizationEngine: AnimationPersonalizationEngine
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Personalization Recommendations")
                .font(.headline)
                .fontWeight(.semibold)
            
            if personalizationEngine.recommendations.isEmpty {
                Text("No recommendations at this time.")
                    .foregroundColor(.secondary)
                    .italic()
            } else {
                ForEach(personalizationEngine.recommendations) { recommendation in
                    EnhancedRecommendationRow(recommendation: recommendation)
                }
            }
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(8)
    }
}

struct EnhancedRecommendationRow: View {
    let recommendation: PersonalizationRecommendation
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: iconName)
                    .foregroundColor(priorityColor)
                Text(recommendation.title)
                    .fontWeight(.semibold)
                Spacer()
                Button("Apply") {
                    recommendation.action()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
            
            Text(recommendation.description)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(6)
    }
    
    private var iconName: String {
        switch recommendation.type {
        case .themeSuggestion: return "paintbrush"
        case .performanceOptimization: return "speedometer"
        case .accessibilitySuggestion: return "accessibility"
        }
    }
    
    private var priorityColor: Color {
        switch recommendation.priority {
        case .low: return .green
        case .medium: return .orange
        case .high: return .red
        }
    }
}

// MARK: - Export/Import Views

struct ExportAnalyticsView: View {
    @ObservedObject var analyticsManager: AnimationAnalyticsManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Export Analytics Data")
                .font(.title2)
                .fontWeight(.bold)
            
            VStack(spacing: 16) {
                Button("Export as JSON") {
                    exportAsJSON()
                }
                .buttonStyle(.borderedProminent)
                
                Button("Export as CSV") {
                    exportAsCSV()
                }
                .buttonStyle(.bordered)
                
                Button("Export Performance Report") {
                    exportPerformanceReport()
                }
                .buttonStyle(.bordered)
            }
            
            Button("Cancel") {
                dismiss()
            }
            .buttonStyle(.bordered)
        }
        .padding()
        .frame(width: 300, height: 250)
    }
    
    private func exportAsJSON() {
        // Placeholder for JSON export functionality
        print("Exporting analytics data as JSON...")
    }
    
    private func exportAsCSV() {
        // Placeholder for CSV export functionality
        print("Exporting analytics data as CSV...")
    }
    
    private func exportPerformanceReport() {
        // Placeholder for performance report export
        print("Exporting performance report...")
    }
}

struct ImportAnalyticsView: View {
    @ObservedObject var analyticsManager: AnimationAnalyticsManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Import Analytics Data")
                .font(.title2)
                .fontWeight(.bold)
            
            VStack(spacing: 16) {
                Button("Select File") {
                    selectFile()
                }
                .buttonStyle(.borderedProminent)
                
                Text("Supported formats: JSON, CSV")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Button("Cancel") {
                dismiss()
            }
            .buttonStyle(.bordered)
        }
        .padding()
        .frame(width: 300, height: 200)
    }
    
    private func selectFile() {
        // Placeholder for file selection functionality
        print("Selecting file for import...")
    }
}

// MARK: - Mock VoiceOver Manager

class AnimationMockVoiceOverManager: VoiceOverManagerProtocol {
    // MARK: - Required Properties
    var currentFocus: AccessibilityElement?
    var isVoiceOverRunning: Bool = false
    var isVoiceOverEnabled: Bool = true
    var isReducedMotionEnabled: Bool = false
    var isFocusIndicatorVisible: Bool = false
    var focusIndicatorElement: String = ""
    
    // MARK: - New AccessibilityElement-based API
    func setAccessibilityLabel(_ label: String, for element: AccessibilityElement) {}
    func getAccessibilityLabel(for element: AccessibilityElement) -> String? { return nil }
    func updateAccessibilityLabel(_ label: String, for element: AccessibilityElement) {}
    
    func setAccessibilityHint(_ hint: String, for element: AccessibilityElement) {}
    func getAccessibilityHint(for element: AccessibilityElement) -> String? { return nil }
    
    func setAccessibilityTraits(_ traits: Set<AccessibilityTrait>, for element: AccessibilityElement) {}
    func getAccessibilityTraits(for element: AccessibilityElement) -> Set<AccessibilityTrait> { return [] }
    
    func setFocus(_ element: AccessibilityElement) {}
    func clearFocus() {}
    func setFocusOrder(_ elements: [AccessibilityElement]) {}
    func moveToNextFocus() {}
    func moveToPreviousFocus() {}
    
    func announce(_ message: String) {
        print("Mock VoiceOver: \(message)")
    }
    
    func updateDynamicContent(_ content: String, for element: AccessibilityElement) {}
    func makeInteractive(_ element: AccessibilityElement, withHint hint: String) {}
    
    // MARK: - Legacy API
    func setFocus(_ element: String) async {}
    func showFocusIndicator(for element: String) async {}
    func hideFocusIndicator() async {}
    func getLabel(for element: String) async -> String { return "" }
    func getHint(for element: String) async -> String { return "" }
    func getTraits(for element: String) async -> Set<String> { return [] }
    func getTabOrder() async -> [String] { return [] }
    func moveFocusToNext() async {}
    func moveFocusToPrevious() async {}
    func getAnnouncements() async -> [String] { return [] }
    func getAnnouncementCount() async -> Int { return 0 }
    func announceAnimationStart(_ animationType: String) async {}
    func announceAnimationComplete(_ animationType: String) async {}
    func announceAnimationDisabled() async {}
    func announceError(_ error: String) async {
        print("Mock VoiceOver Error: \(error)")
    }
    func announceSuccess(_ message: String) async {}
    func checkVoiceOverCompliance() async -> ComplianceReport {
        return ComplianceReport(isCompliant: true, score: 100, issues: [])
    }
    func validateCompliance(for view: any Sendable) async -> Bool { return true }
}

// MARK: - Existing Components (Updated)

struct PrivacySettingsCard: View {
    @ObservedObject var analyticsManager: AnimationAnalyticsManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Privacy Settings")
                .font(.headline)
                .fontWeight(.semibold)
            
            Toggle("Enable Analytics", isOn: $analyticsManager.privacySettings.isAnalyticsEnabled)
            Toggle("Enable Personalization", isOn: $analyticsManager.privacySettings.isPersonalizationEnabled)
            Toggle("Allow Anonymous Usage", isOn: $analyticsManager.privacySettings.allowAnonymousUsage)
            
            HStack {
                Text("Data Retention")
                Spacer()
                Picker("Days", selection: $analyticsManager.privacySettings.dataRetentionDays) {
                    Text("7 days").tag(7)
                    Text("30 days").tag(30)
                    Text("90 days").tag(90)
                }
                .pickerStyle(.menu)
            }
            
            Button("Clear All Data") {
                analyticsManager.updatePrivacySettings(AnalyticsPrivacySettings())
            }
            .foregroundColor(.red)
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(8)
    }
}

struct UsageStatisticsCard: View {
    @ObservedObject var analyticsManager: AnimationAnalyticsManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Usage Statistics")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack {
                StatItem(title: "Total Sessions", value: "\(analyticsManager.analyticsData.count)")
                Spacer()
                StatItem(title: "Active Days", value: "\(uniqueDays)")
                Spacer()
                StatItem(title: "Avg. Duration", value: String(format: "%.1fs", averageDuration))
            }
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(8)
    }
    
    private var uniqueDays: Int {
        let calendar = Calendar.current
        let uniqueDates = Set(analyticsManager.analyticsData.map { calendar.startOfDay(for: $0.timestamp) })
        return uniqueDates.count
    }
    
    private var averageDuration: Double {
        let durations = analyticsManager.analyticsData.map { $0.duration }
        return durations.isEmpty ? 0 : durations.reduce(0, +) / Double(durations.count)
    }
}

struct StatItem: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

struct ThemeUsageChartCard: View {
    @ObservedObject var analyticsManager: AnimationAnalyticsManager
    @ObservedObject var themeManager: AnimationThemeManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Theme Usage")
                .font(.headline)
                .fontWeight(.semibold)
            
            if #available(macOS 13.0, *) {
                Chart(themeUsageData, id: \.theme) { item in
                    BarMark(
                        x: .value("Theme", item.theme),
                        y: .value("Usage", item.count)
                    )
                    .foregroundStyle(by: .value("Theme", item.theme))
                }
                .frame(height: 200)
            } else {
                // Fallback for older macOS versions
                VStack {
                    ForEach(themeUsageData, id: \.theme) { item in
                        HStack {
                            Text(item.theme)
                            Spacer()
                            Text("\(item.count)")
                                .fontWeight(.semibold)
                        }
                    }
                }
            }
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(8)
    }
    
    private var themeUsageData: [ThemeUsageData] {
        let usage = analyticsManager.analyticsData
            .group(by: { $0.themeId })
            .mapValues { $0.count }
        
        return themeManager.availableThemes.map { theme in
            ThemeUsageData(theme: theme.name, count: usage[theme.id] ?? 0)
        }
    }
}

struct ThemeUsageData {
    let theme: String
    let count: Int
}

struct PerformanceMetricsCard: View {
    @ObservedObject var analyticsManager: AnimationAnalyticsManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Performance Metrics")
                .font(.headline)
                .fontWeight(.semibold)
            
            HStack {
                MetricItem(title: "Avg. Frame Rate", value: String(format: "%.1f FPS", averageFrameRate))
                Spacer()
                MetricItem(title: "Avg. CPU Usage", value: String(format: "%.1f%%", averageCPUUsage))
                Spacer()
                MetricItem(title: "Avg. Memory", value: String(format: "%.1f MB", averageMemoryUsage))
            }
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(8)
    }
    
    private var averageFrameRate: Double {
        let frameRates = analyticsManager.analyticsData.map { $0.performanceMetrics.frameRate }
        return frameRates.isEmpty ? 0 : frameRates.reduce(0, +) / Double(frameRates.count)
    }
    
    private var averageCPUUsage: Double {
        let cpuUsage = analyticsManager.analyticsData.map { $0.performanceMetrics.cpuUsage }
        return cpuUsage.isEmpty ? 0 : cpuUsage.reduce(0, +) / Double(cpuUsage.count)
    }
    
    private var averageMemoryUsage: Double {
        let memoryUsage = analyticsManager.analyticsData.map { $0.performanceMetrics.memoryUsage }
        return memoryUsage.isEmpty ? 0 : memoryUsage.reduce(0, +) / Double(memoryUsage.count)
    }
}

struct MetricItem: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack {
            Text(value)
                .font(.headline)
                .fontWeight(.semibold)
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

struct RecommendationsCard: View {
    @ObservedObject var personalizationEngine: AnimationPersonalizationEngine
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Personalization Recommendations")
                .font(.headline)
                .fontWeight(.semibold)
            
            if personalizationEngine.recommendations.isEmpty {
                Text("No recommendations at this time.")
                    .foregroundColor(.secondary)
                    .italic()
            } else {
                ForEach(personalizationEngine.recommendations) { recommendation in
                    RecommendationRow(recommendation: recommendation)
                }
            }
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(8)
    }
}

struct RecommendationRow: View {
    let recommendation: PersonalizationRecommendation
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: iconName)
                    .foregroundColor(priorityColor)
                Text(recommendation.title)
                    .fontWeight(.semibold)
                Spacer()
                Button("Apply") {
                    recommendation.action()
                }
                .buttonStyle(.borderedProminent)
                .controlSize(.small)
            }
            
            Text(recommendation.description)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(6)
    }
    
    private var iconName: String {
        switch recommendation.type {
        case .themeSuggestion: return "paintbrush"
        case .performanceOptimization: return "speedometer"
        case .accessibilitySuggestion: return "accessibility"
        }
    }
    
    private var priorityColor: Color {
        switch recommendation.priority {
        case .low: return .green
        case .medium: return .orange
        case .high: return .red
        }
    }
}

// MARK: - Extensions

extension Array {
    func group<Key: Hashable>(by keyPath: KeyPath<Element, Key>) -> [Key: [Element]] {
        return Dictionary(grouping: self, by: { $0[keyPath: keyPath] })
    }
}

// MARK: - Preview

struct AnimationAnalyticsDashboardView_Previews: PreviewProvider {
    static var previews: some View {
        AnimationAnalyticsDashboardView()
    }
} 