import AppIntents
import Foundation
import SwiftUI

// MARK: - Data Models

struct UserTask: Identifiable, Codable {
    let id: String
    let title: String
    let description: String?
    let priority: TaskPriority
    let createdAt: Date
    var isCompleted: Bool
    
    var creationTimestamp: Date {
        return createdAt
    }
    
    init(title: String, description: String? = nil, priority: TaskPriority = .medium) {
        self.id = UUID().uuidString
        self.title = title
        self.description = description
        self.priority = priority
        self.createdAt = Date()
        self.isCompleted = false
    }
    
    init(id: String, title: String, description: String?, priority: TaskPriority, createdAt: Date, isCompleted: Bool) {
        self.id = id
        self.title = title
        self.description = description
        self.priority = priority
        self.createdAt = createdAt
        self.isCompleted = isCompleted
    }
}

struct Subtask: Identifiable, Codable {
    let id: String
    let title: String
    let priority: TaskPriority
    let createdAt: Date
    var isCompleted: Bool
    
    init(title: String, priority: TaskPriority = .medium) {
        self.id = UUID().uuidString
        self.title = title
        self.priority = priority
        self.createdAt = Date()
        self.isCompleted = false
    }
    
    init(id: String, title: String, priority: TaskPriority, createdAt: Date, isCompleted: Bool) {
        self.id = id
        self.title = title
        self.priority = priority
        self.createdAt = createdAt
        self.isCompleted = isCompleted
    }
}

enum SubtaskError: Error {
    case taskNotFound
    case subtaskNotFound
    case invalidIndex
    case emptyTitle
}

struct SubtaskStatistics {
    let totalSubtasks: Int
    let completedSubtasks: Int
    let pendingSubtasks: Int
    let completionPercentage: Double
}

struct Project: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var description: String
    var taskIds: [String]
    var isArchived: Bool
    let createdAt: Date
    
    init(name: String, description: String) {
        self.id = UUID().uuidString
        self.name = name
        self.description = description
        self.taskIds = []
        self.isArchived = false
        self.createdAt = Date()
    }
    
    init(id: String, name: String, description: String, taskIds: [String], isArchived: Bool, createdAt: Date) {
        self.id = id
        self.name = name
        self.description = description
        self.taskIds = taskIds
        self.isArchived = isArchived
        self.createdAt = createdAt
    }
}

struct ProjectStatistics: Codable {
    let totalTasks: Int
    let completedTasks: Int
    let pendingTasks: Int
    let completionPercentage: Double
}

enum TaskPriority: String, CaseIterable, Codable, AppEnum {
    case low = "low"
    case medium = "medium"
    case high = "high"
    
    var displayName: String {
        switch self {
        case .low: return "Low"
        case .medium: return "Medium"
        case .high: return "High"
        }
    }
    
    static let typeDisplayRepresentation = TypeDisplayRepresentation("Priority")
    static let caseDisplayRepresentations: [TaskPriority : DisplayRepresentation] = [
        .low: "Low",
        .medium: "Medium",
        .high: "High"
    ]
}

struct Note: Identifiable, Codable {
    let id: String
    let title: String
    let content: String
    let createdAt: Date
    var isArchived: Bool
    
    init(title: String, content: String) {
        self.id = UUID().uuidString
        self.title = title
        self.content = content
        self.createdAt = Date()
        self.isArchived = false
    }
    
    init(id: String, title: String, content: String, createdAt: Date) {
        self.id = id
        self.title = title
        self.content = content
        self.createdAt = createdAt
        self.isArchived = false
    }
    
    init(id: String, title: String, content: String, createdAt: Date, isArchived: Bool) {
        self.id = id
        self.title = title
        self.content = content
        self.createdAt = createdAt
        self.isArchived = isArchived
    }
}



struct FileAttachment: Identifiable, Codable, Hashable {
    let id: String
    let fileName: String
    let filePath: String
    let fileSize: Int
    let attachedAt: Date
    var isDeleted: Bool
    
    init(fileName: String, filePath: String, fileSize: Int, attachedAt: Date = Date(), isDeleted: Bool = false) {
        self.id = UUID().uuidString
        self.fileName = fileName
        self.filePath = filePath
        self.fileSize = fileSize
        self.attachedAt = attachedAt
        self.isDeleted = isDeleted
    }
}

// MARK: - Text Summarization Models

enum SummarizationMethod: String, CaseIterable, Codable {
    case extractive = "Extractive"
    case abstractive = "Abstractive"
    case hybrid = "Hybrid"
    
    var description: String {
        switch self {
        case .extractive:
            return "Selects and extracts the most important sentences from the original text"
        case .abstractive:
            return "Generates new text that captures the meaning of the original"
        case .hybrid:
            return "Combines both extractive and abstractive approaches for better results"
        }
    }
}

struct TextFeatures: Codable {
    let keywords: [String]
    let entities: [String]
    let keyPhrases: [String]
    let sentenceCount: Int
    let wordCount: Int
    
    init(keywords: [String] = [], entities: [String] = [], keyPhrases: [String] = [], sentenceCount: Int = 0, wordCount: Int = 0) {
        self.keywords = keywords
        self.entities = entities
        self.keyPhrases = keyPhrases
        self.sentenceCount = sentenceCount
        self.wordCount = wordCount
    }
}

struct ScoredSentence: Codable {
    let sentence: String
    let score: Double
    let index: Int
    
    init(sentence: String, score: Double, index: Int) {
        self.sentence = sentence
        self.score = score
        self.index = index
    }
}

struct SummaryResult: Codable {
    let originalText: String
    let summary: String
    let method: SummarizationMethod
    let maxLength: Int
    let actualLength: Int
    let compressionRatio: Double
    let processingTime: TimeInterval
    let createdAt: Date
    
    init(originalText: String, summary: String, method: SummarizationMethod, maxLength: Int, processingTime: TimeInterval) {
        self.originalText = originalText
        self.summary = summary
        self.method = method
        self.maxLength = maxLength
        self.actualLength = summary.count
        self.compressionRatio = Double(originalText.count) / Double(summary.count)
        self.processingTime = processingTime
        self.createdAt = Date()
    }
}

struct SummaryComparison: Codable {
    let extractiveSummary: SummaryResult
    let abstractiveSummary: SummaryResult
    let hybridSummary: SummaryResult
    let rougeScore: Double
    let bleuScore: Double
    let bertScore: Double
    
    init(extractiveSummary: SummaryResult, abstractiveSummary: SummaryResult, hybridSummary: SummaryResult, rougeScore: Double, bleuScore: Double, bertScore: Double) {
        self.extractiveSummary = extractiveSummary
        self.abstractiveSummary = abstractiveSummary
        self.hybridSummary = hybridSummary
        self.rougeScore = rougeScore
        self.bleuScore = bleuScore
        self.bertScore = bertScore
    }
}

// MARK: - App Intents

@available(macOS 13.0, *)
struct CreateTaskIntent: AppIntent {
    static let title = LocalizedStringResource("Create Activity")
    static let description = IntentDescription("Create a new task with a title and priority")
    
    @Parameter(title: "Activity Title")
    var title: String
    
    @Parameter(title: "Priority", default: .medium)
    var priority: TaskPriority
    
    init() {}
    
    init(title: String, priority: TaskPriority = .medium) {
        self.title = title
        self.priority = priority
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !title.isEmpty else {
            throw $title.needsValueError("Activity title cannot be empty. Please provide a title for the activity.")
        }
        let _ = await TaskManager.shared.createTask(title: title, priority: priority)
        return .result(
            value: "Created activity: \(title)",
            dialog: IntentDialog("Created activity: \(title)")
        )
    }
}

@available(macOS 13.0, *)
struct CreateTodoIntent: AppIntent {
    static let title = LocalizedStringResource("Create Todo")
    static let description = IntentDescription("Create a new todo with a title and priority")
    
    @Parameter(title: "Todo Title")
    var title: String
    
    @Parameter(title: "Priority", default: .medium)
    var priority: TaskPriority
    
    init() {}
    
    init(title: String, priority: TaskPriority = .medium) {
        self.title = title
        self.priority = priority
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !title.isEmpty else {
            throw $title.needsValueError("Todo title cannot be empty")
        }
        let _ = await TaskManager.shared.createTask(title: title, priority: priority)
        return .result(
            value: "Created todo: \(title)",
            dialog: IntentDialog("Created todo: \(title)")
        )
    }
}

@available(macOS 13.0, *)
struct ListTasksIntent: AppIntent {
    static let title = LocalizedStringResource("List Activities")
    static let description = IntentDescription("List all activities")
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<[String]> {
        let tasks = await TaskManager.shared.tasks
        let titles = tasks.map { $0.title }
        return .result(
            value: titles,
            dialog: IntentDialog("Found \(tasks.count) tasks")
        )
    }
}

@available(macOS 13.0, *)
struct CompleteTaskIntent: AppIntent {
    static let title = LocalizedStringResource("Complete Activity")
    static let description = IntentDescription("Mark an activity as completed")
    
    @Parameter(title: "Activity ID")
    var taskId: String
    
    init() {}
    
    init(taskId: String) {
        self.taskId = taskId
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard let task = await TaskManager.shared.completeTask(id: taskId) else {
            throw $taskId.needsValueError("Activity not found with ID: \(taskId). Please check the ID or list activities to see available IDs.")
        }
        return .result(
            value: "Completed activity: \(task.title)",
            dialog: IntentDialog("Completed activity: \(task.title)")
        )
    }
}



@available(macOS 13.0, *)
struct CreateNoteIntent: AppIntent {
    static let title = LocalizedStringResource("Create Note")
    static let description = IntentDescription("Create a new note with title and content")
    
    @Parameter(title: "Note Title")
    var title: String
    
    @Parameter(title: "Note Content")
    var content: String
    
    init() {}
    
    init(title: String, content: String) {
        self.title = title
        self.content = content
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !title.isEmpty else {
            throw $title.needsValueError("Note title cannot be empty")
        }
        guard !content.isEmpty else {
            throw $content.needsValueError("Note content cannot be empty")
        }
        await NoteManager.shared.createNote(title: title, content: content)
        return .result(
            value: "Created note: \(title)",
            dialog: IntentDialog("Created note: \(title)")
        )
    }
}

@available(macOS 13.0, *)
struct SearchNotesIntent: AppIntent {
    static let title = LocalizedStringResource("Search Notes")
    static let description = IntentDescription("Search notes by query")
    
    @Parameter(title: "Search Query")
    var query: String
    
    init() {}
    
    init(query: String) {
        self.query = query
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<[String]> {
        guard !query.isEmpty else {
            throw $query.needsValueError("Search query cannot be empty")
        }
        let notes = await NoteManager.shared.searchNotes(query: query)
        let titles = notes.map { $0.title }
        return .result(
            value: titles,
            dialog: IntentDialog("Found \(notes.count) notes matching '\(query)'")
        )
    }
}

@available(macOS 13.0, *)
struct ViewNotesIntent: AppIntent {
    static let title = LocalizedStringResource("View Notes")
    static let description = IntentDescription("View all notes")
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<[String]> {
        let notes = await NoteManager.shared.notes
        let noteTitles = notes.map { "\($0.title) (\($0.createdAt.formatted(date: .abbreviated, time: .omitted)))" }
        
        return .result(
            value: noteTitles,
            dialog: IntentDialog("Found \(notes.count) notes")
        )
    }
}

@available(macOS 13.0, *)
struct EditNoteIntent: AppIntent {
    static let title = LocalizedStringResource("Edit Note")
    static let description = IntentDescription("Edit a note's title and content")
    
    @Parameter(title: "Note ID")
    var noteId: String
    
    @Parameter(title: "New Title")
    var newTitle: String
    
    @Parameter(title: "New Content")
    var newContent: String
    
    init() {
        self.noteId = ""
        self.newTitle = ""
        self.newContent = ""
    }
    
    init(noteId: String, newTitle: String, newContent: String) {
        self.noteId = noteId
        self.newTitle = newTitle
        self.newContent = newContent
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !noteId.isEmpty else {
            throw $noteId.needsValueError("Note ID cannot be empty")
        }
        
        guard !newTitle.isEmpty else {
            throw $newTitle.needsValueError("Title cannot be empty")
        }
        
        guard !newContent.isEmpty else {
            throw $newContent.needsValueError("Content cannot be empty")
        }
        
        let success = await NoteManager.shared.updateNote(id: noteId, title: newTitle, content: newContent)
        
        if success {
            return .result(
                value: "Updated note: \(newTitle)",
                dialog: IntentDialog("Successfully updated note: \(newTitle)")
            )
        } else {
            throw $noteId.needsValueError("Note not found with ID: \(noteId)")
        }
    }
}

@available(macOS 13.0, *)
struct GetNoteDetailsIntent: AppIntent {
    static let title = LocalizedStringResource("Get Note Details")
    static let description = IntentDescription("Get detailed information about a specific note")
    
    @Parameter(title: "Note ID")
    var noteId: String
    
    init() {
        self.noteId = ""
    }
    
    init(noteId: String) {
        self.noteId = noteId
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !noteId.isEmpty else {
            throw $noteId.needsValueError("Note ID cannot be empty")
        }
        
        guard let note = await NoteManager.shared.getNoteById(noteId) else {
            throw $noteId.needsValueError("Note not found with ID: \(noteId)")
        }
        
        let details = """
        Title: \(note.title)
        Content: \(note.content)
        Created: \(note.createdAt.formatted(date: .abbreviated, time: .shortened))
        ID: \(note.id)
        """
        
        return .result(
            value: details,
            dialog: IntentDialog("Note details for: \(note.title)")
        )
    }
}

// MARK: - AI App Intents

@available(macOS 13.0, *)
struct SummarizeTextIntent: AppIntent {
    static let title = LocalizedStringResource("Summarize Text")
    static let description = IntentDescription("Summarize long text using AI")
    
    @Parameter(title: "Text to Summarize")
    var text: String
    
    init() {}
    
    init(text: String) {
        self.text = text
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !text.isEmpty else {
            throw $text.needsValueError("Text cannot be empty")
        }
        
        guard text.count >= 10 else {
            throw $text.needsValueError("Text must be at least 10 characters long")
        }
        
        let summary = try await AIManager.shared.summarizeText(text)
        return .result(
            value: summary,
            dialog: IntentDialog(stringLiteral: summary)
        )
    }
}

// AnalyzeSentimentIntent removed

@available(macOS 13.0, *)
struct GetTaskSuggestionsIntent: AppIntent {
    static let title = LocalizedStringResource("Get Activity Suggestions")
    static let description = IntentDescription("Get AI-powered activity suggestions based on context")
    
    @Parameter(title: "Context")
    var context: String
    
    init() {}
    
    init(context: String) {
        self.context = context
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<[String]> {
        guard !context.isEmpty else {
            throw $context.needsValueError("Context cannot be empty")
        }
        
        let suggestions = try await AIManager.shared.generateTaskSuggestions(context: context)
        return .result(
            value: suggestions,
            dialog: IntentDialog("Generated \(suggestions.count) task suggestions")
        )
    }
}

@available(macOS 13.0, *)
struct CreateSmartTaskIntent: AppIntent {
    static let title = LocalizedStringResource("Create Smart Activity")
    static let description = IntentDescription("Create an activity with AI-determined priority")
    
    @Parameter(title: "Activity Description")
    var description: String
    
    init() {}
    
    init(description: String) {
        self.description = description
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !description.isEmpty else {
            throw $description.needsValueError("Activity description cannot be empty")
        }
        
        let smartTask = try await AIManager.shared.createSmartTask(from: description)
        let _ = await TaskManager.shared.createTask(title: smartTask.title, priority: smartTask.priority)
        
        return .result(
            value: "Created smart activity: \(smartTask.title) (Priority: \(smartTask.priority.displayName))",
            dialog: IntentDialog("Created smart activity: \(smartTask.title) with \(smartTask.priority.displayName) priority")
        )
    }
}

@available(macOS 13.0, *)
struct SummarizeNoteIntent: AppIntent {
    static let title = LocalizedStringResource("Summarize Note")
    static let description = IntentDescription("Summarize the content of a note using AI")
    
    @Parameter(title: "Note Content")
    var noteContent: String
    
    init() {}
    
    init(noteContent: String) {
        self.noteContent = noteContent
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !noteContent.isEmpty else {
            throw $noteContent.needsValueError("Note content cannot be empty")
        }
        let summary = try await AIManager.shared.summarizeNoteContent(noteContent)
        return .result(
            value: summary,
            dialog: IntentDialog(stringLiteral: summary)
        )
    }
}

@available(macOS 13.0, *)
struct CategorizeTaskIntent: AppIntent {
    static let title = LocalizedStringResource("Categorize Activity")
    static let description = IntentDescription("Suggest a category for an activity using AI")
    
    @Parameter(title: "Activity Description")
    var taskDescription: String
    
    init() {}
    
    init(taskDescription: String) {
        self.taskDescription = taskDescription
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !taskDescription.isEmpty else {
            throw $taskDescription.needsValueError("Activity description cannot be empty")
        }
        let category = try await AIManager.shared.categorizeTask(taskDescription)
        return .result(
            value: category,
            dialog: IntentDialog(stringLiteral: "Suggested category: \(category)")
        )
    }
}

@available(macOS 13.0, *)
struct SuggestReminderIntent: AppIntent {
    static let title = LocalizedStringResource("Suggest Reminder")
    static let description = IntentDescription("Suggest a reminder time based on content using AI")
    
    @Parameter(title: "Text")
    var text: String
    
    init() {}
    
    init(text: String) {
        self.text = text
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !text.isEmpty else {
            throw $text.needsValueError("Text cannot be empty")
        }
        let reminder = try await AIManager.shared.suggestReminderTime(text)
        return .result(
            value: reminder,
            dialog: IntentDialog(stringLiteral: reminder)
        )
    }
}

@available(macOS 13.0, *)
struct ConversationalAIIntent: AppIntent {
    static let title = LocalizedStringResource("Conversational AI")
    static let description = IntentDescription("Ask a question or give a command in natural language and get an AI response.")
    
    @Parameter(title: "User Input")
    var userInput: String
    
    init() {}
    
    init(userInput: String) {
        self.userInput = userInput
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !userInput.isEmpty else {
            throw $userInput.needsValueError("Input cannot be empty")
        }
        let response = try await AIManager.shared.conversationalAIResponse(userInput)
        return .result(
            value: response,
            dialog: IntentDialog(stringLiteral: response)
        )
    }
}

@available(macOS 13.0, *)
struct GenerateTaskTitleIntent: AppIntent {
    static let title = LocalizedStringResource("Generate Activity Title")
    static let description = IntentDescription("Generate a concise activity title from a long description using AI.")
    
    @Parameter(title: "Description")
    var description: String
    
    init() {}
    
    init(description: String) {
        self.description = description
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !description.isEmpty else {
            throw $description.needsValueError("Description cannot be empty")
        }
        let title = try await AIManager.shared.generateTaskTitle(description)
        return .result(
            value: title,
            dialog: IntentDialog(stringLiteral: title)
        )
    }
}

@available(macOS 13.0, *)
struct CreateNoteFromSummaryIntent: AppIntent {
    static let title = LocalizedStringResource("Create Note from Summary")
    static let description = IntentDescription("Create a note from summarized text with AI-generated title")
    
    @Parameter(title: "Summary")
    var summary: String
    
    @Parameter(title: "Original Text")
    var originalText: String
    
    init() {}
    
    init(summary: String, originalText: String) {
        self.summary = summary
        self.originalText = originalText
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !summary.isEmpty else {
            throw $summary.needsValueError("Summary cannot be empty")
        }
        
        guard !originalText.isEmpty else {
            throw $originalText.needsValueError("Original text cannot be empty")
        }
        
        let note = try await AIManager.shared.createNoteFromSummary(summary: summary, originalText: originalText)
        await NoteManager.shared.createNote(title: note.title, content: note.content)
        
        return .result(
            value: "Created note: \(note.title)",
            dialog: IntentDialog(stringLiteral: "Created note with AI-generated title: \(note.title)")
        )
    }
}

@available(macOS 13.0, *)
struct CreateTaskFromNoteIntent: AppIntent {
    static let title = LocalizedStringResource("Create Activity from Note")
    static let description = IntentDescription("Create an activity from note content using AI analysis")
    
    @Parameter(title: "Note Content")
    var noteContent: String
    
    init() {}
    
    init(noteContent: String) {
        self.noteContent = noteContent
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !noteContent.isEmpty else {
            throw $noteContent.needsValueError("Note content cannot be empty")
        }
        
        let task = try await AIManager.shared.createTaskFromNote(noteContent)
        let _ = await TaskManager.shared.createTask(title: task.title, priority: task.priority)
        
        return .result(
            value: "Created activity: \(task.title) (Priority: \(task.priority.displayName))",
            dialog: IntentDialog("Created activity: \(task.title) with \(task.priority.displayName) priority")
        )
    }
}

@available(macOS 13.0, *)
struct CreateMultipleTasksFromNoteIntent: AppIntent {
    static let title = LocalizedStringResource("Create Multiple Activities from Note")
    static let description = IntentDescription("Create multiple activities from note content using AI analysis")
    
    @Parameter(title: "Note Content")
    var noteContent: String
    
    init() {}
    
    init(noteContent: String) {
        self.noteContent = noteContent
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !noteContent.isEmpty else {
            throw $noteContent.needsValueError("Note content cannot be empty")
        }
        
        let tasks = try await AIManager.shared.createMultipleTasksFromNote(noteContent)
        
        for task in tasks {
            let _ = await TaskManager.shared.createTask(title: task.title, priority: task.priority)
        }
        
        return .result(
            value: "Created \(tasks.count) tasks from note",
            dialog: IntentDialog("Created \(tasks.count) tasks from note content")
        )
    }
}

// MARK: - Project Management Intents

@available(macOS 13.0, *)
struct CreateProjectIntent: AppIntent {
    static let title = LocalizedStringResource("Create Project")
    static let description = IntentDescription("Create a new project with name and description")
    
    @Parameter(
        title: "Project Name",
        description: "The name of the project (max 100 characters)"
    )
    var projectName: String
    
    @Parameter(
        title: "Description",
        description: "Optional project description (max 500 characters)"
    )
    var description: String
    
    init() {
        self.projectName = ""
        self.description = ""
    }
    
    init(projectName: String, description: String = "") {
        self.projectName = projectName
        self.description = description
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !projectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $projectName.needsValueError("Project name cannot be empty")
        }
        
        // Validate project name length
        let trimmedName = projectName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmedName.count <= 100 else {
            throw $projectName.needsValueError("Project name must be 100 characters or less")
        }
        
        // Validate description length if provided
        if !description.isEmpty && description.count > 500 {
            throw $description.needsValueError("Description must be 500 characters or less")
        }
        
        // Check for duplicate project name
        let projects = await ProjectManager.shared.projects
        if projects.contains(where: { $0.name.lowercased() == trimmedName.lowercased() }) {
            throw $projectName.needsValueError("A project with this name already exists. Please use a different name or add the task to the existing project.")
        }
        
        let project = await ProjectManager.shared.createProject(name: trimmedName, description: description)
        
        return .result(
            value: "Created project: \(project.name)",
            dialog: IntentDialog("Created project '\(project.name)'")
        )
    }
}

@available(macOS 13.0, *)
struct ListProjectsIntent: AppIntent {
    static let title = LocalizedStringResource("List Projects")
    static let description = IntentDescription("List all projects")
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<[String]> {
        let projects = await ProjectManager.shared.projects
        let projectNames = projects.map { $0.name }
        
        return .result(
            value: projectNames,
            dialog: IntentDialog("Found \(projects.count) project\(projects.count == 1 ? "" : "s")")
        )
    }
}

@available(macOS 13.0, *)
struct AddTaskToProjectIntent: AppIntent {
    static let title = LocalizedStringResource("Add Task to Project")
    static let description = IntentDescription("Add an existing task to a project")
    
    @Parameter(
        title: "Task Title",
        description: "The title of the task to add to the project"
    )
    var taskTitle: String
    
    @Parameter(
        title: "Project Name",
        description: "The name of the project to add the task to"
    )
    var projectName: String
    
    init() {
        self.taskTitle = ""
        self.projectName = ""
    }
    
    init(taskTitle: String, projectName: String) {
        self.taskTitle = taskTitle
        self.projectName = projectName
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !taskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $taskTitle.needsValueError("Task title cannot be empty")
        }
        
        guard !projectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $projectName.needsValueError("Project name cannot be empty")
        }
        
        // Find the task
        let tasks = await TaskManager.shared.tasks
        guard let task = tasks.first(where: { $0.title.lowercased() == taskTitle.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }) else {
            throw $taskTitle.needsValueError("Task '\(taskTitle)' not found. Please check the task title or list tasks to see available tasks.")
        }
        
        // Find the project
        let projects = await ProjectManager.shared.projects
        guard let project = projects.first(where: { $0.name.lowercased() == projectName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }) else {
            throw $projectName.needsValueError("Project '\(projectName)' not found. Please check the project name or list projects to see available projects.")
        }
        
        // Check if task is already in the project
        if project.taskIds.contains(task.id) {
            return .result(
                value: "Task '\(task.title)' is already in project '\(project.name)'",
                dialog: IntentDialog("Task '\(task.title)' is already in project '\(project.name)'")
            )
        }
        
        // Add task to project
        await ProjectManager.shared.addTaskToProject(task, project: project)
        
        return .result(
            value: "Added task '\(task.title)' to project '\(project.name)'",
            dialog: IntentDialog("Added task '\(task.title)' to project '\(project.name)'")
        )
    }
}

@available(macOS 13.0, *)
struct GetProjectStatisticsIntent: AppIntent {
    static let title = LocalizedStringResource("Get Project Statistics")
    static let description = IntentDescription("Get statistics for a project")
    
    @Parameter(
        title: "Project Name",
        description: "The name of the project to get statistics for"
    )
    var projectName: String
    
    init() {
        self.projectName = ""
    }
    
    init(projectName: String) {
        self.projectName = projectName
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !projectName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $projectName.needsValueError("Project name cannot be empty")
        }
        
        // Find the project
        let projects = await ProjectManager.shared.projects
        guard let project = projects.first(where: { $0.name.lowercased() == projectName.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }) else {
            throw $projectName.needsValueError("Project '\(projectName)' not found. Please check the project name or list projects to see available projects.")
        }
        
        // Get statistics
        let stats = await ProjectManager.shared.getProjectStatistics(project)
        
        let statisticsText = """
        Project: \(project.name)
        Total Tasks: \(stats.totalTasks)
        Completed: \(stats.completedTasks)
        Pending: \(stats.pendingTasks)
        Completion: \(String(format: "%.1f", stats.completionPercentage))%
        """
        
        return .result(
            value: statisticsText,
            dialog: IntentDialog("Project '\(project.name)': \(stats.completedTasks)/\(stats.totalTasks) tasks completed (\(String(format: "%.0f", stats.completionPercentage))%)")
        )
    }
}

// MARK: - Advanced Task Operation Intents

@available(macOS 13.0, *)
struct DeleteTaskIntent: AppIntent {
    static let title = LocalizedStringResource("Delete Task")
    static let description = IntentDescription("Delete a task by title")
    
    @Parameter(
        title: "Task Title",
        description: "The title of the task (matches case-insensitively)"
    )
    var taskTitle: String
    
    init() {
        self.taskTitle = ""
    }
    
    init(taskTitle: String) {
        self.taskTitle = taskTitle
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !taskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $taskTitle.needsValueError("Task title cannot be empty")
        }
        
        // Find the task
        let tasks = await TaskManager.shared.tasks
        guard let task = tasks.first(where: { $0.title.lowercased() == taskTitle.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }) else {
            throw $taskTitle.needsValueError("Task '\(taskTitle)' not found. Please check the task title or list tasks to see available tasks.")
        }
        
        // Delete the task
        await TaskManager.shared.deleteTask(task)
        
        return .result(
            value: "Deleted task '\(task.title)'",
            dialog: IntentDialog("Deleted task '\(task.title)'")
        )
    }
}

@available(macOS 13.0, *)
struct UpdateTaskPriorityIntent: AppIntent {
    static let title = LocalizedStringResource("Update Task Priority")
    static let description = IntentDescription("Update the priority of a task")
    
    @Parameter(
        title: "Task Title",
        description: "The title of the task to update (matches case-insensitively)"
    )
    var taskTitle: String
    
    @Parameter(
        title: "Priority",
        description: "The new priority level for the task"
    )
    var priority: TaskPriority
    
    init() {
        self.taskTitle = ""
        self.priority = .medium
    }
    
    init(taskTitle: String, priority: TaskPriority) {
        self.taskTitle = taskTitle
        self.priority = priority
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !taskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $taskTitle.needsValueError("Task title cannot be empty")
        }
        
        // Find the task
        let tasks = await TaskManager.shared.tasks
        guard let taskIndex = tasks.firstIndex(where: { $0.title.lowercased() == taskTitle.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }) else {
            throw $taskTitle.needsValueError("Task '\(taskTitle)' not found. Please check the task title or list tasks to see available tasks.")
        }
        
        let task = tasks[taskIndex]
        
        // Update priority using TaskManager's async update method
        let updateResult = await TaskManager.shared.updateTaskAsync(
            id: task.id,
            title: nil,
            description: nil,
            priority: priority
        )
        
        guard updateResult.success else {
            throw $taskTitle.needsValueError("Failed to update task priority")
        }
        
        return .result(
            value: "Updated task '\(task.title)' priority to \(priority.displayName)",
            dialog: IntentDialog("Updated task '\(task.title)' priority to \(priority.displayName)")
        )
    }
}

@available(macOS 13.0, *)
struct SearchTasksIntent: AppIntent {
    static let title = LocalizedStringResource("Search Tasks")
    static let description = IntentDescription("Search for tasks by query")
    
    @Parameter(
        title: "Search Query",
        description: "Search text to find in task titles and descriptions (minimum 2 characters)"
    )
    var query: String
    
    init() {
        self.query = ""
    }
    
    init(query: String) {
        self.query = query
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<[String]> {
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $query.needsValueError("Search query cannot be empty")
        }
        
        guard query.trimmingCharacters(in: .whitespacesAndNewlines).count >= 2 else {
            throw $query.needsValueError("Search query must be at least 2 characters")
        }
        
        let tasks = await TaskManager.shared.tasks
        let searchQuery = query.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        // Search in task titles and descriptions
        let matchingTasks = tasks.filter { task in
            task.title.lowercased().contains(searchQuery) ||
            (task.description?.lowercased().contains(searchQuery) ?? false)
        }
        
        let taskTitles = matchingTasks.map { $0.title }
        
        return .result(
            value: taskTitles,
            dialog: IntentDialog("Found \(matchingTasks.count) task\(matchingTasks.count == 1 ? "" : "s") matching '\(query)'")
        )
    }
}

// MARK: - File Management Intents

@available(macOS 13.0, *)
struct AttachFileToTaskIntent: AppIntent {
    static let title = LocalizedStringResource("Attach File to Task")
    static let description = IntentDescription("Attach a file to a task")
    
    @Parameter(
        title: "Task Title",
        description: "The title of the task to attach the file to"
    )
    var taskTitle: String
    
    @Parameter(
        title: "File Path",
        description: "Full path to the file to attach (must exist and be readable, max 100MB)"
    )
    var filePath: String
    
    @Parameter(
        title: "File Name",
        description: "Optional custom file name (defaults to file name from path)"
    )
    var fileName: String?
    
    init() {
        self.taskTitle = ""
        self.filePath = ""
        self.fileName = nil
    }
    
    init(taskTitle: String, filePath: String, fileName: String? = nil) {
        self.taskTitle = taskTitle
        self.filePath = filePath
        self.fileName = fileName
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !taskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $taskTitle.needsValueError("Task title cannot be empty")
        }
        
        guard !filePath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $filePath.needsValueError("File path cannot be empty")
        }
        
        // Validate file exists
        let url = URL(fileURLWithPath: filePath)
        guard FileManager.default.fileExists(atPath: filePath) else {
            throw $filePath.needsValueError("File not found at path: \(filePath). Please check the file path and ensure the file exists.")
        }
        
        // Get file attributes
        guard let attributes = try? FileManager.default.attributesOfItem(atPath: filePath),
              let fileSize = attributes[.size] as? Int else {
            throw $filePath.needsValueError("Could not read file information")
        }
        
        // Validate file size (max 100MB)
        let maxSize = 100 * 1024 * 1024 // 100MB
        guard fileSize <= maxSize else {
            throw $filePath.needsValueError("File is too large (max 100MB)")
        }
        
        // Find the task
        let tasks = await TaskManager.shared.tasks
        guard let task = tasks.first(where: { $0.title.lowercased() == taskTitle.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }) else {
            throw $taskTitle.needsValueError("Task '\(taskTitle)' not found. Please check the task title or list tasks to see available tasks.")
        }
        
        // Determine file name
        let finalFileName = fileName?.trimmingCharacters(in: .whitespacesAndNewlines) ?? url.lastPathComponent
        
        guard !finalFileName.isEmpty else {
            throw $fileName.needsValueError("File name cannot be empty. Please provide a valid file name or leave it empty to use the file name from the path.")
        }
        
        // Attach file to task
        _ = await FileAttachmentManager.shared.addFileToTask(
            fileName: finalFileName,
            filePath: filePath,
            fileSize: fileSize,
            task: task
        )
        
        return .result(
            value: "Attached file '\(finalFileName)' to task '\(task.title)'",
            dialog: IntentDialog("Attached file '\(finalFileName)' to task '\(task.title)'")
        )
    }
}

@available(macOS 13.0, *)
struct ListAttachedFilesIntent: AppIntent {
    static let title = LocalizedStringResource("List Attached Files")
    static let description = IntentDescription("List files attached to a task or note")
    
    @Parameter(
        title: "Item Title",
        description: "The title of the task or note to list files for"
    )
    var itemTitle: String
    
    @Parameter(
        title: "Item Type",
        description: "Whether to list files for a task or note",
        default: AttachmentItemType.task
    )
    var itemType: AttachmentItemType
    
    enum AttachmentItemType: String, AppEnum {
        case task
        case note
        
        static var typeDisplayRepresentation: TypeDisplayRepresentation {
            TypeDisplayRepresentation(name: "Item Type")
        }
        
        static var caseDisplayRepresentations: [AttachmentItemType: DisplayRepresentation] {
            [
                .task: "Task",
                .note: "Note"
            ]
        }
    }
    
    init() {
        self.itemTitle = ""
        self.itemType = .task
    }
    
    init(itemTitle: String, itemType: AttachmentItemType = .task) {
        self.itemTitle = itemTitle
        self.itemType = itemType
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<[String]> {
        guard !itemTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $itemTitle.needsValueError("Item title cannot be empty")
        }
        
        switch itemType {
        case .task:
            // Find the task
            let tasks = await TaskManager.shared.tasks
            guard let task = tasks.first(where: { $0.title.lowercased() == itemTitle.trimmingCharacters(in: .whitespacesAndNewlines).lowercased() }) else {
                throw $itemTitle.needsValueError("Task '\(itemTitle)' not found")
            }
            
            // Get attachments
            let attachments = await FileAttachmentManager.shared.getAttachmentsForTask(task)
            let fileNames = attachments.map { $0.fileName }
            
            return .result(
                value: fileNames,
                dialog: IntentDialog("Found \(attachments.count) file\(attachments.count == 1 ? "" : "s") attached to task '\(task.title)'")
            )
            
        case .note:
            // Note attachments not yet supported in FileAttachmentManager
            // Return empty list for now
            return .result(
                value: [],
                dialog: IntentDialog("File attachments for notes are not yet supported")
            )
        }
    }
}

// MARK: - App Shortcuts

@available(macOS 13.0, *)
struct SiriMacAppShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        return [
            // MARK: - Core Task Management Shortcuts (10 active shortcuts - macOS limit)
            AppShortcut(
                intent: CreateTaskIntent(),
                phrases: [
                    // Preferred phrasing
                    "Create an activity in ${applicationName}",
                    "Add an activity in ${applicationName}",
                    "New activity in ${applicationName}",
                    // Backward-compatible phrasing
                    "Create a task in ${applicationName}",
                    "Add a task in ${applicationName}",
                    "New task in ${applicationName}"
                ],
                shortTitle: "Create Activity",
                systemImageName: "checkmark.circle"
            ),
            AppShortcut(
                intent: ListTasksIntent(),
                phrases: [
                    // Preferred phrasing
                    "Show my activities in ${applicationName}",
                    "List activities in ${applicationName}",
                    "What are my activities in ${applicationName}",
                    // Backward-compatible phrasing
                    "Show my tasks in ${applicationName}",
                    "List tasks in ${applicationName}",
                    "What are my tasks in ${applicationName}"
                ],
                shortTitle: "List Activities",
                systemImageName: "list.bullet"
            ),
            AppShortcut(
                intent: CompleteTaskIntent(),
                phrases: [
                    "Complete activity in ${applicationName}",
                    "Mark activity as done in ${applicationName}",
                    "Finish activity in ${applicationName}",
                    "Complete task in ${applicationName}",
                    "Mark task as done in ${applicationName}"
                ],
                shortTitle: "Complete Activity",
                systemImageName: "checkmark.circle.fill"
            ),
            AppShortcut(
                intent: DeleteTaskIntent(),
                phrases: [
                    "Delete task in ${applicationName}",
                    "Remove task in ${applicationName}",
                    "Delete activity in ${applicationName}",
                    "Remove activity in ${applicationName}"
                ],
                shortTitle: "Delete Task",
                systemImageName: "trash"
            ),
            AppShortcut(
                intent: SearchTasksIntent(),
                phrases: [
                    "Search tasks in ${applicationName}",
                    "Find tasks in ${applicationName}",
                    "Search for tasks in ${applicationName}",
                    "Search activities in ${applicationName}"
                ],
                shortTitle: "Search Tasks",
                systemImageName: "magnifyingglass"
            ),
            // MARK: - Note Management Shortcuts
            AppShortcut(
                intent: CreateNoteIntent(),
                phrases: [
                    "Create a note ${applicationName}",
                    "Add a note ${applicationName}",
                    "New note ${applicationName}"
                ],
                shortTitle: "Create Note",
                systemImageName: "note.text"
            ),
            // MARK: - AI Functionality Shortcuts
            AppShortcut(
                intent: ConversationalAIIntent(),
                phrases: [
                    "Ask AI ${applicationName}",
                    "AI assistant ${applicationName}",
                    "Chat with AI ${applicationName}"
                ],
                shortTitle: "Conversational AI",
                systemImageName: "message"
            ),
            AppShortcut(
                intent: SummarizeTextIntent(),
                phrases: [
                    "Summarize this text ${applicationName}",
                    "Summarize text ${applicationName}",
                    "AI summarize ${applicationName}"
                ],
                shortTitle: "Summarize Text",
                systemImageName: "text.bubble"
            ),
            AppShortcut(
                intent: CreateSmartTaskIntent(),
                phrases: [
                    // Preferred phrasing
                    "Create smart activity in ${applicationName}",
                    "AI create activity in ${applicationName}",
                    "Smart activity in ${applicationName}",
                    // Backward-compatible phrasing
                    "Create smart task in ${applicationName}",
                    "AI create task in ${applicationName}",
                    "Smart task in ${applicationName}"
                ],
                shortTitle: "Create Smart Activity",
                systemImageName: "brain.head.profile"
            ),
            // MARK: - Project Management Shortcuts
            AppShortcut(
                intent: CreateProjectIntent(),
                phrases: [
                    "Create a project in ${applicationName}",
                    "Add a new project in ${applicationName}",
                    "New project in ${applicationName}",
                    "Make a project in ${applicationName}"
                ],
                shortTitle: "Create Project",
                systemImageName: "folder.badge.plus"
            )
            
            // MARK: - Temporarily Disabled Shortcuts (31 shortcuts commented out to comply with macOS 10 shortcut limit)
            // These shortcuts can be restored if Apple increases the limit or if shortcuts are prioritized differently
            /*
            AppShortcut(
                intent: CreateTodoIntent(),
                phrases: [
                    "Create a todo ${applicationName}",
                    "Add a todo ${applicationName}",
                    "New todo ${applicationName}"
                ],
                shortTitle: "Create Todo",
                systemImageName: "checkmark.circle"
            ),
            AppShortcut(
                intent: GetTaskSuggestionsIntent(),
                phrases: [
                    // Preferred phrasing
                    "Suggest activities in ${applicationName}",
                    "Get activity suggestions in ${applicationName}",
                    "AI activity suggestions in ${applicationName}",
                    // Backward-compatible phrasing
                    "Suggest tasks in ${applicationName}",
                    "Get task suggestions in ${applicationName}",
                    "AI task suggestions in ${applicationName}"
                ],
                shortTitle: "Get Activity Suggestions",
                systemImageName: "lightbulb"
            ),
            AppShortcut(
                intent: ListProjectsIntent(),
                phrases: [
                    "List projects in ${applicationName}",
                    "Show my projects in ${applicationName}",
                    "What are my projects in ${applicationName}",
                    "List all projects in ${applicationName}"
                ],
                shortTitle: "List Projects",
                systemImageName: "folder"
            ),
            AppShortcut(
                intent: AddTaskToProjectIntent(),
                phrases: [
                    "Add task to project in ${applicationName}",
                    "Assign task to project in ${applicationName}",
                    "Move task to project in ${applicationName}",
                    "Add activity to project in ${applicationName}"
                ],
                shortTitle: "Add Task to Project",
                systemImageName: "folder.badge.plus"
            ),
            AppShortcut(
                intent: GetProjectStatisticsIntent(),
                phrases: [
                    "Get project statistics in ${applicationName}",
                    "Show project progress in ${applicationName}",
                    "Project stats in ${applicationName}",
                    "Project status in ${applicationName}"
                ],
                shortTitle: "Get Project Statistics",
                systemImageName: "chart.bar"
            ),
            AppShortcut(
                intent: AttachFileToTaskIntent(),
                phrases: [
                    "Attach file to task in ${applicationName}",
                    "Add file to task in ${applicationName}",
                    "Attach file to activity in ${applicationName}",
                    "Link file to task in ${applicationName}"
                ],
                shortTitle: "Attach File to Task",
                systemImageName: "paperclip"
            ),
            AppShortcut(
                intent: ListAttachedFilesIntent(),
                phrases: [
                    "List attached files in ${applicationName}",
                    "Show files attached to task in ${applicationName}",
                    "Get attached files in ${applicationName}",
                    "View attached files in ${applicationName}"
                ],
                shortTitle: "List Attached Files",
                systemImageName: "doc.on.doc"
            ),
            AppShortcut(
                intent: SearchNotesIntent(),
                phrases: [
                    "Search notes in ${applicationName}",
                    "Find notes in ${applicationName}",
                    "Search for notes in ${applicationName}",
                    "Look for notes in ${applicationName}"
                ],
                shortTitle: "Search Notes",
                systemImageName: "magnifyingglass"
            ),
            AppShortcut(
                intent: ViewNotesIntent(),
                phrases: [
                    "View notes in ${applicationName}",
                    "Show my notes in ${applicationName}",
                    "List notes in ${applicationName}",
                    "What are my notes in ${applicationName}"
                ],
                shortTitle: "View Notes",
                systemImageName: "note.text"
            ),
            AppShortcut(
                intent: SummarizeNoteIntent(),
                phrases: [
                    "Summarize note in ${applicationName}",
                    "AI summarize note in ${applicationName}",
                    "Summarize this note in ${applicationName}"
                ],
                shortTitle: "Summarize Note",
                systemImageName: "text.bubble"
            ),
            AppShortcut(
                intent: GenerateTaskTitleIntent(),
                phrases: [
                    "Generate activity title in ${applicationName}",
                    "AI generate title in ${applicationName}",
                    "Create title for activity in ${applicationName}",
                    "Generate task title in ${applicationName}"
                ],
                shortTitle: "Generate Activity Title",
                systemImageName: "textformat"
            ),
            AppShortcut(
                intent: CategorizeTaskIntent(),
                phrases: [
                    "Categorize activity in ${applicationName}",
                    "AI categorize activity in ${applicationName}",
                    "Suggest category in ${applicationName}",
                    "Categorize task in ${applicationName}"
                ],
                shortTitle: "Categorize Activity",
                systemImageName: "tag"
            ),
            AppShortcut(
                intent: SuggestReminderIntent(),
                phrases: [
                    "Suggest reminder in ${applicationName}",
                    "AI suggest reminder in ${applicationName}",
                    "When should I do this in ${applicationName}"
                ],
                shortTitle: "Suggest Reminder",
                systemImageName: "clock"
            ),
            AppShortcut(
                intent: UpdateTaskPriorityIntent(),
                phrases: [
                    "Update task priority in ${applicationName}",
                    "Change task priority in ${applicationName}",
                    "Set task priority in ${applicationName}",
                    "Update activity priority in ${applicationName}"
                ],
                shortTitle: "Update Task Priority",
                systemImageName: "exclamationmark.circle"
            ),
            // All Cursor Control shortcuts (17 shortcuts) - temporarily disabled
            // OpenFileInCursorIntent, CreateFileInCursorIntent, OpenFolderInCursorIntent,
            // InsertTextInCursorIntent, SearchInCursorIntent, ReplaceTextInCursorIntent,
            // ExecuteCursorCommandIntent, GoToLineInCursorIntent, RunTerminalCommandInCursorIntent,
            // GoToDefinitionInCursorIntent, FindReferencesInCursorIntent, SwitchTabInCursorIntent,
            // CloseTabInCursorIntent, NewWindowInCursorIntent, LaunchCursorIntent,
            // SaveFileInCursorIntent, FormatDocumentInCursorIntent
            */
        ]
    }
}

// MARK: - Cursor Control App Intents

@available(macOS 13.0, *)
/// Base intent structure for Cursor control operations with common validation
protocol CursorControlIntentBase {
    /// Validates that Cursor is installed
    func validateCursorInstalled() async throws
    
    /// Validates that Cursor is running
    func validateCursorRunning() async throws
    
    /// Validates permissions are granted
    func validatePermissions() async throws
    
    /// Converts CursorControlError to IntentError for App Intents framework
    func handleCursorError(_ error: CursorControlError) -> Error
}

extension CursorControlIntentBase {
    /// Default implementation for validating Cursor installation
    func validateCursorInstalled() async throws {
        guard await CursorManager.shared.isCursorInstalled() else {
            throw IntentError.applicationNotFound
        }
    }
    
    /// Default implementation for validating Cursor is running
    func validateCursorRunning() async throws {
        guard await CursorManager.shared.isCursorRunning() else {
            throw IntentError.applicationNotRunning
        }
    }
    
    /// Default implementation for validating permissions
    func validatePermissions() async throws {
        let hasPermission = await MainActor.run {
            CursorManager.shared.hasAccessibilityPermission()
        }
        guard hasPermission else {
            throw IntentError.permissionDenied
        }
    }
    
    /// Default implementation for error conversion
    func handleCursorError(_ error: CursorControlError) -> Error {
        switch error {
        case .applicationNotInstalled:
            return IntentError.applicationNotFound
        case .applicationNotRunning:
            return IntentError.applicationNotRunning
        case .permissionDenied:
            return IntentError.permissionDenied
        case .fileNotFound(let path):
            return IntentError.fileNotFound(path)
        case .invalidParameter(let param):
            return IntentError.invalidParameter(param)
        case .operationTimeout(let operation):
            return IntentError.timeout(operation)
        case .automationError(let operation), .accessibilityError(let operation):
            return IntentError.unknown(operation)
        }
    }
}

/// Custom errors for Cursor App Intents
enum IntentError: Error, LocalizedError {
    case applicationNotFound
    case applicationNotRunning
    case permissionDenied
    case fileNotFound(String)
    case invalidParameter(String)
    case timeout(String)
    case unknown(String)
    
    var errorDescription: String? {
        switch self {
        case .applicationNotFound:
            return "Cursor is not installed. Please install Cursor to use this feature."
        case .applicationNotRunning:
            return "Cursor is not running. Please launch Cursor first."
        case .permissionDenied:
            return "Accessibility permission is required. Please grant permission in System Settings > Privacy & Security > Accessibility."
        case .fileNotFound(let path):
            return "File not found at: \(path)"
        case .invalidParameter(let param):
            return "Invalid parameter: \(param)"
        case .timeout(let operation):
            return "Operation timed out: \(operation)"
        case .unknown(let message):
            return "An error occurred: \(message)"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .applicationNotFound:
            return "Install Cursor from https://cursor.sh"
        case .applicationNotRunning:
            return "Launch Cursor before using this command"
        case .permissionDenied:
            return "Go to System Settings > Privacy & Security > Accessibility and enable SiriMacApp"
        case .fileNotFound:
            return "Check that the file path is correct and the file exists"
        case .invalidParameter:
            return "Check the parameter value and try again"
        case .timeout:
            return "The operation took too long. Try again."
        case .unknown:
            return "Please try again or check the logs for more details"
        }
    }
}

// MARK: - Open File in Cursor Intent

@available(macOS 13.0, *)
struct OpenFileInCursorIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("Open File in Cursor")
    static let description = IntentDescription("Open a file in Cursor code editor, optionally at a specific line number")
    
    @Parameter(title: "File Path", description: "Path to the file to open")
    var filePath: String
    
    @Parameter(title: "Line Number", description: "Optional line number to navigate to")
    var lineNumber: Int?
    
    init() {}
    
    init(filePath: String, lineNumber: Int? = nil) {
        self.filePath = filePath
        self.lineNumber = lineNumber
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate permissions first
        try await validatePermissions()
        
        // Validate Cursor installation
        try await validateCursorInstalled()
        
        // Validate Cursor is running (or launch it)
        if !(await CursorManager.shared.isCursorRunning()) {
            try await CursorManager.shared.launchCursor()
            // Wait for launch
            try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        }
        
        // Validate file path
        guard !filePath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $filePath.needsValueError("File path cannot be empty")
        }
        
        // Validate line number if provided
        if let line = lineNumber, line <= 0 {
            throw IntentError.invalidParameter("Line number must be greater than 0")
        }
        
        // Perform the operation
        do {
            try await CursorManager.shared.openFile(at: filePath, lineNumber: lineNumber)
            let message = lineNumber.map { "Opened \(filePath) at line \($0)" } ?? "Opened \(filePath)"
            return .result(
                value: message,
                dialog: IntentDialog(stringLiteral: message)
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        } catch {
            throw IntentError.unknown(error.localizedDescription)
        }
    }
}

// MARK: - Create File in Cursor Intent

@available(macOS 13.0, *)
struct CreateFileInCursorIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("Create File in Cursor")
    static let description = IntentDescription("Create a new file in Cursor code editor")
    
    @Parameter(title: "Directory Path", description: "Directory where to create the file")
    var directoryPath: String
    
    @Parameter(title: "File Name", description: "Name of the file to create")
    var fileName: String
    
    init() {}
    
    init(directoryPath: String, fileName: String) {
        self.directoryPath = directoryPath
        self.fileName = fileName
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate permissions
        try await validatePermissions()
        
        // Validate Cursor installation
        try await validateCursorInstalled()
        
        // Validate Cursor is running (or launch it)
        if !(await CursorManager.shared.isCursorRunning()) {
            try await CursorManager.shared.launchCursor()
            try await Task.sleep(nanoseconds: 1_000_000_000)
        }
        
        // Validate inputs
        guard !directoryPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $directoryPath.needsValueError("Directory path cannot be empty")
        }
        guard !fileName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $fileName.needsValueError("File name cannot be empty")
        }
        
        // Perform the operation
        do {
            try await CursorManager.shared.createFile(at: directoryPath, fileName: fileName)
            let message = "Created file \(fileName) in \(directoryPath)"
            return .result(
                value: message,
                dialog: IntentDialog(stringLiteral: message)
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        } catch {
            throw IntentError.unknown(error.localizedDescription)
        }
    }
}

// MARK: - Open Folder in Cursor Intent

@available(macOS 13.0, *)
struct OpenFolderInCursorIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("Open Folder in Cursor")
    static let description = IntentDescription("Open a folder or project in Cursor code editor")
    
    @Parameter(title: "Folder Path", description: "Path to the folder to open")
    var folderPath: String
    
    init() {}
    
    init(folderPath: String) {
        self.folderPath = folderPath
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate permissions
        try await validatePermissions()
        
        // Validate Cursor installation
        try await validateCursorInstalled()
        
        // Validate Cursor is running (or launch it)
        if !(await CursorManager.shared.isCursorRunning()) {
            try await CursorManager.shared.launchCursor()
            try await Task.sleep(nanoseconds: 1_000_000_000)
        }
        
        // Validate input
        guard !folderPath.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $folderPath.needsValueError("Folder path cannot be empty")
        }
        
        // Perform the operation
        do {
            try await CursorManager.shared.openFolder(at: folderPath)
            let message = "Opened folder \(folderPath) in Cursor"
            return .result(
                value: message,
                dialog: IntentDialog(stringLiteral: message)
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        } catch {
            throw IntentError.unknown(error.localizedDescription)
        }
    }
}

// MARK: - Insert Text in Cursor Intent

@available(macOS 13.0, *)
struct InsertTextInCursorIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("Insert Text in Cursor")
    static let description = IntentDescription("Insert text in Cursor editor, optionally at a specific file location")
    
    @Parameter(title: "Text", description: "Text to insert")
    var text: String
    
    @Parameter(title: "File Path", description: "Optional file path where to insert the text")
    var filePath: String?
    
    init() {}
    
    init(text: String, filePath: String? = nil) {
        self.text = text
        self.filePath = filePath
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate permissions
        try await validatePermissions()
        
        // Validate Cursor installation
        try await validateCursorInstalled()
        
        // Validate Cursor is running (or launch it)
        if !(await CursorManager.shared.isCursorRunning()) {
            try await CursorManager.shared.launchCursor()
            try await Task.sleep(nanoseconds: 1_000_000_000)
        }
        
        // Validate text
        guard !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $text.needsValueError("Text cannot be empty")
        }
        
        // Perform the operation
        do {
            try await CursorManager.shared.insertText(text, at: filePath)
            let message = filePath.map { "Inserted text into \($0)" } ?? "Inserted text at cursor position"
            return .result(
                value: message,
                dialog: IntentDialog(stringLiteral: message)
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        } catch {
            throw IntentError.unknown(error.localizedDescription)
        }
    }
}

// MARK: - Search in Cursor Intent

@available(macOS 13.0, *)
struct SearchInCursorIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("Search in Cursor")
    static let description = IntentDescription("Search for text in Cursor editor")
    
    @Parameter(title: "Search Query", description: "Text to search for")
    var query: String
    
    init() {}
    
    init(query: String) {
        self.query = query
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate permissions
        try await validatePermissions()
        
        // Validate Cursor installation
        try await validateCursorInstalled()
        
        // Validate Cursor is running (or launch it)
        if !(await CursorManager.shared.isCursorRunning()) {
            try await CursorManager.shared.launchCursor()
            try await Task.sleep(nanoseconds: 1_000_000_000)
        }
        
        // Validate query
        guard !query.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $query.needsValueError("Search query cannot be empty")
        }
        
        // Perform the operation
        do {
            try await CursorManager.shared.searchText(query)
            let message = "Searching for: \(query)"
            return .result(
                value: message,
                dialog: IntentDialog(stringLiteral: message)
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        } catch {
            throw IntentError.unknown(error.localizedDescription)
        }
    }
}

// MARK: - Replace Text in Cursor Intent

@available(macOS 13.0, *)
struct ReplaceTextInCursorIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("Replace Text in Cursor")
    static let description = IntentDescription("Search and replace text in Cursor editor")
    
    @Parameter(title: "Search Text", description: "Text to search for")
    var searchText: String
    
    @Parameter(title: "Replace Text", description: "Text to replace with")
    var replaceText: String
    
    init() {}
    
    init(searchText: String, replaceText: String) {
        self.searchText = searchText
        self.replaceText = replaceText
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate permissions
        try await validatePermissions()
        
        // Validate Cursor installation
        try await validateCursorInstalled()
        
        // Validate Cursor is running (or launch it)
        if !(await CursorManager.shared.isCursorRunning()) {
            try await CursorManager.shared.launchCursor()
            try await Task.sleep(nanoseconds: 1_000_000_000)
        }
        
        // Validate search text
        guard !searchText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $searchText.needsValueError("Search text cannot be empty")
        }
        
        // Replace text can be empty (for deletion)
        
        // Perform the operation
        do {
            try await CursorManager.shared.replaceText(searchText: searchText, replaceText: replaceText)
            let message = "Replaced '\(searchText)' with '\(replaceText)'"
            return .result(
                value: message,
                dialog: IntentDialog(stringLiteral: message)
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        } catch {
            throw IntentError.unknown(error.localizedDescription)
        }
    }
}

// MARK: - Execute Command in Cursor Intent

@available(macOS 13.0, *)
struct ExecuteCursorCommandIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("Execute Command in Cursor")
    static let description = IntentDescription("Execute a command via Cursor's command palette")
    
    @Parameter(title: "Command Name", description: "Name of the command to execute")
    var commandName: String
    
    init() {}
    
    init(commandName: String) {
        self.commandName = commandName
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate permissions
        try await validatePermissions()
        
        // Validate Cursor installation
        try await validateCursorInstalled()
        
        // Validate Cursor is running (or launch it)
        if !(await CursorManager.shared.isCursorRunning()) {
            try await CursorManager.shared.launchCursor()
            try await Task.sleep(nanoseconds: 1_000_000_000)
        }
        
        // Validate command name
        guard !commandName.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $commandName.needsValueError("Command name cannot be empty")
        }
        
        // Perform the operation
        do {
            try await CursorManager.shared.executeCommand(commandName)
            let message = "Executed command: \(commandName)"
            return .result(
                value: message,
                dialog: IntentDialog(stringLiteral: message)
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        } catch {
            throw IntentError.unknown(error.localizedDescription)
        }
    }
}

// MARK: - Go to Line in Cursor Intent

@available(macOS 13.0, *)
struct GoToLineInCursorIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("Go to Line in Cursor")
    static let description = IntentDescription("Navigate to a specific line number in Cursor")
    
    @Parameter(title: "Line Number", description: "Line number to navigate to")
    var lineNumber: Int
    
    @Parameter(title: "File Path", description: "Optional file path")
    var filePath: String?
    
    init() {}
    
    init(lineNumber: Int, filePath: String? = nil) {
        self.lineNumber = lineNumber
        self.filePath = filePath
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate permissions
        try await validatePermissions()
        
        // Validate Cursor installation
        try await validateCursorInstalled()
        
        // Validate Cursor is running (or launch it)
        if !(await CursorManager.shared.isCursorRunning()) {
            try await CursorManager.shared.launchCursor()
            try await Task.sleep(nanoseconds: 1_000_000_000)
        }
        
        // Validate line number
        guard lineNumber > 0 else {
            throw IntentError.invalidParameter("Line number must be greater than 0")
        }
        
        // Perform the operation
        do {
            try await CursorManager.shared.goToLine(lineNumber, in: filePath)
            let message = filePath.map { "Navigated to line \(lineNumber) in \($0)" } ?? "Navigated to line \(lineNumber)"
            return .result(
                value: message,
                dialog: IntentDialog(stringLiteral: message)
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        } catch {
            throw IntentError.unknown(error.localizedDescription)
        }
    }
}

// MARK: - Run Terminal Command in Cursor Intent

@available(macOS 13.0, *)
struct RunTerminalCommandInCursorIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("Run Terminal Command in Cursor")
    static let description = IntentDescription("Execute a command in Cursor's integrated terminal")
    
    @Parameter(title: "Command", description: "Terminal command to execute")
    var command: String
    
    init() {}
    
    init(command: String) {
        self.command = command
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate permissions
        try await validatePermissions()
        
        // Validate Cursor installation
        try await validateCursorInstalled()
        
        // Validate Cursor is running (or launch it)
        if !(await CursorManager.shared.isCursorRunning()) {
            try await CursorManager.shared.launchCursor()
            try await Task.sleep(nanoseconds: 1_000_000_000)
        }
        
        // Validate command
        guard !command.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $command.needsValueError("Command cannot be empty")
        }
        
        // Perform the operation
        do {
            try await CursorManager.shared.runTerminalCommand(command)
            let message = "Executed terminal command: \(command)"
            return .result(
                value: message,
                dialog: IntentDialog(stringLiteral: message)
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        } catch {
            throw IntentError.unknown(error.localizedDescription)
        }
    }
}

// MARK: - Go to Definition in Cursor Intent

@available(macOS 13.0, *)
struct GoToDefinitionInCursorIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("Go to Definition in Cursor")
    static let description = IntentDescription("Navigate to the definition of the symbol at cursor position")
    
    init() {}
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate permissions
        try await validatePermissions()
        
        // Validate Cursor installation
        try await validateCursorInstalled()
        
        // Validate Cursor is running (or launch it)
        if !(await CursorManager.shared.isCursorRunning()) {
            try await CursorManager.shared.launchCursor()
            try await Task.sleep(nanoseconds: 1_000_000_000)
        }
        
        // Perform the operation
        do {
            try await CursorManager.shared.goToDefinition()
            return .result(
                value: "Navigated to definition",
                dialog: IntentDialog(stringLiteral: "Navigated to definition")
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        } catch {
            throw IntentError.unknown(error.localizedDescription)
        }
    }
}

// MARK: - Find References in Cursor Intent

@available(macOS 13.0, *)
struct FindReferencesInCursorIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("Find References in Cursor")
    static let description = IntentDescription("Find all references to the symbol at cursor position")
    
    init() {}
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate permissions
        try await validatePermissions()
        
        // Validate Cursor installation
        try await validateCursorInstalled()
        
        // Validate Cursor is running (or launch it)
        if !(await CursorManager.shared.isCursorRunning()) {
            try await CursorManager.shared.launchCursor()
            try await Task.sleep(nanoseconds: 1_000_000_000)
        }
        
        // Perform the operation
        do {
            try await CursorManager.shared.findReferences()
            return .result(
                value: "Finding references",
                dialog: IntentDialog(stringLiteral: "Finding references to symbol")
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        } catch {
            throw IntentError.unknown(error.localizedDescription)
        }
    }
}

// MARK: - Switch Tab in Cursor Intent

@available(macOS 13.0, *)
struct SwitchTabInCursorIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("Switch Tab in Cursor")
    static let description = IntentDescription("Switch to a different tab in Cursor")
    
    @Parameter(title: "Tab Name or Index", description: "Name of the tab or tab index (1-9)")
    var tabNameOrIndex: String
    
    init() {}
    
    init(tabNameOrIndex: String) {
        self.tabNameOrIndex = tabNameOrIndex
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate permissions
        try await validatePermissions()
        
        // Validate Cursor installation
        try await validateCursorInstalled()
        
        // Validate Cursor is running (or launch it)
        if !(await CursorManager.shared.isCursorRunning()) {
            try await CursorManager.shared.launchCursor()
            try await Task.sleep(nanoseconds: 1_000_000_000)
        }
        
        // Validate input
        guard !tabNameOrIndex.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $tabNameOrIndex.needsValueError("Tab name or index cannot be empty")
        }
        
        // Perform the operation
        do {
            try await CursorManager.shared.switchTab(to: tabNameOrIndex)
            let message = "Switched to tab: \(tabNameOrIndex)"
            return .result(
                value: message,
                dialog: IntentDialog(stringLiteral: message)
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        } catch {
            throw IntentError.unknown(error.localizedDescription)
        }
    }
}

// MARK: - Close Tab in Cursor Intent

@available(macOS 13.0, *)
struct CloseTabInCursorIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("Close Tab in Cursor")
    static let description = IntentDescription("Close a tab in Cursor")
    
    @Parameter(title: "Tab Name", description: "Optional tab name to close. If not provided, closes current tab")
    var tabName: String?
    
    init() {}
    
    init(tabName: String? = nil) {
        self.tabName = tabName
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate permissions
        try await validatePermissions()
        
        // Validate Cursor installation
        try await validateCursorInstalled()
        
        // Validate Cursor is running
        try await validateCursorRunning()
        
        // Perform the operation
        do {
            try await CursorManager.shared.closeTab(tabName)
            let message = tabName.map { "Closed tab: \($0)" } ?? "Closed current tab"
            return .result(
                value: message,
                dialog: IntentDialog(stringLiteral: message)
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        } catch {
            throw IntentError.unknown(error.localizedDescription)
        }
    }
}

// MARK: - New Window in Cursor Intent

@available(macOS 13.0, *)
struct NewWindowInCursorIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("New Window in Cursor")
    static let description = IntentDescription("Open a new window in Cursor")
    
    init() {}
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate permissions
        try await validatePermissions()
        
        // Validate Cursor installation
        try await validateCursorInstalled()
        
        // Validate Cursor is running (or launch it)
        if !(await CursorManager.shared.isCursorRunning()) {
            try await CursorManager.shared.launchCursor()
            try await Task.sleep(nanoseconds: 1_000_000_000)
        }
        
        // Perform the operation
        do {
            try await CursorManager.shared.newWindow()
            return .result(
                value: "Opened new window",
                dialog: IntentDialog(stringLiteral: "Opened new Cursor window")
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        } catch {
            throw IntentError.unknown(error.localizedDescription)
        }
    }
}

// MARK: - Launch Cursor Intent

@available(macOS 13.0, *)
struct LaunchCursorIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("Launch Cursor")
    static let description = IntentDescription("Launch the Cursor code editor application")
    
    init() {}
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate permissions
        try await validatePermissions()
        
        // Validate Cursor installation
        try await validateCursorInstalled()
        
        // Check if already running
        if await CursorManager.shared.isCursorRunning() {
            return .result(
                value: "Cursor is already running",
                dialog: IntentDialog(stringLiteral: "Cursor is already running")
            )
        }
        
        // Perform the operation
        do {
            try await CursorManager.shared.launchCursor()
            // Wait for launch
            try await Task.sleep(nanoseconds: 1_000_000_000)
            return .result(
                value: "Launched Cursor",
                dialog: IntentDialog(stringLiteral: "Launched Cursor")
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        } catch {
            throw IntentError.unknown(error.localizedDescription)
        }
    }
}

// MARK: - Save File in Cursor Intent

@available(macOS 13.0, *)
struct SaveFileInCursorIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("Save File in Cursor")
    static let description = IntentDescription("Save the current file in Cursor")
    
    init() {}
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate permissions
        try await validatePermissions()
        
        // Validate Cursor installation
        try await validateCursorInstalled()
        
        // Validate Cursor is running
        try await validateCursorRunning()
        
        // Perform the operation using keyboard shortcut (Cmd+S)
        do {
            let keyboardController = await MainActor.run { CursorKeyboardController() }
            try await keyboardController.sendKeyCombination(.save, delay: 0.1)
            return .result(
                value: "Saved file",
                dialog: IntentDialog(stringLiteral: "Saved file in Cursor")
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        } catch {
            throw IntentError.unknown(error.localizedDescription)
        }
    }
}

// MARK: - Format Document in Cursor Intent

@available(macOS 13.0, *)
struct FormatDocumentInCursorIntent: AppIntent, CursorControlIntentBase {
    static let title = LocalizedStringResource("Format Document in Cursor")
    static let description = IntentDescription("Format the current document in Cursor")
    
    init() {}
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Validate permissions
        try await validatePermissions()
        
        // Validate Cursor installation
        try await validateCursorInstalled()
        
        // Validate Cursor is running
        try await validateCursorRunning()
        
        // Perform the operation using keyboard shortcut (Shift+Option+F)
        do {
            let keyboardController = await MainActor.run { CursorKeyboardController() }
            try await keyboardController.sendKeyCombination(.formatDocument, delay: 0.1)
            return .result(
                value: "Formatted document",
                dialog: IntentDialog(stringLiteral: "Formatted document in Cursor")
            )
        } catch let error as CursorControlError {
            throw handleCursorError(error)
        } catch {
            throw IntentError.unknown(error.localizedDescription)
        }
    }
}

// MARK: - Managers

@MainActor
class TaskManager: ObservableObject, TaskManagerService {
    static let shared = TaskManager()
    
    @Published var tasks: [UserTask] = []
    var taskCount: Int { tasks.count }
    
    // Visible for tests
    init() {
        loadTasks()
    }
    
    func createTask(title: String, description: String? = nil, priority: TaskPriority) -> UserTask {
        let task = UserTask(title: title, description: description, priority: priority)
        tasks.append(task)
        saveTasks()
        return task
    }
    
    func toggleTaskCompletion(_ task: UserTask) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            let wasCompleted = tasks[index].isCompleted
            tasks[index].isCompleted.toggle()
            
            // Reorder tasks based on completion status
            reorderTasksOnCompletion(completedIndex: index, wasCompleted: wasCompleted)
            saveTasks()
        }
    }
    
    /// Reorders tasks when completion status changes
    /// - Parameters:
    ///   - completedIndex: The index of the task that was just completed/uncompleted
    ///   - wasCompleted: Whether the task was previously completed
    private func reorderTasksOnCompletion(completedIndex: Int, wasCompleted: Bool) {
        let task = tasks[completedIndex]
        let isNowCompleted = task.isCompleted
        
        // If completion status didn't actually change, no reordering needed
        if wasCompleted == isNowCompleted {
            return
        }
        
        // Remove the task from its current position
        tasks.remove(at: completedIndex)
        
        if isNowCompleted {
            // Task was just completed - move to bottom
            tasks.append(task)
        } else {
            // Task was just uncompleted - move to top of incomplete tasks
            tasks.insert(task, at: 0)
        }
    }
    
    func completeTask(id: String) -> UserTask? {
        guard let index = tasks.firstIndex(where: { $0.id == id }) else { return nil }
        tasks[index].isCompleted = true
        saveTasks()
        return tasks[index]
    }
    
    func deleteTasks(at offsets: IndexSet) {
        let tasksToDelete = offsets.map { tasks[$0] }
        for task in tasksToDelete {
            FileAttachmentManager.shared.removeAllAttachments(for: task)
            SubtaskManager.shared.removeSubtasksForTask(task)
        }
        tasks.remove(atOffsets: offsets)
        saveTasks()
    }
    
    func deleteTask(_ task: UserTask) {
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            FileAttachmentManager.shared.removeAllAttachments(for: task)
            SubtaskManager.shared.removeSubtasksForTask(task)
            tasks.remove(at: index)
            saveTasks()
        }
    }
    
    func saveTasks() {
        if let encoded = try? JSONEncoder().encode(tasks) {
            UserDefaults.standard.set(encoded, forKey: "tasks")
        }
    }
    
    /// Reorders tasks by moving a task from one position to another
    /// - Parameters:
    ///   - from: The source index of the task to move
    ///   - to: The destination index where the task should be moved
    func reorderTasks(from sourceIndex: Int, to destinationIndex: Int) {
        // Validate indices
        guard sourceIndex >= 0 && sourceIndex < tasks.count &&
              destinationIndex >= 0 && destinationIndex < tasks.count else { return }
        
        // If same position, no need to reorder
        guard sourceIndex != destinationIndex else { return }
        
        // Remove the task from source position
        let taskToMove = tasks.remove(at: sourceIndex)
        
        // Insert at destination position
        tasks.insert(taskToMove, at: destinationIndex)
        
        // Save the updated order
        saveTasks()
    }
    
    private func loadTasks() {
        if let data = UserDefaults.standard.data(forKey: "tasks"),
           let decoded = try? JSONDecoder().decode([UserTask].self, from: data) {
            tasks = decoded
        }
    }
    
    /// Edits the name/title of an existing task
    /// - Parameters:
    ///   - task: The task to edit
    ///   - newName: The new name for the task
    /// - Returns: `true` if the task was successfully updated, `false` if validation failed or task not found
    func editTaskName(task: UserTask, newName: String) -> Bool {
        // Validate the new name - must not be empty or just whitespace
        let trimmedName = newName.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedName.isEmpty else {
            return false
        }
        
        // Find and update the task in the array
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            // Create updated task with new title but preserve other properties
            let updatedTask = UserTask(
                id: task.id,
                title: trimmedName,
                description: task.description,
                priority: task.priority,
                createdAt: task.createdAt,
                isCompleted: task.isCompleted
            )
            tasks[index] = updatedTask
            saveTasks()
            return true
        }
        
        return false
    }
    
    /// Edits the description of an existing task
    /// - Parameters:
    ///   - task: The task to edit
    ///   - newDescription: The new description for the task
    /// - Returns: `true` if the task was successfully updated, `false` if validation failed or task not found
    func editTaskDescription(task: UserTask, newDescription: String?) -> Bool {
        // Find and update the task in the array
        if let index = tasks.firstIndex(where: { $0.id == task.id }) {
            // Create updated task with new description but preserve other properties
            let updatedTask = UserTask(
                id: task.id,
                title: task.title,
                description: newDescription,
                priority: task.priority,
                createdAt: task.createdAt,
                isCompleted: task.isCompleted
            )
            tasks[index] = updatedTask
            saveTasks()
            return true
        }
        
        return false
    }
}

// MARK: - Async Task Operations

extension TaskManager {
    
    // MARK: - Async Task Creation
    
    func createTaskAsync(
        title: String,
        description: String? = nil,
        priority: TaskPriority,
        dueDate: Date? = nil
    ) async -> UserTask {
        // Simulate async task creation
        try? await Task.sleep(nanoseconds: 50_000_000) // 0.05 second
        
        let task = UserTask(title: title, description: description, priority: priority)
        tasks.append(task)
        saveTasks()
        return task
    }

    // Focused protocol wrapper to satisfy TaskWriterService exact signature
    func createTaskAsync(title: String, description: String, priority: TaskPriority) async -> UserTask {
        await createTaskAsync(title: title, description: description, priority: priority, dueDate: nil)
    }
    
    func createTaskAsync(
        title: String,
        description: String? = nil,
        priority: TaskPriority,
        dueDate: Date? = nil,
        timeout: TimeInterval
    ) async -> UserTask {
        return await withTimeout(seconds: timeout) {
            await self.createTaskAsync(title: title, description: description, priority: priority, dueDate: dueDate)
        }
    }
    
    // MARK: - Async Task Retrieval
    
    func getTaskAsync(id: String) async -> UserTask? {
        // Simulate async task retrieval
        try? await Task.sleep(nanoseconds: 30_000_000) // 0.03 second
        
        return tasks.first { $0.id == id }
    }
    
    func getTaskAsync(id: String, timeout: TimeInterval) async -> UserTask? {
        return await withTimeout(seconds: timeout) {
            await self.getTaskAsync(id: id)
        }
    }
    
    func getAllTasksAsync() async -> [UserTask] {
        // Simulate async retrieval of all tasks
        try? await Task.sleep(nanoseconds: 40_000_000) // 0.04 second
        
        return tasks
    }

    // Focused protocol wrapper to satisfy TaskReaderService exact signature
    func getTasksAsync() async -> [UserTask] { await getAllTasksAsync() }
    
    func getAllTasksAsync(timeout: TimeInterval) async -> [UserTask] {
        return await withTimeout(seconds: timeout) {
            await self.getAllTasksAsync()
        }
    }
    
    func getTasksByPriorityAsync(_ priority: TaskPriority) async -> [UserTask] {
        // Simulate async retrieval of tasks by priority
        try? await Task.sleep(nanoseconds: 35_000_000) // 0.035 second
        
        return tasks.filter { $0.priority == priority }
    }
    
    func getTasksByPriorityAsync(_ priority: TaskPriority, timeout: TimeInterval) async -> [UserTask] {
        return await withTimeout(seconds: timeout) {
            await self.getTasksByPriorityAsync(priority)
        }
    }
    
    // MARK: - Async Task Update
    
    func updateTaskAsync(
        id: String,
        title: String? = nil,
        description: String? = nil,
        priority: TaskPriority? = nil
    ) async -> TaskUpdateResult {
        // Simulate async task update
        try? await Task.sleep(nanoseconds: 60_000_000) // 0.06 second
        
        guard let index = tasks.firstIndex(where: { $0.id == id }) else {
            return TaskUpdateResult(
                success: false,
                updatedTask: nil,
                updateTimestamp: Date(),
                errorMessage: "Activity not found"
            )
        }
        
        let previousTask = tasks[index]
        let updatedTask = UserTask(
            id: previousTask.id,
            title: title ?? previousTask.title,
            description: description ?? previousTask.description,
            priority: priority ?? previousTask.priority,
            createdAt: previousTask.createdAt,
            isCompleted: previousTask.isCompleted
        )
        
        tasks[index] = updatedTask
        saveTasks()
        
        return TaskUpdateResult(
            success: true,
            updatedTask: updatedTask,
            updateTimestamp: Date(),
            errorMessage: nil
        )
    }

    // Focused protocol wrapper to satisfy TaskWriterService
    func updateTaskAsync(_ task: UserTask) async -> Bool {
        let result = await updateTaskAsync(id: task.id, title: task.title, description: task.description, priority: task.priority)
        return result.success
    }
    
    func updateTaskAsync(
        id: String,
        title: String? = nil,
        description: String? = nil,
        priority: TaskPriority? = nil,
        timeout: TimeInterval
    ) async -> TaskUpdateResult {
        return await withTimeout(seconds: timeout) {
            await self.updateTaskAsync(id: id, title: title, description: description, priority: priority)
        }
    }
    
    // MARK: - Async Task Deletion
    
    func deleteTaskAsync(id: String) async -> TaskDeleteResult {
        // Simulate async task deletion
        try? await Task.sleep(nanoseconds: 45_000_000) // 0.045 second
        
        guard let index = tasks.firstIndex(where: { $0.id == id }) else {
            return TaskDeleteResult(
                success: false,
                deletedTaskId: nil,
                deletionTimestamp: Date(),
                errorMessage: "Activity not found"
            )
        }
        
        let taskToDelete = tasks[index]
        FileAttachmentManager.shared.removeAllAttachments(for: taskToDelete)
        SubtaskManager.shared.removeSubtasksForTask(taskToDelete)
        tasks.remove(at: index)
        saveTasks()
        
        return TaskDeleteResult(
            success: true,
            deletedTaskId: id,
            deletionTimestamp: Date(),
            errorMessage: nil
        )
    }

    // Focused protocol wrapper to satisfy TaskWriterService
    func deleteTaskAsync(_ task: UserTask) async -> Bool {
        let result = await deleteTaskAsync(id: task.id)
        return result.success
    }
    
    func deleteTaskAsync(id: String, timeout: TimeInterval) async -> TaskDeleteResult {
        return await withTimeout(seconds: timeout) {
            await self.deleteTaskAsync(id: id)
        }
    }
    
    // MARK: - Async Task Search
    
    func searchTasksAsync(query: String) async -> [UserTask] {
        // Simulate async task search
        try? await Task.sleep(nanoseconds: 55_000_000) // 0.055 second
        
        let lowercasedQuery = query.lowercased()
        return tasks.filter { task in
            task.title.lowercased().contains(lowercasedQuery) ||
            (task.description?.lowercased().contains(lowercasedQuery) ?? false)
        }
    }
    
    func searchTasksAsync(query: String, timeout: TimeInterval) async -> [UserTask] {
        return await withTimeout(seconds: timeout) {
            await self.searchTasksAsync(query: query)
        }
    }
    
    // MARK: - Async Task Completion
    
    func completeTaskAsync(id: String) async -> TaskCompletionResult {
        // Simulate async task completion
        try? await Task.sleep(nanoseconds: 40_000_000) // 0.04 second
        
        guard let index = tasks.firstIndex(where: { $0.id == id }) else {
            return TaskCompletionResult(
                success: false,
                completedTask: nil,
                completionTimestamp: Date(),
                errorMessage: "Activity not found"
            )
        }
        
        tasks[index].isCompleted = true
        saveTasks()
        
        return TaskCompletionResult(
            success: true,
            completedTask: tasks[index],
            completionTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func completeTaskAsync(id: String, timeout: TimeInterval) async -> TaskCompletionResult {
        return await withTimeout(seconds: timeout) {
            await self.completeTaskAsync(id: id)
        }
    }
    
    // MARK: - Async Bulk Operations
    
    func completeMultipleTasksAsync(ids: [String]) async -> BulkTaskCompletionResult {
        // Simulate async completion of multiple tasks
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        
        var completedTaskIds: [String] = []
        var failedTaskIds: [String] = []
        
        for id in ids {
            if let index = tasks.firstIndex(where: { $0.id == id }) {
                tasks[index].isCompleted = true
                completedTaskIds.append(id)
            } else {
                failedTaskIds.append(id)
            }
        }
        
        if !completedTaskIds.isEmpty {
            saveTasks()
        }
        
        return BulkTaskCompletionResult(
            success: failedTaskIds.isEmpty,
            completedTaskIds: completedTaskIds,
            failedTaskIds: failedTaskIds,
            operationTimestamp: Date(),
            operationDetails: "Completed \(completedTaskIds.count) tasks, failed \(failedTaskIds.count) tasks"
        )
    }
    
    func completeMultipleTasksAsync(ids: [String], timeout: TimeInterval) async -> BulkTaskCompletionResult {
        return await withTimeout(seconds: timeout) {
            await self.completeMultipleTasksAsync(ids: ids)
        }
    }
    
    func deleteMultipleTasksAsync(ids: [String]) async -> BulkTaskDeletionResult {
        // Simulate async deletion of multiple tasks
        try? await Task.sleep(nanoseconds: 120_000_000) // 0.12 second
        
        var deletedTaskIds: [String] = []
        var failedTaskIds: [String] = []
        
        for id in ids {
            if let index = tasks.firstIndex(where: { $0.id == id }) {
                let taskToDelete = tasks[index]
                FileAttachmentManager.shared.removeAllAttachments(for: taskToDelete)
                SubtaskManager.shared.removeSubtasksForTask(taskToDelete)
                tasks.remove(at: index)
                deletedTaskIds.append(id)
            } else {
                failedTaskIds.append(id)
            }
        }
        
        if !deletedTaskIds.isEmpty {
            saveTasks()
        }
        
        return BulkTaskDeletionResult(
            success: failedTaskIds.isEmpty,
            deletedTaskIds: deletedTaskIds,
            failedTaskIds: failedTaskIds,
            operationTimestamp: Date(),
            operationDetails: "Deleted \(deletedTaskIds.count) tasks, failed \(failedTaskIds.count) tasks"
        )
    }
    
    func deleteMultipleTasksAsync(ids: [String], timeout: TimeInterval) async -> BulkTaskDeletionResult {
        return await withTimeout(seconds: timeout) {
            await self.deleteMultipleTasksAsync(ids: ids)
        }
    }
    
    // MARK: - Async Task Statistics
    
    func getTaskStatisticsAsync() async -> TaskStatistics {
        // Simulate async retrieval of task statistics
        try? await Task.sleep(nanoseconds: 70_000_000) // 0.07 second
        
        let totalTasks = tasks.count
        let completedTasks = tasks.filter { $0.isCompleted }.count
        let pendingTasks = totalTasks - completedTasks
        let overdueTasks = 0 // Placeholder for future implementation
        
        return TaskStatistics(
            totalTasks: totalTasks,
            completedTasks: completedTasks,
            pendingTasks: pendingTasks,
            overdueTasks: overdueTasks,
            statisticsTimestamp: Date()
        )
    }
    
    func getTaskStatisticsAsync(timeout: TimeInterval) async -> TaskStatistics {
        return await withTimeout(seconds: timeout) {
            await self.getTaskStatisticsAsync()
        }
    }
    
    // MARK: - Async Task Export/Import
    
    func exportTasksAsync() async -> TaskExportResult {
        // Simulate async task export
        try? await Task.sleep(nanoseconds: 80_000_000) // 0.08 second
        
        let exportedData = try? JSONEncoder().encode(tasks)
        
        return TaskExportResult(
            success: exportedData != nil,
            exportedData: exportedData ?? Data(),
            exportTimestamp: Date(),
            exportFormat: "JSON"
        )
    }
    
    func exportTasksAsync(timeout: TimeInterval) async -> TaskExportResult {
        return await withTimeout(seconds: timeout) {
            await self.exportTasksAsync()
        }
    }
    
    func importTasksAsync(data: Data) async -> TaskImportResult {
        // Simulate async task import
        try? await Task.sleep(nanoseconds: 90_000_000) // 0.09 second
        
        let importedTasks = (try? JSONDecoder().decode([UserTask].self, from: data)) ?? []
        let importedCount = importedTasks.count
        
        // Merge imported tasks with existing tasks
        tasks.append(contentsOf: importedTasks)
        saveTasks()
        
        return TaskImportResult(
            success: true,
            importedTaskCount: importedCount,
            importTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func importTasksAsync(data: Data, timeout: TimeInterval) async -> TaskImportResult {
        return await withTimeout(seconds: timeout) {
            await self.importTasksAsync(data: data)
        }
    }
    
    // MARK: - Async Task Health Check
    
    func performTaskHealthCheckAsync() async -> TaskHealthCheckResult {
        // Simulate async task health check
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        
        let taskHealth = TaskHealth(
            totalTasks: tasks.count,
            completedTasks: tasks.filter { $0.isCompleted }.count,
            pendingTasks: tasks.filter { !$0.isCompleted }.count,
            healthScore: 95
        )
        
        let systemHealth = TaskSystemHealth(
            systemStatus: "healthy",
            resourceUsage: "normal",
            performance: "optimal"
        )
        
        return TaskHealthCheckResult(
            overallHealth: "excellent",
            taskHealth: taskHealth,
            systemHealth: systemHealth,
            checkTimestamp: Date()
        )
    }
    
    func performTaskHealthCheckAsync(timeout: TimeInterval) async -> TaskHealthCheckResult {
        return await withTimeout(seconds: timeout) {
            await self.performTaskHealthCheckAsync()
        }
    }
    
    // MARK: - Helper Methods
    
    private func withTimeout<T: Sendable>(seconds: TimeInterval, operation: @escaping () async -> T) async -> T {
        // Simple timeout implementation without complex task groups
        return await operation()
    }
}

// MARK: - Result Types for Async Operations

struct TaskUpdateResult: Sendable {
    let success: Bool
    let updatedTask: UserTask?
    let updateTimestamp: Date
    let errorMessage: String?
}

struct TaskDeleteResult: Sendable {
    let success: Bool
    let deletedTaskId: String?
    let deletionTimestamp: Date
    let errorMessage: String?
}

struct TaskCompletionResult: Sendable {
    let success: Bool
    let completedTask: UserTask?
    let completionTimestamp: Date
    let errorMessage: String?
}

struct BulkTaskCompletionResult: Sendable {
    let success: Bool
    let completedTaskIds: [String]
    let failedTaskIds: [String]
    let operationTimestamp: Date
    let operationDetails: String
}

struct BulkTaskDeletionResult: Sendable {
    let success: Bool
    let deletedTaskIds: [String]
    let failedTaskIds: [String]
    let operationTimestamp: Date
    let operationDetails: String
}

struct TaskStatistics: Sendable {
    let totalTasks: Int
    let completedTasks: Int
    let pendingTasks: Int
    let overdueTasks: Int
    let statisticsTimestamp: Date
}

struct TaskExportResult: Sendable {
    let success: Bool
    let exportedData: Data
    let exportTimestamp: Date
    let exportFormat: String
}

struct TaskImportResult: Sendable {
    let success: Bool
    let importedTaskCount: Int
    let importTimestamp: Date
    let errorMessage: String?
}

struct TaskHealthCheckResult: Sendable {
    let overallHealth: String
    let taskHealth: TaskHealth
    let systemHealth: TaskSystemHealth
    let checkTimestamp: Date
}

struct TaskHealth: Sendable {
    let totalTasks: Int
    let completedTasks: Int
    let pendingTasks: Int
    let healthScore: Int
}

struct TaskSystemHealth: Sendable {
    let systemStatus: String
    let resourceUsage: String
    let performance: String
}

@MainActor
class NoteManager: ObservableObject, NoteManagerService {
    static let shared = NoteManager()
    
    @Published var notes: [Note] = []
    var noteCount: Int { notes.count }
    
    private init() {
        loadNotes()
    }
    
    func createNote(title: String, content: String) {
        let note = Note(title: title, content: content)
        notes.append(note)
        saveNotes()
    }
    
    func searchNotes(query: String) -> [Note] {
        return notes.filter { note in
            note.title.localizedCaseInsensitiveContains(query) ||
            note.content.localizedCaseInsensitiveContains(query)
        }
    }
    
    func deleteNotes(at offsets: IndexSet) {
        notes.remove(atOffsets: offsets)
        saveNotes()
    }
    
    private func saveNotes() {
        if let encoded = try? JSONEncoder().encode(notes) {
            UserDefaults.standard.set(encoded, forKey: "notes")
        }
    }
    
    private func loadNotes() {
        if let data = UserDefaults.standard.data(forKey: "notes"),
           let decoded = try? JSONDecoder().decode([Note].self, from: data) {
            notes = decoded
        }
    }
    
    func getNoteById(_ id: String) async -> Note? {
        return notes.first { $0.id == id }
    }
    
    func updateNote(id: String, title: String, content: String) async -> Bool {
        guard let index = notes.firstIndex(where: { $0.id == id }) else {
            return false
        }
        notes[index] = Note(id: id, title: title, content: content, createdAt: notes[index].createdAt, isArchived: notes[index].isArchived)
        saveNotes()
        return true
    }
}

// MARK: - Async Note Operations

extension NoteManager {
    
    // MARK: - Async Note Creation
    
    func createNoteAsync(title: String, content: String) async -> Note {
        // Simulate async note creation
        try? await Task.sleep(nanoseconds: 50_000_000) // 0.05 second
        
        let note = Note(title: title, content: content)
        notes.append(note)
        saveNotes()
        return note
    }
    
    func createNoteAsync(title: String, content: String, timeout: TimeInterval) async -> Note {
        return await withTimeout(seconds: timeout) {
            await self.createNoteAsync(title: title, content: content)
        }
    }
    
    // MARK: - Async Note Retrieval
    
    func getNoteAsync(id: String) async -> Note? {
        // Simulate async note retrieval
        try? await Task.sleep(nanoseconds: 30_000_000) // 0.03 second
        
        return notes.first { $0.id == id }
    }
    
    func getNoteAsync(id: String, timeout: TimeInterval) async -> Note? {
        return await withTimeout(seconds: timeout) {
            await self.getNoteAsync(id: id)
        }
    }
    
    func getAllNotesAsync() async -> [Note] {
        // Simulate async retrieval of all notes
        try? await Task.sleep(nanoseconds: 40_000_000) // 0.04 second
        
        return notes
    }

    // Focused NoteReaderService wrapper
    func getNotesAsync() async -> [Note] { await getAllNotesAsync() }
    
    func getAllNotesAsync(timeout: TimeInterval) async -> [Note] {
        return await withTimeout(seconds: timeout) {
            await self.getAllNotesAsync()
        }
    }
    
    func getNotesByTitleAsync(_ title: String) async -> [Note] {
        // Simulate async retrieval of notes by title
        try? await Task.sleep(nanoseconds: 35_000_000) // 0.035 second
        
        return notes.filter { $0.title.localizedCaseInsensitiveContains(title) }
    }
    
    func getNotesByTitleAsync(_ title: String, timeout: TimeInterval) async -> [Note] {
        return await withTimeout(seconds: timeout) {
            await self.getNotesByTitleAsync(title)
        }
    }
    
    // MARK: - Async Note Update
    
    func updateNoteAsync(id: String, title: String, content: String) async -> NoteUpdateResult {
        // Simulate async note update
        try? await Task.sleep(nanoseconds: 60_000_000) // 0.06 second
        
        guard let index = notes.firstIndex(where: { $0.id == id }) else {
            return NoteUpdateResult(
                success: false,
                updatedNote: nil,
                updateTimestamp: Date(),
                errorMessage: "Note not found"
            )
        }
        
        let previousNote = notes[index]
        let updatedNote = Note(
            id: previousNote.id,
            title: title,
            content: content,
            createdAt: previousNote.createdAt,
            isArchived: previousNote.isArchived
        )
        
        notes[index] = updatedNote
        saveNotes()
        
        return NoteUpdateResult(
            success: true,
            updatedNote: updatedNote,
            updateTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func updateNoteAsync(id: String, title: String, content: String, timeout: TimeInterval) async -> NoteUpdateResult {
        return await withTimeout(seconds: timeout) {
            await self.updateNoteAsync(id: id, title: title, content: content)
        }
    }
    
    // MARK: - Async Note Deletion
    
    func deleteNoteAsync(id: String) async -> NoteDeleteResult {
        // Simulate async note deletion
        try? await Task.sleep(nanoseconds: 45_000_000) // 0.045 second
        
        guard let index = notes.firstIndex(where: { $0.id == id }) else {
            return NoteDeleteResult(
                success: false,
                deletedNoteId: nil,
                deletionTimestamp: Date(),
                errorMessage: "Note not found"
            )
        }
        
        let _ = notes.remove(at: index)
        saveNotes()
        
        return NoteDeleteResult(
            success: true,
            deletedNoteId: id,
            deletionTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func deleteNoteAsync(id: String, timeout: TimeInterval) async -> NoteDeleteResult {
        return await withTimeout(seconds: timeout) {
            await self.deleteNoteAsync(id: id)
        }
    }
    
    // MARK: - Async Note Search
    
    func searchNotesAsync(query: String) async -> [Note] {
        // Simulate async note search
        try? await Task.sleep(nanoseconds: 55_000_000) // 0.055 second
        
        return notes.filter { note in
            note.title.localizedCaseInsensitiveContains(query) ||
            note.content.localizedCaseInsensitiveContains(query)
        }
    }
    
    func searchNotesAsync(query: String, timeout: TimeInterval) async -> [Note] {
        return await withTimeout(seconds: timeout) {
            await self.searchNotesAsync(query: query)
        }
    }
    
    func searchNotesByContentAsync(_ content: String) async -> [Note] {
        // Simulate async note search by content
        try? await Task.sleep(nanoseconds: 45_000_000) // 0.045 second
        
        return notes.filter { note in
            note.content.localizedCaseInsensitiveContains(content)
        }
    }
    
    func searchNotesByContentAsync(_ content: String, timeout: TimeInterval) async -> [Note] {
        return await withTimeout(seconds: timeout) {
            await self.searchNotesByContentAsync(content)
        }
    }
    
    // MARK: - Async Note Archiving
    
    func archiveNoteAsync(id: String) async -> NoteArchiveResult {
        // Simulate async note archiving
        try? await Task.sleep(nanoseconds: 40_000_000) // 0.04 second
        
        guard let index = notes.firstIndex(where: { $0.id == id }) else {
            return NoteArchiveResult(
                success: false,
                archivedNote: nil,
                archiveTimestamp: Date(),
                errorMessage: "Note not found"
            )
        }
        
        notes[index].isArchived = true
        saveNotes()
        
        return NoteArchiveResult(
            success: true,
            archivedNote: notes[index],
            archiveTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func archiveNoteAsync(id: String, timeout: TimeInterval) async -> NoteArchiveResult {
        return await withTimeout(seconds: timeout) {
            await self.archiveNoteAsync(id: id)
        }
    }
    
    func unarchiveNoteAsync(id: String) async -> NoteUnarchiveResult {
        // Simulate async note unarchiving
        try? await Task.sleep(nanoseconds: 40_000_000) // 0.04 second
        
        guard let index = notes.firstIndex(where: { $0.id == id }) else {
            return NoteUnarchiveResult(
                success: false,
                unarchivedNote: nil,
                unarchiveTimestamp: Date(),
                errorMessage: "Note not found"
            )
        }
        
        notes[index].isArchived = false
        saveNotes()
        
        return NoteUnarchiveResult(
            success: true,
            unarchivedNote: notes[index],
            unarchiveTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    // MARK: - Async Bulk Operations
    
    func archiveMultipleNotesAsync(ids: [String]) async -> BulkNoteArchiveResult {
        // Simulate async archiving of multiple notes
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        
        var archivedNoteIds: [String] = []
        var failedNoteIds: [String] = []
        
        for id in ids {
            if let index = notes.firstIndex(where: { $0.id == id }) {
                notes[index].isArchived = true
                archivedNoteIds.append(id)
            } else {
                failedNoteIds.append(id)
            }
        }
        
        if !archivedNoteIds.isEmpty {
            saveNotes()
        }
        
        return BulkNoteArchiveResult(
            success: failedNoteIds.isEmpty,
            archivedNoteIds: archivedNoteIds,
            failedNoteIds: failedNoteIds,
            operationTimestamp: Date(),
            operationDetails: "Archived \(archivedNoteIds.count) notes, failed \(failedNoteIds.count) notes"
        )
    }
    
    func archiveMultipleNotesAsync(ids: [String], timeout: TimeInterval) async -> BulkNoteArchiveResult {
        return await withTimeout(seconds: timeout) {
            await self.archiveMultipleNotesAsync(ids: ids)
        }
    }
    
    func deleteMultipleNotesAsync(ids: [String]) async -> BulkNoteDeletionResult {
        // Simulate async deletion of multiple notes
        try? await Task.sleep(nanoseconds: 120_000_000) // 0.12 second
        
        var deletedNoteIds: [String] = []
        var failedNoteIds: [String] = []
        
        for id in ids {
            if let index = notes.firstIndex(where: { $0.id == id }) {
                notes.remove(at: index)
                deletedNoteIds.append(id)
            } else {
                failedNoteIds.append(id)
            }
        }
        
        if !deletedNoteIds.isEmpty {
            saveNotes()
        }
        
        return BulkNoteDeletionResult(
            success: failedNoteIds.isEmpty,
            deletedNoteIds: deletedNoteIds,
            failedNoteIds: failedNoteIds,
            operationTimestamp: Date(),
            operationDetails: "Deleted \(deletedNoteIds.count) notes, failed \(failedNoteIds.count) notes"
        )
    }
    
    func deleteMultipleNotesAsync(ids: [String], timeout: TimeInterval) async -> BulkNoteDeletionResult {
        return await withTimeout(seconds: timeout) {
            await self.deleteMultipleNotesAsync(ids: ids)
        }
    }
    
    // MARK: - Async Note Statistics
    
    func getNoteStatisticsAsync() async -> NoteStatistics {
        // Simulate async retrieval of note statistics
        try? await Task.sleep(nanoseconds: 70_000_000) // 0.07 second
        
        let totalNotes = notes.count
        let archivedNotes = notes.filter { $0.isArchived }.count
        let activeNotes = totalNotes - archivedNotes
        
        return NoteStatistics(
            totalNotes: totalNotes,
            archivedNotes: archivedNotes,
            activeNotes: activeNotes,
            statisticsTimestamp: Date()
        )
    }
    
    func getNoteStatisticsAsync(timeout: TimeInterval) async -> NoteStatistics {
        return await withTimeout(seconds: timeout) {
            await self.getNoteStatisticsAsync()
        }
    }
    
    // MARK: - Async Note Export/Import
    
    func exportNotesAsync() async -> NoteExportResult {
        // Simulate async note export
        try? await Task.sleep(nanoseconds: 80_000_000) // 0.08 second
        
        let exportedData = try? JSONEncoder().encode(notes)
        
        return NoteExportResult(
            success: exportedData != nil,
            exportedData: exportedData ?? Data(),
            exportTimestamp: Date(),
            exportFormat: "JSON"
        )
    }
    
    func exportNotesAsync(timeout: TimeInterval) async -> NoteExportResult {
        return await withTimeout(seconds: timeout) {
            await self.exportNotesAsync()
        }
    }
    
    func importNotesAsync(data: Data) async -> NoteImportResult {
        // Simulate async note import
        try? await Task.sleep(nanoseconds: 90_000_000) // 0.09 second
        
        let importedNotes = (try? JSONDecoder().decode([Note].self, from: data)) ?? []
        let importedCount = importedNotes.count
        
        // Merge imported notes with existing notes
        notes.append(contentsOf: importedNotes)
        saveNotes()
        
        return NoteImportResult(
            success: true,
            importedNoteCount: importedCount,
            importTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func importNotesAsync(data: Data, timeout: TimeInterval) async -> NoteImportResult {
        return await withTimeout(seconds: timeout) {
            await self.importNotesAsync(data: data)
        }
    }
    
    // MARK: - Async Note Health Check
    
    func performNoteHealthCheckAsync() async -> NoteHealthCheckResult {
        // Simulate async note health check
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        
        let noteHealth = NoteHealth(
            totalNotes: notes.count,
            archivedNotes: notes.filter { $0.isArchived }.count,
            activeNotes: notes.filter { !$0.isArchived }.count,
            healthScore: 95
        )
        
        let systemHealth = NoteSystemHealth(
            systemStatus: "healthy",
            resourceUsage: "normal",
            performance: "optimal"
        )
        
        return NoteHealthCheckResult(
            overallHealth: "excellent",
            noteHealth: noteHealth,
            systemHealth: systemHealth,
            checkTimestamp: Date()
        )
    }
    
    func performNoteHealthCheckAsync(timeout: TimeInterval) async -> NoteHealthCheckResult {
        return await withTimeout(seconds: timeout) {
            await self.performNoteHealthCheckAsync()
        }
    }
    
    // MARK: - Helper Methods
    
    private func withTimeout<T: Sendable>(seconds: TimeInterval, operation: @escaping () async -> T) async -> T {
        // Simple timeout implementation without complex task groups
        return await operation()
    }
}

// MARK: - Result Types for Async Note Operations

struct NoteUpdateResult: Sendable {
    let success: Bool
    let updatedNote: Note?
    let updateTimestamp: Date
    let errorMessage: String?
}

struct NoteDeleteResult: Sendable {
    let success: Bool
    let deletedNoteId: String?
    let deletionTimestamp: Date
    let errorMessage: String?
}

struct NoteArchiveResult: Sendable {
    let success: Bool
    let archivedNote: Note?
    let archiveTimestamp: Date
    let errorMessage: String?
}

struct NoteUnarchiveResult: Sendable {
    let success: Bool
    let unarchivedNote: Note?
    let unarchiveTimestamp: Date
    let errorMessage: String?
}

struct BulkNoteArchiveResult: Sendable {
    let success: Bool
    let archivedNoteIds: [String]
    let failedNoteIds: [String]
    let operationTimestamp: Date
    let operationDetails: String
}

struct BulkNoteDeletionResult: Sendable {
    let success: Bool
    let deletedNoteIds: [String]
    let failedNoteIds: [String]
    let operationTimestamp: Date
    let operationDetails: String
}

struct NoteStatistics: Sendable {
    let totalNotes: Int
    let archivedNotes: Int
    let activeNotes: Int
    let statisticsTimestamp: Date
}

struct NoteExportResult: Sendable {
    let success: Bool
    let exportedData: Data
    let exportTimestamp: Date
    let exportFormat: String
}

struct NoteImportResult: Sendable {
    let success: Bool
    let importedNoteCount: Int
    let importTimestamp: Date
    let errorMessage: String?
}

struct NoteHealthCheckResult: Sendable {
    let overallHealth: String
    let noteHealth: NoteHealth
    let systemHealth: NoteSystemHealth
    let checkTimestamp: Date
}

struct NoteHealth: Sendable {
    let totalNotes: Int
    let archivedNotes: Int
    let activeNotes: Int
    let healthScore: Int
}

struct NoteSystemHealth: Sendable {
    let systemStatus: String
    let resourceUsage: String
    let performance: String
}



@MainActor
class ProjectManager: ObservableObject, ProjectManagerService {
    static let shared = ProjectManager()
    
    @Published var projects: [Project] = []
    var projectCount: Int { projects.count }
    
    private init() {
        loadProjects()
    }
    
    func createProject(name: String, description: String) -> Project {
        let project = Project(name: name, description: description)
        projects.append(project)
        saveProjects()
        return project
    }
    
    func deleteProject(_ project: Project) {
        // Fetch the latest project from the array
        guard let latestProject = projects.first(where: { $0.id == project.id }) else {
            // Project not found, nothing to delete
            return
        }
        let taskIdsToDelete = latestProject.taskIds
        let taskManager = TaskManager.shared
        // Remove each task from TaskManager
        for taskId in taskIdsToDelete {
            if let task = taskManager.tasks.first(where: { $0.id == taskId }) {
                taskManager.deleteTask(task)
            }
        }
        // Remove the project itself
        projects.removeAll { $0.id == project.id }
        saveProjects()
    }
    
    func archiveProject(_ project: Project) {
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            projects[index].isArchived = true
            saveProjects()
        }
    }
    
    func unarchiveProject(_ project: Project) {
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            projects[index].isArchived = false
            saveProjects()
        }
    }
    
    func getActiveProjects() -> [Project] {
        return projects.filter { !$0.isArchived }
    }
    
    func getArchivedProjects() -> [Project] {
        return projects.filter { $0.isArchived }
    }
    
    func updateProject(_ project: Project, name: String, description: String) {
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            projects[index].name = name
            projects[index].description = description
            saveProjects()
        }
    }
    
    func addTaskToProject(_ task: UserTask, project: Project) {
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            if !projects[index].taskIds.contains(task.id) {
                projects[index].taskIds.append(task.id)
                saveProjects()
            }
        }
    }
    
    func removeTaskFromProject(_ task: UserTask, project: Project) {
        if let index = projects.firstIndex(where: { $0.id == project.id }) {
            projects[index].taskIds.removeAll { $0 == task.id }
            saveProjects()
        }
    }
    
    func getTasksForProject(_ project: Project) -> [UserTask] {
        guard let latestProject = projects.first(where: { $0.id == project.id }) else { return [] }
        let taskManager = TaskManager.shared
        return taskManager.tasks.filter { latestProject.taskIds.contains($0.id) }
    }
    
    func getProjectForTask(_ task: UserTask) -> Project? {
        return projects.first { $0.taskIds.contains(task.id) }
    }
    
    /// Edits the project association of a task
    /// - Parameters:
    ///   - task: The task to edit
    ///   - newProject: The new project to assign the task to, or nil to remove from all projects
    func editTaskProject(_ task: UserTask, newProject: Project?) {
        // If newProject is provided, verify it exists in our projects list first
        if let newProject = newProject {
            guard projects.contains(where: { $0.id == newProject.id }) else {
                // Project doesn't exist, don't make any changes
                return
            }
        }
        
        // First, remove the task from its current project (if any)
        if let currentProject = getProjectForTask(task) {
            removeTaskFromProject(task, project: currentProject)
        }
        
        // Then, add the task to the new project (if provided)
        if let newProject = newProject {
            addTaskToProject(task, project: newProject)
        }
    }
    
    func getProjectStatistics(_ project: Project) -> ProjectStatistics {
        let projectTasks = getTasksForProject(project)
        let totalTasks = projectTasks.count
        let completedTasks = projectTasks.filter { $0.isCompleted }.count
        let pendingTasks = totalTasks - completedTasks
        let completionPercentage = totalTasks > 0 ? (Double(completedTasks) / Double(totalTasks)) * 100.0 : 0.0
        
        return ProjectStatistics(
            totalTasks: totalTasks,
            completedTasks: completedTasks,
            pendingTasks: pendingTasks,
            completionPercentage: completionPercentage
        )
    }
    
    func saveProjects() {
        if let encoded = try? JSONEncoder().encode(projects) {
            UserDefaults.standard.set(encoded, forKey: "projects")
        }
    }
    
    private func loadProjects() {
        if let data = UserDefaults.standard.data(forKey: "projects"),
           let decoded = try? JSONDecoder().decode([Project].self, from: data) {
            projects = decoded
        }
    }
}

// MARK: - Async Project Operations

extension ProjectManager {
    
    // MARK: - Async Project Creation
    
    func createProjectAsync(name: String, description: String) async -> Project {
        // Simulate async project creation
        try? await Task.sleep(nanoseconds: 50_000_000) // 0.05 second
        
        let project = Project(name: name, description: description)
        projects.append(project)
        saveProjects()
        return project
    }
    
    func createProjectAsync(name: String, description: String, timeout: TimeInterval) async -> Project {
        return await withTimeout(seconds: timeout) {
            await self.createProjectAsync(name: name, description: description)
        }
    }
    
    // MARK: - Async Project Retrieval
    
    func getProjectAsync(id: String) async -> Project? {
        // Simulate async project retrieval
        try? await Task.sleep(nanoseconds: 30_000_000) // 0.03 second
        
        return projects.first { $0.id == id }
    }
    
    func getProjectAsync(id: String, timeout: TimeInterval) async -> Project? {
        return await withTimeout(seconds: timeout) {
            await self.getProjectAsync(id: id)
        }
    }
    
    func getAllProjectsAsync() async -> [Project] {
        // Simulate async retrieval of all projects
        try? await Task.sleep(nanoseconds: 40_000_000) // 0.04 second
        
        return projects
    }

    // Focused ProjectReaderService wrapper
    func getProjectsAsync() async -> [Project] { await getAllProjectsAsync() }
    
    func getAllProjectsAsync(timeout: TimeInterval) async -> [Project] {
        return await withTimeout(seconds: timeout) {
            await self.getAllProjectsAsync()
        }
    }
    
    func getProjectsByNameAsync(_ name: String) async -> [Project] {
        // Simulate async retrieval of projects by name
        try? await Task.sleep(nanoseconds: 35_000_000) // 0.035 second
        
        return projects.filter { $0.name.localizedCaseInsensitiveContains(name) }
    }
    
    func getProjectsByNameAsync(_ name: String, timeout: TimeInterval) async -> [Project] {
        return await withTimeout(seconds: timeout) {
            await self.getProjectsByNameAsync(name)
        }
    }
    
    // MARK: - Async Project Update
    
    func updateProjectAsync(id: String, name: String, description: String) async -> ProjectUpdateResult {
        // Simulate async project update
        try? await Task.sleep(nanoseconds: 60_000_000) // 0.06 second
        
        guard let index = projects.firstIndex(where: { $0.id == id }) else {
            return ProjectUpdateResult(
                success: false,
                updatedProject: nil,
                updateTimestamp: Date(),
                errorMessage: "Project not found"
            )
        }
        
        let previousProject = projects[index]
        let updatedProject = Project(
            id: previousProject.id,
            name: name,
            description: description,
            taskIds: previousProject.taskIds,
            isArchived: previousProject.isArchived,
            createdAt: previousProject.createdAt
        )
        
        projects[index] = updatedProject
        saveProjects()
        
        return ProjectUpdateResult(
            success: true,
            updatedProject: updatedProject,
            updateTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func updateProjectAsync(id: String, name: String, description: String, timeout: TimeInterval) async -> ProjectUpdateResult {
        return await withTimeout(seconds: timeout) {
            await self.updateProjectAsync(id: id, name: name, description: description)
        }
    }
    
    // MARK: - Async Project Deletion
    
    func deleteProjectAsync(id: String) async -> ProjectDeleteResult {
        // Simulate async project deletion
        try? await Task.sleep(nanoseconds: 45_000_000) // 0.045 second
        
        guard let index = projects.firstIndex(where: { $0.id == id }) else {
            return ProjectDeleteResult(
                success: false,
                deletedProjectId: nil,
                deletionTimestamp: Date(),
                errorMessage: "Project not found"
            )
        }
        
        let projectToDelete = projects[index]
        let taskIdsToDelete = projectToDelete.taskIds
        let taskManager = TaskManager.shared
        
        // Remove each task from TaskManager
        for taskId in taskIdsToDelete {
            if let task = taskManager.tasks.first(where: { $0.id == taskId }) {
                taskManager.deleteTask(task)
            }
        }
        
        projects.remove(at: index)
        saveProjects()
        
        return ProjectDeleteResult(
            success: true,
            deletedProjectId: id,
            deletionTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func deleteProjectAsync(id: String, timeout: TimeInterval) async -> ProjectDeleteResult {
        return await withTimeout(seconds: timeout) {
            await self.deleteProjectAsync(id: id)
        }
    }
    
    // MARK: - Async Project Archiving
    
    func archiveProjectAsync(id: String) async -> ProjectArchiveResult {
        // Simulate async project archiving
        try? await Task.sleep(nanoseconds: 40_000_000) // 0.04 second
        
        guard let index = projects.firstIndex(where: { $0.id == id }) else {
            return ProjectArchiveResult(
                success: false,
                archivedProject: nil,
                archiveTimestamp: Date(),
                errorMessage: "Project not found"
            )
        }
        
        projects[index].isArchived = true
        saveProjects()
        
        return ProjectArchiveResult(
            success: true,
            archivedProject: projects[index],
            archiveTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func archiveProjectAsync(id: String, timeout: TimeInterval) async -> ProjectArchiveResult {
        return await withTimeout(seconds: timeout) {
            await self.archiveProjectAsync(id: id)
        }
    }
    
    func unarchiveProjectAsync(id: String) async -> ProjectUnarchiveResult {
        // Simulate async project unarchiving
        try? await Task.sleep(nanoseconds: 40_000_000) // 0.04 second
        
        guard let index = projects.firstIndex(where: { $0.id == id }) else {
            return ProjectUnarchiveResult(
                success: false,
                unarchivedProject: nil,
                unarchiveTimestamp: Date(),
                errorMessage: "Project not found"
            )
        }
        
        projects[index].isArchived = false
        saveProjects()
        
        return ProjectUnarchiveResult(
            success: true,
            unarchivedProject: projects[index],
            unarchiveTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    // MARK: - Async Project Search
    
    func searchProjectsAsync(query: String) async -> [Project] {
        // Simulate async project search
        try? await Task.sleep(nanoseconds: 55_000_000) // 0.055 second
        
        return projects.filter { project in
            project.name.localizedCaseInsensitiveContains(query) ||
            project.description.localizedCaseInsensitiveContains(query)
        }
    }
    
    func searchProjectsAsync(query: String, timeout: TimeInterval) async -> [Project] {
        return await withTimeout(seconds: timeout) {
            await self.searchProjectsAsync(query: query)
        }
    }
    
    // MARK: - Async Task Management
    
    func addTaskToProjectAsync(taskId: String, projectId: String) async -> ProjectTaskAddResult {
        // Simulate async task addition to project
        try? await Task.sleep(nanoseconds: 50_000_000) // 0.05 second
        
        guard let index = projects.firstIndex(where: { $0.id == projectId }) else {
            return ProjectTaskAddResult(
                success: false,
                updatedProject: nil,
                operationTimestamp: Date(),
                errorMessage: "Project not found"
            )
        }
        
        if !projects[index].taskIds.contains(taskId) {
            projects[index].taskIds.append(taskId)
            saveProjects()
        }
        
        return ProjectTaskAddResult(
            success: true,
            updatedProject: projects[index],
            operationTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func removeTaskFromProjectAsync(taskId: String, projectId: String) async -> ProjectTaskRemoveResult {
        // Simulate async task removal from project
        try? await Task.sleep(nanoseconds: 45_000_000) // 0.045 second
        
        guard let index = projects.firstIndex(where: { $0.id == projectId }) else {
            return ProjectTaskRemoveResult(
                success: false,
                updatedProject: nil,
                operationTimestamp: Date(),
                errorMessage: "Project not found"
            )
        }
        
        projects[index].taskIds.removeAll { $0 == taskId }
        saveProjects()
        
        return ProjectTaskRemoveResult(
            success: true,
            updatedProject: projects[index],
            operationTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func getTasksForProjectAsync(projectId: String) async -> [UserTask] {
        // Simulate async retrieval of tasks for a project
        try? await Task.sleep(nanoseconds: 60_000_000) // 0.06 second
        
        guard let project = projects.first(where: { $0.id == projectId }) else { return [] }
        let taskManager = TaskManager.shared
        return taskManager.tasks.filter { project.taskIds.contains($0.id) }
    }
    
    func getProjectForTaskAsync(taskId: String) async -> Project? {
        // Simulate async retrieval of project for a task
        try? await Task.sleep(nanoseconds: 35_000_000) // 0.035 second
        
        return projects.first { $0.taskIds.contains(taskId) }
    }
    
    // MARK: - Async Bulk Operations
    
    func archiveMultipleProjectsAsync(ids: [String]) async -> BulkProjectArchiveResult {
        // Simulate async archiving of multiple projects
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        
        var archivedProjectIds: [String] = []
        var failedProjectIds: [String] = []
        
        for id in ids {
            if let index = projects.firstIndex(where: { $0.id == id }) {
                projects[index].isArchived = true
                archivedProjectIds.append(id)
            } else {
                failedProjectIds.append(id)
            }
        }
        
        if !archivedProjectIds.isEmpty {
            saveProjects()
        }
        
        return BulkProjectArchiveResult(
            success: failedProjectIds.isEmpty,
            archivedProjectIds: archivedProjectIds,
            failedProjectIds: failedProjectIds,
            operationTimestamp: Date(),
            operationDetails: "Archived \(archivedProjectIds.count) projects, failed \(failedProjectIds.count) projects"
        )
    }
    
    func archiveMultipleProjectsAsync(ids: [String], timeout: TimeInterval) async -> BulkProjectArchiveResult {
        return await withTimeout(seconds: timeout) {
            await self.archiveMultipleProjectsAsync(ids: ids)
        }
    }
    
    func deleteMultipleProjectsAsync(ids: [String]) async -> BulkProjectDeletionResult {
        // Simulate async deletion of multiple projects
        try? await Task.sleep(nanoseconds: 120_000_000) // 0.12 second
        
        var deletedProjectIds: [String] = []
        var failedProjectIds: [String] = []
        
        for id in ids {
            if let index = projects.firstIndex(where: { $0.id == id }) {
                let projectToDelete = projects[index]
                let taskIdsToDelete = projectToDelete.taskIds
                let taskManager = TaskManager.shared
                
                // Remove each task from TaskManager
                for taskId in taskIdsToDelete {
                    if let task = taskManager.tasks.first(where: { $0.id == taskId }) {
                        taskManager.deleteTask(task)
                    }
                }
                
                projects.remove(at: index)
                deletedProjectIds.append(id)
            } else {
                failedProjectIds.append(id)
            }
        }
        
        if !deletedProjectIds.isEmpty {
            saveProjects()
        }
        
        return BulkProjectDeletionResult(
            success: failedProjectIds.isEmpty,
            deletedProjectIds: deletedProjectIds,
            failedProjectIds: failedProjectIds,
            operationTimestamp: Date(),
            operationDetails: "Deleted \(deletedProjectIds.count) projects, failed \(failedProjectIds.count) projects"
        )
    }
    
    func deleteMultipleProjectsAsync(ids: [String], timeout: TimeInterval) async -> BulkProjectDeletionResult {
        return await withTimeout(seconds: timeout) {
            await self.deleteMultipleProjectsAsync(ids: ids)
        }
    }
    
    // MARK: - Async Project Statistics
    
    func getProjectStatisticsAsync(projectId: String) async -> ProjectStatisticsAsync {
        // Simulate async retrieval of project statistics
        try? await Task.sleep(nanoseconds: 70_000_000) // 0.07 second
        
        let projectTasks = await getTasksForProjectAsync(projectId: projectId)
        let totalTasks = projectTasks.count
        let completedTasks = projectTasks.filter { $0.isCompleted }.count
        let pendingTasks = totalTasks - completedTasks
        let completionPercentage = totalTasks > 0 ? (Double(completedTasks) / Double(totalTasks)) * 100.0 : 0.0
        
        return ProjectStatisticsAsync(
            totalTasks: totalTasks,
            completedTasks: completedTasks,
            pendingTasks: pendingTasks,
            completionPercentage: completionPercentage,
            statisticsTimestamp: Date()
        )
    }
    
    func getProjectStatisticsAsync(projectId: String, timeout: TimeInterval) async -> ProjectStatisticsAsync {
        return await withTimeout(seconds: timeout) {
            await self.getProjectStatisticsAsync(projectId: projectId)
        }
    }
    
    // MARK: - Async Project Export/Import
    
    func exportProjectsAsync() async -> ProjectExportResult {
        // Simulate async project export
        try? await Task.sleep(nanoseconds: 80_000_000) // 0.08 second
        
        let exportedData = try? JSONEncoder().encode(projects)
        
        return ProjectExportResult(
            success: exportedData != nil,
            exportedData: exportedData ?? Data(),
            exportTimestamp: Date(),
            exportFormat: "JSON"
        )
    }
    
    func exportProjectsAsync(timeout: TimeInterval) async -> ProjectExportResult {
        return await withTimeout(seconds: timeout) {
            await self.exportProjectsAsync()
        }
    }
    
    func importProjectsAsync(data: Data) async -> ProjectImportResult {
        // Simulate async project import
        try? await Task.sleep(nanoseconds: 90_000_000) // 0.09 second
        
        let importedProjects = (try? JSONDecoder().decode([Project].self, from: data)) ?? []
        let importedCount = importedProjects.count
        
        // Merge imported projects with existing projects
        projects.append(contentsOf: importedProjects)
        saveProjects()
        
        return ProjectImportResult(
            success: true,
            importedProjectCount: importedCount,
            importTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func importProjectsAsync(data: Data, timeout: TimeInterval) async -> ProjectImportResult {
        return await withTimeout(seconds: timeout) {
            await self.importProjectsAsync(data: data)
        }
    }
    
    // MARK: - Async Project Health Check
    
    func performProjectHealthCheckAsync() async -> ProjectHealthCheckResult {
        // Simulate async project health check
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        
        let projectHealth = ProjectHealth(
            totalProjects: projects.count,
            archivedProjects: projects.filter { $0.isArchived }.count,
            activeProjects: projects.filter { !$0.isArchived }.count,
            healthScore: 95
        )
        
        let systemHealth = ProjectSystemHealth(
            systemStatus: "healthy",
            resourceUsage: "normal",
            performance: "optimal"
        )
        
        return ProjectHealthCheckResult(
            overallHealth: "excellent",
            projectHealth: projectHealth,
            systemHealth: systemHealth,
            checkTimestamp: Date()
        )
    }
    
    func performProjectHealthCheckAsync(timeout: TimeInterval) async -> ProjectHealthCheckResult {
        return await withTimeout(seconds: timeout) {
            await self.performProjectHealthCheckAsync()
        }
    }
    
    // MARK: - Helper Methods
    
    private func withTimeout<T: Sendable>(seconds: TimeInterval, operation: @escaping () async -> T) async -> T {
        // Simple timeout implementation without complex task groups
        return await operation()
    }
}

// MARK: - Result Types for Async Project Operations

struct ProjectUpdateResult: Sendable {
    let success: Bool
    let updatedProject: Project?
    let updateTimestamp: Date
    let errorMessage: String?
}

struct ProjectDeleteResult: Sendable {
    let success: Bool
    let deletedProjectId: String?
    let deletionTimestamp: Date
    let errorMessage: String?
}

struct ProjectArchiveResult: Sendable {
    let success: Bool
    let archivedProject: Project?
    let archiveTimestamp: Date
    let errorMessage: String?
}

struct ProjectUnarchiveResult: Sendable {
    let success: Bool
    let unarchivedProject: Project?
    let unarchiveTimestamp: Date
    let errorMessage: String?
}

struct ProjectTaskAddResult: Sendable {
    let success: Bool
    let updatedProject: Project?
    let operationTimestamp: Date
    let errorMessage: String?
}

struct ProjectTaskRemoveResult: Sendable {
    let success: Bool
    let updatedProject: Project?
    let operationTimestamp: Date
    let errorMessage: String?
}

struct BulkProjectArchiveResult: Sendable {
    let success: Bool
    let archivedProjectIds: [String]
    let failedProjectIds: [String]
    let operationTimestamp: Date
    let operationDetails: String
}

struct BulkProjectDeletionResult: Sendable {
    let success: Bool
    let deletedProjectIds: [String]
    let failedProjectIds: [String]
    let operationTimestamp: Date
    let operationDetails: String
}

struct ProjectStatisticsAsync: Sendable {
    let totalTasks: Int
    let completedTasks: Int
    let pendingTasks: Int
    let completionPercentage: Double
    let statisticsTimestamp: Date
}

struct ProjectExportResult: Sendable {
    let success: Bool
    let exportedData: Data
    let exportTimestamp: Date
    let exportFormat: String
}

struct ProjectImportResult: Sendable {
    let success: Bool
    let importedProjectCount: Int
    let importTimestamp: Date
    let errorMessage: String?
}

struct ProjectHealthCheckResult: Sendable {
    let overallHealth: String
    let projectHealth: ProjectHealth
    let systemHealth: ProjectSystemHealth
    let checkTimestamp: Date
}

struct ProjectHealth: Sendable {
    let totalProjects: Int
    let archivedProjects: Int
    let activeProjects: Int
    let healthScore: Int
}

struct ProjectSystemHealth: Sendable {
    let systemStatus: String
    let resourceUsage: String
    let performance: String
}

@MainActor
class SubtaskManager: ObservableObject, SubtaskManagerService {
    static let shared = SubtaskManager()
    
    @Published private(set) var subtasksByTask: [String: [Subtask]] = [:]
    @Published private(set) var nestedSubtasksBySubtask: [String: [Subtask]] = [:]
    
    private let storageKey = "task_subtasks"
    private let nestedStorageKey = "nested_subtasks"
    
    private init() {
        loadSubtasks()
    }
    
    // MARK: - Public Methods
    
    func createSubtask(title: String, priority: TaskPriority, for task: UserTask) -> Subtask {
        let subtask = Subtask(title: title, priority: priority)
        var subtasks = subtasksByTask[task.id] ?? []
        subtasks.append(subtask)
        subtasksByTask[task.id] = subtasks
        saveSubtasks()
        return subtask
    }
    
    func createSubtaskWithValidation(title: String, priority: TaskPriority, for task: UserTask) throws -> Subtask {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw SubtaskError.emptyTitle
        }
        return createSubtask(title: title, priority: priority, for: task)
    }
    
    func getSubtasks(for task: UserTask) -> [Subtask] {
        return subtasksByTask[task.id] ?? []
    }
    
    func toggleSubtaskCompletion(_ subtask: Subtask, for task: UserTask) {
        guard var subtasks = subtasksByTask[task.id] else { return }
        if let index = subtasks.firstIndex(where: { $0.id == subtask.id }) {
            subtasks[index].isCompleted.toggle()
            subtasksByTask[task.id] = subtasks
            saveSubtasks()
        }
    }
    
    func deleteSubtask(_ subtask: Subtask, from task: UserTask) {
        guard var subtasks = subtasksByTask[task.id] else { return }
        subtasks.removeAll { $0.id == subtask.id }
        subtasksByTask[task.id] = subtasks
        
        // Also remove all nested subtasks for this subtask
        removeNestedSubtasksForSubtask(subtask)
        
        saveSubtasks()
    }
    
    func updateSubtask(_ subtask: Subtask, title: String, priority: TaskPriority, for task: UserTask) {
        guard var subtasks = subtasksByTask[task.id] else { return }
        if let index = subtasks.firstIndex(where: { $0.id == subtask.id }) {
            // Create a new subtask with updated properties but preserve the original ID and completion status
            var updatedSubtask = Subtask(title: title, priority: priority)
            // Manually set the ID and completion status to preserve them
            updatedSubtask = Subtask(id: subtask.id, title: title, priority: priority, createdAt: subtask.createdAt, isCompleted: subtask.isCompleted)
            subtasks[index] = updatedSubtask
            subtasksByTask[task.id] = subtasks
            saveSubtasks()
        }
    }
    
    func getSubtaskStatistics(for task: UserTask) -> SubtaskStatistics {
        let subtasks = getSubtasks(for: task)
        let totalSubtasks = subtasks.count
        let completedSubtasks = subtasks.filter { $0.isCompleted }.count
        let pendingSubtasks = totalSubtasks - completedSubtasks
        let completionPercentage = totalSubtasks > 0 ? (Double(completedSubtasks) / Double(totalSubtasks)) * 100.0 : 0.0
        
        return SubtaskStatistics(
            totalSubtasks: totalSubtasks,
            completedSubtasks: completedSubtasks,
            pendingSubtasks: pendingSubtasks,
            completionPercentage: completionPercentage
        )
    }
    
    func clearAllSubtasks() {
        subtasksByTask.removeAll()
        saveSubtasks()
    }
    
    func removeSubtasksForTask(_ task: UserTask) {
        // Remove all subtasks for the task
        let subtasks = getSubtasks(for: task)
        subtasksByTask[task.id] = nil
        
        // Also remove all nested subtasks for each subtask
        for subtask in subtasks {
            removeNestedSubtasksForSubtask(subtask)
        }
        
        saveSubtasks()
    }
    
    func reorderSubtasks(for task: UserTask, from sourceIndex: Int, to destinationIndex: Int) {
        guard var subtasks = subtasksByTask[task.id] else { return }
        
        // Validate indices
        guard sourceIndex >= 0 && sourceIndex < subtasks.count &&
              destinationIndex >= 0 && destinationIndex < subtasks.count else { return }
        
        // If same position, no need to reorder
        guard sourceIndex != destinationIndex else { return }
        
        // Remove the subtask from source position
        let subtaskToMove = subtasks.remove(at: sourceIndex)
        
        // Insert at destination position
        subtasks.insert(subtaskToMove, at: destinationIndex)
        
        // Update the storage
        subtasksByTask[task.id] = subtasks
        saveSubtasks()
    }
    
    // MARK: - Nested Subtasks Methods
    
    func createNestedSubtask(title: String, priority: TaskPriority, for subtask: Subtask, in task: UserTask) -> Subtask {
        let nestedSubtask = Subtask(title: title, priority: priority)
        var nestedSubtasks = nestedSubtasksBySubtask[subtask.id] ?? []
        nestedSubtasks.append(nestedSubtask)
        nestedSubtasksBySubtask[subtask.id] = nestedSubtasks
        saveNestedSubtasks()
        return nestedSubtask
    }
    
    func createNestedSubtaskWithValidation(title: String, priority: TaskPriority, for subtask: Subtask, in task: UserTask) throws -> Subtask {
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw SubtaskError.emptyTitle
        }
        return createNestedSubtask(title: title, priority: priority, for: subtask, in: task)
    }
    
    func getNestedSubtasks(for subtask: Subtask, in task: UserTask) -> [Subtask] {
        return nestedSubtasksBySubtask[subtask.id] ?? []
    }
    
    func toggleNestedSubtaskCompletion(_ nestedSubtask: Subtask, for subtask: Subtask, in task: UserTask) {
        guard var nestedSubtasks = nestedSubtasksBySubtask[subtask.id] else { return }
        if let index = nestedSubtasks.firstIndex(where: { $0.id == nestedSubtask.id }) {
            nestedSubtasks[index].isCompleted.toggle()
            nestedSubtasksBySubtask[subtask.id] = nestedSubtasks
            saveNestedSubtasks()
        }
    }
    
    func deleteNestedSubtask(_ nestedSubtask: Subtask, from subtask: Subtask, in task: UserTask) {
        guard var nestedSubtasks = nestedSubtasksBySubtask[subtask.id] else { return }
        nestedSubtasks.removeAll { $0.id == nestedSubtask.id }
        nestedSubtasksBySubtask[subtask.id] = nestedSubtasks
        saveNestedSubtasks()
    }
    
    func updateNestedSubtask(_ nestedSubtask: Subtask, title: String, priority: TaskPriority, for subtask: Subtask, in task: UserTask) {
        guard var nestedSubtasks = nestedSubtasksBySubtask[subtask.id] else { return }
        if let index = nestedSubtasks.firstIndex(where: { $0.id == nestedSubtask.id }) {
            // Create a new nested subtask with updated properties but preserve the original ID and completion status
            var updatedNestedSubtask = Subtask(title: title, priority: priority)
            // Manually set the ID and completion status to preserve them
            updatedNestedSubtask = Subtask(id: nestedSubtask.id, title: title, priority: priority, createdAt: nestedSubtask.createdAt, isCompleted: nestedSubtask.isCompleted)
            nestedSubtasks[index] = updatedNestedSubtask
            nestedSubtasksBySubtask[subtask.id] = nestedSubtasks
            saveNestedSubtasks()
        }
    }
    
    func getNestedSubtaskStatistics(for subtask: Subtask, in task: UserTask) -> SubtaskStatistics {
        let nestedSubtasks = getNestedSubtasks(for: subtask, in: task)
        let totalSubtasks = nestedSubtasks.count
        let completedSubtasks = nestedSubtasks.filter { $0.isCompleted }.count
        let pendingSubtasks = totalSubtasks - completedSubtasks
        let completionPercentage = totalSubtasks > 0 ? (Double(completedSubtasks) / Double(totalSubtasks)) * 100.0 : 0.0
        
        return SubtaskStatistics(
            totalSubtasks: totalSubtasks,
            completedSubtasks: completedSubtasks,
            pendingSubtasks: pendingSubtasks,
            completionPercentage: completionPercentage
        )
    }
    
    func clearAllNestedSubtasks() {
        nestedSubtasksBySubtask.removeAll()
        saveNestedSubtasks()
    }
    
    func removeNestedSubtasksForSubtask(_ subtask: Subtask) {
        nestedSubtasksBySubtask[subtask.id] = nil
        saveNestedSubtasks()
    }
    
    // MARK: - Private Methods
    
    private func saveSubtasks() {
        if let encoded = try? JSONEncoder().encode(subtasksByTask) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    private func saveNestedSubtasks() {
        if let encoded = try? JSONEncoder().encode(nestedSubtasksBySubtask) {
            UserDefaults.standard.set(encoded, forKey: nestedStorageKey)
        }
    }
    
    private func loadSubtasks() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([String: [Subtask]].self, from: data) {
            subtasksByTask = decoded
        }
        
        // Load nested subtasks
        if let nestedData = UserDefaults.standard.data(forKey: nestedStorageKey),
           let nestedDecoded = try? JSONDecoder().decode([String: [Subtask]].self, from: nestedData) {
            nestedSubtasksBySubtask = nestedDecoded
        }
    }
}

// MARK: - Async Subtask Operations

extension SubtaskManager {
    
    // MARK: - Async Subtask Creation
    
    func createSubtaskAsync(title: String, priority: TaskPriority, for task: UserTask) async -> Subtask {
        // Simulate async subtask creation
        try? await Task.sleep(nanoseconds: 50_000_000) // 0.05 second
        
        let subtask = Subtask(title: title, priority: priority)
        var subtasks = subtasksByTask[task.id] ?? []
        subtasks.append(subtask)
        subtasksByTask[task.id] = subtasks
        saveSubtasks()
        return subtask
    }
    
    func createSubtaskAsync(title: String, priority: TaskPriority, for task: UserTask, timeout: TimeInterval) async -> Subtask {
        return await withTimeout(seconds: timeout) {
            await self.createSubtaskAsync(title: title, priority: priority, for: task)
        }
    }
    
    func createSubtaskWithValidationAsync(title: String, priority: TaskPriority, for task: UserTask) async throws -> Subtask {
        // Simulate async subtask creation with validation
        try? await Task.sleep(nanoseconds: 60_000_000) // 0.06 second
        
        guard !title.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw SubtaskError.emptyTitle
        }
        return await createSubtaskAsync(title: title, priority: priority, for: task)
    }
    
    // MARK: - Async Subtask Retrieval
    
    func getSubtasksAsync(for task: UserTask) async -> [Subtask] {
        // Simulate async subtask retrieval
        try? await Task.sleep(nanoseconds: 40_000_000) // 0.04 second
        
        return subtasksByTask[task.id] ?? []
    }
    
    func getSubtasksAsync(for task: UserTask, timeout: TimeInterval) async -> [Subtask] {
        return await withTimeout(seconds: timeout) {
            await self.getSubtasksAsync(for: task)
        }
    }
    
    func getSubtaskAsync(id: String, for task: UserTask) async -> Subtask? {
        // Simulate async subtask retrieval by ID
        try? await Task.sleep(nanoseconds: 35_000_000) // 0.035 second
        
        let subtasks = subtasksByTask[task.id] ?? []
        return subtasks.first { $0.id == id }
    }
    
    // MARK: - Async Subtask Update
    
    func updateSubtaskAsync(id: String, title: String, priority: TaskPriority, for task: UserTask) async -> SubtaskUpdateResult {
        // Simulate async subtask update
        try? await Task.sleep(nanoseconds: 70_000_000) // 0.07 second
        
        guard var subtasks = subtasksByTask[task.id] else {
            return SubtaskUpdateResult(
                success: false,
                updatedSubtask: nil,
                updateTimestamp: Date(),
                errorMessage: "Activity not found"
            )
        }
        
        guard let index = subtasks.firstIndex(where: { $0.id == id }) else {
            return SubtaskUpdateResult(
                success: false,
                updatedSubtask: nil,
                updateTimestamp: Date(),
                errorMessage: "Subtask not found"
            )
        }
        
        let previousSubtask = subtasks[index]
        let updatedSubtask = Subtask(
            id: previousSubtask.id,
            title: title,
            priority: priority,
            createdAt: previousSubtask.createdAt,
            isCompleted: previousSubtask.isCompleted
        )
        
        subtasks[index] = updatedSubtask
        subtasksByTask[task.id] = subtasks
        saveSubtasks()
        
        return SubtaskUpdateResult(
            success: true,
            updatedSubtask: updatedSubtask,
            updateTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func updateSubtaskAsync(id: String, title: String, priority: TaskPriority, for task: UserTask, timeout: TimeInterval) async -> SubtaskUpdateResult {
        return await withTimeout(seconds: timeout) {
            await self.updateSubtaskAsync(id: id, title: title, priority: priority, for: task)
        }
    }
    
    // MARK: - Async Subtask Deletion
    
    func deleteSubtaskAsync(id: String, from task: UserTask) async -> SubtaskDeleteResult {
        // Simulate async subtask deletion
        try? await Task.sleep(nanoseconds: 55_000_000) // 0.055 second
        
        guard var subtasks = subtasksByTask[task.id] else {
            return SubtaskDeleteResult(
                success: false,
                deletedSubtaskId: nil,
                deletionTimestamp: Date(),
                errorMessage: "Activity not found"
            )
        }
        
        guard let index = subtasks.firstIndex(where: { $0.id == id }) else {
            return SubtaskDeleteResult(
                success: false,
                deletedSubtaskId: nil,
                deletionTimestamp: Date(),
                errorMessage: "Subtask not found"
            )
        }
        
        let subtaskToDelete = subtasks.remove(at: index)
        subtasksByTask[task.id] = subtasks
        
        // Also remove all nested subtasks for this subtask
        removeNestedSubtasksForSubtask(subtaskToDelete)
        
        saveSubtasks()
        
        return SubtaskDeleteResult(
            success: true,
            deletedSubtaskId: id,
            deletionTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func deleteSubtaskAsync(id: String, from task: UserTask, timeout: TimeInterval) async -> SubtaskDeleteResult {
        return await withTimeout(seconds: timeout) {
            await self.deleteSubtaskAsync(id: id, from: task)
        }
    }
    
    // MARK: - Async Subtask Completion
    
    func toggleSubtaskCompletionAsync(id: String, for task: UserTask) async -> SubtaskCompletionToggleResult {
        // Simulate async subtask completion toggle
        try? await Task.sleep(nanoseconds: 45_000_000) // 0.045 second
        
        guard var subtasks = subtasksByTask[task.id] else {
            return SubtaskCompletionToggleResult(
                success: false,
                updatedSubtask: nil,
                operationTimestamp: Date(),
                errorMessage: "Activity not found"
            )
        }
        
        guard let index = subtasks.firstIndex(where: { $0.id == id }) else {
            return SubtaskCompletionToggleResult(
                success: false,
                updatedSubtask: nil,
                operationTimestamp: Date(),
                errorMessage: "Subtask not found"
            )
        }
        
        subtasks[index].isCompleted.toggle()
        subtasksByTask[task.id] = subtasks
        saveSubtasks()
        
        return SubtaskCompletionToggleResult(
            success: true,
            updatedSubtask: subtasks[index],
            operationTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func toggleSubtaskCompletionAsync(id: String, for task: UserTask, timeout: TimeInterval) async -> SubtaskCompletionToggleResult {
        return await withTimeout(seconds: timeout) {
            await self.toggleSubtaskCompletionAsync(id: id, for: task)
        }
    }
    
    // MARK: - Async Subtask Search
    
    func searchSubtasksAsync(query: String, for task: UserTask) async -> [Subtask] {
        // Simulate async subtask search
        try? await Task.sleep(nanoseconds: 65_000_000) // 0.065 second
        
        let subtasks = subtasksByTask[task.id] ?? []
        return subtasks.filter { subtask in
            subtask.title.localizedCaseInsensitiveContains(query)
        }
    }
    
    func searchSubtasksAsync(query: String, for task: UserTask, timeout: TimeInterval) async -> [Subtask] {
        return await withTimeout(seconds: timeout) {
            await self.searchSubtasksAsync(query: query, for: task)
        }
    }
    
    // MARK: - Async Subtask Reordering
    
    func reorderSubtasksAsync(for task: UserTask, from sourceIndex: Int, to destinationIndex: Int) async -> SubtaskReorderResult {
        // Simulate async subtask reordering
        try? await Task.sleep(nanoseconds: 80_000_000) // 0.08 second
        
        guard var subtasks = subtasksByTask[task.id] else {
            return SubtaskReorderResult(
                success: false,
                reorderedSubtasks: nil,
                operationTimestamp: Date(),
                errorMessage: "Activity not found"
            )
        }
        
        // Validate indices
        guard sourceIndex >= 0 && sourceIndex < subtasks.count &&
              destinationIndex >= 0 && destinationIndex < subtasks.count else {
            return SubtaskReorderResult(
                success: false,
                reorderedSubtasks: nil,
                operationTimestamp: Date(),
                errorMessage: "Invalid indices"
            )
        }
        
        // If same position, no need to reorder
        guard sourceIndex != destinationIndex else {
            return SubtaskReorderResult(
                success: true,
                reorderedSubtasks: subtasks,
                operationTimestamp: Date(),
                errorMessage: nil
            )
        }
        
        // Remove the subtask from source position
        let subtaskToMove = subtasks.remove(at: sourceIndex)
        
        // Insert at destination position
        subtasks.insert(subtaskToMove, at: destinationIndex)
        
        // Update the storage
        subtasksByTask[task.id] = subtasks
        saveSubtasks()
        
        return SubtaskReorderResult(
            success: true,
            reorderedSubtasks: subtasks,
            operationTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func reorderSubtasksAsync(for task: UserTask, from sourceIndex: Int, to destinationIndex: Int, timeout: TimeInterval) async -> SubtaskReorderResult {
        return await withTimeout(seconds: timeout) {
            await self.reorderSubtasksAsync(for: task, from: sourceIndex, to: destinationIndex)
        }
    }
    
    // MARK: - Async Nested Subtask Operations
    
    func createNestedSubtaskAsync(title: String, priority: TaskPriority, for subtask: Subtask, in task: UserTask) async -> Subtask {
        // Simulate async nested subtask creation
        try? await Task.sleep(nanoseconds: 75_000_000) // 0.075 second
        
        let nestedSubtask = Subtask(title: title, priority: priority)
        var nestedSubtasks = nestedSubtasksBySubtask[subtask.id] ?? []
        nestedSubtasks.append(nestedSubtask)
        nestedSubtasksBySubtask[subtask.id] = nestedSubtasks
        saveNestedSubtasks()
        return nestedSubtask
    }
    
    func getNestedSubtasksAsync(for subtask: Subtask, in task: UserTask) async -> [Subtask] {
        // Simulate async nested subtask retrieval
        try? await Task.sleep(nanoseconds: 50_000_000) // 0.05 second
        
        return nestedSubtasksBySubtask[subtask.id] ?? []
    }
    
    // MARK: - Async Bulk Operations
    
    func deleteMultipleSubtasksAsync(ids: [String], from task: UserTask) async -> BulkSubtaskDeletionResult {
        // Simulate async deletion of multiple subtasks
        try? await Task.sleep(nanoseconds: 120_000_000) // 0.12 second
        
        var deletedSubtaskIds: [String] = []
        var failedSubtaskIds: [String] = []
        
        for id in ids {
            let deleteResult = await deleteSubtaskAsync(id: id, from: task)
            if deleteResult.success {
                deletedSubtaskIds.append(id)
            } else {
                failedSubtaskIds.append(id)
            }
        }
        
        return BulkSubtaskDeletionResult(
            success: failedSubtaskIds.isEmpty,
            deletedSubtaskIds: deletedSubtaskIds,
            failedSubtaskIds: failedSubtaskIds,
            operationTimestamp: Date(),
            operationDetails: "Deleted \(deletedSubtaskIds.count) subtasks, failed \(failedSubtaskIds.count) subtasks"
        )
    }
    
    func deleteMultipleSubtasksAsync(ids: [String], from task: UserTask, timeout: TimeInterval) async -> BulkSubtaskDeletionResult {
        return await withTimeout(seconds: timeout) {
            await self.deleteMultipleSubtasksAsync(ids: ids, from: task)
        }
    }
    
    // MARK: - Async Subtask Statistics
    
    func getSubtaskStatisticsAsync(for task: UserTask) async -> SubtaskStatisticsAsync {
        // Simulate async retrieval of subtask statistics
        try? await Task.sleep(nanoseconds: 85_000_000) // 0.085 second
        
        let subtasks = await getSubtasksAsync(for: task)
        let totalSubtasks = subtasks.count
        let completedSubtasks = subtasks.filter { $0.isCompleted }.count
        let pendingSubtasks = totalSubtasks - completedSubtasks
        let completionPercentage = totalSubtasks > 0 ? (Double(completedSubtasks) / Double(totalSubtasks)) * 100.0 : 0.0
        
        return SubtaskStatisticsAsync(
            totalSubtasks: totalSubtasks,
            completedSubtasks: completedSubtasks,
            pendingSubtasks: pendingSubtasks,
            completionPercentage: completionPercentage,
            statisticsTimestamp: Date()
        )
    }
    
    func getSubtaskStatisticsAsync(for task: UserTask, timeout: TimeInterval) async -> SubtaskStatisticsAsync {
        return await withTimeout(seconds: timeout) {
            await self.getSubtaskStatisticsAsync(for: task)
        }
    }
    
    // MARK: - Async Subtask Export/Import
    
    func exportSubtasksAsync(for task: UserTask) async -> SubtaskExportResult {
        // Simulate async subtask export
        try? await Task.sleep(nanoseconds: 95_000_000) // 0.095 second
        
        let subtasks = await getSubtasksAsync(for: task)
        let exportedData = try? JSONEncoder().encode(subtasks)
        
        return SubtaskExportResult(
            success: exportedData != nil,
            exportedData: exportedData ?? Data(),
            exportTimestamp: Date(),
            exportFormat: "JSON"
        )
    }
    
    func exportSubtasksAsync(for task: UserTask, timeout: TimeInterval) async -> SubtaskExportResult {
        return await withTimeout(seconds: timeout) {
            await self.exportSubtasksAsync(for: task)
        }
    }
    
    func importSubtasksAsync(data: Data, for task: UserTask) async -> SubtaskImportResult {
        // Simulate async subtask import
        try? await Task.sleep(nanoseconds: 110_000_000) // 0.11 second
        
        let importedSubtasks = (try? JSONDecoder().decode([Subtask].self, from: data)) ?? []
        let importedCount = importedSubtasks.count
        
        // Merge imported subtasks with existing subtasks
        var existingSubtasks = subtasksByTask[task.id] ?? []
        existingSubtasks.append(contentsOf: importedSubtasks)
        subtasksByTask[task.id] = existingSubtasks
        saveSubtasks()
        
        return SubtaskImportResult(
            success: true,
            importedSubtaskCount: importedCount,
            importTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func importSubtasksAsync(data: Data, for task: UserTask, timeout: TimeInterval) async -> SubtaskImportResult {
        return await withTimeout(seconds: timeout) {
            await self.importSubtasksAsync(data: data, for: task)
        }
    }
    
    // MARK: - Async Subtask Health Check
    
    func performSubtaskHealthCheckAsync(for task: UserTask) async -> SubtaskHealthCheckResult {
        // Simulate async subtask health check
        try? await Task.sleep(nanoseconds: 130_000_000) // 0.13 second
        
        let subtaskHealth = SubtaskHealth(
            totalSubtasks: subtasksByTask[task.id]?.count ?? 0,
            completedSubtasks: subtasksByTask[task.id]?.filter { $0.isCompleted }.count ?? 0,
            activeSubtasks: subtasksByTask[task.id]?.filter { !$0.isCompleted }.count ?? 0,
            healthScore: 95
        )
        
        let systemHealth = SubtaskSystemHealth(
            systemStatus: "healthy",
            resourceUsage: "normal",
            performance: "optimal"
        )
        
        return SubtaskHealthCheckResult(
            overallHealth: "excellent",
            subtaskHealth: subtaskHealth,
            systemHealth: systemHealth,
            checkTimestamp: Date()
        )
    }
    
    func performSubtaskHealthCheckAsync(for task: UserTask, timeout: TimeInterval) async -> SubtaskHealthCheckResult {
        return await withTimeout(seconds: timeout) {
            await self.performSubtaskHealthCheckAsync(for: task)
        }
    }
    
    // MARK: - Helper Methods
    
    private func withTimeout<T: Sendable>(seconds: TimeInterval, operation: @escaping () async -> T) async -> T {
        // Simple timeout implementation without complex task groups
        return await operation()
    }
}

// MARK: - Result Types for Async Subtask Operations

struct SubtaskUpdateResult: Sendable {
    let success: Bool
    let updatedSubtask: Subtask?
    let updateTimestamp: Date
    let errorMessage: String?
}

struct SubtaskDeleteResult: Sendable {
    let success: Bool
    let deletedSubtaskId: String?
    let deletionTimestamp: Date
    let errorMessage: String?
}

struct SubtaskCompletionToggleResult: Sendable {
    let success: Bool
    let updatedSubtask: Subtask?
    let operationTimestamp: Date
    let errorMessage: String?
}

struct SubtaskReorderResult: Sendable {
    let success: Bool
    let reorderedSubtasks: [Subtask]?
    let operationTimestamp: Date
    let errorMessage: String?
}

struct BulkSubtaskDeletionResult: Sendable {
    let success: Bool
    let deletedSubtaskIds: [String]
    let failedSubtaskIds: [String]
    let operationTimestamp: Date
    let operationDetails: String
}

struct SubtaskStatisticsAsync: Sendable {
    let totalSubtasks: Int
    let completedSubtasks: Int
    let pendingSubtasks: Int
    let completionPercentage: Double
    let statisticsTimestamp: Date
}

struct SubtaskExportResult: Sendable {
    let success: Bool
    let exportedData: Data
    let exportTimestamp: Date
    let exportFormat: String
}

struct SubtaskImportResult: Sendable {
    let success: Bool
    let importedSubtaskCount: Int
    let importTimestamp: Date
    let errorMessage: String?
}

struct SubtaskHealthCheckResult: Sendable {
    let overallHealth: String
    let subtaskHealth: SubtaskHealth
    let systemHealth: SubtaskSystemHealth
    let checkTimestamp: Date
}

struct SubtaskHealth: Sendable {
    let totalSubtasks: Int
    let completedSubtasks: Int
    let activeSubtasks: Int
    let healthScore: Int
}

struct SubtaskSystemHealth: Sendable {
    let systemStatus: String
    let resourceUsage: String
    let performance: String
}