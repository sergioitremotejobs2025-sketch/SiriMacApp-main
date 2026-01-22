import SwiftUI

/**
 * TwoColumnTaskListSection (Now Three Columns)
 * 
 * A SwiftUI view component that displays tasks in a three-column layout.
 * First column contains the existing task interface, second column shows project info,
 * third column displays priority and status.
 * 
 * Features:
 * - Three-column responsive layout
 * - Existing task functionality preserved
 * - Project metadata display in second column
 * - Priority/status display in third column
 * - Accessibility support
 * - Dynamic type scaling
 * - Clean and maintainable code
 */
struct TwoColumnTaskListSection: View {
    let tasks: [UserTask]
    let project: Project?
    @Binding var editingTaskId: String?
    @Binding var editedTaskName: String
    @Binding var taskNameError: String?
    let onEditTapped: (UserTask) -> Void
    let onEditFinished: () -> Void
    let onCommitEdit: (UserTask, String) -> Bool
    let onDelete: (IndexSet) -> Void
    let onMove: ((IndexSet, Int) -> Void)?
    
    @EnvironmentObject var projectManager: ProjectManager
    @Environment(\.userFontSizeScale) var userFontSizeScale
    
    var body: some View {
        List {
            ForEach(tasks) { task in
                TwoColumnTaskRow(
                    task: task,
                    project: projectForTask(task),
                    isEditing: editingTaskId == task.id,
                    editedTaskName: editingTaskId == task.id ? $editedTaskName : .constant(""),
                    taskNameError: editingTaskId == task.id ? $taskNameError : .constant(nil),
                    onEditTapped: { onEditTapped(task) },
                    onEditFinished: onEditFinished,
                    onCommitEdit: { newName in onCommitEdit(task, newName) }
                )
            }
            .onDelete(perform: onDelete)
            .onMove(perform: onMove ?? { _, _ in })
        }
        .accessibilityIdentifier("TaskList")
        .accessibilityLabel("Two-column task list")
    }
    
    private func projectForTask(_ task: UserTask) -> Project? {
        return project ?? projectManager.getProjectForTask(task)
    }
}

/**
 * TwoColumnTaskRow (Now Three Columns)
 * 
 * Individual task row component that displays:
 * - First column: Task interface (completion, expand/collapse, title, subtasks)
 * - Second column: Project metadata
 * - Third column: Priority, status, and creation date
 * Layout is responsive and maintains independent column widths.
 */
private struct TwoColumnTaskRow: View {
    let task: UserTask
    let project: Project?
    let isEditing: Bool
    @Binding var editedTaskName: String
    @Binding var taskNameError: String?
    let onEditTapped: () -> Void
    let onEditFinished: () -> Void
    let onCommitEdit: (String) -> Bool
    
    @EnvironmentObject var taskManager: TaskManager
    @EnvironmentObject var projectManager: ProjectManager
    @EnvironmentObject var subtaskManager: SubtaskManager
    @EnvironmentObject var taskCollapseManager: TaskCollapseManager
    @Environment(\.userFontSizeScale) var userFontSizeScale
    @State private var newSubtaskTitle = ""
    @State private var subtaskEditTitle: String = ""
    @State private var editingSubtaskId: String? = nil
    @State private var showingNestedSubtaskCreation = false
    @State private var selectedSubtaskForNesting: Subtask? = nil
    @State private var newNestedSubtaskTitle = ""
    @State private var showingTaskDetail = false
    
    private var subtasks: [Subtask] {
        subtaskManager.getSubtasks(for: task)
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 16) {
            // First Column - Existing Task Interface
            VStack(alignment: .leading, spacing: taskCollapseManager.isTaskCollapsed(task) ? 2 : 8) {
                taskHeaderView
                
                if !taskCollapseManager.isTaskCollapsed(task) {
                    subtaskSection
                    actionButtonsView
                }
            }
            .accessibilityIdentifier("TaskListFirstColumn")
            .accessibilityLabel("Task details and actions")
            .frame(minWidth: 300, maxWidth: .infinity, alignment: .leading)
            
            // Second Column - Project Metadata
            TaskRowMetadataView(task: task, project: project)
                .accessibilityIdentifier("TaskListSecondColumn")
                .accessibilityLabel("Task project information")
                .frame(width: 180, alignment: .top)
            
            // Third Column - Additional Metadata
            TaskRowThirdColumnView(task: task)
                .environmentObject(taskManager)
                .accessibilityIdentifier("TaskListThirdColumn")
                .accessibilityLabel("Task priority and status")
                .frame(width: 180, alignment: .top)
        }
        .padding(.vertical, 8)
        .sheet(isPresented: $showingTaskDetail) {
            Group {
                if showingTaskDetail {
                    TaskDetailsViewComponent(task: task, project: project)
                        .environmentObject(taskManager)
                        .environmentObject(projectManager)
                        .environmentObject(subtaskManager)
                        .environmentObject(TimeTrackingManager.shared)
                        .frame(minWidth: 600, minHeight: 500)
                }
            }
        }
    }
    
    private var taskHeaderView: some View {
        HStack(spacing: taskCollapseManager.isTaskCollapsed(task) ? 4 : 8) {
            Button(action: {
                taskManager.toggleTaskCompletion(task)
            }) {
                Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(task.isCompleted ? .green : .gray)
            }
            .buttonStyle(PlainButtonStyle())
            .accessibilityIdentifier("TaskCompletionButton")
            
            // Collapse/Expand Button
            if taskCollapseManager.shouldShowCollapseIndicator(for: task) {
                Button(action: {
                    taskCollapseManager.toggleTaskCollapse(task)
                }) {
                    Image(systemName: taskCollapseManager.collapseButtonIconName(for: task))
                        .foregroundColor(taskCollapseManager.collapseButtonColor(for: task))
                }
                .buttonStyle(PlainButtonStyle())
                .accessibilityIdentifier("TaskCollapseButton")
                .accessibilityLabel(taskCollapseManager.collapseButtonAccessibilityLabel(for: task))
                .accessibilityHint(taskCollapseManager.collapseButtonAccessibilityHint(for: task))
            }
            
            VStack(alignment: .leading, spacing: taskCollapseManager.isTaskCollapsed(task) ? 2 : 4) {
                HStack(spacing: 6) {
                    if isEditing {
                        TextField("Task name", text: $editedTaskName, onCommit: {
                            if onCommitEdit(editedTaskName) {
                                onEditFinished()
                            }
                        })
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(minWidth: 100, maxWidth: 200)
                        .accessibilityIdentifier("TaskNameEditField")
                        
                        Button("✓") {
                            if onCommitEdit(editedTaskName) {
                                onEditFinished()
                            }
                        }
                        .buttonStyle(PlainButtonStyle())
                        .accessibilityIdentifier("SaveTaskNameEditButton")
                        
                        Button("✗") {
                            onEditFinished()
                        }
                        .buttonStyle(PlainButtonStyle())
                        .accessibilityIdentifier("CancelTaskNameEditButton")
                    } else {
                        VStack(alignment: .leading, spacing: 4) {
                            Button(action: {
                                showingTaskDetail = true
                            }) {
                                Text(task.title)
                                    .strikethrough(task.isCompleted)
                                    .foregroundColor(task.isCompleted ? .gray : .primary)
                                    .font(.system(size: 14 * userFontSizeScale, weight: .medium))
                                    .lineLimit(3)
                                    .truncationMode(.tail)
                                    .multilineTextAlignment(.leading)
                                    .frame(minWidth: 100, maxWidth: .infinity, alignment: .leading)
                                    .layoutPriority(1)
                                    .fixedSize(horizontal: false, vertical: true)
                            }
                            .buttonStyle(PlainButtonStyle())
                            .frame(maxWidth: .infinity, alignment: .leading)
                            
                            // Task Description Display
                            if !taskCollapseManager.isTaskCollapsed(task), 
                               let description = task.description, 
                               !description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                                Text(description)
                                    .font(.system(size: 12.5 * userFontSizeScale, weight: .regular))
                                    .foregroundColor(.secondary)
                                    .lineLimit(5)
                                    .truncationMode(.tail)
                                    .multilineTextAlignment(.leading)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                                    .fixedSize(horizontal: false, vertical: true)
                                    .padding(.top, 2)
                                    .accessibilityIdentifier("TaskDescriptionPreview")
                                    .accessibilityLabel("Task description: \(description)")
                            }
                        }
                        .frame(minWidth: 100, maxWidth: .infinity, alignment: .leading)
                        
                        Button(action: {
                            onEditTapped()
                        }) {
                            Image(systemName: "pencil")
                        }
                        .buttonStyle(PlainButtonStyle())
                        .accessibilityIdentifier("EditTaskNameButton")
                    }
                }
                if let error = taskNameError {
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.red)
                }
            }
        }
    }
    
    private var subtaskSection: some View {
        VStack(alignment: .leading, spacing: 6) {
            if !subtasks.isEmpty {
                ForEach(subtasks) { subtask in
                    SubtaskRowView(
                        subtask: subtask,
                        task: task,
                        editingSubtaskId: $editingSubtaskId,
                        subtaskEditTitle: $subtaskEditTitle,
                        showingNestedSubtaskCreation: $showingNestedSubtaskCreation,
                        selectedSubtaskForNesting: $selectedSubtaskForNesting,
                        newNestedSubtaskTitle: $newNestedSubtaskTitle
                    )
                    .environmentObject(subtaskManager)
                    .environmentObject(taskCollapseManager)
                }
            }
            
            // Add subtask section
            HStack {
                TextField("Add subtask", text: $newSubtaskTitle, onCommit: {
                    addSubtask()
                })
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .font(.system(size: 15 * userFontSizeScale))
                .accessibilityIdentifier("NewSubtaskField")
                
                Button(action: addSubtask) {
                    Image(systemName: "plus.circle.fill")
                        .foregroundColor(.blue)
                }
                .buttonStyle(PlainButtonStyle())
                .accessibilityIdentifier("AddSubtaskButton")
            }
        }
        .padding(.leading, 20)
    }
    
    private var actionButtonsView: some View {
        HStack(spacing: 8) {
            Text("\(subtasks.filter { $0.isCompleted }.count)/\(subtasks.count) subtasks")
                .font(.caption)
                .foregroundColor(.secondary)
                .accessibilityIdentifier("SubtaskProgressLabel")
        }
        .padding(.leading, 20)
        .font(.system(size: 13.75 * userFontSizeScale))
    }
    
    private func addSubtask() {
        guard !newSubtaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let subtask = Subtask(title: newSubtaskTitle.trimmingCharacters(in: .whitespacesAndNewlines))
        _ = subtaskManager.createSubtask(title: subtask.title, priority: .medium, for: task)
        newSubtaskTitle = ""
    }
}

// MARK: - SubtaskRowView for Two-Column Layout

private struct SubtaskRowView: View {
    let subtask: Subtask
    let task: UserTask
    @Binding var editingSubtaskId: String?
    @Binding var subtaskEditTitle: String
    @Binding var showingNestedSubtaskCreation: Bool
    @Binding var selectedSubtaskForNesting: Subtask?
    @Binding var newNestedSubtaskTitle: String
    @EnvironmentObject var subtaskManager: SubtaskManager
    @EnvironmentObject var taskCollapseManager: TaskCollapseManager
    @Environment(\.userFontSizeScale) var userFontSizeScale
    
    var body: some View {
        HStack(spacing: 6) {
            Button(action: {
                subtaskManager.toggleSubtaskCompletion(subtask, for: task)
            }) {
                Image(systemName: subtask.isCompleted ? "checkmark.circle.fill" : "circle")
                    .foregroundColor(subtask.isCompleted ? .green : .gray)
            }
            .buttonStyle(PlainButtonStyle())
            .accessibilityIdentifier("SubtaskCompletionButton")
            
            if editingSubtaskId == subtask.id {
                TextField("Subtask name", text: $subtaskEditTitle, onCommit: {
                    finishEditingSubtask()
                })
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .font(.system(size: 15 * userFontSizeScale))
                .accessibilityIdentifier("SubtaskEditField")
                
                Button("✓") {
                    finishEditingSubtask()
                }
                .buttonStyle(PlainButtonStyle())
                .accessibilityIdentifier("SaveSubtaskEditButton")
                
                Button("✗") {
                    cancelEditingSubtask()
                }
                .buttonStyle(PlainButtonStyle())
                .accessibilityIdentifier("CancelSubtaskEditButton")
            } else {
                Text(subtask.title)
                    .strikethrough(subtask.isCompleted)
                    .foregroundColor(subtask.isCompleted ? .gray : .primary)
                    .font(.system(size: 15 * userFontSizeScale))
                    .lineLimit(1)
                
                Button(action: {
                    startEditingSubtask()
                }) {
                    Image(systemName: "pencil")
                        .font(.system(size: 12.5 * userFontSizeScale))
                }
                .buttonStyle(PlainButtonStyle())
                .accessibilityIdentifier("EditSubtaskButton")
                
                Button(action: {
                    subtaskManager.deleteSubtask(subtask, from: task)
                }) {
                    Image(systemName: "trash")
                        .font(.system(size: 12.5 * userFontSizeScale))
                        .foregroundColor(.red)
                }
                .buttonStyle(PlainButtonStyle())
                .accessibilityIdentifier("DeleteSubtaskButton")
            }
        }
    }
    
    private func startEditingSubtask() {
        editingSubtaskId = subtask.id
        subtaskEditTitle = subtask.title
    }
    
    private func finishEditingSubtask() {
        let trimmedTitle = subtaskEditTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        if !trimmedTitle.isEmpty {
            subtaskManager.updateSubtask(subtask, title: trimmedTitle, priority: subtask.priority, for: task)
        }
        cancelEditingSubtask()
    }
    
    private func cancelEditingSubtask() {
        editingSubtaskId = nil
        subtaskEditTitle = ""
    }
}

// MARK: - Preview Provider

struct TwoColumnTaskListSection_Previews: PreviewProvider {
    static var previews: some View {
        let sampleTask = UserTask(
            id: "sample-1",
            title: "Sample Task with Long Title That Might Wrap",
            description: "Sample description",
            priority: .high,
            createdAt: Date().addingTimeInterval(-86400),
            isCompleted: false
        )
        
        let sampleProject = Project(
            id: "sample-project",
            name: "Sample Project",
            description: "Project description",
            taskIds: [sampleTask.id],
            isArchived: false,
            createdAt: Date()
        )
        
        TwoColumnTaskListSection(
            tasks: [sampleTask],
            project: sampleProject,
            editingTaskId: .constant(nil),
            editedTaskName: .constant(""),
            taskNameError: .constant(nil),
            onEditTapped: { _ in },
            onEditFinished: { },
            onCommitEdit: { _, _ in true },
            onDelete: { _ in },
            onMove: nil
        )
        .environmentObject(TaskManager.shared)
        .environmentObject(ProjectManager.shared)
        .environmentObject(SubtaskManager.shared)
        .environmentObject(TaskCollapseManager.shared)
        .frame(width: 800, height: 400)
        .previewDisplayName("Two Column Task List")
    }
}