import Foundation

/// Imports tasks and subtasks from markdown files
/// Supports the format: # [ ] Task Title and ## [ ] Subtask Title
/// Enhanced support for: # [ ] Task Title ✅ **COMPLETED** with metadata
@MainActor
final class MarkdownImporter: ObservableObject {
    
    // MARK: - Properties
    
    /// Regular expression pattern for matching task headings with checkboxes
    private let taskPattern = try! NSRegularExpression(
        pattern: "^(#{1,6})\\s*\\[([ x])\\]\\s*(.+)$",
        options: [.anchorsMatchLines]
    )
    
    /// Regular expression pattern for matching subtask headings with checkboxes (level 2)
    private let subtaskPattern = try! NSRegularExpression(
        pattern: "^(#{2})\\s*\\[([ x])\\]\\s*(.+)$",
        options: [.anchorsMatchLines]
    )
    
    /// Regular expression pattern for matching nested subtask headings with checkboxes (level 3 only)
    private let nestedSubtaskPattern = try! NSRegularExpression(
        pattern: "^(#{3})\\s*\\[([ x])\\]\\s*(.+)$",
        options: [.anchorsMatchLines]
    )
    
    /// Enhanced pattern for matching tasks with status indicators
    private let enhancedTaskPattern = try! NSRegularExpression(
        pattern: "^(#{1,6})\\s*\\[([ x])\\]\\s*(.+?)(?:\\s*([✅🔄⏳❌]\\s*\\*\\*[^*]+\\*\\*))?$",
        options: [.anchorsMatchLines]
    )
    
    /// Pattern for matching metadata lines
    private let metadataPattern = try! NSRegularExpression(
        pattern: "^\\s*-\\s*\\*\\*([^*]+)\\*\\*:\\s*(.+)$",
        options: [.anchorsMatchLines]
    )

    // MARK: - Enhanced Markdown Parsing
    
    /// Parses enhanced markdown content with status indicators and metadata
    /// - Parameter markdown: The markdown content to parse
    /// - Returns: An `EnhancedMarkdownParseResult` containing parsed tasks and subtasks with metadata
    /// - Throws: `MarkdownImportError` if parsing fails
    func parseEnhancedMarkdown(_ markdown: String) async throws -> EnhancedMarkdownParseResult {
        guard !markdown.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return EnhancedMarkdownParseResult(tasks: [], subtasks: [], nestedSubtasks: [])
        }
        
        let lines = markdown.components(separatedBy: .newlines)
        var tasks: [EnhancedParsedTask] = []
        var subtasks: [EnhancedParsedSubtask] = []
        var nestedSubtasks: [EnhancedParsedNestedSubtask] = []
        var currentTaskTitle: String?
        var currentSubtaskTitle: String?
        var currentMetadata: [String: String] = [:]
        
        for (lineNumber, line) in lines.enumerated() {
            let trimmedLine = line.trimmingCharacters(in: .whitespacesAndNewlines)
            
            // Skip empty lines
            guard !trimmedLine.isEmpty else { continue }
            
            // Check if this is a metadata line
            if let metadataMatch = try? parseMetadataLine(trimmedLine) {
                currentMetadata[metadataMatch.key] = metadataMatch.value
                continue
            }
            
            // Check if this is a task heading (level 1)
            if let taskMatch = try? parseEnhancedTaskLine(trimmedLine, lineNumber: lineNumber) {
                currentTaskTitle = taskMatch.title
                currentSubtaskTitle = nil // Reset subtask context when new task starts
                currentMetadata = [:] // Reset metadata for new task
                
                let enhancedTask = EnhancedParsedTask(
                    title: taskMatch.title,
                    isCompleted: taskMatch.isCompleted,
                    status: taskMatch.status,
                    metadata: currentMetadata
                )
                tasks.append(enhancedTask)
                continue
            }
            
            // Check if this is a subtask heading (level 2)
            if let subtaskMatch = try? parseEnhancedSubtaskLine(trimmedLine, lineNumber: lineNumber, parentTaskTitle: currentTaskTitle) {
                currentSubtaskTitle = subtaskMatch.title
                currentMetadata = [:] // Reset metadata for new subtask
                
                let enhancedSubtask = EnhancedParsedSubtask(
                    title: subtaskMatch.title,
                    isCompleted: subtaskMatch.isCompleted,
                    status: subtaskMatch.status,
                    metadata: currentMetadata
                )
                subtasks.append(enhancedSubtask)
                continue
            }
            
            // Check if this is a nested subtask heading (level 3 only)
            if let nestedSubtaskMatch = try? parseEnhancedNestedSubtaskLine(trimmedLine, lineNumber: lineNumber, parentTaskTitle: currentTaskTitle, parentSubtaskTitle: currentSubtaskTitle) {
                let enhancedNestedSubtask = EnhancedParsedNestedSubtask(
                    title: nestedSubtaskMatch.title,
                    isCompleted: nestedSubtaskMatch.isCompleted,
                    status: nestedSubtaskMatch.status,
                    metadata: currentMetadata
                )
                nestedSubtasks.append(enhancedNestedSubtask)
                continue
            }
            
            // If we reach here, the line doesn't match expected format
            // For non-heading lines, we'll be lenient and skip them
            // For heading lines that don't match the expected format, we'll throw an error
            if trimmedLine.hasPrefix("#") {
                throw MarkdownImportError.invalidMarkdownFormat("Line \(lineNumber + 1): '\(trimmedLine)'")
            }
            // Skip non-heading lines silently
        }
        
        return EnhancedMarkdownParseResult(tasks: tasks, subtasks: subtasks, nestedSubtasks: nestedSubtasks)
    }
    
    /// Parses an enhanced task line with status indicators
    private func parseEnhancedTaskLine(_ line: String, lineNumber: Int) throws -> EnhancedTaskMatch? {
        guard let match = enhancedTaskPattern.firstMatch(in: line, options: [], range: NSRange(location: 0, length: line.utf16.count)) else {
            return nil
        }
        
        let level = String(line[Range(match.range(at: 1), in: line)!])
        let checkbox = String(line[Range(match.range(at: 2), in: line)!])
        let title = String(line[Range(match.range(at: 3), in: line)!]).trimmingCharacters(in: .whitespaces)
        
        // Only process level 1 tasks
        guard level == "#" else { return nil }
        
        let isCompleted = checkbox == "x"
        let status = match.range(at: 4).location != NSNotFound ? 
            String(line[Range(match.range(at: 4), in: line)!]).trimmingCharacters(in: .whitespaces) : nil
        
        return EnhancedTaskMatch(title: title, isCompleted: isCompleted, status: status)
    }
    
    /// Parses an enhanced subtask line with status indicators
    private func parseEnhancedSubtaskLine(_ line: String, lineNumber: Int, parentTaskTitle: String?) throws -> EnhancedSubtaskMatch? {
        guard let match = enhancedTaskPattern.firstMatch(in: line, options: [], range: NSRange(location: 0, length: line.utf16.count)) else {
            return nil
        }
        
        let level = String(line[Range(match.range(at: 1), in: line)!])
        let checkbox = String(line[Range(match.range(at: 2), in: line)!])
        let title = String(line[Range(match.range(at: 3), in: line)!]).trimmingCharacters(in: .whitespaces)
        
        // Only process level 2 subtasks
        guard level == "##" else { return nil }
        
        let isCompleted = checkbox == "x"
        let status = match.range(at: 4).location != NSNotFound ? 
            String(line[Range(match.range(at: 4), in: line)!]).trimmingCharacters(in: .whitespaces) : nil
        
        return EnhancedSubtaskMatch(title: title, isCompleted: isCompleted, status: status)
    }
    
    /// Parses an enhanced nested subtask line with status indicators
    private func parseEnhancedNestedSubtaskLine(_ line: String, lineNumber: Int, parentTaskTitle: String?, parentSubtaskTitle: String?) throws -> EnhancedNestedSubtaskMatch? {
        guard let match = enhancedTaskPattern.firstMatch(in: line, options: [], range: NSRange(location: 0, length: line.utf16.count)) else {
            return nil
        }
        
        let level = String(line[Range(match.range(at: 1), in: line)!])
        let checkbox = String(line[Range(match.range(at: 2), in: line)!])
        let title = String(line[Range(match.range(at: 3), in: line)!]).trimmingCharacters(in: .whitespaces)
        
        // Only process level 3 nested subtasks
        guard level == "###" else { return nil }
        
        let isCompleted = checkbox == "x"
        let status = match.range(at: 4).location != NSNotFound ? 
            String(line[Range(match.range(at: 4), in: line)!]).trimmingCharacters(in: .whitespaces) : nil
        
        return EnhancedNestedSubtaskMatch(title: title, isCompleted: isCompleted, status: status)
    }
    
    /// Parses a metadata line
    private func parseMetadataLine(_ line: String) throws -> MetadataMatch? {
        guard let match = metadataPattern.firstMatch(in: line, options: [], range: NSRange(location: 0, length: line.utf16.count)) else {
            return nil
        }
        
        let key = String(line[Range(match.range(at: 1), in: line)!])
        let value = String(line[Range(match.range(at: 2), in: line)!]).trimmingCharacters(in: .whitespaces)
        
        return MetadataMatch(key: key, value: value)
    }
    
    /// Exports enhanced markdown with status indicators and metadata
    func exportEnhancedMarkdown(_ result: EnhancedMarkdownParseResult) -> String {
        var markdown = ""
        
        // Export tasks
        for task in result.tasks {
            let checkbox = task.isCompleted ? "[x]" : "[ ]"
            let status = task.status ?? ""
            markdown += "# \(checkbox) \(task.title)\(status.isEmpty ? "" : " \(status)")\n"
            
            // Export task metadata
            for (key, value) in task.metadata {
                markdown += "- **\(key)**: \(value)\n"
            }
            
            // Export subtasks for this task
            let taskSubtasks = result.subtasks.filter { subtask in
                // Simple heuristic: check if subtask title starts with task number
                let taskNumber = extractTaskNumber(from: task.title)
                let subtaskNumber = extractTaskNumber(from: subtask.title)
                return subtaskNumber.hasPrefix(taskNumber)
            }
            
            for subtask in taskSubtasks {
                let subtaskCheckbox = subtask.isCompleted ? "[x]" : "[ ]"
                let subtaskStatus = subtask.status ?? ""
                markdown += "## \(subtaskCheckbox) \(subtask.title)\(subtaskStatus.isEmpty ? "" : " \(subtaskStatus)")\n"
                
                // Export subtask metadata
                for (key, value) in subtask.metadata {
                    markdown += "- **\(key)**: \(value)\n"
                }
                
                // Export nested subtasks for this subtask
                let nestedSubtasks = result.nestedSubtasks.filter { nestedSubtask in
                    // Simple heuristic: check if nested subtask title starts with subtask number
                    let subtaskNumber = extractTaskNumber(from: subtask.title)
                    let nestedNumber = extractTaskNumber(from: nestedSubtask.title)
                    return nestedNumber.hasPrefix(subtaskNumber)
                }
                
                for nestedSubtask in nestedSubtasks {
                    let nestedCheckbox = nestedSubtask.isCompleted ? "[x]" : "[ ]"
                    let nestedStatus = nestedSubtask.status ?? ""
                    markdown += "### \(nestedCheckbox) \(nestedSubtask.title)\(nestedStatus.isEmpty ? "" : " \(nestedStatus)")\n"
                    
                    // Export nested subtask metadata
                    for (key, value) in nestedSubtask.metadata {
                        markdown += "- **\(key)**: \(value)\n"
                    }
                }
            }
            
            markdown += "\n"
        }
        
        return markdown.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// Extracts task number from title (e.g., "1.1.1" from "1.1.1 Extract task list view component")
    private func extractTaskNumber(from title: String) -> String {
        let components = title.components(separatedBy: " ")
        guard let firstComponent = components.first else { return "" }
        
        // Check if first component looks like a task number (e.g., "1.1.1")
        if firstComponent.range(of: #"^\d+(\.\d+)*$"#, options: .regularExpression) != nil {
            return firstComponent
        }
        
        return ""
    }

    // MARK: - Public Methods
    
    /// Parses markdown content and extracts tasks and subtasks
    /// - Parameter markdown: The markdown content to parse
    /// - Returns: A `MarkdownParseResult` containing parsed tasks and subtasks
    /// - Throws: `MarkdownImportError` if parsing fails
    func parseMarkdown(_ markdown: String) throws -> MarkdownParseResult {
        guard !markdown.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return MarkdownParseResult(tasks: [], subtasks: [], nestedSubtasks: [])
        }
        
        let lines = markdown.components(separatedBy: .newlines)
        var tasks: [ParsedMarkdownTask] = []
        var subtasks: [ParsedMarkdownSubtask] = []
        var nestedSubtasks: [ParsedMarkdownNestedSubtask] = []
        var currentTaskTitle: String?
        var currentSubtaskTitle: String?
        
        for (lineNumber, line) in lines.enumerated() {
            let trimmedLine = line.trimmingCharacters(in: .whitespacesAndNewlines)
            
            // Skip empty lines
            guard !trimmedLine.isEmpty else { continue }
            
            // Check if this is a task heading (level 1)
            if let taskMatch = try? parseTaskLine(trimmedLine, lineNumber: lineNumber) {
                currentTaskTitle = taskMatch.title
                currentSubtaskTitle = nil // Reset subtask context when new task starts
                tasks.append(taskMatch)
                continue
            }
            
            // Check if this is a subtask heading (level 2)
            if let subtaskMatch = try? parseSubtaskLine(trimmedLine, lineNumber: lineNumber, parentTaskTitle: currentTaskTitle) {
                currentSubtaskTitle = subtaskMatch.title
                subtasks.append(subtaskMatch)
                continue
            }
            
            // Check if this is a nested subtask heading (level 3 only)
            if let nestedSubtaskMatch = try? parseNestedSubtaskLine(trimmedLine, lineNumber: lineNumber, parentTaskTitle: currentTaskTitle, parentSubtaskTitle: currentSubtaskTitle) {
                nestedSubtasks.append(nestedSubtaskMatch)
                continue
            }
            
            // If we reach here, the line doesn't match expected format
            // For non-heading lines, we'll be lenient and skip them
            // For heading lines that don't match the expected format, we'll throw an error
            if trimmedLine.hasPrefix("#") {
                throw MarkdownImportError.invalidMarkdownFormat("Line \(lineNumber + 1): '\(trimmedLine)'")
            }
            // Skip non-heading lines silently
        }
        
        return MarkdownParseResult(tasks: tasks, subtasks: subtasks, nestedSubtasks: nestedSubtasks)
    }
    
    /// Imports parsed markdown content into the app's task management system
    /// - Parameter markdown: The markdown content to import
    /// - Returns: A `MarkdownImportResult` containing the imported tasks and subtasks
    /// - Throws: `MarkdownImportError` if import fails
    func importMarkdown(_ markdown: String) throws -> MarkdownImportResult {
        let parseResult = try parseMarkdown(markdown)
        
        var importedTasks: [UserTask] = []
        var importedSubtasks: [Subtask] = []
        var importedNestedSubtasks: [Subtask] = []
        
        // Import tasks
        for parsedTask in parseResult.tasks {
            let task = TaskManager.shared.createTask(
                title: parsedTask.title,
                priority: .medium // Default priority
            )
            
            // Set completion status using toggle method
            if parsedTask.isCompleted {
                TaskManager.shared.toggleTaskCompletion(task)
            }
            
            // Get the updated task from the manager to ensure we have the correct completion status
            if let updatedTask = TaskManager.shared.tasks.first(where: { $0.id == task.id }) {
                importedTasks.append(updatedTask)
            } else {
                importedTasks.append(task)
            }
        }
        
        // Import subtasks
        for parsedSubtask in parseResult.subtasks {
            // Find the parent task by title
            if let parentTask = importedTasks.first(where: { $0.title == parsedSubtask.parentTaskTitle }) {
                let subtask = SubtaskManager.shared.createSubtask(
                    title: parsedSubtask.title,
                    priority: .medium, // Default priority
                    for: parentTask
                )
                
                // Set completion status using toggle method
                if parsedSubtask.isCompleted {
                    SubtaskManager.shared.toggleSubtaskCompletion(subtask, for: parentTask)
                }
                
                // Get the updated subtask from the manager to ensure we have the correct completion status
                if let updatedSubtasks = SubtaskManager.shared.subtasksByTask[parentTask.id],
                   let updatedSubtask = updatedSubtasks.first(where: { $0.id == subtask.id }) {
                    importedSubtasks.append(updatedSubtask)
                } else {
                    importedSubtasks.append(subtask)
                }
            }
        }
        
        // Import nested subtasks
        for parsedNestedSubtask in parseResult.nestedSubtasks {
            // Find the parent task by title
            if let parentTask = importedTasks.first(where: { $0.title == parsedNestedSubtask.parentTaskTitle }) {
                // Find the parent subtask by title
                if let parentSubtask = importedSubtasks.first(where: { $0.title == parsedNestedSubtask.parentSubtaskTitle }) {
                    let nestedSubtask = SubtaskManager.shared.createNestedSubtask(
                        title: parsedNestedSubtask.title,
                        priority: .medium, // Default priority
                        for: parentSubtask,
                        in: parentTask
                    )
                    
                    // Set completion status using toggle method
                    if parsedNestedSubtask.isCompleted {
                        SubtaskManager.shared.toggleNestedSubtaskCompletion(nestedSubtask, for: parentSubtask, in: parentTask)
                    }
                    
                    // Get the updated nested subtask from the manager to ensure we have the correct completion status
                    if let updatedNestedSubtasks = SubtaskManager.shared.nestedSubtasksBySubtask[parentSubtask.id],
                       let updatedNestedSubtask = updatedNestedSubtasks.first(where: { $0.id == nestedSubtask.id }) {
                        importedNestedSubtasks.append(updatedNestedSubtask)
                    } else {
                        importedNestedSubtasks.append(nestedSubtask)
                    }
                }
            }
        }
        
        return MarkdownImportResult(
            importedTasks: importedTasks,
            importedSubtasks: importedSubtasks,
            importedNestedSubtasks: importedNestedSubtasks,
            parseResult: parseResult
        )
    }
    
    /// Validates markdown content without importing
    /// - Parameter markdown: The markdown content to validate
    /// - Returns: A `MarkdownValidationResult` indicating validity and any errors
    /// - Throws: `MarkdownImportError` if validation fails
    func validateMarkdown(_ markdown: String) throws -> MarkdownValidationResult {
        guard !markdown.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return MarkdownValidationResult(isValid: true)
        }
        
        let lines = markdown.components(separatedBy: .newlines)
        var errors: [MarkdownImportError] = []
        let warnings: [String] = []
        
        for (lineNumber, line) in lines.enumerated() {
            let trimmedLine = line.trimmingCharacters(in: .whitespacesAndNewlines)
            
            // Skip empty lines
            guard !trimmedLine.isEmpty else { continue }
            
            // Check if line starts with # (potential heading)
            if trimmedLine.hasPrefix("#") {
                // Try to parse as task first
                if let _ = try? parseTaskLine(trimmedLine, lineNumber: lineNumber) {
                    continue
                }
                
                // Try to parse as subtask
                if let _ = try? parseSubtaskLine(trimmedLine, lineNumber: lineNumber, parentTaskTitle: nil) {
                    continue
                }
                
                // Try to parse as nested subtask
                if let _ = try? parseNestedSubtaskLine(trimmedLine, lineNumber: lineNumber, parentTaskTitle: nil, parentSubtaskTitle: nil) {
                    continue
                }
                
                // Check if this is a level 4+ heading (not supported for now)
                if trimmedLine.hasPrefix("####") || trimmedLine.hasPrefix("#####") || trimmedLine.hasPrefix("######") {
                    // For now, we'll treat level 4+ headings as warnings, not errors
                    continue
                }
                
                // If we can't parse it as any of the three, it's an invalid format
                errors.append(.invalidMarkdownFormat("Line \(lineNumber + 1): '\(trimmedLine)'"))
            }
        }
        
        let isValid = errors.isEmpty
        return MarkdownValidationResult(isValid: isValid, errors: errors, warnings: warnings)
    }
    
    // MARK: - Private Methods
    
    /// Parses a single line as a task heading
    /// - Parameters:
    ///   - line: The line to parse
    ///   - lineNumber: The line number for error reporting
    /// - Returns: A `ParsedMarkdownTask` if parsing succeeds
    /// - Throws: `MarkdownImportError` if parsing fails
    private func parseTaskLine(_ line: String, lineNumber: Int) throws -> ParsedMarkdownTask {
        let range = NSRange(location: 0, length: line.utf16.count)
        
        guard let match = taskPattern.firstMatch(in: line, options: [], range: range) else {
            throw MarkdownImportError.invalidMarkdownFormat("Line \(lineNumber + 1): '\(line)'")
        }
        
        // Extract heading level
        let headingLevelRange = match.range(at: 1)
        let headingLevel = String(line[Range(headingLevelRange, in: line)!]).count
        
        // Validate heading level
        guard headingLevel == 1 else {
            throw MarkdownImportError.invalidHeadingLevel(headingLevel)
        }
        
        // Extract checkbox status
        let checkboxRange = match.range(at: 2)
        let checkboxContent = String(line[Range(checkboxRange, in: line)!])
        let isCompleted = checkboxContent == "x"
        
        // Extract task title
        let titleRange = match.range(at: 3)
        let title = String(line[Range(titleRange, in: line)!]).trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Validate title
        guard !title.isEmpty else {
            throw MarkdownImportError.emptyTaskTitle("Line \(lineNumber + 1)")
        }
        
        return ParsedMarkdownTask(
            title: title,
            isCompleted: isCompleted,
            level: headingLevel,
            lineNumber: lineNumber
        )
    }
    
    /// Parses a single line as a subtask heading
    /// - Parameters:
    ///   - line: The line to parse
    ///   - lineNumber: The line number for error reporting
    ///   - parentTaskTitle: The title of the parent task
    /// - Returns: A `ParsedMarkdownSubtask` if parsing succeeds
    /// - Throws: `MarkdownImportError` if parsing fails
    private func parseSubtaskLine(_ line: String, lineNumber: Int, parentTaskTitle: String?) throws -> ParsedMarkdownSubtask {
        let range = NSRange(location: 0, length: line.utf16.count)
        
        guard let match = subtaskPattern.firstMatch(in: line, options: [], range: range) else {
            throw MarkdownImportError.invalidMarkdownFormat("Line \(lineNumber + 1): '\(line)'")
        }
        
        // Extract heading level
        let headingLevelRange = match.range(at: 1)
        let headingLevel = String(line[Range(headingLevelRange, in: line)!]).count
        
        // Validate heading level (must be 2 or higher for subtasks)
        guard headingLevel >= 2 else {
            throw MarkdownImportError.invalidHeadingLevel(headingLevel)
        }
        
        // Extract checkbox status
        let checkboxRange = match.range(at: 2)
        let checkboxContent = String(line[Range(checkboxRange, in: line)!])
        let isCompleted = checkboxContent == "x"
        
        // Extract subtask title
        let titleRange = match.range(at: 3)
        let title = String(line[Range(titleRange, in: line)!]).trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Validate title
        guard !title.isEmpty else {
            throw MarkdownImportError.emptyTaskTitle("Line \(lineNumber + 1)")
        }
        
        // Use parent task title or default
        let effectiveParentTitle = parentTaskTitle ?? "Unknown Task"
        
        return ParsedMarkdownSubtask(
            title: title,
            isCompleted: isCompleted,
            level: headingLevel,
            lineNumber: lineNumber,
            parentTaskTitle: effectiveParentTitle
        )
    }
    
    /// Parses a single line as a nested subtask heading
    /// - Parameters:
    ///   - line: The line to parse
    ///   - lineNumber: The line number for error reporting
    ///   - parentTaskTitle: The title of the parent task
    ///   - parentSubtaskTitle: The title of the parent subtask
    /// - Returns: A `ParsedMarkdownNestedSubtask` if parsing succeeds
    /// - Throws: `MarkdownImportError` if parsing fails
    private func parseNestedSubtaskLine(_ line: String, lineNumber: Int, parentTaskTitle: String?, parentSubtaskTitle: String?) throws -> ParsedMarkdownNestedSubtask {
        let range = NSRange(location: 0, length: line.utf16.count)
        
        guard let match = nestedSubtaskPattern.firstMatch(in: line, options: [], range: range) else {
            throw MarkdownImportError.invalidMarkdownFormat("Line \(lineNumber + 1): '\(line)'")
        }
        
        // Extract heading level
        let headingLevelRange = match.range(at: 1)
        let headingLevel = String(line[Range(headingLevelRange, in: line)!]).count
        
        // Validate heading level (must be 3 or higher for nested subtasks)
        guard headingLevel >= 3 else {
            throw MarkdownImportError.invalidHeadingLevel(headingLevel)
        }
        
        // Extract checkbox status
        let checkboxRange = match.range(at: 2)
        let checkboxContent = String(line[Range(checkboxRange, in: line)!])
        let isCompleted = checkboxContent == "x"
        
        // Extract nested subtask title
        let titleRange = match.range(at: 3)
        let title = String(line[Range(titleRange, in: line)!]).trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Validate title
        guard !title.isEmpty else {
            throw MarkdownImportError.emptyTaskTitle("Line \(lineNumber + 1)")
        }
        
        // Use parent task title and subtask title or default
        let effectiveParentTaskTitle = parentTaskTitle ?? "Unknown Task"
        let effectiveParentSubtaskTitle = parentSubtaskTitle ?? "Unknown Subtask"
        
        return ParsedMarkdownNestedSubtask(
            title: title,
            isCompleted: isCompleted,
            level: headingLevel,
            lineNumber: lineNumber,
            parentTaskTitle: effectiveParentTaskTitle,
            parentSubtaskTitle: effectiveParentSubtaskTitle
        )
    }
}

// MARK: - Enhanced Markdown Data Models

/// Result of parsing enhanced markdown content
public struct EnhancedMarkdownParseResult {
    public let tasks: [EnhancedParsedTask]
    public let subtasks: [EnhancedParsedSubtask]
    public let nestedSubtasks: [EnhancedParsedNestedSubtask]
    
    public init(tasks: [EnhancedParsedTask], subtasks: [EnhancedParsedSubtask], nestedSubtasks: [EnhancedParsedNestedSubtask]) {
        self.tasks = tasks
        self.subtasks = subtasks
        self.nestedSubtasks = nestedSubtasks
    }
}

/// Enhanced parsed task with status and metadata
public struct EnhancedParsedTask {
    public let title: String
    public let isCompleted: Bool
    public let status: String?
    public let metadata: [String: String]
    
    public init(title: String, isCompleted: Bool, status: String?, metadata: [String: String]) {
        self.title = title
        self.isCompleted = isCompleted
        self.status = status
        self.metadata = metadata
    }
}

/// Enhanced parsed subtask with status and metadata
public struct EnhancedParsedSubtask {
    public let title: String
    public let isCompleted: Bool
    public let status: String?
    public let metadata: [String: String]
    
    public init(title: String, isCompleted: Bool, status: String?, metadata: [String: String]) {
        self.title = title
        self.isCompleted = isCompleted
        self.status = status
        self.metadata = metadata
    }
}

/// Enhanced parsed nested subtask with status and metadata
public struct EnhancedParsedNestedSubtask {
    public let title: String
    public let isCompleted: Bool
    public let status: String?
    public let metadata: [String: String]
    
    public init(title: String, isCompleted: Bool, status: String?, metadata: [String: String]) {
        self.title = title
        self.isCompleted = isCompleted
        self.status = status
        self.metadata = metadata
    }
}

// MARK: - Enhanced Markdown Match Types

/// Match result for enhanced task parsing
private struct EnhancedTaskMatch {
    let title: String
    let isCompleted: Bool
    let status: String?
}

/// Match result for enhanced subtask parsing
private struct EnhancedSubtaskMatch {
    let title: String
    let isCompleted: Bool
    let status: String?
}

/// Match result for enhanced nested subtask parsing
private struct EnhancedNestedSubtaskMatch {
    let title: String
    let isCompleted: Bool
    let status: String?
}

/// Match result for metadata parsing
private struct MetadataMatch {
    let key: String
    let value: String
}

// MARK: - Extensions

extension MarkdownImporter {
    
    /// Imports markdown from a file URL
    /// - Parameter fileURL: The URL of the markdown file to import
    /// - Returns: A `MarkdownImportResult` containing the imported tasks and subtasks
    /// - Throws: `MarkdownImportError` if import fails
    func importMarkdownFromFile(_ fileURL: URL) throws -> MarkdownImportResult {
        let markdownContent = try String(contentsOf: fileURL, encoding: .utf8)
        return try importMarkdown(markdownContent)
    }
    
    /// Exports current tasks to markdown format
    /// - Returns: A markdown string representation of current tasks
    func exportTasksToMarkdown() -> String {
        let tasks = TaskManager.shared.tasks
        var markdown = ""
        
        for task in tasks {
            let checkbox = task.isCompleted ? "[x]" : "[ ]"
            markdown += "# \(checkbox) \(task.title)\n"
            
            let subtasks = SubtaskManager.shared.getSubtasks(for: task)
            for subtask in subtasks {
                let subtaskCheckbox = subtask.isCompleted ? "[x]" : "[ ]"
                markdown += "## \(subtaskCheckbox) \(subtask.title)\n"
                
                // Export nested subtasks
                let nestedSubtasks = SubtaskManager.shared.getNestedSubtasks(for: subtask, in: task)
                for nestedSubtask in nestedSubtasks {
                    let nestedSubtaskCheckbox = nestedSubtask.isCompleted ? "[x]" : "[ ]"
                    markdown += "### \(nestedSubtaskCheckbox) \(nestedSubtask.title)\n"
                }
            }
            
            markdown += "\n"
        }
        
        return markdown.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// Exports tasks to markdown with custom formatting options
    /// - Parameters:
    ///   - includeCompleted: Whether to include completed tasks
    ///   - includeSubtasks: Whether to include subtasks
    ///   - sortByPriority: Whether to sort tasks by priority
    /// - Returns: A formatted markdown string
    func exportTasksToMarkdown(
        includeCompleted: Bool = true,
        includeSubtasks: Bool = true,
        sortByPriority: Bool = false
    ) -> String {
        var tasks = TaskManager.shared.tasks
        
        // Filter completed tasks if needed
        if !includeCompleted {
            tasks = tasks.filter { !$0.isCompleted }
        }
        
        // Sort by priority if requested
        if sortByPriority {
            tasks.sort { $0.priority.rawValue > $1.priority.rawValue }
        }
        
        var markdown = ""
        
        for task in tasks {
            let checkbox = task.isCompleted ? "[x]" : "[ ]"
            markdown += "# \(checkbox) \(task.title)\n"
            
            if includeSubtasks {
                let subtasks = SubtaskManager.shared.getSubtasks(for: task)
                for subtask in subtasks {
                    let subtaskCheckbox = subtask.isCompleted ? "[x]" : "[ ]"
                    markdown += "## \(subtaskCheckbox) \(subtask.title)\n"
                    
                    // Export nested subtasks
                    let nestedSubtasks = SubtaskManager.shared.getNestedSubtasks(for: subtask, in: task)
                    for nestedSubtask in nestedSubtasks {
                        let nestedSubtaskCheckbox = nestedSubtask.isCompleted ? "[x]" : "[ ]"
                        markdown += "### \(nestedSubtaskCheckbox) \(nestedSubtask.title)\n"
                    }
                }
            }
            
            markdown += "\n"
        }
        
        return markdown.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    /// Gets statistics about the markdown content
    /// - Parameter markdown: The markdown content to analyze
    /// - Returns: A dictionary with statistics about the content
    func getMarkdownStatistics(_ markdown: String) -> [String: Any] {
        do {
            let result = try parseMarkdown(markdown)
            let totalTasks = result.tasks.count
            let totalSubtasks = result.subtasks.count
            let totalNestedSubtasks = result.nestedSubtasks.count
            let completedTasks = result.tasks.filter { $0.isCompleted }.count
            let completedSubtasks = result.subtasks.filter { $0.isCompleted }.count
            let completedNestedSubtasks = result.nestedSubtasks.filter { $0.isCompleted }.count
            
            return [
                "totalTasks": totalTasks,
                "totalSubtasks": totalSubtasks,
                "totalNestedSubtasks": totalNestedSubtasks,
                "completedTasks": completedTasks,
                "completedSubtasks": completedSubtasks,
                "completedNestedSubtasks": completedNestedSubtasks,
                "completionRate": totalTasks > 0 ? Double(completedTasks) / Double(totalTasks) : 0.0,
                "subtaskCompletionRate": totalSubtasks > 0 ? Double(completedSubtasks) / Double(totalSubtasks) : 0.0,
                "nestedSubtaskCompletionRate": totalNestedSubtasks > 0 ? Double(completedNestedSubtasks) / Double(totalNestedSubtasks) : 0.0
            ]
        } catch {
            return ["error": error.localizedDescription]
        }
    }
}
