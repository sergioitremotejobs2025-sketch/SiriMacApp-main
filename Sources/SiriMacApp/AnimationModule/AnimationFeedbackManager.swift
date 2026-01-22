import Foundation
import SwiftUI

// MARK: - Animation Feedback Manager

/// Manages animation user feedback collection and analysis
@MainActor
public class AnimationFeedbackManager: AnimationFeedbackManagerProtocol, ObservableObject {

    // MARK: - Properties

    @Published public private(set) var isInitialized: Bool = false
    
    private var feedbackHistory: [AnimationFeedback] = []

    // MARK: - Initialization

    public init() {
        // Initialize the manager
        Task {
            try? await initialize()
        }
    }

    // MARK: - Initialization

    public func initialize() async throws {
        // Set up any necessary initialization
        isInitialized = true
    }
    
    public func shutdown() async {
        // Clean up resources
        isInitialized = false
    }

    // MARK: - Feedback Management

    public func collectFeedback(_ feedback: AnimationFeedback) async {
        guard isInitialized else { return }

        // Add feedback to history
        feedbackHistory.append(feedback)
        
        // In a real implementation, you might want to persist this feedback
        // or send it to a remote service
    }

    public func getFeedbackHistory() async -> [AnimationFeedback] {
        return feedbackHistory
    }

    public func analyzeFeedback() async -> AnimationFeedbackAnalysis {
        guard isInitialized else {
            return AnimationFeedbackAnalysis(
                totalFeedback: 0,
                positiveCount: 0,
                negativeCount: 0,
                averageRating: 0.0,
                topIssues: [],
                recommendations: ["Manager not initialized"],
                timestamp: Date()
            )
        }

        let totalFeedback = feedbackHistory.count
        
        guard totalFeedback > 0 else {
            return AnimationFeedbackAnalysis(
                totalFeedback: 0,
                positiveCount: 0,
                negativeCount: 0,
                averageRating: 0.0,
                topIssues: [],
                recommendations: ["No feedback available"],
                timestamp: Date()
            )
        }

        let positiveCount = feedbackHistory.filter { $0.type == .positive }.count
        let negativeCount = feedbackHistory.filter { $0.type == .negative }.count
        
        // Calculate average rating (simplified - in real implementation you might have actual ratings)
        let averageRating = calculateAverageRating()

        return AnimationFeedbackAnalysis(
            totalFeedback: totalFeedback,
            positiveCount: positiveCount,
            negativeCount: negativeCount,
            averageRating: averageRating,
            topIssues: generateTopIssues(),
            recommendations: generateRecommendations(),
            timestamp: Date()
        )
    }

    // MARK: - Helper Methods

    /// Clears all feedback history
    public func clearFeedbackHistory() {
        feedbackHistory.removeAll()
    }

    /// Gets feedback by type
    public func getFeedbackByType(_ type: FeedbackType) -> [AnimationFeedback] {
        return feedbackHistory.filter { $0.type == type }
    }

    /// Gets recent feedback (last N items)
    public func getRecentFeedback(limit: Int = 10) -> [AnimationFeedback] {
        return Array(feedbackHistory.suffix(limit))
    }

    /// Calculates average rating from feedback
    private func calculateAverageRating() -> Double {
        // This is a simplified calculation
        // In a real implementation, you might have actual rating values
        
        let positiveWeight = 1.0
        let negativeWeight = 0.0
        let suggestionWeight = 0.5
        let bugWeight = 0.2
        
        var totalWeight = 0.0
        var count = 0
        
        for feedback in feedbackHistory {
            let weight: Double
            switch feedback.type {
            case .positive:
                weight = positiveWeight
            case .negative:
                weight = negativeWeight
            case .suggestion:
                weight = suggestionWeight
            case .bug:
                weight = bugWeight
            case .performanceIssue:
                weight = bugWeight // Use bug weight for performance issues
            case .accessibilityProblem:
                weight = bugWeight // Use bug weight for accessibility problems
            case .general:
                weight = suggestionWeight // Use suggestion weight for general feedback
            }
            
            totalWeight += weight
            count += 1
        }
        
        guard count > 0 else { return 0.0 }
        return totalWeight / Double(count)
    }
    
    private func generateTopIssues() -> [String] {
        // Generate top issues based on feedback
        let issues = feedbackHistory.compactMap { feedback -> String? in
            switch feedback.type {
            case .bug, .performanceIssue, .accessibilityProblem:
                return feedback.title
            default:
                return nil
            }
        }
        return Array(Set(issues)).prefix(5).map { $0 }
    }
    
    private func generateRecommendations() -> [String] {
        // Generate recommendations based on feedback analysis
        var recommendations: [String] = []
        
        let totalFeedback = feedbackHistory.count
        let positiveCount = feedbackHistory.filter { $0.type == .positive }.count
        let negativeCount = feedbackHistory.filter { $0.type == .negative }.count
        
        if totalFeedback > 0 {
            let positiveRatio = Double(positiveCount) / Double(totalFeedback)
            if positiveRatio < 0.7 {
                recommendations.append("Consider improving user experience based on feedback")
            }
            
            if negativeCount > positiveCount {
                recommendations.append("Address negative feedback to improve satisfaction")
            }
        }
        
        if recommendations.isEmpty {
            recommendations.append("Continue monitoring feedback trends")
        }
        
        return recommendations
    }
}
