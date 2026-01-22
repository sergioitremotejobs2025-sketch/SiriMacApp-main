import Foundation
import SwiftUI

final class SpeechFilterManager: ObservableObject {
    @Published var filters: SpeechFilters {
        didSet {
            saveFilters()
        }
    }
    
    private let userDefaults = UserDefaults.standard
    private let filtersKey = "SpeechFilters"
    
    init() {
        self.filters = SpeechFilterManager.loadFilters()
    }
    
    @MainActor
    func applyFilters(to tasks: [UserTask]) -> [UserTask] {
        // Check if speech is enabled in SpeechSettingsManager
        let speechEnabled = SpeechSettingsManager.shared.isEnabled
        guard speechEnabled else {
            return tasks
        }
        
        var filteredTasks: [UserTask] = []
        for task in tasks {
            // Priority filter
            if !filters.priorityFilter.isEmpty {
                guard filters.priorityFilter.contains(task.priority) else {
                    continue
                }
            }
            // Project filter
            if !filters.projectFilter.isEmpty {
                let projectManager = ProjectManager.shared
                guard let project = projectManager.getProjectForTask(task),
                      filters.projectFilter.contains(project.name) else {
                    continue
                }
            }
            // Completion filter
            if !filters.completionFilter.isEmpty {
                let taskStatus: SpeechCompletionFilter = task.isCompleted ? .completed : .pending
                guard filters.completionFilter.contains(taskStatus) else {
                    continue
                }
            }
            // Date filter - since UserTask doesn't have dueDate, we'll filter by creation date
            if filters.dateFilter != .all {
                let calendar = Calendar.current
                let today = Date()
                let taskDate = task.createdAt
                
                switch filters.dateFilter {
                case .today:
                    guard calendar.isDate(taskDate, inSameDayAs: today) else { continue }
                case .tomorrow:
                    let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!
                    guard calendar.isDate(taskDate, inSameDayAs: tomorrow) else { continue }
                case .thisWeek:
                    let weekOfYear = calendar.component(.weekOfYear, from: today)
                    let taskWeekOfYear = calendar.component(.weekOfYear, from: taskDate)
                    guard weekOfYear == taskWeekOfYear else { continue }
                case .overdue:
                    // Since there's no due date, we'll consider tasks created more than 7 days ago as "overdue"
                    let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: today)!
                    guard taskDate < sevenDaysAgo && !task.isCompleted else { continue }
                case .all:
                    break
                }
            }
            filteredTasks.append(task)
        }
        return filteredTasks
    }
    
    func resetToDefaults() {
        filters = SpeechFilters()
    }
    
    func validateFilters() -> Bool {
        // Validate priority filters
        for priority in filters.priorityFilter {
            guard TaskPriority.allCases.contains(priority) else {
                return false
            }
        }
        
        // Validate completion filters
        for completion in filters.completionFilter {
            guard SpeechCompletionFilter.allCases.contains(completion) else {
                return false
            }
        }
        
        // Validate date filter
        guard SpeechDateFilter.allCases.contains(filters.dateFilter) else {
            return false
        }
        
        return true
    }
    
    func getFilterSummary() -> String {
        return filters.summary
    }
    
    func addProjectFilter(_ project: String) {
        guard !project.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return
        }
        filters.projectFilter.insert(project.trimmingCharacters(in: .whitespacesAndNewlines))
    }
    
    func removeProjectFilter(_ project: String) {
        filters.projectFilter.remove(project)
    }
    
    func togglePriorityFilter(_ priority: TaskPriority) {
        if filters.priorityFilter.contains(priority) {
            filters.priorityFilter.remove(priority)
        } else {
            filters.priorityFilter.insert(priority)
        }
    }
    
    func toggleCompletionFilter(_ completion: SpeechCompletionFilter) {
        if filters.completionFilter.contains(completion) {
            filters.completionFilter.remove(completion)
        } else {
            filters.completionFilter.insert(completion)
        }
    }
    
    // MARK: - Persistence
    
    private func saveFilters() {
        do {
            let data = try JSONEncoder().encode(filters)
            userDefaults.set(data, forKey: filtersKey)
        } catch {
            print("Failed to save speech filters: \(error)")
        }
    }
    
    private static func loadFilters() -> SpeechFilters {
        guard let data = UserDefaults.standard.data(forKey: "SpeechFilters") else {
            return SpeechFilters()
        }
        
        do {
            let filters = try JSONDecoder().decode(SpeechFilters.self, from: data)
            return filters
        } catch {
            print("Failed to load speech filters: \(error)")
            return SpeechFilters()
        }
    }
} 