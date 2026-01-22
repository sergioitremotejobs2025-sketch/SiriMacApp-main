// Project 3 Task 3.0.5: Animation System User Analytics and Personalization
// This file defines the analytics data model and privacy controls.

import Foundation

/// Analytics data for animation system usage
struct AnimationAnalytics: Codable {
    let sessionId: String
    let timestamp: Date
    let themeId: String
    let animationType: String
    let duration: Double
    let performanceMetrics: PerformanceMetrics
    let accessibilitySettings: AccessibilitySettings
    let userActions: [UserAction]
    
    // MARK: - CI Pipeline Compatible Initializer
    
    init(timestamp: Date, eventType: String, userAgent: String, systemInfo: String, performanceMetrics: PerformanceMetrics, metadata: [String: String]) {
        self.sessionId = UUID().uuidString
        self.timestamp = timestamp
        self.themeId = metadata["themeId"] ?? "default"
        self.animationType = metadata["animationType"] ?? eventType
        self.duration = Double(metadata["duration"] ?? "0.0") ?? 0.0
        self.performanceMetrics = performanceMetrics
        self.accessibilitySettings = AccessibilitySettings(
            reducedMotion: Bool(metadata["reducedMotion"] ?? "false") ?? false,
            highContrast: Bool(metadata["highContrast"] ?? "false") ?? false,
            voiceOverEnabled: Bool(metadata["voiceOverEnabled"] ?? "false") ?? false
        )
        self.userActions = []
    }
    
    // MARK: - Legacy Initializer
    
    init(sessionId: String, timestamp: Date, themeId: String, animationType: String, duration: Double, performanceMetrics: PerformanceMetrics, accessibilitySettings: AccessibilitySettings, userActions: [UserAction]) {
        self.sessionId = sessionId
        self.timestamp = timestamp
        self.themeId = themeId
        self.animationType = animationType
        self.duration = duration
        self.performanceMetrics = performanceMetrics
        self.accessibilitySettings = accessibilitySettings
        self.userActions = userActions
    }
    
    struct PerformanceMetrics: Codable {
        let frameRate: Double
        let cpuUsage: Double
        let memoryUsage: Double
    }
    
    struct AccessibilitySettings: Codable {
        let reducedMotion: Bool
        let highContrast: Bool
        let voiceOverEnabled: Bool
    }
    
    struct UserAction: Codable {
        let action: String
        let timestamp: Date
        let context: String
    }
}

/// Privacy controls for analytics collection
struct AnalyticsPrivacySettings: Codable {
    var isAnalyticsEnabled: Bool = true
    var isPersonalizationEnabled: Bool = true
    var dataRetentionDays: Int = 30
    var allowAnonymousUsage: Bool = true
}

/// Analytics collection manager
@MainActor
final class AnimationAnalyticsManager: ObservableObject {
    @Published var privacySettings = AnalyticsPrivacySettings()
    @Published var analyticsData: [AnimationAnalytics] = []
    
    private let storageKey = "AnimationAnalytics"
    private let privacyKey = "AnalyticsPrivacySettings"
    
    init() {
        loadPrivacySettings()
        loadAnalyticsData()
    }
    
    func recordAnalytics(_ analytics: AnimationAnalytics) async {
        guard privacySettings.isAnalyticsEnabled else { return }
        
        analyticsData.append(analytics)
        await saveAnalyticsData()
        cleanupOldData()
    }
    
    // MARK: - CI Pipeline Analytics
    
    func recordPipelineExecution(success: Bool, duration: TimeInterval, stepResults: [String: Bool]) async {
        let pipelineAnalytics = AnimationAnalytics(
            timestamp: Date(),
            eventType: "pipeline_execution",
            userAgent: getUserAgent(),
            systemInfo: getSystemInfo(),
            performanceMetrics: AnimationAnalytics.PerformanceMetrics(
                frameRate: 60.0, // Default value for pipeline analytics
                cpuUsage: 0.0,
                memoryUsage: 0.0
            ),
            metadata: [
                "pipeline_success": String(success),
                "pipeline_duration": String(duration),
                "step_results": stepResults.mapValues { String($0) }.description
            ]
        )
        
        analyticsData.append(pipelineAnalytics)
        await saveAnalyticsData()
    }
    
    // MARK: - Helper Methods
    
    private func getUserAgent() -> String {
        return "AnimationSystem/1.0"
    }
    
    private func getSystemInfo() -> String {
        return "macOS \(ProcessInfo.processInfo.operatingSystemVersionString)"
    }
    
    private func saveAnalyticsData() async {
        if let data = try? JSONEncoder().encode(analyticsData) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
    
    func updatePrivacySettings(_ settings: AnalyticsPrivacySettings) {
        privacySettings = settings
        savePrivacySettings()
        
        if !settings.isAnalyticsEnabled {
            clearAnalyticsData()
        }
    }
    
    // MARK: - Private Methods
    
    private func loadPrivacySettings() {
        if let data = UserDefaults.standard.data(forKey: privacyKey),
           let settings = try? JSONDecoder().decode(AnalyticsPrivacySettings.self, from: data) {
            privacySettings = settings
        }
    }
    
    private func savePrivacySettings() {
        if let data = try? JSONEncoder().encode(privacySettings) {
            UserDefaults.standard.set(data, forKey: privacyKey)
        }
    }
    
    private func loadAnalyticsData() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let analytics = try? JSONDecoder().decode([AnimationAnalytics].self, from: data) {
            analyticsData = analytics
        }
    }
    
    private func clearAnalyticsData() {
        analyticsData.removeAll()
        UserDefaults.standard.removeObject(forKey: storageKey)
    }
    
    private func cleanupOldData() {
        let cutoffDate = Calendar.current.date(byAdding: .day, value: -privacySettings.dataRetentionDays, to: Date()) ?? Date()
        analyticsData.removeAll { $0.timestamp < cutoffDate }
        Task {
            await saveAnalyticsData()
        }
    }
} 