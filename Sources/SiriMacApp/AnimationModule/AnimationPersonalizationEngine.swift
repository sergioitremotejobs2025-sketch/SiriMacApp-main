// Project 3 Task 3.0.5: Animation System User Analytics and Personalization
// This file implements adaptive logic for theme/preset suggestions based on user behavior.

import Foundation

/// Personalization engine that analyzes user behavior and provides recommendations
@MainActor
final class AnimationPersonalizationEngine: ObservableObject {
    @Published var recommendations: [PersonalizationRecommendation] = []
    
    private let analyticsManager: AnimationAnalyticsManager
    private let themeManager: AnimationThemeManager
    
    init(analyticsManager: AnimationAnalyticsManager, themeManager: AnimationThemeManager) {
        self.analyticsManager = analyticsManager
        self.themeManager = themeManager
    }
    
    func generateRecommendations() {
        guard analyticsManager.privacySettings.isPersonalizationEnabled else {
            recommendations = []
            return
        }
        
        var newRecommendations: [PersonalizationRecommendation] = []
        
        // Analyze theme usage patterns
        if let themeRecommendation = analyzeThemeUsage() {
            newRecommendations.append(themeRecommendation)
        }
        
        // Analyze performance patterns
        if let performanceRecommendation = analyzePerformance() {
            newRecommendations.append(performanceRecommendation)
        }
        
        // Analyze accessibility patterns
        if let accessibilityRecommendation = analyzeAccessibility() {
            newRecommendations.append(accessibilityRecommendation)
        }
        
        recommendations = newRecommendations
    }
    
    private func analyzeThemeUsage() -> PersonalizationRecommendation? {
        let themeUsage = analyticsManager.analyticsData
            .group(by: { $0.themeId })
            .mapValues { $0.count }
        
        guard let mostUsedTheme = themeUsage.max(by: { $0.value < $1.value }) else {
            return nil
        }
        
        let currentTheme = themeManager.selectedTheme
        if mostUsedTheme.key != currentTheme.id {
            let recommendedTheme = themeManager.availableThemes.first { $0.id == mostUsedTheme.key }
            if let theme = recommendedTheme {
                return PersonalizationRecommendation(
                    type: .themeSuggestion,
                    title: "Try \(theme.name) Theme",
                    description: "You've used this theme most frequently in the past.",
                    priority: .medium,
                    action: { [weak self] in
                        Task {
                            await self?.themeManager.selectTheme(theme)
                        }
                    }
                )
            }
        }
        
        return nil
    }
    
    private func analyzePerformance() -> PersonalizationRecommendation? {
        let recentAnalytics = analyticsManager.analyticsData
            .filter { $0.timestamp > Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date() }
        
        let averageFrameRate = recentAnalytics.map { $0.performanceMetrics.frameRate }.reduce(0, +) / Double(max(recentAnalytics.count, 1))
        
        if averageFrameRate < 30 {
            return PersonalizationRecommendation(
                type: .performanceOptimization,
                title: "Performance Optimization",
                description: "Consider using the Minimal theme for better performance.",
                priority: .high,
                action: { [weak self] in
                    Task {
                        if let minimalTheme = self?.themeManager.availableThemes.first(where: { $0.minimal }) {
                            await self?.themeManager.selectTheme(minimalTheme)
                        }
                    }
                }
            )
        }
        
        return nil
    }
    
    private func analyzeAccessibility() -> PersonalizationRecommendation? {
        let recentAnalytics = analyticsManager.analyticsData
            .filter { $0.timestamp > Calendar.current.date(byAdding: .day, value: -7, to: Date()) ?? Date() }
        
        let reducedMotionCount = recentAnalytics.filter { $0.accessibilitySettings.reducedMotion }.count
        let totalCount = recentAnalytics.count
        
        if totalCount > 0 && Double(reducedMotionCount) / Double(totalCount) > 0.7 {
            return PersonalizationRecommendation(
                type: .accessibilitySuggestion,
                title: "Accessibility Enhancement",
                description: "Consider enabling reduced motion for a more comfortable experience.",
                priority: .medium,
                action: {
                    // This would typically update system accessibility settings
                    print("Suggestion: Enable reduced motion")
                }
            )
        }
        
        return nil
    }
}

/// Represents a personalization recommendation
struct PersonalizationRecommendation: Identifiable {
    let id = UUID()
    let type: RecommendationType
    let title: String
    let description: String
    let priority: Priority
    let action: () -> Void
    
    enum RecommendationType {
        case themeSuggestion, performanceOptimization, accessibilitySuggestion
    }
    
    enum Priority {
        case low, medium, high
    }
}

// MARK: - Extensions

extension Array {
    func group<T: Hashable>(by keyPath: (Element) -> T) -> [T: [Element]] {
        return Dictionary(grouping: self, by: keyPath)
    }
} 