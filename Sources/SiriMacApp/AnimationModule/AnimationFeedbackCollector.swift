// Subtask 3.7: Animation Feedback Collection System
import Foundation
import SwiftUI

// MARK: - Animation Feedback Collector

/// Collects and manages user feedback for animations
@MainActor
public class AnimationFeedbackCollector: ObservableObject {
    
    // MARK: - Properties
    
    @Published public private(set) var feedbackHistory: [AnimationFeedback] = []
    @Published public private(set) var isCollecting = false
    
    // MARK: - UI State Properties
    
    @Published public var analyticsEnabled: Bool = true
    @Published public var submissionError: String? = nil
    @Published public var isSubmittingFeedback: Bool = false
    
    private let voiceOverManager: any VoiceOverManagerProtocol
    private let performanceMonitor: AnimationPerformanceMonitor
    private let maxHistorySize = 1000
    
    // MARK: - Initialization
    
    init(voiceOverManager: any VoiceOverManagerProtocol, performanceMonitor: AnimationPerformanceMonitor) {
        self.voiceOverManager = voiceOverManager
        self.performanceMonitor = performanceMonitor
    }
    
    // MARK: - Public Methods
    
    /// Submits feedback from a user
    public func submitFeedback(
        type: FeedbackType,
        severity: FeedbackSeverity,
        title: String,
        description: String,
        rating: Int = 3,
        comment: String = "",
        isAnonymous: Bool = true
    ) async -> Bool {
        guard !title.isEmpty else { return false }
        
        isSubmittingFeedback = true
        submissionError = nil
        
        defer { 
            isSubmittingFeedback = false 
        }
        
        let feedback = AnimationFeedback(
            type: type,
            rating: max(1, min(5, rating)),
            comment: comment,
            severity: severity,
            title: title,
            description: description,
            isAnonymous: isAnonymous
        )
        
        // Add to history
        addFeedbackToHistory(feedback)
        
        // Announce to VoiceOver if enabled
        if voiceOverManager.isVoiceOverEnabled {
            voiceOverManager.announce("Feedback submitted: \(title)")
        }
        
        // Log performance impact
        logPerformanceImpact()
        
        return true
    }
    
    /// Gets feedback history
    public func getFeedbackHistory() -> [AnimationFeedback] {
        return feedbackHistory
    }
    
    /// Gets feedback by type
    public func getFeedbackByType(_ type: FeedbackType) -> [AnimationFeedback] {
        return feedbackHistory.filter { $0.type == type }
    }
    
    /// Gets recent feedback (last N items)
    public func getRecentFeedback(limit: Int = 10) -> [AnimationFeedback] {
        return Array(feedbackHistory.suffix(limit))
    }
    
    /// Analyzes feedback patterns
    func analyzeFeedback() -> FeedbackAnalytics {
        let totalSubmissions = feedbackHistory.count
        let submissionsByType = Dictionary(grouping: feedbackHistory, by: { $0.type })
            .mapValues { $0.count }
        let submissionsBySeverity = Dictionary(grouping: feedbackHistory, by: { $0.severity })
            .mapValues { $0.count }
        
        let totalRating = feedbackHistory.reduce(0) { $0 + $1.rating }
        let averageRating = totalSubmissions > 0 ? Double(totalRating) / Double(totalSubmissions) : 0.0
        
        // Calculate performance score based on ratings and severity
        let performanceScore = calculatePerformanceScore()
        
        // Calculate common issues based on feedback descriptions
        let commonIssues = calculateCommonIssues()
        
        return FeedbackAnalytics(
            totalSubmissions: totalSubmissions,
            submissionsByType: submissionsByType,
            submissionsBySeverity: submissionsBySeverity,
            averageRating: averageRating,
            averagePerformanceScore: performanceScore,
            commonIssues: commonIssues
        )
    }
    
    /// Calculates overall performance score based on feedback
    private func calculatePerformanceScore() -> Double {
        guard !feedbackHistory.isEmpty else { return 0.0 }
        
        let totalScore = feedbackHistory.reduce(0.0) { score, feedback in
            let ratingScore = Double(feedback.rating) * 0.6 // 60% weight for rating
            let severityScore = severityToScore(feedback.severity) * 0.4 // 40% weight for severity
            return score + ratingScore + severityScore
        }
        
        return totalScore / Double(feedbackHistory.count)
    }
    
    /// Converts severity to numerical score
    private func severityToScore(_ severity: FeedbackSeverity) -> Double {
        switch severity {
        case .low: return 1.0
        case .medium: return 2.0
        case .high: return 3.0
        case .critical: return 4.0
        }
    }
    
    /// Calculates common issues from feedback descriptions
    private func calculateCommonIssues() -> [String: Int] {
        var issueCounts: [String: Int] = [:]
        
        for feedback in feedbackHistory {
            let words = feedback.description.lowercased().components(separatedBy: .whitespacesAndNewlines)
            for word in words {
                if word.count > 3 { // Only count meaningful words
                    issueCounts[word, default: 0] += 1
                }
            }
        }
        
        // Return top 10 most common issues
        let topIssues = Array(issueCounts.sorted { $0.value > $1.value }.prefix(10))
        return Dictionary(uniqueKeysWithValues: topIssues)
    }
    
    /// Gets total feedback count
    public func getFeedbackCount() -> Int {
        return feedbackHistory.count
    }
    
    /// Gets feedback responses for a specific feedback ID
    public func getFeedbackResponses(for feedbackId: UUID) -> [AnimationFeedback] {
        // For now, return empty array - in real implementation this would return actual responses
        return []
    }
    
    // MARK: - Private Methods
    
    private func addFeedbackToHistory(_ feedback: AnimationFeedback) {
        feedbackHistory.append(feedback)
        
        // Maintain history size limit
        if feedbackHistory.count > maxHistorySize {
            feedbackHistory.removeFirst(feedbackHistory.count - maxHistorySize)
        }
    }
    
    private func logPerformanceImpact() {
        let metrics = performanceMonitor.getCurrentMetrics()
        // Log performance impact of feedback collection
        if let metrics = metrics {
            print("Feedback collection performance impact: \(metrics)")
        } else {
            print("Feedback collection performance impact: No metrics available")
        }
    }
}

// MARK: - Feedback Analytics

struct FeedbackAnalytics: Codable {
    let totalSubmissions: Int
    let submissionsByType: [FeedbackType: Int]
    let submissionsBySeverity: [FeedbackSeverity: Int]
    let averageRating: Double
    let averagePerformanceScore: Double
    let commonIssues: [String: Int]
} 