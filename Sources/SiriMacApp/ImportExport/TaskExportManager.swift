import Foundation

/// Manager for exporting tasks in various formats
@MainActor
class TaskExportManager: ObservableObject {
    
    @Published var isExporting = false
    @Published var exportProgress: Double = 0.0
    
    init() {}
    
    /// Export tasks to specified format
    func exportTasks(
        _ tasks: [UserTask],
        format: ImprovedTaskExportFormat,
        options: ImprovedTaskExportOptions = ImprovedTaskExportOptions(),
        progressHandler: ((Double) -> Void)? = nil
    ) -> ExportResult {
        isExporting = true
        exportProgress = 0.0
        
        defer {
            isExporting = false
            exportProgress = 1.0
        }
        
        // Filter tasks based on options
        var filteredTasks = tasks
        if !options.includeCompleted {
            filteredTasks = filteredTasks.filter { !$0.isCompleted }
        }
        
        // Sort tasks
        filteredTasks = sortTasks(filteredTasks, by: options.sortBy)
        
        // Report initial progress
        progressHandler?(0.0)
        
        // Export based on format
        let data: Data?
        switch format {
        case .json:
            data = exportToJSON(filteredTasks, options: options, progressHandler: progressHandler)
        case .csv:
            data = exportToCSV(filteredTasks, options: options, progressHandler: progressHandler)
        case .markdown:
            data = exportToMarkdown(filteredTasks, options: options, progressHandler: progressHandler)
        }
        
        progressHandler?(1.0)
        
        guard let data = data else {
            return ExportResult(
                success: false,
                data: nil,
                error: "Failed to export tasks",
                metadata: nil
            )
        }
        
        let metadata = ImprovedTaskExportMetadata(
            taskCount: filteredTasks.count,
            exportDate: Date(),
            format: format
        )
        
        return ExportResult(
            success: true,
            data: data,
            error: nil,
            metadata: metadata
        )
    }
    
    /// Create a backup of current tasks
    func createBackup(_ tasks: [UserTask]) -> BackupResult {
        let timestamp = Date()
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let timestampString = formatter.string(from: timestamp)
        
        let backupFilename = "tasks_backup_\(timestampString).json"
        let backupPath = FileManager.default.temporaryDirectory
            .appendingPathComponent(backupFilename)
            .path
        
        do {
            let jsonData = try JSONEncoder().encode(tasks)
            try jsonData.write(to: URL(fileURLWithPath: backupPath))
            
            return BackupResult(
                success: true,
                path: backupPath,
                timestamp: timestamp
            )
        } catch {
            return BackupResult(
                success: false,
                path: nil,
                timestamp: timestamp
            )
        }
    }
    
    // MARK: - Private Export Methods
    
    private func exportToJSON(
        _ tasks: [UserTask],
        options: ImprovedTaskExportOptions,
        progressHandler: ((Double) -> Void)?
    ) -> Data? {
        do {
            progressHandler?(0.5)
            
            let subtaskManager = SubtaskManager.shared
            
            // Create enriched task data with subtasks if needed
            var enrichedTasks: [Any] = []
            
            for task in tasks {
                var taskDict: [String: Any] = [
                    "id": task.id,
                    "title": task.title,
                    "description": task.description ?? "",
                    "priority": task.priority.rawValue,
                    "isCompleted": task.isCompleted,
                    "createdAt": ISO8601DateFormatter().string(from: task.createdAt)
                ]
                
                // Include subtasks if requested
                if options.includeSubtasks {
                    let subtasks = subtaskManager.getSubtasks(for: task)
                    if !subtasks.isEmpty {
                        taskDict["subtasks"] = subtasks.map { subtask in
                            [
                                "id": subtask.id,
                                "title": subtask.title,
                                "isCompleted": subtask.isCompleted,
                                "priority": subtask.priority.rawValue
                            ]
                        }
                    }
                }
                
                enrichedTasks.append(taskDict)
            }
            
            let encoder = JSONEncoder()
            encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
            
            let data = try JSONSerialization.data(withJSONObject: enrichedTasks, options: [.prettyPrinted, .sortedKeys])
            progressHandler?(1.0)
            return data
        } catch {
            print("JSON export error: \(error)")
            return nil
        }
    }
    
    private func exportToCSV(
        _ tasks: [UserTask],
        options: ImprovedTaskExportOptions,
        progressHandler: ((Double) -> Void)?
    ) -> Data? {
        var csv = "Title,Description,Priority,Status,Created"
        
        // Add subtasks column if including them
        if options.includeSubtasks {
            csv += ",Subtasks\n"
        } else {
            csv += "\n"
        }
        
        let subtaskManager = SubtaskManager.shared
        
        for (index, task) in tasks.enumerated() {
            let description = task.description ?? ""
            let status = task.isCompleted ? "Completed" : "Active"
            let priority = task.priority.displayName
            
            // Escape CSV fields
            let escapedTitle = escapeCSVField(task.title)
            let escapedDesc = escapeCSVField(description)
            
            let formatter = ISO8601DateFormatter()
            let createdDate = formatter.string(from: task.createdAt)
            
            csv += "\(escapedTitle),\(escapedDesc),\(priority),\(status),\(createdDate)"
            
            // Add subtasks if requested
            if options.includeSubtasks {
                let subtasks = subtaskManager.getSubtasks(for: task)
                let subtaskNames = subtasks.map { $0.title }.joined(separator: "; ")
                csv += ",\(escapeCSVField(subtaskNames))\n"
            } else {
                csv += "\n"
            }
            
            let progress = Double(index + 1) / Double(tasks.count)
            progressHandler?(progress)
        }
        
        return csv.data(using: .utf8)
    }
    
    private func exportToMarkdown(
        _ tasks: [UserTask],
        options: ImprovedTaskExportOptions,
        progressHandler: ((Double) -> Void)?
    ) -> Data? {
        var markdown = "# Tasks Export\n\n"
        markdown += "Exported: \(Date().formatted())\n\n"
        markdown += "Total Tasks: \(tasks.count)\n\n"
        markdown += "---\n\n"
        
        // Group by priority
        let highTasks = tasks.filter { $0.priority == .high }
        let mediumTasks = tasks.filter { $0.priority == .medium }
        let lowTasks = tasks.filter { $0.priority == .low }
        
        if !highTasks.isEmpty {
            markdown += "## High Priority\n\n"
            markdown += formatTasksAsMarkdown(highTasks, includeSubtasks: options.includeSubtasks)
        }
        
        progressHandler?(0.33)
        
        if !mediumTasks.isEmpty {
            markdown += "## Medium Priority\n\n"
            markdown += formatTasksAsMarkdown(mediumTasks, includeSubtasks: options.includeSubtasks)
        }
        
        progressHandler?(0.66)
        
        if !lowTasks.isEmpty {
            markdown += "## Low Priority\n\n"
            markdown += formatTasksAsMarkdown(lowTasks, includeSubtasks: options.includeSubtasks)
        }
        
        progressHandler?(1.0)
        
        return markdown.data(using: .utf8)
    }
    
    private func formatTasksAsMarkdown(_ tasks: [UserTask], includeSubtasks: Bool) -> String {
        var markdown = ""
        let subtaskManager = SubtaskManager.shared
        
        for task in tasks {
            let checkbox = task.isCompleted ? "[x]" : "[ ]"
            markdown += "- \(checkbox) **\(task.title)**\n"
            if let description = task.description, !description.isEmpty {
                markdown += "  - \(description)\n"
            }
            
            // Add subtasks if requested
            if includeSubtasks {
                let subtasks = subtaskManager.getSubtasks(for: task)
                if !subtasks.isEmpty {
                    markdown += "  Subtasks:\n"
                    for subtask in subtasks {
                        let subtaskCheckbox = subtask.isCompleted ? "[x]" : "[ ]"
                        markdown += "  - \(subtaskCheckbox) \(subtask.title)\n"
                    }
                }
            }
            
            markdown += "\n"
        }
        return markdown
    }
    
    private func escapeCSVField(_ field: String) -> String {
        if field.contains(",") || field.contains("\"") || field.contains("\n") {
            return "\"\(field.replacingOccurrences(of: "\"", with: "\"\""))\""
        }
        return field
    }
    
    private func sortTasks(_ tasks: [UserTask], by option: ImprovedTaskExportOptions.SortOption) -> [UserTask] {
        switch option {
        case .createdDate:
            return tasks.sorted { $0.createdAt < $1.createdAt }
        case .priority:
            return tasks.sorted { $0.priority.rawValue > $1.priority.rawValue }
        case .title:
            return tasks.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
        }
    }
}

// MARK: - Supporting Types

enum ImprovedTaskExportFormat: String, Codable, CaseIterable {
    case json = "JSON"
    case csv = "CSV"
    case markdown = "Markdown"
    
    var fileExtension: String {
        switch self {
        case .json: return "json"
        case .csv: return "csv"
        case .markdown: return "md"
        }
    }
}

struct ImprovedTaskExportOptions {
    var includeCompleted: Bool
    var includeSubtasks: Bool
    var sortBy: SortOption
    
    init(
        includeCompleted: Bool = true,
        includeSubtasks: Bool = true,
        sortBy: SortOption = .createdDate
    ) {
        self.includeCompleted = includeCompleted
        self.includeSubtasks = includeSubtasks
        self.sortBy = sortBy
    }
    
    enum SortOption {
        case createdDate
        case priority
        case title
    }
}

struct ExportResult {
    let success: Bool
    let data: Data?
    let error: String?
    let metadata: ImprovedTaskExportMetadata?
    
    init(success: Bool, data: Data?, error: String?, metadata: ImprovedTaskExportMetadata?) {
        self.success = success
        self.data = data
        self.error = error
        self.metadata = metadata
    }
}

struct ImprovedTaskExportMetadata {
    let taskCount: Int
    let exportDate: Date
    let format: ImprovedTaskExportFormat
    
    init(taskCount: Int, exportDate: Date, format: ImprovedTaskExportFormat) {
        self.taskCount = taskCount
        self.exportDate = exportDate
        self.format = format
    }
}

struct BackupResult {
    let success: Bool
    let path: String?
    let timestamp: Date
    
    init(success: Bool, path: String?, timestamp: Date) {
        self.success = success
        self.path = path
        self.timestamp = timestamp
    }
}

