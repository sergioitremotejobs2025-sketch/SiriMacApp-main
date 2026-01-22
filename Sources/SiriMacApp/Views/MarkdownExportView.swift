import SwiftUI
import UniformTypeIdentifiers
import AppKit

/// A focused view for exporting tasks to markdown files
struct MarkdownExportView: View {
    @StateObject private var markdownImporter = MarkdownImporter()
    @EnvironmentObject var taskManager: TaskManager
    @EnvironmentObject var subtaskManager: SubtaskManager
    
    // MARK: - State Variables
    
    @State private var includeCompleted = true
    @State private var includeSubtasks = true
    @State private var sortByPriority = false
    @State private var showingSuccessAlert = false
    @State private var showingErrorAlert = false
    @State private var successMessage = ""
    @State private var errorMessage = ""
    
    var body: some View {
        VStack(spacing: 20) {
            headerView
            exportOptionsSection
            taskStatisticsSection
            exportPreviewSection
            Spacer()
            actionButtons
        }
        .padding()
        .frame(minWidth: 1000, idealWidth: 1200, maxWidth: .infinity, minHeight: 720, idealHeight: 800, maxHeight: .infinity, alignment: .top)
        .onAppear { enforceWindowSize() }
        .navigationTitle("Export Tasks")
        .alert("Export Successful", isPresented: $showingSuccessAlert) {
            Button("OK") { }
        } message: {
            Text(successMessage)
        }
        .alert("Export Error", isPresented: $showingErrorAlert) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private func enforceWindowSize() {
        // Ensure the sheet window is wide enough on macOS
        if let window = NSApp.keyWindow ?? NSApp.mainWindow {
            window.setContentSize(NSSize(width: 1200, height: 800))
        }
    }
    
    // MARK: - View Components
    
    private var headerView: some View {
        VStack(spacing: 8) {
            Image(systemName: "square.and.arrow.up")
                .font(.system(size: 40))
                .foregroundColor(.green)
            
            Text("Export Tasks to Markdown")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Export your current tasks to a markdown file")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
    
    private var exportOptionsSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Export Options")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 12) {
                Toggle("Include Completed Tasks", isOn: $includeCompleted)
                    .accessibilityIdentifier("IncludeCompletedToggle")
                
                Toggle("Include Subtasks", isOn: $includeSubtasks)
                    .accessibilityIdentifier("IncludeSubtasksToggle")
                
                Toggle("Sort by Priority", isOn: $sortByPriority)
                    .accessibilityIdentifier("SortByPriorityToggle")
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(8)
        }
    }
    
    private var taskStatisticsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Current Task Statistics")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Total Tasks:")
                    Spacer()
                    Text("\(taskManager.tasks.count)")
                        .fontWeight(.semibold)
                }
                
                HStack {
                    Text("Completed Tasks:")
                    Spacer()
                    Text("\(taskManager.tasks.filter { $0.isCompleted }.count)")
                        .fontWeight(.semibold)
                        .foregroundColor(.green)
                }
                
                HStack {
                    Text("Pending Tasks:")
                    Spacer()
                    Text("\(taskManager.tasks.filter { !$0.isCompleted }.count)")
                        .fontWeight(.semibold)
                        .foregroundColor(.orange)
                }
                
                HStack {
                    Text("Total Subtasks:")
                    Spacer()
                                            Text("\(getTotalSubtaskCount())")
                        .fontWeight(.semibold)
                }
            }
            .padding()
            .background(Color.gray.opacity(0.05))
            .cornerRadius(8)
        }
    }
    
    private var exportPreviewSection: some View {
        Group {
            if !taskManager.tasks.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Export Preview")
                        .font(.headline)
                    
                    ScrollView {
                        VStack(alignment: .leading, spacing: 8) {
                            ForEach(getTasksForExport(), id: \.id) { task in
                                VStack(alignment: .leading, spacing: 4) {
                                    HStack {
                                        Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                            .foregroundColor(task.isCompleted ? .green : .gray)
                                        Text(task.title)
                                            .fontWeight(.medium)
                                        Spacer()
                                        Text(task.priority.displayName)
                                            .font(.caption)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 2)
                                            .background(priorityColor(for: task.priority))
                                            .foregroundColor(.white)
                                            .cornerRadius(4)
                                    }
                                    
                                    if includeSubtasks {
                                        let subtasks = subtaskManager.getSubtasks(for: task)
                                        if !subtasks.isEmpty {
                                            ForEach(subtasks, id: \.id) { subtask in
                                                HStack {
                                                    Text("  ")
                                                    Image(systemName: subtask.isCompleted ? "checkmark.circle.fill" : "circle")
                                                        .foregroundColor(subtask.isCompleted ? .green : .gray)
                                                    Text(subtask.title)
                                                        .foregroundColor(.secondary)
                                                }
                                                .padding(.leading, 20)
                                            }
                                        }
                                    }
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .padding()
                        .background(Color.gray.opacity(0.05))
                        .cornerRadius(8)
                    }
                    .frame(maxHeight: 200)
                }
            }
        }
    }
    
    private var actionButtons: some View {
        HStack(spacing: 16) {
            Button("Cancel") {
                // This will be handled by the sheet dismissal
            }
            .buttonStyle(.bordered)
            
            Button("Export to Markdown") {
                exportTasks()
            }
            .buttonStyle(.borderedProminent)
            .disabled(taskManager.tasks.isEmpty)
            .accessibilityIdentifier("ExportButton")
        }
    }
    
    // MARK: - Helper Methods
    
    private func getTotalSubtaskCount() -> Int {
        var total = 0
        for task in taskManager.tasks {
            total += subtaskManager.getSubtasks(for: task).count
        }
        return total
    }
    
    // MARK: - Private Methods
    
    private func getTasksForExport() -> [UserTask] {
        var tasks = taskManager.tasks
        
        // Filter completed tasks if needed
        if !includeCompleted {
            tasks = tasks.filter { !$0.isCompleted }
        }
        
        // Sort by priority if requested
        if sortByPriority {
            tasks.sort { $0.priority.rawValue > $1.priority.rawValue }
        }
        
        return tasks
    }
    
    private func priorityColor(for priority: TaskPriority) -> Color {
        switch priority {
        case .high:
            return .red
        case .medium:
            return .orange
        case .low:
            return .green
        }
    }
    
    private func exportTasks() {
        let markdown = markdownImporter.exportTasksToMarkdown(
            includeCompleted: includeCompleted,
            includeSubtasks: includeSubtasks,
            sortByPriority: sortByPriority
        )
        
        let panel = NSSavePanel()
        panel.allowedContentTypes = [.text, .plainText]
        panel.nameFieldStringValue = "tasks_export.md"
        panel.message = "Choose where to save your exported tasks"
        panel.prompt = "Export"
        
        panel.begin { response in
            if response == .OK, let url = panel.url {
                do {
                    try markdown.write(to: url, atomically: true, encoding: .utf8)
                    successMessage = "Tasks exported successfully to \(url.lastPathComponent)"
                    showingSuccessAlert = true
                } catch {
                    errorMessage = "Export failed: \(error.localizedDescription)"
                    showingErrorAlert = true
                }
            }
        }
    }
}

#if DEBUG
struct MarkdownExportView_Previews: PreviewProvider {
    static var previews: some View {
        MarkdownExportView()
            .environmentObject(TaskManager.shared)
            .environmentObject(SubtaskManager.shared)
    }
}
#endif
