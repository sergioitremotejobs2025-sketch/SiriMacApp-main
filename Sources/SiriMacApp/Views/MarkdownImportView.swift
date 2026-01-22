import SwiftUI
import UniformTypeIdentifiers

/// A comprehensive view for importing and exporting tasks via markdown files
struct MarkdownImportView: View {
    @StateObject private var markdownImporter = MarkdownImporter()
    @EnvironmentObject var taskManager: TaskManager
    @EnvironmentObject var subtaskManager: SubtaskManager
    
    // MARK: - State Variables
    
    @State private var showingFilePicker = false
    @State private var showingImportPreview = false
    @State private var showingSuccessAlert = false
    @State private var showingErrorAlert = false
    @State private var showingValidationAlert = false
    
    @State private var selectedFileURL: URL? = nil
    @State private var markdownContent = ""
    @State private var parsedContent: MarkdownParseResult?
    @State private var importResult: MarkdownImportResult?
    @State private var errorMessage = ""
    @State private var successMessage = ""
    @State private var validationResult: MarkdownValidationResult?
    
    // Export options
    @State private var includeCompleted = true
    @State private var includeSubtasks = true
    @State private var sortByPriority = false
    
    var body: some View {
        VStack(spacing: 20) {
            headerView
            importSection
            exportSection
            Spacer()
        }
        .padding()
        .frame(maxWidth: 600)
        .navigationTitle("Markdown Import/Export")
        .fileImporter(
            isPresented: $showingFilePicker,
            allowedContentTypes: [.text, .plainText],
            allowsMultipleSelection: false
        ) { result in
            handleFileSelection(result)
        }
        .sheet(isPresented: $showingImportPreview) {
            ImportPreviewView(
                parsedContent: parsedContent,
                onImport: performImport
            )
        }
        // Export Options popup removed per request
        .alert("Import Successful", isPresented: $showingSuccessAlert) {
            Button("OK") { }
        } message: {
            Text(successMessage)
        }
        .alert("Import Error", isPresented: $showingErrorAlert) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
        .alert("Validation Error", isPresented: $showingValidationAlert) {
            Button("OK") { }
        } message: {
            if let validationResult = validationResult {
                Text("Found \(validationResult.errors.count) errors in the markdown file.")
            } else {
                Text("The markdown file contains invalid formatting.")
            }
        }
    }
    
    // MARK: - View Components
    
    private var headerView: some View {
        VStack(spacing: 8) {
            Image(systemName: "doc.text.magnifyingglass")
                .font(.system(size: 40))
                .foregroundColor(.blue)
            
            Text("Markdown Import/Export")
                .font(.title)
                .fontWeight(.bold)
            
            Text("Import tasks from markdown files or export your current tasks")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .multilineTextAlignment(.center)
        }
    }
    
    private var importSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Import Tasks")
                    .font(.headline)
                Spacer()
                Button("Choose File") {
                    showingFilePicker = true
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("ChooseFileButton")
            }
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Supported Format:")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text("• # [ ] Task Title")
                    Text("• ## [ ] Subtask Title")
                    Text("• Use [x] for completed tasks")
                }
                .font(.caption)
                .foregroundColor(.secondary)
            }
            
                            if let selectedFileURL = selectedFileURL {
                    HStack {
                        Image(systemName: "doc")
                            .foregroundColor(.blue)
                        Text(selectedFileURL.lastPathComponent)
                            .lineLimit(1)
                        Spacer()
                        Button("Remove") {
                            removeSelectedFile()
                        }
                        .buttonStyle(.bordered)
                    }
                    .padding()
                    .background(Color.gray.opacity(0.1))
                    .cornerRadius(8)
                }
            
            if !markdownContent.isEmpty {
                HStack(spacing: 12) {
                    Button("Import") {
                        performImport()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(parsedContent == nil)
                    .accessibilityIdentifier("ImportButton")
                    
                    Button("Preview Import") {
                        showingImportPreview = true
                    }
                    .buttonStyle(.bordered)
                    .disabled(parsedContent == nil)
                }
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
    }
    
    private var exportSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Export Tasks")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Current Task Count: \(taskManager.tasks.count)")
                Text("Current Subtask Count: \(getTotalSubtaskCount())")
            }
            .font(.caption)
            .foregroundColor(.secondary)
            
            Button("Export to Markdown") { exportTasks() }
            .buttonStyle(.borderedProminent)
            .disabled(taskManager.tasks.isEmpty)
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
    }
    
    // MARK: - Helper Methods
    
    private func getTotalSubtaskCount() -> Int {
        var total = 0
        for task in taskManager.tasks {
            total += subtaskManager.getSubtasks(for: task).count
        }
        return total
    }
    
    private func removeSelectedFile() {
        selectedFileURL = nil
        markdownContent = ""
        parsedContent = nil
    }
    
    // MARK: - Private Methods
    
    private func handleFileSelection(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            selectedFileURL = url
            
            do {
                markdownContent = try String(contentsOf: url, encoding: .utf8)
                try validateAndParseContent()
            } catch {
                errorMessage = "Failed to read file: \(error.localizedDescription)"
                showingErrorAlert = true
            }
            
        case .failure(let error):
            errorMessage = "File selection failed: \(error.localizedDescription)"
            showingErrorAlert = true
        }
    }
    
    private func validateAndParseContent() throws {
        // First validate the content
        validationResult = try markdownImporter.validateMarkdown(markdownContent)
        
        if validationResult?.isValid == true {
            // Parse the content for preview
            parsedContent = try markdownImporter.parseMarkdown(markdownContent)
        } else {
            showingValidationAlert = true
        }
    }
    
    private func performImport() {
        guard let selectedFileURL = selectedFileURL else { return }
        
        do {
            importResult = try markdownImporter.importMarkdownFromFile(selectedFileURL)
            
            let taskCount = importResult?.importedTasks.count ?? 0
            let subtaskCount = importResult?.importedSubtasks.count ?? 0
            
            successMessage = "Successfully imported \(taskCount) tasks and \(subtaskCount) subtasks!"
            showingSuccessAlert = true
            
            // Reset the view
            removeSelectedFile()
            
        } catch {
            errorMessage = "Import failed: \(error.localizedDescription)"
            showingErrorAlert = true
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

// MARK: - Import Preview View

struct ImportPreviewView: View {
    let parsedContent: MarkdownParseResult?
    let onImport: () -> Void
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                if let parsedContent = parsedContent {
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Import Preview")
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Tasks to Import: \(parsedContent.tasks.count)")
                                .font(.headline)
                            
                            ForEach(parsedContent.tasks) { task in
                                HStack {
                                    Image(systemName: task.isCompleted ? "checkmark.circle.fill" : "circle")
                                        .foregroundColor(task.isCompleted ? .green : .gray)
                                    Text(task.title)
                                    Spacer()
                                }
                                .padding(.horizontal)
                            }
                            
                            if !parsedContent.subtasks.isEmpty {
                                Text("Subtasks to Import: \(parsedContent.subtasks.count)")
                                    .font(.headline)
                                    .padding(.top)
                                
                                ForEach(parsedContent.subtasks) { subtask in
                                    HStack {
                                        Image(systemName: subtask.isCompleted ? "checkmark.circle.fill" : "circle")
                                            .foregroundColor(subtask.isCompleted ? .green : .gray)
                                        Text(subtask.title)
                                            .foregroundColor(.secondary)
                                        Spacer()
                                        Text("→ \(subtask.parentTaskTitle)")
                                            .font(.caption)
                                            .foregroundColor(.secondary)
                                    }
                                    .padding(.horizontal)
                                }
                            }
                        }
                        .padding()
                        .background(Color.gray.opacity(0.1))
                        .cornerRadius(8)
                    }
                } else {
                    Text("No content to preview")
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                HStack {
                    Button("Cancel") {
                        dismiss()
                    }
                    .buttonStyle(.bordered)
                    
                    Button("Import") {
                        onImport()
                        dismiss()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(parsedContent == nil)
                }
            }
            .padding()
            .frame(minWidth: 400, minHeight: 300)
            .navigationTitle("Import Preview")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

// MARK: - Export Options View

struct ExportOptionsView: View {
    @Binding var includeCompleted: Bool
    @Binding var includeSubtasks: Bool
    @Binding var sortByPriority: Bool
    
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Export Options")
                    .font(.title2)
                    .fontWeight(.bold)
                
                VStack(alignment: .leading, spacing: 16) {
                    Toggle("Include Completed Tasks", isOn: $includeCompleted)
                    Toggle("Include Subtasks", isOn: $includeSubtasks)
                    Toggle("Sort by Priority", isOn: $sortByPriority)
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
                
                Spacer()
                
                Button("Done") {
                    dismiss()
                }
                .buttonStyle(.borderedProminent)
            }
            .padding()
            .frame(minWidth: 300, minHeight: 200)
            .navigationTitle("Export Options")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

#if DEBUG
struct MarkdownImportView_Previews: PreviewProvider {
    static var previews: some View {
        MarkdownImportView()
            .environmentObject(TaskManager.shared)
            .environmentObject(SubtaskManager.shared)
    }
}
#endif
