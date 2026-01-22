import Foundation

// MARK: - AI Function Types

/// Enumeration of available AI functions in the application
public enum AIFunction: String, CaseIterable {
    case advancedSummarization = "Advanced Summarization"
    case suggestions = "Task Suggestions"
    case smartTask = "Smart Task"
    case categorizeTask = "Categorize Task"
    case suggestReminder = "Smart Reminder"
    case generateTitle = "Generate Task Title"
    
    /// Icon name for the AI function
    public var icon: String {
        switch self {
        case .advancedSummarization: return "chart.bar.doc.horizontal"
        case .suggestions: return "lightbulb"
        case .smartTask: return "brain.head.profile"
        case .categorizeTask: return "tag"
        case .suggestReminder: return "clock"
        case .generateTitle: return "textformat"
        }
    }
    
    /// Description of what the AI function does
    public var description: String {
        switch self {
        case .advancedSummarization: return "Compare different summarization methods with metrics"
        case .suggestions: return "Get AI-powered task suggestions"
        case .smartTask: return "Create a task with AI-determined priority"
        case .categorizeTask: return "Suggest a category for a task"
        case .suggestReminder: return "Suggest reminder time based on content"
        case .generateTitle: return "Generate concise task title from description"
        }
    }
} 