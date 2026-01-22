import SwiftUI

/**
 * TaskRowThirdColumnView
 * 
 * A SwiftUI view component that displays additional task information in the third column.
 * This column is independent from the existing two columns and can display custom content.
 * 
 * Features:
 * - Independent from first and second columns
 * - Displays additional task metadata
 * - Accessibility support
 * - Dynamic type scaling
 * - Clean and maintainable design
 */
struct TaskRowThirdColumnView: View {
    let task: UserTask
    @Environment(\.userFontSizeScale) var userFontSizeScale
    @EnvironmentObject var taskManager: TaskManager
    
    private var dateFormatter: DateFormatter {
        let formatter = DateFormatter()
        formatter.dateStyle = .short
        formatter.timeStyle = .none
        return formatter
    }
    
    private var priorityColor: Color {
        switch task.priority {
        case .low:
            return .blue
        case .medium:
            return .orange
        case .high:
            return .red
        }
    }
    
    private var statusText: String {
        task.isCompleted ? "✓ Complete" : "⧖ Pending"
    }
    
    private var statusColor: Color {
        task.isCompleted ? .green : .orange
    }
    
    private var statusButtonText: String {
        task.isCompleted ? "Mark Pending" : "Mark Complete"
    }
    
    private var statusButtonIcon: String {
        task.isCompleted ? "arrow.counterclockwise" : "checkmark.circle"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Priority indicator
            HStack(spacing: 4) {
                Circle()
                    .fill(priorityColor)
                    .frame(width: 10, height: 10)
                Text(task.priority.displayName)
                    .font(.system(size: 12.5 * userFontSizeScale, weight: .medium))
                    .foregroundColor(priorityColor)
            }
            
            // Status indicator - now clickable to change status
            Button(action: {
                taskManager.toggleTaskCompletion(task)
            }) {
                HStack(spacing: 4) {
                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                        .font(.system(size: 12 * userFontSizeScale))
                        .foregroundColor(statusColor)
                    Text(statusText)
                        .font(.system(size: 12.5 * userFontSizeScale, weight: .semibold))
                        .foregroundColor(statusColor)
                }
            }
            .buttonStyle(PlainButtonStyle())
            .padding(.vertical, 4)
            .padding(.horizontal, 6)
            .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
            .cornerRadius(6)
            .accessibilityIdentifier("TaskStatusToggleButton")
            .accessibilityLabel(statusButtonText)
            .accessibilityHint("Tap to change task status from \(task.isCompleted ? "Complete" : "Pending") to \(task.isCompleted ? "Pending" : "Complete")")
            
            // Explicit status change button with compact design
            Button(action: {
                taskManager.toggleTaskCompletion(task)
            }) {
                HStack(spacing: 3) {
                    Image(systemName: statusButtonIcon)
                        .font(.system(size: 10 * userFontSizeScale))
                    Text(statusButtonText)
                        .font(.system(size: 10.5 * userFontSizeScale, weight: .medium))
                }
                .foregroundColor(statusColor)
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.bordered)
            .controlSize(.mini)
            .accessibilityIdentifier("ChangeStatusButton")
            .accessibilityLabel(statusButtonText)
            
            // Creation date
            Text(dateFormatter.string(from: task.createdAt))
                .font(.system(size: 11.25 * userFontSizeScale, weight: .regular))
                .foregroundColor(.secondary)
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
        .accessibilityLabel(accessibilityDescription)
    }
    
    private var accessibilityDescription: String {
        var description = "Priority: \(task.priority.displayName). "
        description += "Status: \(statusText). "
        description += "Created: \(dateFormatter.string(from: task.createdAt))"
        return description
    }
}

// MARK: - Preview Provider

struct TaskRowThirdColumnView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // High priority incomplete task
            TaskRowThirdColumnView(
                task: UserTask(
                    id: "preview-1",
                    title: "High Priority Task",
                    description: "Description",
                    priority: .high,
                    createdAt: Date(),
                    isCompleted: false
                )
            )
            .environmentObject(TaskManager.shared)
            .previewDisplayName("High Priority - Pending")
            
            // Medium priority completed task
            TaskRowThirdColumnView(
                task: UserTask(
                    id: "preview-2",
                    title: "Completed Task",
                    description: "Description",
                    priority: .medium,
                    createdAt: Date().addingTimeInterval(-86400),
                    isCompleted: true
                )
            )
            .environmentObject(TaskManager.shared)
            .previewDisplayName("Medium Priority - Completed")
            
            // Low priority task
            TaskRowThirdColumnView(
                task: UserTask(
                    id: "preview-3",
                    title: "Low Priority Task",
                    description: "Description",
                    priority: .low,
                    createdAt: Date().addingTimeInterval(-172800),
                    isCompleted: false
                )
            )
            .environmentObject(TaskManager.shared)
            .previewDisplayName("Low Priority - Pending")
        }
        .padding()
        .frame(width: 180)
    }
}

