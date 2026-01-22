import SwiftUI
import UniformTypeIdentifiers

/// Improved Import/Export view with format selection and options
struct ImprovedImportExportView: View {
    @StateObject private var viewModel = ImportExportViewModel()
    @EnvironmentObject var taskManager: TaskManager
    @EnvironmentObject var projectManager: ProjectManager
    @Environment(\.userFontSizeScale) var userFontSizeScale
    
    @State private var showingExportPreview = false
    @State private var showingExportFilePicker = false
    @State private var showingImportFilePicker = false
    @State private var showingImportPreview = false
    @State private var showingSuccessAlert = false
    @State private var showingErrorAlert = false
    @State private var alertMessage = ""
    
    @State private var selectedImportData: Data?
    @State private var detectedImportFormat: ImprovedTaskExportFormat = .json
    @State private var importFileName = ""
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                headerView
                exportSection
                Divider()
                importSection
            }
            .padding()
        }
        .navigationTitle("Import/Export")
        .fileExporter(
            isPresented: $showingExportFilePicker,
            document: ExportDocument(data: lastExportData()),
            contentType: contentTypeForFormat(viewModel.selectedExportFormat),
            defaultFilename: viewModel.suggestedExportFileName()
        ) { result in
            handleExportResult(result)
        }
        .fileImporter(
            isPresented: $showingImportFilePicker,
            allowedContentTypes: [.json, .commaSeparatedText, .text, .plainText],
            allowsMultipleSelection: false
        ) { result in
            handleImportFileSelection(result)
        }
        .sheet(isPresented: $showingExportPreview) {
            ExportPreviewSheet(
                preview: viewModel.exportPreviewText,
                format: viewModel.selectedExportFormat,
                onExport: {
                    showingExportPreview = false
                    performExport()
                }
            )
        }
        .sheet(isPresented: $showingImportPreview) {
            ImportPreviewSheet(
                preview: viewModel.importPreviewData,
                onImport: {
                    showingImportPreview = false
                    performImport()
                },
                onCancel: {
                    showingImportPreview = false
                    selectedImportData = nil
                }
            )
        }
        .alert(showingSuccessAlert ? "Success" : "Error", isPresented: $showingSuccessAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
        .alert("Error", isPresented: $showingErrorAlert) {
            Button("OK") { }
        } message: {
            Text(alertMessage)
        }
    }
    
    // MARK: - Header View
    
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Import & Export Tasks")
                .font(.system(size: 24 * userFontSizeScale, weight: .bold))
            
            Text("Export your tasks to various formats or import tasks from files")
                .font(.system(size: 14 * userFontSizeScale))
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    // MARK: - Export Section
    
    private var exportSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Export Tasks")
                .font(.system(size: 18 * userFontSizeScale, weight: .semibold))
            
            exportFormatSelection
            exportOptionsView
            exportTaskCountInfo
            exportButtonsView
            exportProgressView
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor).opacity(0.3))
        .cornerRadius(12)
    }
    
    private var exportFormatSelection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Export Format")
                .font(.system(size: 13 * userFontSizeScale, weight: .medium))
                .foregroundColor(.secondary)
            
            Picker("Export Format", selection: $viewModel.selectedExportFormat) {
                ForEach(ImprovedTaskExportFormat.allCases, id: \.self) { format in
                    HStack {
                        Image(systemName: iconForFormat(format))
                        Text(format.rawValue)
                    }
                    .tag(format)
                }
            }
            .pickerStyle(.segmented)
            .accessibilityIdentifier("ExportFormatPicker")
            .accessibilityLabel("Select export format")
        }
    }
    
    private var exportOptionsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Export Options")
                .font(.system(size: 13 * userFontSizeScale, weight: .medium))
                .foregroundColor(.secondary)
            
            Toggle("Include Completed Tasks", isOn: $viewModel.includeCompletedTasks)
                .font(.system(size: 12 * userFontSizeScale))
                .accessibilityIdentifier("IncludeCompletedToggle")
            
            Toggle("Include Subtasks", isOn: $viewModel.includeSubtasks)
                .font(.system(size: 12 * userFontSizeScale))
                .accessibilityIdentifier("IncludeSubtasksToggle")
            
            HStack {
                Text("Sort By:")
                    .font(.system(size: 12 * userFontSizeScale))
                Picker("Sort By", selection: $viewModel.sortBy) {
                    Text("Created Date").tag(ImprovedTaskExportOptions.SortOption.createdDate)
                    Text("Priority").tag(ImprovedTaskExportOptions.SortOption.priority)
                    Text("Title").tag(ImprovedTaskExportOptions.SortOption.title)
                }
                .pickerStyle(.menu)
                .font(.system(size: 12 * userFontSizeScale))
                .accessibilityIdentifier("SortByPicker")
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }
    
    @ViewBuilder
    private var exportTaskCountInfo: some View {
        let filteredCount = getFilteredTaskCount()
        VStack(alignment: .leading, spacing: 4) {
            Text("Tasks to export: \(filteredCount)")
                .font(.system(size: 12 * userFontSizeScale))
                .foregroundColor(.secondary)
            
            if filteredCount == 0 {
                Text("No tasks match the current filter")
                    .font(.system(size: 11 * userFontSizeScale))
                    .foregroundColor(.orange)
            }
        }
    }
    
    private var exportButtonsView: some View {
        HStack(spacing: 12) {
            Button(action: {
                generatePreview()
                showingExportPreview = true
            }) {
                HStack {
                    Image(systemName: "eye")
                    Text("Preview Export")
                }
                .font(.system(size: 13 * userFontSizeScale))
            }
            .buttonStyle(.bordered)
            .disabled(taskManager.tasks.isEmpty)
            .accessibilityIdentifier("PreviewExportButton")
            
            Button(action: {
                performExport()
            }) {
                HStack {
                    Image(systemName: "square.and.arrow.up")
                    Text("Export Now")
                }
                .font(.system(size: 13 * userFontSizeScale))
            }
            .buttonStyle(.borderedProminent)
            .disabled(taskManager.tasks.isEmpty || viewModel.isExporting)
            .accessibilityIdentifier("ExportButton")
        }
    }
    
    @ViewBuilder
    private var exportProgressView: some View {
        if viewModel.isExporting {
            ProgressView(value: viewModel.exportProgress) {
                Text("Exporting...")
                    .font(.system(size: 11 * userFontSizeScale))
            }
        }
    }
    
    // MARK: - Import Section
    
    private var importSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Import Tasks")
                .font(.system(size: 18 * userFontSizeScale, weight: .semibold))
            
            importOptionsView
            supportedFormatsView
            importButton
            importProgressView
            lastImportResultView
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor).opacity(0.3))
        .cornerRadius(12)
    }
    
    private var importOptionsView: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Import Options")
                .font(.system(size: 13 * userFontSizeScale, weight: .medium))
                .foregroundColor(.secondary)
            
            Toggle("Create Backup Before Import", isOn: $viewModel.createBackupBeforeImport)
                .font(.system(size: 12 * userFontSizeScale))
                .accessibilityIdentifier("CreateBackupToggle")
            
            Toggle("Detect Duplicates", isOn: $viewModel.detectDuplicates)
                .font(.system(size: 12 * userFontSizeScale))
                .accessibilityIdentifier("DetectDuplicatesToggle")
            
            HStack {
                Text("On Conflict:")
                    .font(.system(size: 12 * userFontSizeScale))
                Picker("Conflict Strategy", selection: $viewModel.conflictStrategy) {
                    Text("Skip").tag(ImprovedTaskImportOptions.ConflictStrategy.skip)
                    Text("Replace").tag(ImprovedTaskImportOptions.ConflictStrategy.replace)
                    Text("Merge").tag(ImprovedTaskImportOptions.ConflictStrategy.merge)
                }
                .pickerStyle(.menu)
                .font(.system(size: 12 * userFontSizeScale))
                .accessibilityIdentifier("ConflictStrategyPicker")
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }
    
    private var supportedFormatsView: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Supported Formats:")
                .font(.system(size: 12 * userFontSizeScale, weight: .medium))
                .foregroundColor(.secondary)
            
            HStack(spacing: 12) {
                FormatBadge(icon: "doc.text", label: "JSON", color: .blue)
                FormatBadge(icon: "tablecells", label: "CSV", color: .green)
                FormatBadge(icon: "doc.richtext", label: "Markdown", color: .purple)
            }
        }
    }
    
    private var importButton: some View {
        Button(action: {
            showingImportFilePicker = true
        }) {
            HStack {
                Image(systemName: "square.and.arrow.down")
                Text("Choose File to Import")
            }
            .font(.system(size: 13 * userFontSizeScale))
            .frame(maxWidth: .infinity)
        }
        .buttonStyle(.borderedProminent)
        .disabled(viewModel.isImporting)
        .accessibilityIdentifier("ImportButton")
    }
    
    @ViewBuilder
    private var importProgressView: some View {
        if viewModel.isImporting {
            ProgressView(value: viewModel.importProgress) {
                Text("Importing...")
                    .font(.system(size: 11 * userFontSizeScale))
            }
        }
    }
    
    @ViewBuilder
    private var lastImportResultView: some View {
        if let result = viewModel.lastImportResult {
            importResultSummary(result)
        }
    }
    
    // MARK: - Helper Views
    
    private func importResultSummary(_ result: ImprovedTaskImportResult) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Last Import:")
                .font(.system(size: 12 * userFontSizeScale, weight: .medium))
                .foregroundColor(.secondary)
            
            if result.success {
                HStack {
                    Image(systemName: "checkmark.circle.fill")
                        .foregroundColor(.green)
                    Text("Imported \(result.importedCount) tasks")
                        .font(.system(size: 11 * userFontSizeScale))
                }
                
                if result.skippedCount > 0 {
                    HStack {
                        Image(systemName: "info.circle")
                            .foregroundColor(.orange)
                        Text("Skipped \(result.skippedCount) duplicates")
                            .font(.system(size: 11 * userFontSizeScale))
                    }
                }
                
                if let backup = result.backupPath {
                    Text("Backup: \(URL(fileURLWithPath: backup).lastPathComponent)")
                        .font(.system(size: 10 * userFontSizeScale))
                        .foregroundColor(.secondary)
                }
            } else {
                HStack {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.red)
                    Text(result.error ?? "Import failed")
                        .font(.system(size: 11 * userFontSizeScale))
                }
            }
        }
        .padding(8)
        .background(Color.gray.opacity(0.08))
        .cornerRadius(6)
    }
    
    // MARK: - Helper Methods
    
    private func iconForFormat(_ format: ImprovedTaskExportFormat) -> String {
        switch format {
        case .json: return "doc.text"
        case .csv: return "tablecells"
        case .markdown: return "doc.richtext"
        }
    }
    
    private func contentTypeForFormat(_ format: ImprovedTaskExportFormat) -> UTType {
        switch format {
        case .json: return .json
        case .csv: return .commaSeparatedText
        case .markdown: return .plainText
        }
    }
    
    private func getFilteredTaskCount() -> Int {
        var tasks = taskManager.tasks
        
        // Filter by project (only show tasks with projects)
        tasks = tasks.filter { task in
            projectManager.getProjectForTask(task) != nil
        }
        
        if !viewModel.includeCompletedTasks {
            tasks = tasks.filter { !$0.isCompleted }
        }
        return tasks.count
    }
    
    private func generatePreview() {
        let tasks = taskManager.tasks.filter { task in
            projectManager.getProjectForTask(task) != nil
        }
        
        viewModel.exportPreviewText = viewModel.generateExportPreview(
            tasks: tasks,
            format: viewModel.selectedExportFormat
        )
    }
    
    private func performExport() {
        let tasks = taskManager.tasks.filter { task in
            projectManager.getProjectForTask(task) != nil
        }
        
        viewModel.isExporting = true
        
        Task { @MainActor in
            let result = viewModel.performExport(tasks: tasks)
            
            viewModel.isExporting = false
            
            if result.success {
                // Show file picker to save
                showingExportFilePicker = true
            } else {
                alertMessage = result.error ?? "Export failed"
                showingErrorAlert = true
            }
        }
    }
    
    private func lastExportData() -> Data {
        return viewModel.lastExportResult?.data ?? Data()
    }
    
    private func handleExportResult(_ result: Result<URL, Error>) {
        switch result {
        case .success(let url):
            alertMessage = "Tasks exported successfully to:\n\(url.lastPathComponent)"
            showingSuccessAlert = true
        case .failure(let error):
            alertMessage = "Failed to save file: \(error.localizedDescription)"
            showingErrorAlert = true
        }
    }
    
    private func handleImportFileSelection(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            guard let url = urls.first else { return }
            
            do {
                let data = try Data(contentsOf: url)
                selectedImportData = data
                importFileName = url.lastPathComponent
                
                // Detect format
                detectedImportFormat = viewModel.detectImportFormat(from: data, filename: importFileName)
                
                // Generate preview
                let preview = viewModel.generateImportPreview(from: data, format: detectedImportFormat)
                viewModel.importPreviewData = preview
                
                if preview.success {
                    showingImportPreview = true
                } else {
                    alertMessage = preview.errors?.joined(separator: "\n") ?? "Invalid file format"
                    showingErrorAlert = true
                }
                
            } catch {
                alertMessage = "Failed to read file: \(error.localizedDescription)"
                showingErrorAlert = true
            }
            
        case .failure(let error):
            alertMessage = "File selection failed: \(error.localizedDescription)"
            showingErrorAlert = true
        }
    }
    
    private func performImport() {
        guard let data = selectedImportData else { return }
        
        viewModel.isImporting = true
        
        Task { @MainActor in
            let result = viewModel.performImport(from: data, format: detectedImportFormat)
            
            viewModel.isImporting = false
            
            if result.success {
                var message = "Successfully imported \(result.importedCount) tasks"
                if result.skippedCount > 0 {
                    message += "\n\(result.skippedCount) duplicates skipped"
                }
                if let backup = result.backupPath {
                    message += "\n\nBackup created at:\n\(URL(fileURLWithPath: backup).lastPathComponent)"
                }
                alertMessage = message
                showingSuccessAlert = true
            } else {
                alertMessage = result.error ?? "Import failed"
                showingErrorAlert = true
            }
            
            selectedImportData = nil
        }
    }
}

// MARK: - Supporting Views

struct FormatBadge: View {
    let icon: String
    let label: String
    let color: Color
    
    var body: some View {
        HStack(spacing: 4) {
            Image(systemName: icon)
            Text(label)
        }
        .font(.system(size: 10, weight: .medium))
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .background(color.opacity(0.2))
        .foregroundColor(color)
        .cornerRadius(4)
    }
}

struct ExportPreviewSheet: View {
    let preview: String
    let format: ImprovedTaskExportFormat
    let onExport: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 16) {
            HStack {
                VStack(alignment: .leading) {
                    Text("Export Preview")
                        .font(.title2)
                        .fontWeight(.semibold)
                    Text("Format: \(format.rawValue)")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                Spacer()
            }
            
            ScrollView {
                Text(preview)
                    .font(.system(.body, design: .monospaced))
                    .textSelection(.enabled)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding()
                    .background(Color(NSColor.textBackgroundColor))
                    .cornerRadius(8)
            }
            .frame(height: 400)
            
            HStack {
                Button("Cancel") {
                    dismiss()
                }
                .keyboardShortcut(.cancelAction)
                
                Spacer()
                
                Button("Export") {
                    onExport()
                }
                .keyboardShortcut(.defaultAction)
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(width: 600, height: 550)
    }
}

struct ImportPreviewSheet: View {
    let preview: ImportPreview?
    let onImport: () -> Void
    let onCancel: () -> Void
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 16) {
            Text("Import Preview")
                .font(.title2)
                .fontWeight(.semibold)
            
            if let preview = preview {
                if preview.success {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "checkmark.circle.fill")
                                .foregroundColor(.green)
                            Text("File is valid")
                                .font(.headline)
                        }
                        
                        Text("Tasks to import: \(preview.taskCount)")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        ScrollView {
                            Text(preview.summary)
                                .font(.system(.body, design: .monospaced))
                                .frame(maxWidth: .infinity, alignment: .leading)
                                .padding()
                                .background(Color(NSColor.textBackgroundColor))
                                .cornerRadius(8)
                        }
                        .frame(height: 300)
                    }
                    
                    HStack {
                        Button("Cancel") {
                            dismiss()
                            onCancel()
                        }
                        .keyboardShortcut(.cancelAction)
                        
                        Spacer()
                        
                        Button("Import \(preview.taskCount) Tasks") {
                            dismiss()
                            onImport()
                        }
                        .keyboardShortcut(.defaultAction)
                        .buttonStyle(.borderedProminent)
                    }
                } else {
                    VStack(alignment: .leading, spacing: 12) {
                        HStack {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.red)
                            Text("Validation Failed")
                                .font(.headline)
                        }
                        
                        if let errors = preview.errors {
                            ScrollView {
                                VStack(alignment: .leading, spacing: 6) {
                                    ForEach(errors, id: \.self) { error in
                                        HStack(alignment: .top) {
                                            Image(systemName: "exclamationmark.triangle")
                                                .foregroundColor(.orange)
                                            Text(error)
                                                .font(.system(size: 12))
                                        }
                                    }
                                }
                                .padding()
                                .background(Color.red.opacity(0.1))
                                .cornerRadius(8)
                            }
                            .frame(height: 200)
                        }
                    }
                    
                    Button("Close") {
                        dismiss()
                        onCancel()
                    }
                    .buttonStyle(.borderedProminent)
                }
            }
        }
        .padding()
        .frame(width: 500, height: 500)
    }
}

// MARK: - Export Document

struct ExportDocument: FileDocument {
    static var readableContentTypes: [UTType] { [.json, .commaSeparatedText, .plainText] }
    
    var data: Data
    
    init(data: Data) {
        self.data = data
    }
    
    init(configuration: ReadConfiguration) throws {
        if let data = configuration.file.regularFileContents {
            self.data = data
        } else {
            throw CocoaError(.fileReadCorruptFile)
        }
    }
    
    func fileWrapper(configuration: WriteConfiguration) throws -> FileWrapper {
        return FileWrapper(regularFileWithContents: data)
    }
}

