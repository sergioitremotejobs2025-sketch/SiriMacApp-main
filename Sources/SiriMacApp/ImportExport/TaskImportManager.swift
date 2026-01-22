import Foundation

/// Manager for importing tasks from various formats
@MainActor
class TaskImportManager: ObservableObject {
    
    @Published var isImporting = false
    @Published var importProgress: Double = 0.0
    
    private let taskManager = TaskManager.shared
    private let exportManager = TaskExportManager()
    
    init() {}
    
    /// Import tasks from data
    func importTasks(
        from data: Data,
        format: ImprovedTaskExportFormat,
        options: ImprovedTaskImportOptions = ImprovedTaskImportOptions(),
        progressHandler: ((Double) -> Void)? = nil
    ) -> ImprovedTaskImportResult {
        isImporting = true
        importProgress = 0.0
        
        defer {
            isImporting = false
            importProgress = 1.0
        }
        
        progressHandler?(0.0)
        
        // Create backup if requested
        var backupPath: String? = nil
        if options.createBackup {
            let backup = exportManager.createBackup(taskManager.tasks)
            backupPath = backup.path
        }
        
        progressHandler?(0.1)
        
        // Validate data
        let validation = validateImportData(data, format: format)
        if !validation.isValid {
            return ImprovedTaskImportResult(
                success: false,
                importedCount: 0,
                skippedCount: 0,
                validationErrors: validation.errors,
                duplicates: nil,
                backupPath: backupPath,
                error: "Validation failed"
            )
        }
        
        progressHandler?(0.2)
        
        // Parse tasks
        guard let tasksToImport = parseTasks(from: data, format: format) else {
            return ImprovedTaskImportResult(
                success: false,
                importedCount: 0,
                skippedCount: 0,
                validationErrors: ["Failed to parse tasks"],
                duplicates: nil,
                backupPath: backupPath,
                error: "Parsing failed"
            )
        }
        
        progressHandler?(0.4)
        
        // Detect duplicates
        var duplicates: [String] = []
        var tasksToProcess = tasksToImport
        
        if options.detectDuplicates {
            let existingTitles = Set(taskManager.tasks.map { $0.title })
            duplicates = tasksToImport.filter { existingTitles.contains($0.title) }.map { $0.title }
            
            // Handle conflicts based on strategy
            switch options.conflictStrategy {
            case .skip:
                tasksToProcess = tasksToImport.filter { !existingTitles.contains($0.title) }
            case .replace:
                // Remove existing tasks with same title
                for duplicate in duplicates {
                    if let existing = taskManager.tasks.first(where: { $0.title == duplicate }) {
                        taskManager.deleteTask(existing)
                    }
                }
            case .merge:
                // Update existing tasks
                for importedTask in tasksToImport where existingTitles.contains(importedTask.title) {
                    if let existingIndex = taskManager.tasks.firstIndex(where: { $0.title == importedTask.title }) {
                        // Update the existing task
                        taskManager.tasks[existingIndex] = UserTask(
                            title: importedTask.title,
                            description: importedTask.description,
                            priority: importedTask.priority
                        )
                    }
                }
                tasksToProcess = tasksToImport.filter { !existingTitles.contains($0.title) }
            }
        }
        
        progressHandler?(0.6)
        
        // Import tasks
        var importedCount = 0
        for (index, task) in tasksToProcess.enumerated() {
            _ = taskManager.createTask(
                title: task.title,
                description: task.description,
                priority: task.priority
            )
            importedCount += 1
            
            let progress = 0.6 + (0.4 * Double(index + 1) / Double(tasksToProcess.count))
            progressHandler?(progress)
        }
        
        let skippedCount = tasksToImport.count - importedCount
        
        return ImprovedTaskImportResult(
            success: true,
            importedCount: importedCount,
            skippedCount: skippedCount,
            validationErrors: nil,
            duplicates: duplicates.isEmpty ? nil : duplicates,
            backupPath: backupPath,
            error: nil
        )
    }
    
    /// Validate import data
    func validateImportData(_ data: Data, format: ImprovedTaskExportFormat) -> ImprovedTaskImportValidation {
        var errors: [String] = []
        var warnings: [String] = []
        
        switch format {
        case .json:
            do {
                let decoder = JSONDecoder()
                decoder.dateDecodingStrategy = .iso8601
                let tasks = try decoder.decode([UserTask].self, from: data)
                
                // Validate each task
                for (index, task) in tasks.enumerated() {
                    if task.title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                        errors.append("Task at index \(index) has empty title")
                    }
                }
                
                if tasks.isEmpty {
                    warnings.append("No tasks found in import data")
                }
                
            } catch {
                errors.append("Invalid JSON format: \(error.localizedDescription)")
            }
            
        case .csv:
            guard let csvString = String(data: data, encoding: .utf8) else {
                errors.append("Invalid CSV encoding")
                return ImprovedTaskImportValidation(isValid: false, errors: errors, warnings: warnings)
            }
            
            let lines = csvString.components(separatedBy: .newlines)
            if lines.count < 2 {
                errors.append("CSV file must have at least a header and one data row")
            }
            
        case .markdown:
            guard let markdownString = String(data: data, encoding: .utf8) else {
                errors.append("Invalid Markdown encoding")
                return ImprovedTaskImportValidation(isValid: false, errors: errors, warnings: warnings)
            }
            
            if markdownString.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                errors.append("Markdown file is empty")
            }
        }
        
        return ImprovedTaskImportValidation(
            isValid: errors.isEmpty,
            errors: errors,
            warnings: warnings
        )
    }
    
    /// Restore tasks from backup
    func restoreFromBackup(_ path: String) -> ImprovedTaskImportResult {
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: path)) else {
            return ImprovedTaskImportResult(
                success: false,
                importedCount: 0,
                skippedCount: 0,
                validationErrors: ["Failed to read backup file"],
                duplicates: nil,
                backupPath: nil,
                error: "File read error"
            )
        }
        
        // Clear existing tasks
        let existingTasks = taskManager.tasks
        for task in existingTasks {
            taskManager.deleteTask(task)
        }
        
        // Import from backup
        return importTasks(
            from: data,
            format: ImprovedTaskExportFormat.json,
            options: ImprovedTaskImportOptions(createBackup: false, detectDuplicates: false)
        )
    }
    
    // MARK: - Private Methods
    
    private func parseTasks(from data: Data, format: ImprovedTaskExportFormat) -> [UserTask]? {
        switch format {
        case .json:
            return parseJSONTasks(data)
        case .csv:
            return parseCSVTasks(data)
        case .markdown:
            return parseMarkdownTasks(data)
        }
    }
    
    private func parseJSONTasks(_ data: Data) -> [UserTask]? {
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            return try decoder.decode([UserTask].self, from: data)
        } catch {
            print("JSON parse error: \(error)")
            return nil
        }
    }
    
    private func parseCSVTasks(_ data: Data) -> [UserTask]? {
        guard let csvString = String(data: data, encoding: .utf8) else {
            return nil
        }
        
        let lines = csvString.components(separatedBy: .newlines)
        guard lines.count > 1 else { return nil }
        
        var tasks: [UserTask] = []
        for line in lines.dropFirst() where !line.isEmpty {
            let fields = parseCSVLine(line)
            guard fields.count >= 3 else { continue }
            
            let title = fields[0]
            let description = fields.count > 1 ? fields[1] : nil
            let priorityString = fields.count > 2 ? fields[2] : "medium"
            let priority = TaskPriority(rawValue: priorityString.lowercased()) ?? .medium
            
            tasks.append(UserTask(title: title, description: description, priority: priority))
        }
        
        return tasks
    }
    
    private func parseCSVLine(_ line: String) -> [String] {
        var fields: [String] = []
        var currentField = ""
        var inQuotes = false
        
        for char in line {
            if char == "\"" {
                inQuotes.toggle()
            } else if char == "," && !inQuotes {
                fields.append(currentField)
                currentField = ""
            } else {
                currentField.append(char)
            }
        }
        fields.append(currentField)
        
        return fields.map { $0.trimmingCharacters(in: .whitespaces) }
    }
    
    private func parseMarkdownTasks(_ data: Data) -> [UserTask]? {
        guard let markdown = String(data: data, encoding: .utf8) else {
            return nil
        }
        
        var tasks: [UserTask] = []
        let lines = markdown.components(separatedBy: .newlines)
        
        var currentPriority: TaskPriority = .medium
        
        for line in lines {
            // Detect priority sections
            if line.contains("## High Priority") {
                currentPriority = .high
            } else if line.contains("## Medium Priority") {
                currentPriority = .medium
            } else if line.contains("## Low Priority") {
                currentPriority = .low
            }
            
            // Parse task lines
            if line.hasPrefix("- [ ]") || line.hasPrefix("- [x]") {
                let title = line
                    .replacingOccurrences(of: "- [ ] ", with: "")
                    .replacingOccurrences(of: "- [x] ", with: "")
                    .replacingOccurrences(of: "**", with: "")
                    .trimmingCharacters(in: .whitespaces)
                
                if !title.isEmpty {
                    tasks.append(UserTask(title: title, description: nil, priority: currentPriority))
                }
            }
        }
        
        return tasks
    }
}

// MARK: - Supporting Types

struct ImprovedTaskImportOptions {
    var createBackup: Bool
    var detectDuplicates: Bool
    var conflictStrategy: ConflictStrategy
    
    init(
        createBackup: Bool = true,
        detectDuplicates: Bool = true,
        conflictStrategy: ConflictStrategy = .skip
    ) {
        self.createBackup = createBackup
        self.detectDuplicates = detectDuplicates
        self.conflictStrategy = conflictStrategy
    }
    
    enum ConflictStrategy {
        case skip
        case replace
        case merge
    }
}

struct ImprovedTaskImportResult {
    let success: Bool
    let importedCount: Int
    let skippedCount: Int
    let validationErrors: [String]?
    let duplicates: [String]?
    let backupPath: String?
    let error: String?
    
    init(
        success: Bool,
        importedCount: Int,
        skippedCount: Int,
        validationErrors: [String]?,
        duplicates: [String]?,
        backupPath: String?,
        error: String?
    ) {
        self.success = success
        self.importedCount = importedCount
        self.skippedCount = skippedCount
        self.validationErrors = validationErrors
        self.duplicates = duplicates
        self.backupPath = backupPath
        self.error = error
    }
}

struct ImprovedTaskImportValidation {
    let isValid: Bool
    let errors: [String]
    let warnings: [String]
    
    init(isValid: Bool, errors: [String], warnings: [String]) {
        self.isValid = isValid
        self.errors = errors
        self.warnings = warnings
    }
}

