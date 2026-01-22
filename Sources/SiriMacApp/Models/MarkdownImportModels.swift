import Foundation

// MARK: - Markdown Import Models

/// Represents a parsed markdown task structure
public struct ParsedMarkdownTask: Identifiable, Codable {
    public let id: String
    public let title: String
    public let isCompleted: Bool
    public let level: Int
    public let lineNumber: Int
    
    public init(title: String, isCompleted: Bool, level: Int, lineNumber: Int) {
        self.id = UUID().uuidString
        self.title = title
        self.isCompleted = isCompleted
        self.level = level
        self.lineNumber = lineNumber
    }
}

/// Represents a parsed markdown subtask structure
public struct ParsedMarkdownSubtask: Identifiable, Codable {
    public let id: String
    public let title: String
    public let isCompleted: Bool
    public let level: Int
    public let lineNumber: Int
    public let parentTaskTitle: String
    
    public init(title: String, isCompleted: Bool, level: Int, lineNumber: Int, parentTaskTitle: String) {
        self.id = UUID().uuidString
        self.title = title
        self.isCompleted = isCompleted
        self.level = level
        self.lineNumber = lineNumber
        self.parentTaskTitle = parentTaskTitle
    }
}

/// Represents a parsed markdown nested subtask structure
public struct ParsedMarkdownNestedSubtask: Identifiable, Codable {
    public let id: String
    public let title: String
    public let isCompleted: Bool
    public let level: Int
    public let lineNumber: Int
    public let parentTaskTitle: String
    public let parentSubtaskTitle: String
    
    public init(title: String, isCompleted: Bool, level: Int, lineNumber: Int, parentTaskTitle: String, parentSubtaskTitle: String) {
        self.id = UUID().uuidString
        self.title = title
        self.isCompleted = isCompleted
        self.level = level
        self.lineNumber = lineNumber
        self.parentTaskTitle = parentTaskTitle
        self.parentSubtaskTitle = parentSubtaskTitle
    }
}

/// Result of parsing markdown content
public struct MarkdownParseResult: Codable {
    public let tasks: [ParsedMarkdownTask]
    public let subtasks: [ParsedMarkdownSubtask]
    public let nestedSubtasks: [ParsedMarkdownNestedSubtask]
    
    public init(tasks: [ParsedMarkdownTask], subtasks: [ParsedMarkdownSubtask], nestedSubtasks: [ParsedMarkdownNestedSubtask]) {
        self.tasks = tasks
        self.subtasks = subtasks
        self.nestedSubtasks = nestedSubtasks
    }
}

/// Result of importing markdown content into the app
struct MarkdownImportResult {
    let importedTasks: [UserTask]
    let importedSubtasks: [Subtask]
    let importedNestedSubtasks: [Subtask]
    let parseResult: MarkdownParseResult
    
    init(importedTasks: [UserTask], importedSubtasks: [Subtask], importedNestedSubtasks: [Subtask], parseResult: MarkdownParseResult) {
        self.importedTasks = importedTasks
        self.importedSubtasks = importedSubtasks
        self.importedNestedSubtasks = importedNestedSubtasks
        self.parseResult = parseResult
    }
}

// MARK: - Markdown Import Errors

/// Errors that can occur during markdown import operations
public enum MarkdownImportError: LocalizedError, Equatable {
    case invalidMarkdownFormat(String)
    case malformedCheckbox(String)
    case unclosedBracket(String)
    case invalidHeadingLevel(Int)
    case emptyTaskTitle(String)
    case parsingFailed(String)
    
    public var errorDescription: String? {
        switch self {
        case .invalidMarkdownFormat(let details):
            return "Invalid markdown format: \(details)"
        case .malformedCheckbox(let details):
            return "Malformed checkbox: \(details)"
        case .unclosedBracket(let details):
            return "Unclosed bracket: \(details)"
        case .invalidHeadingLevel(let level):
            return "Invalid heading level: \(level)"
        case .emptyTaskTitle(let details):
            return "Empty task title: \(details)"
        case .parsingFailed(let details):
            return "Parsing failed: \(details)"
        }
    }
    
    public var failureReason: String? {
        switch self {
        case .invalidMarkdownFormat:
            return "The markdown content does not follow the expected task format"
        case .malformedCheckbox:
            return "Checkbox format is invalid (should be [ ] or [x])"
        case .unclosedBracket:
            return "Brackets are not properly closed"
        case .invalidHeadingLevel:
            return "Heading level is outside the valid range"
        case .emptyTaskTitle:
            return "Task title cannot be empty"
        case .parsingFailed:
            return "An error occurred during the parsing process"
        }
    }
    
    public var recoverySuggestion: String? {
        switch self {
        case .invalidMarkdownFormat:
            return "Ensure your markdown follows the format: # [ ] Task Title"
        case .malformedCheckbox:
            return "Use [ ] for incomplete tasks and [x] for completed tasks"
        case .unclosedBracket:
            return "Ensure all brackets are properly closed: [ ] or [x]"
        case .invalidHeadingLevel:
            return "Use heading levels 1-6 (# through ######)"
        case .emptyTaskTitle:
            return "Provide a meaningful title for each task"
        case .parsingFailed:
            return "Check the markdown syntax and try again"
        }
    }
}

// MARK: - Markdown Validation Result

/// Result of markdown validation
public struct MarkdownValidationResult {
    public let isValid: Bool
    public let errors: [MarkdownImportError]
    public let warnings: [String]
    
    public init(isValid: Bool, errors: [MarkdownImportError] = [], warnings: [String] = []) {
        self.isValid = isValid
        self.errors = errors
        self.warnings = warnings
    }
}
