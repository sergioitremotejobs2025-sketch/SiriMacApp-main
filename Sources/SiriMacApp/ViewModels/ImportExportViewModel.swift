import Foundation
import SwiftUI
import UniformTypeIdentifiers

/// ViewModel for managing import/export UI state and operations
@MainActor
class ImportExportViewModel: ObservableObject {
    
    // MARK: - Published Properties
    
    // Export settings
    @Published var selectedExportFormat: ImprovedTaskExportFormat = .json
    @Published var includeCompletedTasks: Bool = true
    @Published var includeSubtasks: Bool = true
    @Published var sortBy: ImprovedTaskExportOptions.SortOption = .createdDate
    
    // Import settings
    @Published var createBackupBeforeImport: Bool = true
    @Published var detectDuplicates: Bool = true
    @Published var conflictStrategy: ImprovedTaskImportOptions.ConflictStrategy = .skip
    
    // State
    @Published var isExporting: Bool = false
    @Published var exportProgress: Double = 0.0
    @Published var isImporting: Bool = false
    @Published var importProgress: Double = 0.0
    
    // Preview
    @Published var exportPreviewText: String = ""
    @Published var importPreviewData: ImportPreview?
    
    // Results
    @Published var lastExportResult: ExportResult?
    @Published var lastImportResult: ImprovedTaskImportResult?
    
    // MARK: - Managers
    
    private let exportManager = TaskExportManager()
    private let importManager = TaskImportManager()
    private let taskManager = TaskManager.shared
    
    // MARK: - Export Methods
    
    /// Generate a preview of what will be exported
    func generateExportPreview(tasks: [UserTask], format: ImprovedTaskExportFormat) -> String {
        // Filter tasks based on options
        var filteredTasks = tasks
        if !includeCompletedTasks {
            filteredTasks = filteredTasks.filter { !$0.isCompleted }
        }
        
        // Create export options
        let options = ImprovedTaskExportOptions(
            includeCompleted: includeCompletedTasks,
            includeSubtasks: includeSubtasks,
            sortBy: sortBy
        )
        
        // Export with manager
        let result = exportManager.exportTasks(filteredTasks, format: format, options: options)
        
        guard let data = result.data else {
            return "Error: Failed to generate preview"
        }
        
        // Convert to string for preview
        if let preview = String(data: data, encoding: .utf8) {
            // Limit preview to first 1000 characters
            if preview.count > 1000 {
                return String(preview.prefix(1000)) + "\n\n... (truncated)"
            }
            return preview
        }
        
        return "Preview not available"
    }
    
    /// Get suggested filename for export
    func suggestedExportFileName() -> String {
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd_HH-mm-ss"
        let timestamp = dateFormatter.string(from: Date())
        
        let format = selectedExportFormat
        let ext = format.fileExtension
        
        return "tasks_export_\(timestamp).\(ext)"
    }
    
    /// Perform the actual export
    func performExport(tasks: [UserTask]) -> ExportResult {
        let options = ImprovedTaskExportOptions(
            includeCompleted: includeCompletedTasks,
            includeSubtasks: includeSubtasks,
            sortBy: sortBy
        )
        
        let result = exportManager.exportTasks(
            tasks,
            format: selectedExportFormat,
            options: options,
            progressHandler: { [weak self] progress in
                self?.exportProgress = progress
            }
        )
        
        lastExportResult = result
        return result
    }
    
    // MARK: - Import Methods
    
    /// Detect import format from data and filename
    func detectImportFormat(from data: Data, filename: String) -> ImprovedTaskExportFormat {
        // First, try to detect from file extension
        let lowercasedFilename = filename.lowercased()
        
        if lowercasedFilename.hasSuffix(".json") {
            return .json
        } else if lowercasedFilename.hasSuffix(".csv") {
            return .csv
        } else if lowercasedFilename.hasSuffix(".md") || lowercasedFilename.hasSuffix(".markdown") {
            return .markdown
        }
        
        // Fallback: Try to detect from content
        if let content = String(data: data, encoding: .utf8) {
            let trimmed = content.trimmingCharacters(in: .whitespacesAndNewlines)
            
            // JSON starts with [ or {
            if trimmed.hasPrefix("[") || trimmed.hasPrefix("{") {
                return .json
            }
            
            // CSV typically has commas in header
            if trimmed.contains(",") && trimmed.components(separatedBy: .newlines).first?.contains("Title") == true {
                return .csv
            }
            
            // Markdown has # or - [ ]
            if trimmed.contains("#") || trimmed.contains("- [ ]") || trimmed.contains("- [x]") {
                return .markdown
            }
        }
        
        // Default to JSON
        return .json
    }
    
    /// Generate import preview
    func generateImportPreview(from data: Data, format: ImprovedTaskExportFormat) -> ImportPreview {
        // Validate first
        let validation = importManager.validateImportData(data, format: format)
        
        if !validation.isValid {
            return ImportPreview(
                success: false,
                taskCount: 0,
                summary: "Validation failed",
                errors: validation.errors
            )
        }
        
        // Try to parse and count tasks
        guard let content = String(data: data, encoding: .utf8) else {
            return ImportPreview(
                success: false,
                taskCount: 0,
                summary: "Failed to read file",
                errors: ["Unable to decode file content"]
            )
        }
        
        // Quick parse to get count and preview
        var taskCount = 0
        var summary = "Preview:\n\n"
        
        switch format {
        case .json:
            if let tasks = try? JSONDecoder().decode([UserTask].self, from: data) {
                taskCount = tasks.count
                summary += "Tasks to import: \(taskCount)\n\n"
                for (index, task) in tasks.prefix(5).enumerated() {
                    summary += "\(index + 1). \(task.title) (\(task.priority.displayName))\n"
                }
                if taskCount > 5 {
                    summary += "\n... and \(taskCount - 5) more"
                }
            }
            
        case .csv:
            let lines = content.components(separatedBy: .newlines)
            taskCount = max(0, lines.count - 1) // Minus header
            summary += "Tasks to import: \(taskCount)\n\n"
            for (index, line) in lines.dropFirst().prefix(5).enumerated() where !line.isEmpty {
                let fields = line.components(separatedBy: ",")
                if let title = fields.first {
                    summary += "\(index + 1). \(title)\n"
                }
            }
            if taskCount > 5 {
                summary += "\n... and \(taskCount - 5) more"
            }
            
        case .markdown:
            let lines = content.components(separatedBy: .newlines)
            let taskLines = lines.filter { $0.contains("- [ ]") || $0.contains("- [x]") }
            taskCount = taskLines.count
            summary += "Tasks to import: \(taskCount)\n\n"
            for (index, line) in taskLines.prefix(5).enumerated() {
                summary += "\(index + 1). \(line)\n"
            }
            if taskCount > 5 {
                summary += "\n... and \(taskCount - 5) more"
            }
        }
        
        return ImportPreview(
            success: true,
            taskCount: taskCount,
            summary: summary,
            errors: nil
        )
    }
    
    /// Perform the actual import
    func performImport(from data: Data, format: ImprovedTaskExportFormat) -> ImprovedTaskImportResult {
        let options = ImprovedTaskImportOptions(
            createBackup: createBackupBeforeImport,
            detectDuplicates: detectDuplicates,
            conflictStrategy: conflictStrategy
        )
        
        let result = importManager.importTasks(
            from: data,
            format: format,
            options: options,
            progressHandler: { [weak self] progress in
                self?.importProgress = progress
            }
        )
        
        lastImportResult = result
        return result
    }
}

// MARK: - Supporting Types

struct ImportPreview {
    let success: Bool
    let taskCount: Int
    let summary: String
    let errors: [String]?
}

