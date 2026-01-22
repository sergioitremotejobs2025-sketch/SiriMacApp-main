import Foundation
import SwiftUI

/// Manages the collapse/expand state of tasks with subtasks
/// Provides persistence, thread safety, and accessibility support
@MainActor
final class TaskCollapseManager: ObservableObject {
    static let shared = TaskCollapseManager()
    
    @Published private(set) var collapsedTaskIds: Set<String> = []
    
    private let storageKey = "task_collapse_states"
    private let queue = DispatchQueue(label: "com.sirimacapp.taskcollapse", qos: .userInitiated)
    
    private init() {
        loadCollapseStates()
    }
    
    // MARK: - Public Methods
    
    /// Checks if a task is currently collapsed
    /// - Parameter task: The task to check
    /// - Returns: True if the task is collapsed, false otherwise
    func isTaskCollapsed(_ task: UserTask) -> Bool {
        guard !task.id.isEmpty else { return false }
        guard TaskManager.shared.tasks.contains(where: { $0.id == task.id }) else { return false }
        return collapsedTaskIds.contains(task.id)
    }
    
    /// Toggles the collapse state of a task
    /// - Parameter task: The task to toggle
    func toggleTaskCollapse(_ task: UserTask) {
        guard !task.id.isEmpty else { return }
        guard TaskManager.shared.tasks.contains(where: { $0.id == task.id }) else { return }
        
        if collapsedTaskIds.contains(task.id) {
            collapsedTaskIds.remove(task.id)
        } else {
            collapsedTaskIds.insert(task.id)
        }
        
        saveCollapseStates()
    }
    
    /// Collapses a specific task
    /// - Parameter task: The task to collapse
    func collapseTask(_ task: UserTask) {
        guard !task.id.isEmpty else { return }
        collapsedTaskIds.insert(task.id)
        saveCollapseStates()
    }
    
    /// Expands a specific task
    /// - Parameter task: The task to expand
    func expandTask(_ task: UserTask) {
        guard !task.id.isEmpty else { return }
        collapsedTaskIds.remove(task.id)
        saveCollapseStates()
    }
    
    /// Determines if a collapse indicator should be shown for a task
    /// - Parameter task: The task to check
    /// - Returns: True if the task has subtasks and should show collapse indicator
    func shouldShowCollapseIndicator(for task: UserTask) -> Bool {
        guard !task.id.isEmpty else { return false }
        
        // Check if task has subtasks
        let subtasks = SubtaskManager.shared.getSubtasks(for: task)
        return !subtasks.isEmpty
    }
    
    /// Clears all collapse states, expanding all tasks
    func clearAllCollapseStates() {
        collapsedTaskIds.removeAll()
        saveCollapseStates()
    }
    
    /// Removes the collapse state for a specific task
    /// - Parameter task: The task to remove collapse state for
    func removeCollapseState(for task: UserTask) {
        guard !task.id.isEmpty else { return }
        collapsedTaskIds.remove(task.id)
        saveCollapseStates()
    }
    
    // MARK: - Accessibility Support
    
    /// Returns the accessibility label for the collapse button
    /// - Parameter task: The task to get label for
    /// - Returns: Descriptive accessibility label
    func collapseButtonAccessibilityLabel(for task: UserTask) -> String {
        guard !task.id.isEmpty else { return "" }
        
        let isCollapsed = isTaskCollapsed(task)
        let action = isCollapsed ? "Expand" : "Collapse"
        let subtaskCount = SubtaskManager.shared.getSubtasks(for: task).count
        
        if subtaskCount == 1 {
            return "\(action) 1 subtask"
        } else {
            return "\(action) \(subtaskCount) subtasks"
        }
    }
    
    /// Returns the accessibility hint for the collapse button
    /// - Parameter task: The task to get hint for
    /// - Returns: Helpful accessibility hint
    func collapseButtonAccessibilityHint(for task: UserTask) -> String {
        guard !task.id.isEmpty else { return "" }
        
        let isCollapsed = isTaskCollapsed(task)
        let action = isCollapsed ? "expand" : "collapse"
        return "Double tap to \(action) subtasks"
    }
    
    // MARK: - Private Methods
    
    private func saveCollapseStates() {
        let taskIds = Array(collapsedTaskIds)
        queue.async { [weak self] in
            guard let self = self else { return }
            
            do {
                let data = try JSONEncoder().encode(taskIds)
                UserDefaults.standard.set(data, forKey: self.storageKey)
            } catch {
                print("Failed to save collapse states: \(error)")
            }
        }
    }
    
    private func loadCollapseStates() {
        queue.async { [weak self] in
            guard let self = self else { return }
            
            do {
                if let data = UserDefaults.standard.data(forKey: self.storageKey) {
                    let taskIds = try JSONDecoder().decode([String].self, from: data)
                    
                    DispatchQueue.main.async {
                        self.collapsedTaskIds = Set(taskIds)
                    }
                }
            } catch {
                print("Failed to load collapse states: \(error)")
                DispatchQueue.main.async {
                    self.collapsedTaskIds = []
                }
            }
        }
    }
}

// MARK: - Extensions for SwiftUI Integration

extension TaskCollapseManager {
    /// Returns the appropriate icon name for the collapse button
    /// - Parameter task: The task to get icon for
    /// - Returns: SF Symbol name for the icon
    func collapseButtonIconName(for task: UserTask) -> String {
        guard !task.id.isEmpty else { return "chevron.down" }
        
        return isTaskCollapsed(task) ? "chevron.right" : "chevron.down"
    }
    
    /// Returns the appropriate color for the collapse button
    /// - Parameter task: The task to get color for
    /// - Returns: Color for the button
    func collapseButtonColor(for task: UserTask) -> Color {
        guard !task.id.isEmpty else { return .gray }
        
        return isTaskCollapsed(task) ? .blue : .gray
    }
} 