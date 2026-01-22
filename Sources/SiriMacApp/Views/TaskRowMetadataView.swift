import SwiftUI

/**
 * TaskRowMetadataView
 * 
 * A SwiftUI view component that displays task metadata in the second column of the task list.
 * Shows priority, creation date, completion status, and project information.
 * 
 * Features:
 * - Priority display with color coding
 * - Creation date formatting
 * - Completion status indicator
 * - Project assignment information
 * - Accessibility support
 * - Dynamic type scaling
 * - Responsive design
 */
struct TaskRowMetadataView: View {
    let task: UserTask
    let project: Project?
    @Environment(\.userFontSizeScale) var userFontSizeScale
    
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
        task.isCompleted ? "Completed" : "Pending"
    }
    
    private var statusColor: Color {
        task.isCompleted ? .green : .secondary
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            if let project = project {
                Text(project.name)
                    .font(.system(size: 13.75 * userFontSizeScale, weight: .medium))
                    .foregroundColor(.primary)
            } else {
                Text("No Project Assigned")
                    .italic()
                    .foregroundColor(.secondary)
            }
        }
        .accessibilityLabel(accessibilityDescription)
    }
    
    private var accessibilityDescription: String {
        var description = "Project: "
        if let project = project {
            description += project.name
        } else {
            description += "No project assigned"
        }
        return description
    }
}

// MARK: - Preview Provider

struct TaskRowMetadataView_Previews: PreviewProvider {
    static var previews: some View {
        Group {
            // High priority task with project
            TaskRowMetadataView(
                task: UserTask(
                    id: "preview-1",
                    title: "High Priority Task",
                    description: "Description",
                    priority: .high,
                    createdAt: Date(),
                    isCompleted: false
                ),
                project: Project(
                    id: "preview-project",
                    name: "Sample Project",
                    description: "Description",
                    taskIds: [],
                    isArchived: false,
                    createdAt: Date()
                )
            )
            .previewDisplayName("High Priority with Project")
            
            // Completed task without project
            TaskRowMetadataView(
                task: UserTask(
                    id: "preview-2",
                    title: "Completed Task",
                    description: "Description",
                    priority: .medium,
                    createdAt: Date().addingTimeInterval(-86400), // Yesterday
                    isCompleted: true
                ),
                project: nil
            )
            .previewDisplayName("Completed Task - No Project")
            
            // Low priority pending task
            TaskRowMetadataView(
                task: UserTask(
                    id: "preview-3",
                    title: "Low Priority Task",
                    description: "Description",
                    priority: .low,
                    createdAt: Date().addingTimeInterval(-172800), // 2 days ago
                    isCompleted: false
                ),
                project: Project(
                    id: "preview-project-2",
                    name: "Very Long Project Name That Might Truncate",
                    description: "Description",
                    taskIds: [],
                    isArchived: false,
                    createdAt: Date()
                )
            )
            .previewDisplayName("Low Priority with Long Project Name")
        }
        .padding()
        .frame(width: 200)
    }
}