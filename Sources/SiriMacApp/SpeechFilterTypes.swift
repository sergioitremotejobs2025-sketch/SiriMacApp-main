import Foundation

// MARK: - Speech Filter Types

enum SpeechCompletionFilter: String, CaseIterable, Codable {
    case pending = "pending"
    case completed = "completed"
    
    var displayName: String {
        switch self {
        case .pending:
            return "Pending"
        case .completed:
            return "Completed"
        }
    }
}

enum SpeechDateFilter: String, CaseIterable, Codable {
    case all = "all"
    case today = "today"
    case tomorrow = "tomorrow"
    case thisWeek = "thisWeek"
    case overdue = "overdue"
    
    var displayName: String {
        switch self {
        case .all:
            return "All Dates"
        case .today:
            return "Today"
        case .tomorrow:
            return "Tomorrow"
        case .thisWeek:
            return "This Week"
        case .overdue:
            return "Overdue"
        }
    }
}

struct SpeechFilters: Codable, Equatable {
    var priorityFilter: Set<TaskPriority> = []
    var projectFilter: Set<String> = []
    var completionFilter: Set<SpeechCompletionFilter> = []
    var dateFilter: SpeechDateFilter = .all
    var isEnabled: Bool = true
    
    var isEmpty: Bool {
        return priorityFilter.isEmpty && 
               projectFilter.isEmpty && 
               completionFilter.isEmpty && 
               dateFilter == .all
    }
    
    var summary: String {
        guard isEnabled else {
            return "Filters disabled"
        }
        
        guard !isEmpty else {
            return "All tasks"
        }
        
        var parts: [String] = []
        
        if !priorityFilter.isEmpty {
            let priorities = priorityFilter.map { $0.displayName }.sorted().joined(separator: ", ")
            parts.append("Priority: \(priorities)")
        }
        
        if !projectFilter.isEmpty {
            let projects = projectFilter.sorted().joined(separator: ", ")
            parts.append("Projects: \(projects)")
        }
        
        if !completionFilter.isEmpty {
            let completions = completionFilter.map { $0.displayName }.sorted().joined(separator: ", ")
            parts.append("Status: \(completions)")
        }
        
        if dateFilter != .all {
            parts.append("Date: \(dateFilter.displayName)")
        }
        
        return parts.joined(separator: " | ")
    }
}

 