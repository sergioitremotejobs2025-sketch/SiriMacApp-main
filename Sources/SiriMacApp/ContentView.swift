import SwiftUI
import UniformTypeIdentifiers
import AppKit

// User font size preference EnvironmentKey
public struct UserFontSizePreferenceKey: EnvironmentKey {
    public static let defaultValue: CGFloat = 1.0 // Normal size
}
extension EnvironmentValues {
    public var userFontSizeScale: CGFloat {
        get { self[UserFontSizePreferenceKey.self] }
        set { self[UserFontSizePreferenceKey.self] = newValue }
    }
}

struct ContentView: View {
    @EnvironmentObject var taskManager: TaskManager
    @EnvironmentObject var noteManager: NoteManager

    @EnvironmentObject var aiManager: AIManager
    @EnvironmentObject var projectManager: ProjectManager
    @EnvironmentObject var globalAccessibilityManager: GlobalAccessibilityManager
    @Environment(\.userFontSizeScale) var userFontSizeScale
    @State private var showingSettings = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Settings view component
            SettingsViewComponent(
                globalAccessibilityManager: globalAccessibilityManager,
                userFontSizeScale: userFontSizeScale,
                onSettingsTapped: showSettings
            )
            
            NavigationViewComponent(userFontSizeScale: userFontSizeScale)
                .sheet(isPresented: $showingSettings) {
                    SettingsView()
                        .environmentObject(globalAccessibilityManager)
                }
        }
    }
    
    private func formatFileSize(_ size: Int) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(size))
    }
    
    private func showSettings() {
        showingSettings = true
    }
}

struct TaskView: View {
    @EnvironmentObject var taskManager: TaskManager
    @EnvironmentObject var projectManager: ProjectManager
    @EnvironmentObject var fileAttachmentManager: FileAttachmentManager
    @EnvironmentObject var subtaskManager: SubtaskManager
    @EnvironmentObject var taskCollapseManager: TaskCollapseManager
    @EnvironmentObject var taskListSpeechManager: TaskListSpeechManager
    @EnvironmentObject var speechFilterManager: SpeechFilterManager
    @Environment(\.userFontSizeScale) var userFontSizeScale
    @State private var newTaskTitle = ""
    @State private var newTaskDescription = ""
    @State private var selectedPriority: TaskPriority = .medium
    @State private var selectedProject: Project? = nil
    @State private var showingProjectCreation = false
    @State private var newProjectName = ""
    @State private var newProjectDescription = ""
    @State private var showingArchivedProjects = false
    @State private var showingFilePicker = false
    @State private var newSubtaskTitle = ""
    @State private var subtaskEditTitle: String = ""
    @State private var editingSubtaskId: String? = nil
    @State private var selectedTask: UserTask? = nil
    @State private var showTaskDetails: Bool = false
    @State private var showSpeechSettings = false
    // Centralized edit state for task name editing
    @State private var editingTaskId: String? = nil
    @State private var editedTaskName: String = ""
    @State private var taskNameError: String? = nil
    @State private var showingMarkdownImport = false
    // Removed: showingMarkdownExport (no popup)
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            headerView
            projectSelectionView
            taskListContainer
            projectManagementView
        }
        .padding()
        .sheet(isPresented: $showingProjectCreation) {
            ProjectCreationView(
                projectName: $newProjectName,
                projectDescription: $newProjectDescription,
                isPresented: $showingProjectCreation
            )
        }
        .sheet(isPresented: $showingArchivedProjects) {
            ArchivedProjectsView()
        }
        .sheet(isPresented: $showTaskDetails) {
            if let selectedTask = selectedTask {
                TaskDetailsViewComponent(task: selectedTask, project: projectForTask(selectedTask))
                    .environmentObject(taskManager)
                    .environmentObject(projectManager)
                    .environmentObject(subtaskManager)
                    .environmentObject(TimeTrackingManager.shared)
            }
        }
        .sheet(isPresented: $showSpeechSettings) {
            SpeechSettingsView()
                .environmentObject(SpeechSettingsManager.shared)
                .environmentObject(SpeechFilterManager())
        }
        .sheet(isPresented: $showingMarkdownImport) {
            MarkdownImportView()
                .environmentObject(taskManager)
                .environmentObject(subtaskManager)
        }
        // Removed export sheet
    }
    
    private var taskCreationView: some View {
        VStack(alignment: .leading, spacing: 10) {
            Text("Create New Task")
                .font(.headline)
            
            // Task Title and Priority
            HStack(spacing: 10) {
                TextField("Task title", text: $newTaskTitle, onCommit: {
                    addNewTask()
                })
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .frame(minWidth: 220)
                .accessibilityIdentifier("NewTaskTitleField")

                Picker("Priority", selection: $selectedPriority) {
                    ForEach(TaskPriority.allCases, id: \.self) { priority in
                        Text(priority.displayName).tag(priority)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .accessibilityIdentifier("PriorityPicker")

                Button("Add Task") {
                    addNewTask()
                }
                .buttonStyle(.borderedProminent)
                .disabled(newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .accessibilityIdentifier("AddTaskButton")
                .keyboardShortcut(.defaultAction)
            }
            
            // Task Description
            TextField("Task description (optional)", text: $newTaskDescription, axis: .vertical)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .lineLimit(2...4)
                .accessibilityIdentifier("NewTaskDescriptionField")
            
            // Markdown Import/Export Section
            HStack(spacing: 10) {
                Button("Import from Markdown") {
                    showingMarkdownImport = true
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("ImportMarkdownButton")
                
                Button("Export to Markdown") {
                    exportTasksQuick()
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("ExportMarkdownButton")
                
                Spacer()
            }
        }
        .padding(.vertical, 6)
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }

    private var taskListContainer: some View {
        VStack(alignment: .leading, spacing: 12) {
            Group {
                taskListView
            }
            .accessibilityIdentifier("TaskList")
            
            taskCreationView
                .accessibilityIdentifier("TaskCreationSection")
        }
    }

    private var headerView: some View {
        ToolbarViewComponent(
            userFontSizeScale: userFontSizeScale,
            isSpeaking: taskListSpeechManager.isSpeaking,
            onSpeakTapped: {
                Task {
                    print("[DEBUG] Speak button tapped, current isSpeaking: \(taskListSpeechManager.isSpeaking)")
                    await taskListSpeechManager.toggleSpeak(with: speechFilterManager.filters)
                    print("[DEBUG] After toggleSpeak, isSpeaking: \(taskListSpeechManager.isSpeaking)")
                }
            },
            onStopSpeakingTapped: {
                print("[DEBUG] Stop button tapped")
                taskListSpeechManager.stopSpeaking()
            },
            onSpeechSettingsTapped: {
                showSpeechSettings = true
            }
        )
    }
    
    private var projectSelectionView: some View {
        HStack {
            Text("Project:")
                .font(.system(size: 18 * userFontSizeScale, weight: .semibold))
                .dynamicTypeSize(.medium ... .accessibility5)
                .lineLimit(1)
                .truncationMode(.tail)
                .frame(minWidth: 80, maxWidth: 200, alignment: .leading)
                .layoutPriority(1)
            
            Picker("Select Project", selection: $selectedProject) {
                Text("All Tasks").tag(nil as Project?)
                ForEach(projectManager.getActiveProjects()) { project in
                    Text(project.name).tag(project as Project?)
                }
            }
            .pickerStyle(MenuPickerStyle())
            .font(.system(size: 16 * userFontSizeScale))
            .dynamicTypeSize(.medium ... .accessibility5)
            .frame(minWidth: 100, maxWidth: 200)
            
            if !projectManager.getArchivedProjects().isEmpty {
                Button("Show Archived") {
                    showingArchivedProjects = true
                }
                .buttonStyle(.bordered)
            }
        }
    }

    private var taskListView: some View {
        Group {
            if let project = selectedProject {
                projectTaskListView(for: project)
            } else {
                allTasksListView
            }
        }
    }

    private func projectTaskListView(for project: Project) -> some View {
        let projectTasks = projectManager.getTasksForProject(project)
        if projectTasks.isEmpty {
            return AnyView(
                VStack {
                    Text("No tasks in this project")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    Text("Add tasks above to get started")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            )
        } else {
            return AnyView(
                TwoColumnTaskListSection(
                    tasks: projectTasks,
                    project: project,
                    editingTaskId: $editingTaskId,
                    editedTaskName: $editedTaskName,
                    taskNameError: $taskNameError,
                    onEditTapped: { task in
                        editingTaskId = task.id
                        editedTaskName = task.title
                        taskNameError = nil
                    },
                    onEditFinished: {
                        editingTaskId = nil
                        editedTaskName = ""
                        taskNameError = nil
                    },
                    onCommitEdit: { task, newName in
                        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else {
                            taskNameError = "Task name cannot be empty."
                            return false
                        }
                        let success = taskManager.editTaskName(task: task, newName: trimmed)
                        if success {
                            editingTaskId = nil
                            editedTaskName = ""
                            taskNameError = nil
                        } else {
                            taskNameError = "Failed to update task name."
                        }
                        return success
                    },
                    onDelete: { indexSet in
                        for index in indexSet {
                            let task = projectTasks[index]
                            projectManager.removeTaskFromProject(task, project: project)
                            if let taskIndex = taskManager.tasks.firstIndex(where: { $0.id == task.id }) {
                                taskManager.tasks.remove(at: taskIndex)
                                taskManager.saveTasks()
                            }
                        }
                    },
                    onMove: nil
                )
            )
        }
    }

    private var allTasksListView: some View {
        let allTasks = taskManager.tasks
        if allTasks.isEmpty {
            return AnyView(
                VStack {
                    Text("No tasks yet")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    Text("Create your first task above")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            )
        } else {
            return AnyView(
                TwoColumnTaskListSection(
                    tasks: allTasks,
                    project: nil,
                    editingTaskId: $editingTaskId,
                    editedTaskName: $editedTaskName,
                    taskNameError: $taskNameError,
                    onEditTapped: { task in
                        editingTaskId = task.id
                        editedTaskName = task.title
                        taskNameError = nil
                    },
                    onEditFinished: {
                        editingTaskId = nil
                        editedTaskName = ""
                        taskNameError = nil
                    },
                    onCommitEdit: { task, newName in
                        let trimmed = newName.trimmingCharacters(in: .whitespacesAndNewlines)
                        guard !trimmed.isEmpty else {
                            taskNameError = "Task name cannot be empty."
                            return false
                        }
                        let success = taskManager.editTaskName(task: task, newName: trimmed)
                        if success {
                            editingTaskId = nil
                            editedTaskName = ""
                            taskNameError = nil
                        } else {
                            taskNameError = "Failed to update task name."
                        }
                        return success
                    },
                    onDelete: { indexSet in
                        taskManager.deleteTasks(at: indexSet)
                    },
                    onMove: { source, destination in
                        if let from = source.first {
                            taskManager.reorderTasks(from: from, to: destination)
                        }
                    }
                )
            )
        }
    }
    
    private var projectManagementView: some View {
        HStack {
            Button("Create Project") {
                showingProjectCreation = true
            }
            .buttonStyle(.borderedProminent)
            
            Button("View Archived Projects") {
                showingArchivedProjects = true
            }
            .buttonStyle(.bordered)
            
            Spacer()
        }
    }
    
    private func formatFileSize(_ size: Int) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(size))
    }
    
    private func projectForTask(_ task: UserTask) -> Project? {
        projectManager.getProjectForTask(task)
    }
    
    private func addNewTask() {
        let title = newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !title.isEmpty else { return }
        
        let description = newTaskDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        let finalDescription = description.isEmpty ? nil : description
        
        let createdTask = taskManager.createTask(title: title, description: finalDescription, priority: selectedPriority)
        if let project = selectedProject {
            projectManager.addTaskToProject(createdTask, project: project)
        }
        newTaskTitle = ""
        newTaskDescription = ""
        selectedPriority = .medium
    }

    // Direct export without popup options
    private func exportTasksQuick() {
        let markdown = MarkdownImporter().exportTasksToMarkdown(
            includeCompleted: true,
            includeSubtasks: true,
            sortByPriority: false
        )
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.text, .plainText]
        panel.nameFieldStringValue = "tasks_export.md"
        panel.message = "Choose where to save your exported tasks"
        panel.prompt = "Export"
        panel.begin { response in
            if response == .OK, let url = panel.url {
                try? markdown.write(to: url, atomically: true, encoding: .utf8)
            }
        }
    }
}

// TaskListSection subview
private struct TaskListSection: View {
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
    
    var body: some View {
        List {
            taskRows
        }
    }
    
    private var taskRows: some View {
        ForEach(tasks) { task in
            TaskRowView(
                task: task,
                project: project,
                isEditing: editingTaskId == task.id,
                editedTaskName: editingTaskId == task.id ? $editedTaskName : .constant(""),
                taskNameError: editingTaskId == task.id ? $taskNameError : .constant(nil),
                onEditTapped: { onEditTapped(task) },
                onEditFinished: onEditFinished,
                onCommitEdit: { newName in onCommitEdit(task, newName) }
            )
        }
        .onDelete(perform: onDelete)
        .onMove(perform: onMove ?? { _,_  in })
    }
}

struct TaskRowView: View {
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
    // Removed per-row isEditingTaskName, editedTaskName, taskNameError
    
    private var subtasks: [Subtask] {
        subtaskManager.getSubtasks(for: task)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: taskCollapseManager.isTaskCollapsed(task) ? 2 : 8) {
            taskHeaderView
            if !taskCollapseManager.isTaskCollapsed(task) {
                Spacer()
            }
            actionButtonsView
            subtasksSection
        }
        .padding(.vertical, taskCollapseManager.isTaskCollapsed(task) ? 4 : 8)
        .sheet(isPresented: $showingNestedSubtaskCreation) {
            nestedSubtaskCreationSheet
        }
        .sheet(isPresented: $showingTaskDetail) {
            TaskDetailsViewComponent(task: task, project: project)
                .environmentObject(taskManager)
                .environmentObject(projectManager)
                .environmentObject(subtaskManager)
                .environmentObject(TimeTrackingManager.shared)
                .frame(minWidth: 600, minHeight: 500)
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
                HStack(spacing: taskCollapseManager.isTaskCollapsed(task) ? 4 : 8) {
                    if isEditing {
                        TextField("Task name", text: $editedTaskName, onCommit: {
                            _ = onCommitEdit(editedTaskName)
                        })
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .frame(minWidth: 100, maxWidth: 200)
                        .onExitCommand { onEditFinished() }
                        .accessibilityIdentifier("EditTaskNameField")
                        
                        Button(action: {
                            _ = onCommitEdit(editedTaskName)
                        }) {
                            Image(systemName: "checkmark")
                        }
                        .buttonStyle(PlainButtonStyle())
                        .accessibilityIdentifier("SaveTaskNameButton")
                        
                        Button(action: {
                            onEditFinished()
                        }) {
                            Image(systemName: "xmark")
                        }
                        .buttonStyle(PlainButtonStyle())
                        .accessibilityIdentifier("CancelTaskNameEditButton")
                    } else {
                        Button(action: {
                            showingTaskDetail = true
                        }) {
                            Text(task.title)
                                .strikethrough(task.isCompleted)
                                .foregroundColor(task.isCompleted ? .gray : .primary)
                                .lineLimit(1)
                                .truncationMode(.tail)
                                .frame(minWidth: 100, maxWidth: 200, alignment: .leading)
                                .layoutPriority(1)
                        }
                        .buttonStyle(PlainButtonStyle())
                        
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
    
    private var actionButtonsView: some View {
        HStack(spacing: 8) {
            // Only show project assignment section if not collapsed
            if !taskCollapseManager.isTaskCollapsed(task) {
                if let assignedProject = projectManager.getProjectForTask(task) {
                    // Show current project assignment with option to remove
                    HStack(spacing: 4) {
                        Text("Project: \(assignedProject.name)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Button(action: {
                            projectManager.removeTaskFromProject(task, project: assignedProject)
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.red)
                                .font(.caption2)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .accessibilityIdentifier("RemoveFromProjectButton")
                        .accessibilityLabel("Remove task from project")
                    }
                } else {
                    // Show assign to project menu
                    Menu("Assign to Project") {
                        ForEach(projectManager.getActiveProjects()) { project in
                            Button(project.name) {
                                projectManager.addTaskToProject(task, project: project)
                            }
                        }
                    }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("AssignToProjectMenu")
                }
            }
        }
    }
    
    private var subtasksSection: some View {
        VStack(alignment: .leading) {
            // Only show subtasks list if not collapsed
            if !taskCollapseManager.isTaskCollapsed(task) {
                subtasksListView
                
                // Only show "Add Subtask" section if not collapsed
                HStack {
                    TextField("New subtask title", text: $newSubtaskTitle, onCommit: {
                        addNewSubtask()
                    })
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .frame(maxWidth: 200)
                    .accessibilityIdentifier("New subtask title")
                    
                    Button(action: {
                        addNewSubtask()
                    }) {
                        Text("Add Subtask")
                    }
                    .buttonStyle(.borderedProminent)
                    .accessibilityIdentifier("Add Subtask")
                }
                .padding(.leading, 28)
            }
        }
    }
    
    private var subtasksListView: some View {
        List {
            ForEach(Array(subtasks.enumerated()), id: \.element.id) { index, subtask in
                VStack(alignment: .leading, spacing: 4) {
                    subtaskRowView(index: index, subtask: subtask)
                    
                    // Show nested subtasks if any exist
                    let nestedSubtasks = subtaskManager.getNestedSubtasks(for: subtask, in: task)
                    if !nestedSubtasks.isEmpty {
                        nestedSubtasksView(for: subtask)
                    }
                }
            }
            .onMove { source, destination in
                subtaskManager.reorderSubtasks(for: task, from: source.first!, to: destination)
            }
        }
        .frame(height: min(CGFloat(subtasks.count) * 44 + CGFloat(getTotalNestedSubtasksCount()) * 32, 300))
        .accessibilityIdentifier("SubtasksList")
    }
    
    private func nestedSubtasksView(for subtask: Subtask) -> some View {
        let nestedSubtasks = subtaskManager.getNestedSubtasks(for: subtask, in: task)
        return VStack(alignment: .leading, spacing: 2) {
            ForEach(nestedSubtasks) { nestedSubtask in
                HStack {
                    Button(action: {
                        subtaskManager.toggleNestedSubtaskCompletion(nestedSubtask, for: subtask, in: task)
                    }) {
                        Image(systemName: nestedSubtask.isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(nestedSubtask.isCompleted ? .green : .gray)
                            .font(.caption)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Text(nestedSubtask.title)
                        .font(.caption)
                        .strikethrough(nestedSubtask.isCompleted)
                        .foregroundColor(nestedSubtask.isCompleted ? .secondary : .primary)
                    
                    Spacer()
                    
                    Button(action: {
                        subtaskManager.deleteNestedSubtask(nestedSubtask, from: subtask, in: task)
                    }) {
                        Image(systemName: "trash")
                            .foregroundColor(.red)
                            .font(.caption2)
                    }
                    .buttonStyle(PlainButtonStyle())
                }
                .padding(.leading, 20)
                .padding(.vertical, 1)
            }
        }
    }
    
    private func getTotalNestedSubtasksCount() -> Int {
        var total = 0
        for subtask in subtasks {
            total += subtaskManager.getNestedSubtasks(for: subtask, in: task).count
        }
        return total
    }
    
    private func subtaskRowView(index: Int, subtask: Subtask) -> some View {
        HStack {
            Button(action: {
                subtaskManager.toggleSubtaskCompletion(subtask, for: task)
            }) {
                Image(systemName: subtask.isCompleted ? "checkmark.square.fill" : "square")
                    .foregroundColor(subtask.isCompleted ? .green : .gray)
            }
            .buttonStyle(PlainButtonStyle())
            .accessibilityIdentifier("SubtaskCompletionButton")
            
            if editingSubtaskId == subtask.id {
                TextField("Edit subtask", text: $subtaskEditTitle, onCommit: {
                    updateSubtask(subtask)
                })
                .textFieldStyle(RoundedBorderTextFieldStyle())
            } else {
                Text(subtask.title)
                    .strikethrough(subtask.isCompleted)
                    .foregroundColor(subtask.isCompleted ? .gray : .primary)
                    .onTapGesture(count: 2) {
                        editingSubtaskId = subtask.id
                        subtaskEditTitle = subtask.title
                    }
            }
            
            Spacer()
            
            // Add nested subtask button
            Button(action: {
                // Show nested subtask creation interface
                showNestedSubtaskCreation(for: subtask)
            }) {
                Image(systemName: "plus.circle")
                    .foregroundColor(.blue)
            }
            .buttonStyle(PlainButtonStyle())
            .accessibilityIdentifier("AddNestedSubtaskButton")
            .help("Add a subtask to this subtask")
            
            Button(action: {
                subtaskManager.deleteSubtask(subtask, from: task)
            }) {
                Image(systemName: "trash")
                    .foregroundColor(.red)
            }
            .buttonStyle(PlainButtonStyle())
            .accessibilityIdentifier("DeleteSubtask")
        }
        .padding(.vertical, 2)
        .background(Color.clear)
        .contentShape(Rectangle())
    }
    
    private func addNewSubtask() {
        if !newSubtaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            _ = subtaskManager.createSubtask(title: newSubtaskTitle, priority: .medium, for: task)
            newSubtaskTitle = ""
        }
    }
    
    private func updateSubtask(_ subtask: Subtask) {
        if !subtaskEditTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            subtaskManager.updateSubtask(subtask, title: subtaskEditTitle, priority: subtask.priority, for: task)
        }
        editingSubtaskId = nil
        subtaskEditTitle = ""
    }
    
    private func showNestedSubtaskCreation(for subtask: Subtask) {
        selectedSubtaskForNesting = subtask
        newNestedSubtaskTitle = ""
        showingNestedSubtaskCreation = true
    }
    
    private func addNewNestedSubtask() {
        guard let selectedSubtask = selectedSubtaskForNesting,
              !newNestedSubtaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        _ = subtaskManager.createNestedSubtask(
            title: newNestedSubtaskTitle,
            priority: .medium,
            for: selectedSubtask,
            in: task
        )
        
        newNestedSubtaskTitle = ""
        selectedSubtaskForNesting = nil
        showingNestedSubtaskCreation = false
    }
    
    private var nestedSubtaskCreationSheet: some View {
        VStack(spacing: 20) {
            Text("Add Nested Subtask")
                .font(.headline)
                .fontWeight(.bold)
            
            if let selectedSubtask = selectedSubtaskForNesting {
                Text("Adding to: \(selectedSubtask.title)")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
            }
            
            TextField("Nested subtask title", text: $newNestedSubtaskTitle)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .onSubmit {
                    addNewNestedSubtask()
                }
            
            HStack(spacing: 12) {
                Button("Cancel") {
                    showingNestedSubtaskCreation = false
                    selectedSubtaskForNesting = nil
                    newNestedSubtaskTitle = ""
                }
                .buttonStyle(.bordered)
                
                Button("Create Nested Subtask") {
                    addNewNestedSubtask()
                }
                .buttonStyle(.borderedProminent)
                .disabled(newNestedSubtaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
            }
        }
        .padding()
        .frame(width: 400)
    }
    
    private func priorityColor(for priority: TaskPriority) -> Color {
        switch priority {
        case .low: return .blue
        case .medium: return .orange
        case .high: return .red
        }
    }
}

struct ProjectCreationView: View {
    @Binding var projectName: String
    @Binding var projectDescription: String
    @Binding var isPresented: Bool
    @EnvironmentObject var projectManager: ProjectManager
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Create New Project")
                .font(.title)
                .fontWeight(.bold)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Project Name")
                    .font(.headline)
                TextField("Enter project name", text: $projectName)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Description")
                    .font(.headline)
                TextField("Enter project description", text: $projectDescription)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
            }
            
            HStack {
                Button("Cancel") {
                    isPresented = false
                }
                .buttonStyle(.bordered)
                
                Button("Create Project") {
                    if !projectName.isEmpty {
                        _ = projectManager.createProject(name: projectName, description: projectDescription)
                        projectName = ""
                        projectDescription = ""
                        isPresented = false
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(projectName.isEmpty)
            }
        }
        .padding()
        .frame(width: 400)
    }
}

struct ArchivedProjectsView: View {
    @EnvironmentObject var projectManager: ProjectManager
    @State private var projectToDelete: Project? = nil
    @State private var showingDeleteAlert = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Archived Projects")
                .font(.title)
                .fontWeight(.bold)
            
            let archivedProjects = projectManager.getArchivedProjects()
            if archivedProjects.isEmpty {
                Text("No archived projects")
                    .foregroundColor(.secondary)
            } else {
                List {
                    ForEach(archivedProjects) { project in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(project.name)
                                    .font(.headline)
                                Text(project.description)
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                
                                let stats = projectManager.getProjectStatistics(project)
                                Text("\(stats.totalTasks) tasks • \(Int(stats.completionPercentage))% complete")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            
                            HStack(spacing: 8) {
                                Button("Unarchive") {
                                    projectManager.unarchiveProject(project)
                                }
                                .buttonStyle(.bordered)
                                
                                Button("Delete") {
                                    projectToDelete = project
                                    showingDeleteAlert = true
                                }
                                .buttonStyle(.bordered)
                                .foregroundColor(.red)
                            }
                        }
                    }
                }
            }
            
            Button("Close") {
                // This will be handled by the sheet presentation
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(width: 500, height: 400)
        .alert("Delete Project", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                if let project = projectToDelete {
                    projectManager.deleteProject(project)
                    projectToDelete = nil
                }
            }
        } message: {
            if let project = projectToDelete {
                let taskCount = projectManager.getTasksForProject(project).count
                Text("Are you sure you want to delete '\(project.name)'? This will also delete all \(taskCount) associated tasks. This action cannot be undone.")
            }
        }
    }
}

struct NoteView: View {
    @EnvironmentObject var noteManager: NoteManager
    @EnvironmentObject var taskManager: TaskManager
    @EnvironmentObject var aiManager: AIManager
    @State private var newNoteTitle = ""
    @State private var newNoteContent = ""
    @State private var selectedNote: Note? = nil
    @State private var showingNoteDetail = false
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Text("Notes")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Spacer()
                Text("Total: \(noteManager.notes.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            // Create new note
            VStack(spacing: 10) {
                Text("Create New Note")
                    .font(.headline)
                
                TextField("Note title", text: $newNoteTitle)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                TextEditor(text: $newNoteContent)
                    .frame(height: 80)
                    .border(Color.gray.opacity(0.3), width: 1)
                    .cornerRadius(8)
                
                Button("Add Note") {
                    if !newNoteTitle.isEmpty && !newNoteContent.isEmpty {
                        noteManager.createNote(title: newNoteTitle, content: newNoteContent)
                        newNoteTitle = ""
                        newNoteContent = ""
                    }
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .background(Color.green.opacity(0.1))
            .cornerRadius(10)
            
            // Notes list
            if noteManager.notes.isEmpty {
                VStack {
                    Text("No notes yet")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    Text("Create your first note above")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                ScrollView {
                    LazyVStack(spacing: 12) {
                        ForEach(noteManager.notes) { note in
                            NoteCard(note: note) {
                                selectedNote = note
                                showingNoteDetail = true
                            }
                        }
                    }
                    .padding(.horizontal)
                }
            }
        }
        .padding()
        .sheet(isPresented: $showingNoteDetail) {
            if let note = selectedNote {
                NoteDetailView(note: note, noteManager: noteManager)
                    .environmentObject(taskManager)
                    .environmentObject(aiManager)
            }
        }
    }
}

struct NoteCard: View {
    let note: Note
    let onView: () -> Void
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(note.title)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(note.content)
                        .font(.body)
                        .lineLimit(2)
                        .foregroundColor(.secondary)
                    
                    Text("Created: \(note.createdAt.formatted(date: .abbreviated, time: .shortened))")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                Button("VIEW") {
                    onView()
                }
                .buttonStyle(.borderedProminent)
                .font(.caption)
                .fontWeight(.bold)
            }
        }
        .padding()
        .background(Color.blue.opacity(0.1))
        .cornerRadius(10)
        .overlay(
            RoundedRectangle(cornerRadius: 10)
                .stroke(Color.blue.opacity(0.3), lineWidth: 1)
        )
    }
}

struct NoteDetailView: View {
    let note: Note
    let noteManager: NoteManager
    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var taskManager: TaskManager
    @EnvironmentObject var aiManager: AIManager
    @State private var isEditing = false
    @State private var editTitle: String
    @State private var editContent: String
    @State private var showingDeleteAlert = false
    @State private var isCreatingTask = false
    @State private var taskCreationMessage = ""
    
    init(note: Note, noteManager: NoteManager) {
        self.note = note
        self.noteManager = noteManager
        self.editTitle = note.title
        self.editContent = note.content
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            if isEditing {
                // Edit mode
                Text("EDITING NOTE")
                    .font(.title)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity, alignment: .center)
                
                TextField("Title", text: $editTitle)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                
                TextEditor(text: $editContent)
                    .frame(height: 150)
                    .border(Color.gray.opacity(0.3), width: 1)
                    .cornerRadius(8)
                
                HStack {
                    Button("CANCEL") {
                        editTitle = note.title
                        editContent = note.content
                        isEditing = false
                    }
                    .buttonStyle(.bordered)
                    
                    Spacer()
                    
                    Button("SAVE") {
                        Task {
                            _ = await noteManager.updateNote(id: note.id, title: editTitle, content: editContent)
                            isEditing = false
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else {
                // View mode
                Text("NOTE DETAILS")
                    .font(.title)
                    .fontWeight(.bold)
                    .frame(maxWidth: .infinity, alignment: .center)
                
                Text(note.title)
                    .font(.title2)
                    .fontWeight(.semibold)
                
                ScrollView {
                    Text(note.content)
                        .font(.body)
                        .padding(.vertical, 4)
                }
                .frame(maxHeight: 200)
                
                Text("Created: \(note.createdAt.formatted(date: .abbreviated, time: .shortened))")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                // Task creation section
                VStack(spacing: 8) {
                    if !taskCreationMessage.isEmpty {
                        Text(taskCreationMessage)
                            .font(.caption)
                            .foregroundColor(.green)
                            .padding(.horizontal)
                    }
                    
                    HStack {
                        Button("CREATE TASK FROM NOTE") {
                            createTaskFromNote()
                        }
                        .buttonStyle(.borderedProminent)
                        .disabled(isCreatingTask)
                        
                        if isCreatingTask {
                            ProgressView()
                                .scaleEffect(0.8)
                        }
                    }
                }
                .padding(.vertical, 8)
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
                
                HStack {
                    Button("DELETE") {
                        showingDeleteAlert = true
                    }
                    .buttonStyle(.bordered)
                    .foregroundColor(.red)
                    
                    Spacer()
                    
                    Button("EDIT") {
                        isEditing = true
                    }
                    .buttonStyle(.borderedProminent)
                    
                    Button("CLOSE") {
                        dismiss()
                    }
                    .buttonStyle(.bordered)
                }
            }
        }
        .padding()
        .frame(width: 500, height: 450)
        .alert("Delete Note", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                if let index = noteManager.notes.firstIndex(where: { $0.id == note.id }) {
                    noteManager.deleteNotes(at: IndexSet(integer: index))
                    dismiss()
                }
            }
        } message: {
            Text("Are you sure you want to delete '\(note.title)'? This action cannot be undone.")
        }
    }
    
    private func createTaskFromNote() {
        isCreatingTask = true
        taskCreationMessage = ""
        
        Task {
            do {
                let task = try await aiManager.createTaskFromNote(note.content)
                let createdTask = taskManager.createTask(title: task.title, priority: task.priority)
                
                await MainActor.run {
                    taskCreationMessage = "✅ Created task: \(createdTask.title) (\(createdTask.priority.displayName) priority)"
                    isCreatingTask = false
                }
            } catch {
                await MainActor.run {
                    taskCreationMessage = "❌ Error: \(error.localizedDescription)"
                    isCreatingTask = false
                }
            }
        }
    }
}



struct FileAttachmentDetailView: View {
    let task: UserTask
    @EnvironmentObject var fileAttachmentManager: FileAttachmentManager
    @EnvironmentObject var fileDownloadManager: FileDownloadManager
    @Environment(\.dismiss) private var dismiss
    @State private var downloadStatus: String? = nil
    @State private var downloadingAttachmentId: String? = nil
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Text("File Attachments")
                    .font(.title)
                    .fontWeight(.bold)
                Spacer()
                Button("Close") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
            
            let attachments = fileAttachmentManager.getAttachmentsForTask(task)
            if attachments.isEmpty {
                VStack {
                    Image(systemName: "paperclip")
                        .font(.system(size: 48))
                        .foregroundColor(.gray)
                    Text("No files attached")
                        .font(.title2)
                        .foregroundColor(.secondary)
                    Text("Use the + button in the task to attach files")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else {
                List {
                    ForEach(attachments) { attachment in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(attachment.fileName)
                                    .font(.headline)
                                Text(formatFileSize(attachment.fileSize))
                                    .font(.caption)
                                    .foregroundColor(.secondary)
                                Text("Attached: \(attachment.attachedAt.formatted(date: .abbreviated, time: .shortened))")
                                    .font(.caption2)
                                    .foregroundColor(.secondary)
                            }
                            Spacer()
                            Button("Download") {
                                Task {
                                    downloadingAttachmentId = attachment.id
                                    do {
                                        let result = try await fileDownloadManager.downloadFile(attachment, for: task)
                                        downloadStatus = "Downloaded to: \(result.downloadPath ?? "Unknown")"
                                    } catch {
                                        downloadStatus = "Download failed: \(error.localizedDescription)"
                                    }
                                    downloadingAttachmentId = nil
                                }
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(downloadingAttachmentId == attachment.id)
                            .help("Download this file")
                            Button("Remove") {
                                fileAttachmentManager.removeFileFromTask(attachment, task: task)
                            }
                            .buttonStyle(.bordered)
                            .foregroundColor(.red)
                        }
                        .padding(.vertical, 4)
                    }
                }
                if let downloadStatus = downloadStatus {
                    Text(downloadStatus)
                        .font(.caption)
                        .foregroundColor(downloadStatus.hasPrefix("Downloaded") ? .green : .red)
                        .padding(.top, 8)
                }
            }
        }
        .padding()
        .frame(width: 500, height: 400)
    }
    
    private func formatFileSize(_ size: Int) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(size))
    }
}

struct ProjectsView: View {
    @EnvironmentObject var projectManager: ProjectManager
    @EnvironmentObject var taskManager: TaskManager
    @State private var showingProjectCreation = false
    @State private var newProjectName = ""
    @State private var newProjectDescription = ""
    @State private var showingArchivedProjects = false
    @State private var projectToDelete: Project? = nil
    @State private var showingDeleteAlert = false
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Text("Projects")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Spacer()
                Button("Create Project") {
                    showingProjectCreation = true
                }
                .buttonStyle(.borderedProminent)
            }
            
            // Statistics
            HStack(spacing: 20) {
                VStack {
                    Text("\(projectManager.getActiveProjects().count)")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("Active Projects")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
                
                VStack {
                    Text("\(projectManager.getArchivedProjects().count)")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("Archived Projects")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.orange.opacity(0.1))
                .cornerRadius(8)
                
                VStack {
                    Text("\(taskManager.tasks.count)")
                        .font(.title2)
                        .fontWeight(.bold)
                    Text("Total Tasks")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .padding()
                .background(Color.green.opacity(0.1))
                .cornerRadius(8)
                
                Spacer()
            }
            
            // Active Projects List
            VStack(alignment: .leading, spacing: 10) {
                HStack {
                    Text("Active Projects")
                        .font(.headline)
                    Spacer()
                    if !projectManager.getArchivedProjects().isEmpty {
                        Button("View Archived") {
                            showingArchivedProjects = true
                        }
                        .buttonStyle(.bordered)
                    }
                }
                
                let activeProjects = projectManager.getActiveProjects()
                if activeProjects.isEmpty {
                    VStack {
                        Text("No active projects")
                            .font(.title2)
                            .foregroundColor(.secondary)
                        Text("Create your first project to get started")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(activeProjects) { project in
                                ProjectCardView(
                                    project: project,
                                    onDelete: {
                                        projectToDelete = project
                                        showingDeleteAlert = true
                                    }
                                )
                            }
                        }
                    }
                }
            }
        }
        .padding()
        .sheet(isPresented: $showingProjectCreation) {
            ProjectCreationView(
                projectName: $newProjectName,
                projectDescription: $newProjectDescription,
                isPresented: $showingProjectCreation
            )
        }
        .sheet(isPresented: $showingArchivedProjects) {
            ArchivedProjectsView()
        }
        .alert("Delete Project", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                if let project = projectToDelete {
                    projectManager.deleteProject(project)
                    projectToDelete = nil
                }
            }
        } message: {
            if let project = projectToDelete {
                let taskCount = projectManager.getTasksForProject(project).count
                Text("Are you sure you want to delete '\(project.name)'? This will also delete all \(taskCount) associated tasks. This action cannot be undone.")
            }
        }
    }
}

struct ProjectCardView: View {
    let project: Project
    let onDelete: () -> Void
    @EnvironmentObject var projectManager: ProjectManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text(project.name)
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text(project.description)
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                }
                
                Spacer()
                
                Menu {
                    Button("Archive") {
                        projectManager.archiveProject(project)
                    }
                    Button("Delete", role: .destructive) {
                        onDelete()
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                        .foregroundColor(.secondary)
                }
                .buttonStyle(PlainButtonStyle())
            }
            
            // Project statistics
            let stats = projectManager.getProjectStatistics(project)
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("\(stats.totalTasks) tasks")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if stats.totalTasks > 0 {
                        ProgressView(value: stats.completionPercentage, total: 100)
                            .frame(width: 100)
                        Text("\(Int(stats.completionPercentage))% complete")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
                
                Spacer()
                
                VStack(alignment: .trailing, spacing: 4) {
                    Text("\(stats.completedTasks) completed")
                        .font(.caption)
                        .foregroundColor(.green)
                    Text("\(stats.pendingTasks) pending")
                        .font(.caption)
                        .foregroundColor(.orange)
                }
            }
            
            // Task list preview
            let projectTasks = projectManager.getTasksForProject(project)
            if !projectTasks.isEmpty {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Recent Tasks:")
                        .font(.caption)
                        .fontWeight(.medium)
                        .foregroundColor(.secondary)
                    
                    ForEach(projectTasks.prefix(3)) { task in
                        HStack {
                            Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                .foregroundColor(task.isCompleted ? .green : .gray)
                                .font(.caption)
                            
                            Text(task.title)
                                .font(.caption)
                                .strikethrough(task.isCompleted)
                                .foregroundColor(task.isCompleted ? .gray : .primary)
                                .lineLimit(1)
                            
                            Spacer()
                            
                            Text(task.priority.displayName)
                                .font(.caption2)
                                .padding(.horizontal, 4)
                                .padding(.vertical, 1)
                                .background(priorityColor(for: task.priority))
                                .foregroundColor(.white)
                                .cornerRadius(3)
                        }
                    }
                    
                    if projectTasks.count > 3 {
                        Text("+ \(projectTasks.count - 3) more tasks")
                            .font(.caption2)
                            .foregroundColor(.secondary)
                    }
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
    
    private func priorityColor(for priority: TaskPriority) -> Color {
        switch priority {
        case .low:
            return .green
        case .medium:
            return .orange
        case .high:
            return .red
        }
    }
}

#Preview {
    ContentView()
        .environmentObject(TaskManager.shared)
        .environmentObject(NoteManager.shared)

} 