import SwiftUI

/// Task completion filter enum
enum TaskCompletionFilter {
    case all
    case completed
    case notCompleted
    
    var displayName: String {
        switch self {
        case .all: return "All"
        case .completed: return "Completed"
        case .notCompleted: return "Not Completed"
        }
    }
}

/**
 * TaskListViewComponent - Extracted Task Management View Component
 * 
 * This component encapsulates the task list functionality that was previously
 * embedded in ContentView.swift. It provides a clean, focused interface for
 * task management operations.
 * 
 * Features:
 * - Task creation and management
 * - Project assignment and creation
 * - File attachment handling
 * - Subtask management
 * - Speech accessibility support
 * - Dynamic type scaling support
 * 
 * Design Principles:
 * - Single Responsibility: Focused solely on task list functionality
 * - Dependency Injection: Accepts managers through environment objects
 * - Accessibility First: Built with accessibility compliance in mind
 * - Responsive Design: Supports dynamic type and accessibility features
 */
struct TaskListViewComponent: View {
    @EnvironmentObject var taskManager: TaskManager
    @EnvironmentObject var projectManager: ProjectManager
    @EnvironmentObject var fileAttachmentManager: FileAttachmentManager
    @EnvironmentObject var subtaskManager: SubtaskManager
    @EnvironmentObject var taskCollapseManager: TaskCollapseManager
    @EnvironmentObject var taskListSpeechManager: TaskListSpeechManager
    @EnvironmentObject var speechFilterManager: SpeechFilterManager
    @Environment(\.userFontSizeScale) var userFontSizeScale
    
    // Saved search manager
    @StateObject private var savedSearchManager = SavedSearchManager()
    
    // MARK: - State Management
    
    @State private var newTaskTitle = ""
    @State private var newTaskDescription = ""
    @State private var selectedPriority: TaskPriority = .medium
    @State private var selectedProject: Project? = nil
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
    @State private var editedTaskName = ""
    @State private var taskNameError: String? = nil
    
    // Left column collapse state
    @State private var isLeftColumnCollapsed = false
    
    // Right column collapse state
    @State private var isRightColumnCollapsed = false
    
    // Search functionality
    @State private var searchQuery = ""
    
    // Project filter
    @State private var selectedFilterProject: Project? = nil
    
    // Saved search functionality
    @State private var showingSaveSearchDialog = false
    @State private var newSavedSearchName = ""
    
    // Task completion filter
    @State private var completionFilter: TaskCompletionFilter = .notCompleted
    
    var body: some View {
        HStack(spacing: 0) {
            // Left Column - New additional content (collapsible)
            if !isLeftColumnCollapsed {
                leftColumnContent
                    .frame(width: 250)
                    .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
                    .transition(.move(edge: .leading))
            }
            
            // Toggle button for left column
            VStack {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isLeftColumnCollapsed.toggle()
                    }
                }) {
                    Image(systemName: isLeftColumnCollapsed ? "chevron.right" : "chevron.left")
                        .foregroundColor(.secondary)
                        .padding(8)
                }
                .buttonStyle(PlainButtonStyle())
                .help(isLeftColumnCollapsed ? "Show Quick Info" : "Hide Quick Info")
                .accessibilityLabel(isLeftColumnCollapsed ? "Show Quick Info Panel" : "Hide Quick Info Panel")
                
                Spacer()
            }
            .padding(.top, 8)
            
            Divider()
            
            // Middle Column - All existing content
            VStack(spacing: 0) {
                // Toolbar with Speak/Stop/Speech Settings controls (restored)
                headerToolbar
                    .padding(.bottom, 8)
                // Task creation section
                taskCreationSection
                
                // Task list section
                taskListSection
            }
            .padding()
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            
            Divider()
            
            // Toggle button for right column
            VStack {
                Button(action: {
                    withAnimation(.easeInOut(duration: 0.3)) {
                        isRightColumnCollapsed.toggle()
                    }
                }) {
                    Image(systemName: isRightColumnCollapsed ? "chevron.left" : "chevron.right")
                        .foregroundColor(.secondary)
                        .padding(8)
                }
                .buttonStyle(PlainButtonStyle())
                .help(isRightColumnCollapsed ? "Show Quick Info" : "Hide Quick Info")
                .accessibilityLabel(isRightColumnCollapsed ? "Show Right Quick Info Panel" : "Hide Right Quick Info Panel")
                
                Spacer()
            }
            .padding(.top, 8)
            
            // Right Column - Clone of Quick Info (collapsible)
            if !isRightColumnCollapsed {
                rightColumnContent
                    .frame(width: 250)
                    .background(Color(NSColor.controlBackgroundColor).opacity(0.5))
                    .transition(.move(edge: .trailing))
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityIdentifier("TaskListViewComponent")
        .accessibilityLabel("Task List View Component")
        .accessibilityHint("Main task management interface")
        .sheet(isPresented: $showSpeechSettings) {
            SpeechSettingsView()
                .environmentObject(SpeechSettingsManager.shared)
                .environmentObject(SpeechFilterManager())
        }
    }
    
    // MARK: - View Components
    
    private var taskCreationSection: some View {
        VStack(spacing: 8) {
            // First row: Title field only
            TextField("New task title", text: $newTaskTitle)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .font(.system(size: 14 * userFontSizeScale))
                .accessibilityIdentifier("NewTaskTitleField")
                .accessibilityLabel("New task title input field")
            
            // Second row: Priority picker, Project picker, and Add Task button
            HStack {
                Picker("Priority", selection: $selectedPriority) {
                    ForEach(TaskPriority.allCases, id: \.self) { priority in
                        Text(priority.displayName).tag(priority)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .frame(width: 100)
                .font(.system(size: 12 * userFontSizeScale))
                .accessibilityIdentifier("PriorityPicker")
                .accessibilityLabel("Task priority selection")
                
                Picker("Project", selection: $selectedProject) {
                    Text("No Project").tag(nil as Project?)
                    ForEach(projectManager.projects, id: \.id) { project in
                        Text(project.name).tag(project as Project?)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .frame(width: 150)
                .font(.system(size: 12 * userFontSizeScale))
                .accessibilityIdentifier("ProjectPicker")
                .accessibilityLabel("Project assignment selection")
                
                Spacer()
                
                Button("Add Task") {
                    addNewTask()
                }
                .buttonStyle(.borderedProminent)
                .font(.system(size: 12 * userFontSizeScale))
                .disabled(newTaskTitle.isEmpty)
                .accessibilityIdentifier("AddTaskButton")
                .accessibilityLabel("Add new task button")
                .accessibilityHint("Creates a new task with the entered title and priority")
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
    
    // Computed property for filtered tasks
    private var filteredTasks: [UserTask] {
        var result = taskManager.tasks.filter { task in
            // Only show tasks that belong to a project
            projectManager.getProjectForTask(task) != nil
        }
        
        // Apply completion filter
        switch completionFilter {
        case .notCompleted:
            result = result.filter { !$0.isCompleted }
        case .completed:
            result = result.filter { $0.isCompleted }
        case .all:
            break // Show all
        }
        
        // Apply project filter
        if let selectedFilterProject = selectedFilterProject {
            result = result.filter { task in
                projectManager.getProjectForTask(task)?.id == selectedFilterProject.id
            }
        }
        
        // Apply search filter
        let trimmedQuery = searchQuery.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedQuery.isEmpty else {
            return result
        }
        
        // Filter by title or description (case-insensitive)
        return result.filter { task in
            let titleMatch = task.title.lowercased().contains(trimmedQuery.lowercased())
            let descriptionMatch = task.description?.lowercased().contains(trimmedQuery.lowercased()) ?? false
            return titleMatch || descriptionMatch
        }
    }
    
    private var taskListSection: some View {
        TwoColumnTaskListSection(
            tasks: filteredTasks,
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
                let success = taskManager.editTaskName(task: task, newName: newName)
                if success {
                    editingTaskId = nil
                    editedTaskName = ""
                    taskNameError = nil
                } else {
                    taskNameError = "Invalid task name"
                }
                return success
            },
            onDelete: deleteTasks,
            onMove: reorderTasks
        )
    }
    
    private var leftColumnContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Info")
                .font(.headline)
                .padding(.horizontal)
                .padding(.top)
            
            Divider()
            
            // Task Statistics
            VStack(alignment: .leading, spacing: 8) {
                Text("Statistics")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack {
                    Text("Total Tasks:")
                    Spacer()
                    Text("\(taskManager.tasks.count)")
                        .bold()
                }
                
                HStack {
                    Text("Completed:")
                    Spacer()
                    Text("\(taskManager.tasks.filter { $0.isCompleted }.count)")
                        .foregroundColor(.green)
                        .bold()
                }
                
                HStack {
                    Text("Pending:")
                    Spacer()
                    Text("\(taskManager.tasks.filter { !$0.isCompleted }.count)")
                        .foregroundColor(.orange)
                        .bold()
                }
            }
            .padding(.horizontal)
            .font(.system(size: 12 * userFontSizeScale))
            
            Divider()
            
            // Projects Summary
            VStack(alignment: .leading, spacing: 8) {
                Text("Projects")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                Text("Active: \(projectManager.getActiveProjects().count)")
                    .font(.system(size: 12 * userFontSizeScale))
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .accessibilityIdentifier("LeftColumnContent")
        .accessibilityLabel("Quick information panel")
    }
    
    private var rightColumnContent: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Quick Info")
                .font(.headline)
                .padding(.horizontal)
                .padding(.top)
            
            Divider()
            
            // Saved Views Section (MOVED TO TOP)
            savedViewsSection
            
            Divider()
            
            // Search Field
            VStack(alignment: .leading, spacing: 8) {
                Text("Search Tasks")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack {
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.secondary)
                    TextField("Search by title or description...", text: $searchQuery)
                        .textFieldStyle(RoundedBorderTextFieldStyle())
                        .font(.system(size: 12 * userFontSizeScale))
                        .accessibilityIdentifier("TaskSearchField")
                        .accessibilityLabel("Search tasks input field")
                    
                    if !searchQuery.isEmpty {
                        Button(action: {
                            searchQuery = ""
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .accessibilityIdentifier("ClearSearchButton")
                        .accessibilityLabel("Clear search")
                    }
                }
            }
            .padding(.horizontal)
            
            Divider()
            
            // Project Filter
            VStack(alignment: .leading, spacing: 8) {
                Text("Filter by Project")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack {
                    Image(systemName: "folder")
                        .foregroundColor(.secondary)
                    
                    Picker("Project", selection: $selectedFilterProject) {
                        Text("All Projects").tag(nil as Project?)
                        ForEach(projectManager.getActiveProjects()) { project in
                            Text(project.name).tag(project as Project?)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    .font(.system(size: 12 * userFontSizeScale))
                    .accessibilityIdentifier("ProjectFilterPicker")
                    .accessibilityLabel("Filter tasks by project")
                    
                    if selectedFilterProject != nil {
                        Button(action: {
                            selectedFilterProject = nil
                        }) {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.secondary)
                        }
                        .buttonStyle(PlainButtonStyle())
                        .accessibilityIdentifier("ClearProjectFilterButton")
                        .accessibilityLabel("Clear project filter")
                    }
                }
            }
            .padding(.horizontal)
            
            Divider()
            
            // Task Completion Filter
            VStack(alignment: .leading, spacing: 8) {
                Text("Filter by Status")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                HStack {
                    Image(systemName: "checkmark.circle")
                        .foregroundColor(.secondary)
                    Picker("Completion Status", selection: $completionFilter) {
                        ForEach([TaskCompletionFilter.notCompleted, .completed, .all], id: \.self) { filter in
                            Text(filter.displayName).tag(filter)
                        }
                    }
                    .pickerStyle(MenuPickerStyle())
                    .font(.system(size: 12 * userFontSizeScale))
                    .accessibilityIdentifier("CompletionFilterPicker")
                    .accessibilityLabel("Task completion status filter")
                    
                    Spacer()
                }
            }
            .padding(.horizontal)
            
            Spacer()
        }
        .accessibilityIdentifier("RightColumnContent")
        .accessibilityLabel("Right quick information panel")
        .sheet(isPresented: $showingSaveSearchDialog) {
            saveSearchDialogView
        }
    }
    
    private var savedViewsSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Saved Views")
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            // Save current search button
            if !searchQuery.isEmpty || selectedFilterProject != nil {
                Button(action: {
                    showingSaveSearchDialog = true
                }) {
                    HStack {
                        Image(systemName: "star.fill")
                        Text("Save Current View")
                    }
                    .font(.system(size: 11 * userFontSizeScale))
                }
                .buttonStyle(.bordered)
                .accessibilityIdentifier("SaveSearchButton")
                .accessibilityLabel("Save current search as view")
            }
            
            // List of saved searches
            if !savedSearchManager.savedSearches.isEmpty {
                ScrollView {
                    VStack(alignment: .leading, spacing: 6) {
                        ForEach(savedSearchManager.savedSearches) { savedSearch in
                            HStack {
                                Button(action: {
                                    applySavedSearch(savedSearch)
                                }) {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(savedSearch.name)
                                            .font(.system(size: 11 * userFontSizeScale, weight: .medium))
                                        if !savedSearch.searchQuery.isEmpty {
                                            Text("Search: \(savedSearch.searchQuery)")
                                                .font(.system(size: 9 * userFontSizeScale))
                                                .foregroundColor(.secondary)
                                        }
                                        if let project = savedSearch.projectFilter {
                                            Text("Project: \(project)")
                                                .font(.system(size: 9 * userFontSizeScale))
                                                .foregroundColor(.blue)
                                        }
                                    }
                                }
                                .buttonStyle(.plain)
                                
                                Spacer()
                                
                                Button(action: {
                                    savedSearchManager.delete(savedSearch)
                                }) {
                                    Image(systemName: "trash")
                                        .foregroundColor(.red)
                                }
                                .buttonStyle(.plain)
                                .accessibilityLabel("Delete saved view")
                            }
                            .padding(.vertical, 4)
                            .padding(.horizontal, 8)
                            .background(Color.gray.opacity(0.1))
                            .cornerRadius(6)
                        }
                    }
                }
                .frame(maxHeight: 200)
            }
        }
        .padding(.horizontal)
    }
    
    private var headerToolbar: some View {
        ToolbarViewComponent(
            userFontSizeScale: userFontSizeScale,
            isSpeaking: taskListSpeechManager.isSpeaking,
            onSpeakTapped: {
                Task {
                    // Speak only the visible/filtered tasks
                    await taskListSpeechManager.toggleSpeakVisibleTasks(filteredTasks)
                }
            },
            onStopSpeakingTapped: {
                taskListSpeechManager.stopSpeaking()
            },
            onSpeechSettingsTapped: {
                showSpeechSettings = true
            }
        )
    }
    
    // MARK: - Task Management Methods
    
    private func addNewTask() {
        guard !newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        let task = taskManager.createTask(
            title: newTaskTitle.trimmingCharacters(in: .whitespacesAndNewlines),
            description: newTaskDescription.isEmpty ? nil : newTaskDescription,
            priority: selectedPriority
        )
        
        // Assign to selected project if any
        if let project = selectedProject {
            projectManager.addTaskToProject(task, project: project)
        }
        
        // Reset form
        newTaskTitle = ""
        newTaskDescription = ""
        selectedPriority = .medium
        selectedProject = nil
    }
    
    private func addSubtask(to task: UserTask, title: String) {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        _ = subtaskManager.createSubtask(
            title: title.trimmingCharacters(in: .whitespacesAndNewlines),
            priority: .medium,
            for: task
        )
    }
    
    private func deleteTasks(at offsets: IndexSet) {
        taskManager.deleteTasks(at: offsets)
    }
    
    private func reorderTasks(from source: IndexSet, to destination: Int) {
        // Convert IndexSet to array of indices for easier handling
        let sourceIndices = Array(source)
        
        // Handle single move
        if sourceIndices.count == 1 {
            let sourceIndex = sourceIndices[0]
            taskManager.reorderTasks(from: sourceIndex, to: destination)
        }
    }
    
    // MARK: - Saved Search Methods
    
    private func applySavedSearch(_ savedSearch: SavedSearch) {
        let filters = savedSearchManager.applySavedSearch(savedSearch)
        
        // Apply the search query
        searchQuery = filters.searchQuery
        
        // Apply the project filter
        if let projectName = filters.projectFilter {
            selectedFilterProject = projectManager.getActiveProjects().first { $0.name == projectName }
        } else {
            selectedFilterProject = nil
        }
    }
    
    private func saveCurrentSearch() {
        guard !newSavedSearchName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return }
        
        _ = savedSearchManager.createSavedSearch(
            name: newSavedSearchName.trimmingCharacters(in: .whitespacesAndNewlines),
            searchQuery: searchQuery,
            projectFilter: selectedFilterProject?.name
        )
        
        // Reset dialog
        newSavedSearchName = ""
        showingSaveSearchDialog = false
    }
    
    // MARK: - Save Search Dialog View
    
    private var saveSearchDialogView: some View {
        VStack(spacing: 16) {
            Text("Save Search View")
                .font(.headline)
            
            TextField("View name", text: $newSavedSearchName)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .accessibilityIdentifier("SavedSearchNameField")
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Current Filters:")
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                
                if !searchQuery.isEmpty {
                    Text("Search: \(searchQuery)")
                        .font(.caption)
                }
                
                if let project = selectedFilterProject {
                    Text("Project: \(project.name)")
                        .font(.caption)
                        .foregroundColor(.blue)
                }
            }
            
            HStack {
                Button("Cancel") {
                    newSavedSearchName = ""
                    showingSaveSearchDialog = false
                }
                .keyboardShortcut(.cancelAction)
                
                Button("Save") {
                    saveCurrentSearch()
                }
                .keyboardShortcut(.defaultAction)
                .disabled(newSavedSearchName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(width: 350)
    }
}


// MARK: - Preview

#Preview {
    TaskListViewComponent()
        .environmentObject(TaskManager.shared)
        .environmentObject(ProjectManager.shared)
        .environmentObject(FileAttachmentManager.shared)
        .environmentObject(SubtaskManager.shared)
        .environmentObject(TaskCollapseManager.shared)
        .environmentObject(TaskListSpeechManager.shared)
        .environmentObject(SpeechFilterManager())
}
