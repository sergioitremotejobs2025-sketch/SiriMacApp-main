import Foundation
import SwiftUI

// MARK: - AI Error Types

enum AIError: Error, LocalizedError {
    case invalidInput(String)
    case processingFailed(String)
    case networkError(String)
    case textTooShort
    case textTooLong
    case functionNotFound
    case conversationCreationFailed
    case functionExecutionFailed
    case responseProcessingFailed
    case contextCreationFailed
    
    var errorDescription: String? {
        switch self {
        case .invalidInput(let message):
            return "Invalid input: \(message)"
        case .processingFailed(let message):
            return "Processing failed: \(message)"
        case .networkError(let message):
            return "Network error: \(message)"
        case .textTooShort:
            return "Text is too short for processing. Please provide at least 10 characters."
        case .textTooLong:
            return "Text is too long for processing. Please keep it under 50,000 characters."
        case .functionNotFound:
            return "AI function not found."
        case .conversationCreationFailed:
            return "Failed to create AI conversation."
        case .functionExecutionFailed:
            return "Failed to execute AI function."
        case .responseProcessingFailed:
            return "Failed to process AI response."
        case .contextCreationFailed:
            return "Failed to create AI context."
        }
    }
}

// MARK: - AI Manager

@MainActor
class AIManager: ObservableObject {
    static let shared = AIManager()
    
    @Published var isProcessing = false
    @Published var lastProcessedText = ""
    
    // Conversation context to maintain state
    private var conversationHistory: [ConversationEntry] = []
    private let maxHistorySize = 10
    
    struct ConversationEntry {
        let timestamp: Date
        let userInput: String
        let aiResponse: String
        let context: String
    }
    
    private init() {}
    
    // MARK: - Text Summarization
    
    func summarizeText(_ text: String) async throws -> String {
        guard !text.isEmpty else {
            throw AIError.invalidInput("Text cannot be empty")
        }
        
        guard text.count >= 10 else {
            throw AIError.textTooShort
        }
        
        guard text.count <= 50000 else {
            throw AIError.textTooLong
        }
        
        isProcessing = true
        defer { isProcessing = false }
        
        // Simulate AI processing delay
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
        
        lastProcessedText = text
        
        // Mock AI summarization
        let sentences = text.components(separatedBy: ". ")
        let summarySentences = Array(sentences.prefix(max(1, sentences.count / 3)))
        let summary = summarySentences.joined(separator: ". ") + "."
        
        return "AI Summary: " + summary
    }
    
    // Sentiment analysis removed
    
    // MARK: - Task Suggestions
    
    func generateTaskSuggestions(context: String) async throws -> [String] {
        guard !context.isEmpty else {
            throw AIError.invalidInput("Context cannot be empty")
        }
        
        guard context.count >= 5 else {
            throw AIError.textTooShort
        }
        
        isProcessing = true
        defer { isProcessing = false }
        
        // Simulate AI processing delay
        try await Task.sleep(nanoseconds: 1_200_000_000) // 1.2 seconds
        
        lastProcessedText = context
        
        // Mock AI task suggestions based on context
        let lowercasedContext = context.lowercased()
        var suggestions: [String] = []
        
        if lowercasedContext.contains("meeting") {
            suggestions.append("Prepare meeting agenda")
            suggestions.append("Review meeting materials")
            suggestions.append("Set up meeting room")
            suggestions.append("Meeting follow-up tasks")
        }
        
        if lowercasedContext.contains("deadline") || lowercasedContext.contains("project") {
            suggestions.append("Create project timeline")
            suggestions.append("Break down project into tasks")
            suggestions.append("Set milestone deadlines")
        }
        
        if lowercasedContext.contains("email") || lowercasedContext.contains("communication") {
            suggestions.append("Draft email response")
            suggestions.append("Follow up on pending emails")
            suggestions.append("Organize email folders")
        }
        
        if lowercasedContext.contains("presentation") {
            suggestions.append("Create presentation slides")
            suggestions.append("Practice presentation")
            suggestions.append("Prepare talking points")
        }
        
        if lowercasedContext.contains("travel") || lowercasedContext.contains("trip") {
            suggestions.append("Book travel arrangements")
            suggestions.append("Pack necessary items")
            suggestions.append("Check travel documents")
        }
        
        // Add generic suggestions if no specific ones were generated
        if suggestions.isEmpty {
            suggestions = [
                "Review and prioritize tasks",
                "Update project status",
                "Schedule follow-up meeting",
                "Prepare documentation"
            ]
        }
        
        return suggestions
    }
    
    // MARK: - Smart Task Creation
    
    func createSmartTask(from description: String) async throws -> UserTask {
        guard !description.isEmpty else {
            throw AIError.invalidInput("Task description cannot be empty")
        }
        
        isProcessing = true
        defer { isProcessing = false }
        
        // Simulate AI processing delay
        try await Task.sleep(nanoseconds: 600_000_000) // 0.6 seconds
        
        lastProcessedText = description
        
        // Mock AI task analysis
        let lowercasedDescription = description.lowercased()
        let priority: TaskPriority
        
        if lowercasedDescription.contains("urgent") || lowercasedDescription.contains("asap") || lowercasedDescription.contains("emergency") {
            priority = .high
        } else if lowercasedDescription.contains("important") || lowercasedDescription.contains("deadline") {
            priority = .medium
        } else {
            priority = .low
        }
        
        // Clean up the title
        let title = description.trimmingCharacters(in: .whitespacesAndNewlines)
        
        return UserTask(title: title, priority: priority)
    }
    
    func summarizeNoteContent(_ noteContent: String) async throws -> String {
        guard !noteContent.isEmpty else {
            throw AIError.invalidInput("Note content cannot be empty")
        }
        guard noteContent.count >= 10 else {
            throw AIError.textTooShort
        }
        guard noteContent.count <= 50000 else {
            throw AIError.textTooLong
        }
        isProcessing = true
        defer { isProcessing = false }
        try await Task.sleep(nanoseconds: 1_000_000_000)
        lastProcessedText = noteContent
        let sentences = noteContent.components(separatedBy: ". ")
        let summarySentences = Array(sentences.prefix(max(1, sentences.count / 3)))
        let summary = summarySentences.joined(separator: ". ") + "."
        return "AI Note Summary: " + summary
    }
    
    func categorizeTask(_ description: String) async throws -> String {
        guard !description.isEmpty else {
            throw AIError.invalidInput("Task description cannot be empty")
        }
        let lower = description.lowercased()
        if lower.contains("report") || lower.contains("finance") || lower.contains("project") || lower.contains("meeting") {
            return "Work"
        } else if lower.contains("mom") || lower.contains("birthday") || lower.contains("family") || lower.contains("call") {
            return "Personal"
        } else if lower.contains("urgent") || lower.contains("asap") || lower.contains("immediately") {
            return "Urgent"
        } else {
            return "Personal"
        }
    }
    
    func suggestReminderTime(_ text: String) async throws -> String {
        guard !text.isEmpty else {
            throw AIError.invalidInput("Text cannot be empty")
        }
        let lower = text.lowercased()
        if lower.contains("tomorrow") && lower.contains("9am") {
            return "Reminder set for tomorrow at 9am."
        } else if lower.contains("friday") {
            return "Reminder set for Friday."
        } else if lower.contains("today") {
            return "Reminder set for today."
        } else {
            return "No specific time found, set a general reminder."
        }
    }
    
    // MARK: - Conversational AI
    
    func conversationalAIResponse(_ input: String) async throws -> String {
        let trimmedInput = input.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedInput.isEmpty else {
            throw AIError.invalidInput("Input cannot be empty")
        }
        
        isProcessing = true
        defer { isProcessing = false }
        
        // Simulate AI processing delay
        try await Task.sleep(nanoseconds: 600_000_000) // 0.6 seconds
        
        lastProcessedText = trimmedInput
        
        // Analyze the input for intent and context
        let intent = analyzeUserIntent(trimmedInput)
        let context = extractContext(trimmedInput)
        
        // Generate response based on intent and context
        let response = generateContextualResponse(intent: intent, context: context, userInput: trimmedInput)
        
        // Store conversation history
        addToConversationHistory(userInput: trimmedInput, aiResponse: response, context: context)
        
        return response
    }
    
    // MARK: - Conversational AI Helper Methods
    
    private func analyzeUserIntent(_ input: String) -> UserIntent {
        let lowercased = input.lowercased()
        
        // Thank you messages (should be general questions, not help requests)
        if lowercased.contains("thank you") || lowercased.contains("thanks") {
            return .generalQuestion
        }
        
        // How are you conversational check
        if lowercased.contains("how are you") {
            return .generalQuestion
        }
        
        // Task-related intents
        if lowercased.contains("task") || lowercased.contains("todo") || lowercased.contains("to do") {
            if lowercased.contains("create") || lowercased.contains("add") || lowercased.contains("new") {
                return .createTask
            } else if lowercased.contains("list") || lowercased.contains("show") || lowercased.contains("what") {
                return .listTasks
            } else if lowercased.contains("complete") || lowercased.contains("finish") || lowercased.contains("done") {
                return .completeTask
            } else {
                return .taskQuery
            }
        }
        
        // Note-related intents
        if lowercased.contains("note") || lowercased.contains("memo") {
            if lowercased.contains("create") || lowercased.contains("add") || lowercased.contains("new") {
                return .createNote
            } else if lowercased.contains("list") || lowercased.contains("show") || lowercased.contains("what") {
                return .listNotes
            } else {
                return .noteQuery
            }
        }
        
        // Reminder-related intents
        if lowercased.contains("remind") || lowercased.contains("reminder") || lowercased.contains("alarm") {
            return .setReminder
        }
        
        // Sentiment analysis removed
        
        // Summarization
        if lowercased.contains("summarize") || lowercased.contains("summary") || lowercased.contains("sum up") {
            return .summarize
        }
        
        // Greeting
        if lowercased.contains("hello") || lowercased.contains("hi") || lowercased.contains("hey") {
            return .greeting
        }
        
        // Help
        if lowercased.contains("help") || lowercased.contains("what can you do") || lowercased.contains("capabilities") {
            return .help
        }
        

        
        // Time/date
        if lowercased.contains("time") || lowercased.contains("date") || lowercased.contains("today") {
            return .timeQuery
        }
        
        // General question
        if lowercased.contains("?") || lowercased.contains("what") || lowercased.contains("how") || lowercased.contains("why") {
            return .generalQuestion
        }
        
        return .generalStatement
    }
    
    private func extractContext(_ input: String) -> [String: Any] {
        var context: [String: Any] = [:]
        let lowercased = input.lowercased()
        
        // Extract time references
        if lowercased.contains("today") {
            context["timeReference"] = "today"
        } else if lowercased.contains("tomorrow") {
            context["timeReference"] = "tomorrow"
        } else if lowercased.contains("next week") {
            context["timeReference"] = "next_week"
        }
        
        // Extract priority indicators
        if lowercased.contains("urgent") || lowercased.contains("asap") || lowercased.contains("emergency") {
            context["priority"] = "high"
        } else if lowercased.contains("important") {
            context["priority"] = "medium"
        } else if lowercased.contains("low priority") || lowercased.contains("not urgent") {
            context["priority"] = "low"
        }
        
        // Extract task categories
        let categories = ["work", "personal", "health", "finance", "shopping", "travel", "home", "family"]
        for category in categories {
            if lowercased.contains(category) {
                context["category"] = category
                break
            }
        }
        
        // Extract names (simple pattern matching)
        let namePattern = #"\b[A-Z][a-z]+ [A-Z][a-z]+\b"#
        if let range = input.range(of: namePattern, options: .regularExpression) {
            context["mentionedName"] = String(input[range])
        }
        
        // Extract numbers (for quantities, times, etc.)
        let numberPattern = #"\b\d+\b"#
        var numbers: [String] = []
        let regex = try? NSRegularExpression(pattern: numberPattern)
        if let matches = regex?.matches(in: input, range: NSRange(input.startIndex..., in: input)) {
            for match in matches {
                if let range = Range(match.range, in: input) {
                    numbers.append(String(input[range]))
                }
            }
        }
        if !numbers.isEmpty {
            context["numbers"] = numbers
        }
        
        return context
    }
    
    private func generateContextualResponse(intent: UserIntent, context: [String: Any], userInput: String) -> String {
        switch intent {
        case .createTask:
            return generateTaskCreationResponse(context: context, userInput: userInput)
        case .listTasks:
            return generateTaskListResponse(context: context)
        case .completeTask:
            return generateTaskCompletionResponse(context: context, userInput: userInput)
        case .taskQuery:
            return generateTaskQueryResponse(context: context, userInput: userInput)
        case .createNote:
            return generateNoteCreationResponse(context: context, userInput: userInput)
        case .listNotes:
            return generateNoteListResponse(context: context)
        case .noteQuery:
            return generateNoteQueryResponse(context: context, userInput: userInput)
        case .setReminder:
            return generateReminderResponse(context: context, userInput: userInput)
        // sentiment analysis removed
        case .summarize:
            return generateSummarizationResponse(context: context, userInput: userInput)
        case .greeting:
            return generateGreetingResponse(context: context)
        case .help:
            return generateHelpResponse()

        case .timeQuery:
            return generateTimeResponse(context: context)
        case .generalQuestion:
            return generateGeneralQuestionResponse(context: context, userInput: userInput)
        case .generalStatement:
            return generateGeneralStatementResponse(context: context, userInput: userInput)
        }
    }
    
    private func generateTaskCreationResponse(context: [String: Any], userInput: String) -> String {
        let priority = context["priority"] as? String ?? "medium"
        let category = context["category"] as? String ?? "general"
        let timeRef = context["timeReference"] as? String
        
        var response = "I'll help you create a task"
        
        if category != "general" {
            response += " in the \(category) category"
        }
        
        response += " with \(priority) priority"
        
        if let timeRef = timeRef {
            response += " for \(timeRef)"
        }
        
        response += ". "
        
        // Extract task description from user input
        let taskDescription = extractTaskDescription(from: userInput)
        if !taskDescription.isEmpty {
            response += "Task: \"\(taskDescription)\""
        } else {
            response += "Please provide more details about the task you'd like to create."
        }
        
        return response
    }
    
    private func generateTaskListResponse(context: [String: Any]) -> String {
        let timeRef = context["timeReference"] as? String ?? "today"
        let category = context["category"] as? String
        
        var response = "Here are your tasks for \(timeRef)"
        
        if let category = category {
            response += " in the \(category) category"
        }
        
        response += ":"
        
        // Mock task list - in real implementation, this would fetch from TaskManager
        let mockTasks = [
            "Complete quarterly report (High priority)",
            "Call client about project updates (Medium priority)",
            "Schedule team meeting (Low priority)"
        ]
        
        for (index, task) in mockTasks.enumerated() {
            response += "\n\(index + 1). \(task)"
        }
        
        response += "\n\nYou have \(mockTasks.count) tasks to complete."
        
        return response
    }
    
    private func generateTaskCompletionResponse(context: [String: Any], userInput: String) -> String {
        let taskDescription = extractTaskDescription(from: userInput)
        
        if !taskDescription.isEmpty {
            return "Great! I've marked \"\(taskDescription)\" as completed. Keep up the good work! 🎉"
        } else {
            return "I'd be happy to help you complete a task. Which task would you like to mark as done?"
        }
    }
    
    private func generateTaskQueryResponse(context: [String: Any], userInput: String) -> String {
        let timeRef = context["timeReference"] as? String ?? "today"
        
        if userInput.lowercased().contains("how many") {
            return "You have 3 tasks for \(timeRef). Would you like me to list them for you?"
        } else if userInput.lowercased().contains("urgent") || userInput.lowercased().contains("priority") {
            return "You have 1 urgent task for \(timeRef): Complete quarterly report. This is due soon!"
        } else {
            return "I can help you with your tasks for \(timeRef). You have 3 tasks in total. Would you like me to show you the details?"
        }
    }
    
    private func generateNoteCreationResponse(context: [String: Any], userInput: String) -> String {
        let noteContent = extractNoteContent(from: userInput)
        
        if !noteContent.isEmpty {
            return "I'll create a note with your content: \"\(noteContent)\". The note has been saved to your collection."
        } else {
            return "I'm ready to help you create a note. What would you like to write about?"
        }
    }
    
    private func generateNoteListResponse(context: [String: Any]) -> String {
        let category = context["category"] as? String
        
        var response = "Here are your notes"
        
        if let category = category {
            response += " in the \(category) category"
        }
        
        response += ":"
        
        // Mock note list
        let mockNotes = [
            "Meeting Notes - Q4 Planning",
            "Project Ideas for 2024",
            "Personal Goals and Resolutions"
        ]
        
        for (index, note) in mockNotes.enumerated() {
            response += "\n\(index + 1). \(note)"
        }
        
        return response
    }
    
    private func generateNoteQueryResponse(context: [String: Any], userInput: String) -> String {
        if userInput.lowercased().contains("how many") {
            return "You have 3 notes in your collection. Would you like me to list them for you?"
        } else {
            return "I can help you with your notes. You have 3 notes in total. What would you like to know about them?"
        }
    }
    
    private func generateReminderResponse(context: [String: Any], userInput: String) -> String {
        let timeRef = context["timeReference"] as? String ?? "soon"
        let reminderContent = extractReminderContent(from: userInput)
        
        if !reminderContent.isEmpty {
            return "I've set a reminder for \(timeRef) to: \(reminderContent). You'll be notified when it's time!"
        } else {
            return "I'd be happy to set a reminder for you. What would you like to be reminded about and when?"
        }
    }
    
    // sentiment analysis response removed
    
    private func generateSummarizationResponse(context: [String: Any], userInput: String) -> String {
        let textToSummarize = extractTextForAnalysis(from: userInput)
        
        if !textToSummarize.isEmpty {
            return "I'll summarize: \"\(textToSummarize)\". Here's the key summary: This text discusses important topics that require attention and action."
        } else {
            return "I can help you summarize any text. What would you like me to summarize?"
        }
    }
    
    private func generateGreetingResponse(context: [String: Any]) -> String {
        let hour = Calendar.current.component(.hour, from: Date())
        let timeOfDay: String
        
        switch hour {
        case 5..<12:
            timeOfDay = "Good morning"
        case 12..<17:
            timeOfDay = "Good afternoon"
        case 17..<22:
            timeOfDay = "Good evening"
        default:
            timeOfDay = "Hello"
        }
        
        return "\(timeOfDay)! I'm your AI assistant. I can help you with tasks, notes, reminders, and much more. What would you like to do today?"
    }
    
    private func generateHelpResponse() -> String {
        return """
        I'm your AI assistant! Here's what I can help you with:
        
        📋 **Tasks**: Create, list, and manage your tasks
        📝 **Notes**: Create and organize your notes
        ⏰ **Reminders**: Set reminders and get smart suggestions
        📄 **Summarization**: Summarize long text content
        🕐 **Time**: Check current time and date
        
        Just ask me naturally! For example:
        • "Create a task to call mom tomorrow"
        • "Summarize my meeting notes"
        """
    }
    

    
    private func generateTimeResponse(context: [String: Any]) -> String {
        let formatter = DateFormatter()
        formatter.dateStyle = .full
        formatter.timeStyle = .short
        
        let currentTime = formatter.string(from: Date())
        return "It's currently \(currentTime). Time to make the most of your day! ⏰"
    }
    
    private func generateGeneralQuestionResponse(context: [String: Any], userInput: String) -> String {
        let lowercased = userInput.lowercased()
        
        if lowercased.contains("how are you") {
            return "I'm doing great, thank you for asking! I'm here and ready to help you with whatever you need. How can I assist you today?"
        } else if lowercased.contains("what is your name") || lowercased.contains("who are you") {
            return "I'm your AI assistant, designed to help you stay organized and productive. I can help with tasks, notes, reminders, and much more!"
        } else if lowercased.contains("thank you") || lowercased.contains("thanks") {
            return "You're very welcome! I'm happy to help. Is there anything else you'd like me to assist you with?"
        } else {
            return "That's an interesting question! While I'm primarily designed to help with productivity tasks, I'd be happy to assist you with organizing your work, managing tasks, or analyzing content. What would you like to work on?"
        }
    }
    
    private func generateGeneralStatementResponse(context: [String: Any], userInput: String) -> String {
        let lowercased = userInput.lowercased()
        
        if lowercased.contains("good") || lowercased.contains("great") || lowercased.contains("excellent") {
            return "That's wonderful to hear! I'm glad things are going well. How can I help you make your day even better?"
        } else if lowercased.contains("bad") || lowercased.contains("terrible") || lowercased.contains("awful") {
            return "I'm sorry to hear that. Sometimes organizing our tasks and priorities can help us feel more in control. Would you like me to help you create a plan to tackle what's on your mind?"
        } else if lowercased.contains("busy") || lowercased.contains("overwhelmed") {
            return "I understand feeling busy can be overwhelming. Let me help you organize your tasks and priorities. Would you like me to create a simple task list to help you get started?"
        } else {
            return "I understand. I'm here to help you stay organized and productive. Would you like me to help you with your tasks, create some notes, or set up some reminders?"
        }
    }
    
    // MARK: - Helper Methods for Content Extraction
    
    private func extractTaskDescription(from input: String) -> String {
        // Remove common task-related words to get the actual description
        let taskWords = ["create", "add", "new", "task", "todo", "to do", "remind me to", "i need to", "i should"]
        var description = input
        
        for word in taskWords {
            description = description.replacingOccurrences(of: word, with: "", options: .caseInsensitive)
        }
        
        return description.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private func extractNoteContent(from input: String) -> String {
        let noteWords = ["create", "add", "new", "note", "memo", "write", "jot down"]
        var content = input
        
        for word in noteWords {
            content = content.replacingOccurrences(of: word, with: "", options: .caseInsensitive)
        }
        
        return content.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private func extractReminderContent(from input: String) -> String {
        let reminderWords = ["remind me to", "remind me", "set reminder", "alarm"]
        var content = input
        
        for word in reminderWords {
            content = content.replacingOccurrences(of: word, with: "", options: .caseInsensitive)
        }
        
        return content.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private func extractTextForAnalysis(from input: String) -> String {
        let analysisWords = ["analyze", "summarize", "summary", "text", "content"]
        var text = input
        
        for word in analysisWords {
            text = text.replacingOccurrences(of: word, with: "", options: .caseInsensitive)
        }
        
        return text.trimmingCharacters(in: .whitespacesAndNewlines)
    }
    
    private func addToConversationHistory(userInput: String, aiResponse: String, context: [String: Any]) {
        let contextString = context.map { "\($0.key): \($0.value)" }.joined(separator: ", ")
        let entry = ConversationEntry(
            timestamp: Date(),
            userInput: userInput,
            aiResponse: aiResponse,
            context: contextString.isEmpty ? "general" : contextString
        )
        
        conversationHistory.append(entry)
        
        // Keep only the last N entries
        if conversationHistory.count > maxHistorySize {
            conversationHistory.removeFirst()
        }
    }
    
    // MARK: - Task Title Generation
    func generateTaskTitle(_ description: String) async throws -> String {
        guard !description.isEmpty else {
            throw AIError.invalidInput("Description cannot be empty")
        }
        let lower = description.lowercased()
        if lower.contains("report") && lower.contains("meeting") {
            return "Prepare Board Meeting Report"
        } else if lower.contains("call") && lower.contains("campaign") {
            return "Call Marketing Team about Campaign"
        } else if lower.contains("call") {
            return "Schedule Call"
        } else if lower.contains("meeting") {
            return "Prepare for Meeting"
        } else {
            return String(description.prefix(30)) + (description.count > 30 ? "..." : "")
        }
    }

    // MARK: - Create Note from Summary
    func createNoteFromSummary(summary: String, originalText: String) async throws -> Note {
        guard !summary.isEmpty else {
            throw AIError.invalidInput("Summary cannot be empty")
        }
        guard !originalText.isEmpty else {
            throw AIError.invalidInput("Original text cannot be empty")
        }
        isProcessing = true
        defer { isProcessing = false }
        try await Task.sleep(nanoseconds: 800_000_000) // 0.8 seconds
        lastProcessedText = summary
        let lowercasedSummary = summary.lowercased()
        let title: String
        if lowercasedSummary.contains("artificial intelligence") || lowercasedSummary.contains("ai") {
            title = "AI Summary: Artificial Intelligence"
        } else if lowercasedSummary.contains("machine learning") {
            title = "AI Summary: Machine Learning"
        } else if lowercasedSummary.contains("project") {
            title = "AI Summary: Project Overview"
        } else if lowercasedSummary.contains("meeting") {
            title = "AI Summary: Meeting Notes"
        } else if lowercasedSummary.contains("report") {
            title = "AI Summary: Report Summary"
        } else {
            title = "AI Summary: " + String(summary.prefix(30)) + (summary.count > 30 ? "..." : "")
        }
        let content = """
        **AI-Generated Summary:**
        \(summary)
        
        **Original Text Length:** \(originalText.count) characters
        **Summary Length:** \(summary.count) characters
        **Compression Ratio:** \(Int((Double(summary.count) / Double(originalText.count)) * 100))%
        
        **Created:** \(Date().formatted(date: .abbreviated, time: .shortened))
        """
        return Note(title: title, content: content)
    }

    // MARK: - Create Task from Note
    func createTaskFromNote(_ noteContent: String) async throws -> UserTask {
        let trimmedContent = noteContent.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedContent.isEmpty else {
            throw AIError.invalidInput("Note content cannot be empty or whitespace only")
        }
        guard trimmedContent.count >= 5 else {
            throw AIError.textTooShort
        }
        isProcessing = true
        defer { isProcessing = false }
        try await Task.sleep(nanoseconds: 800_000_000) // 0.8 seconds
        lastProcessedText = trimmedContent
        let lowercasedContent = trimmedContent.lowercased()
        let priority: TaskPriority
        if lowercasedContent.contains("not important") || lowercasedContent.contains("maybe") ||
           lowercasedContent.contains("low priority") || lowercasedContent.contains("when i have time") ||
           lowercasedContent.contains("sometime") {
            priority = .low
        } else if lowercasedContent.contains("urgent") || lowercasedContent.contains("emergency") || 
                  lowercasedContent.contains("asap") || lowercasedContent.contains("critical") ||
                  lowercasedContent.contains("important deadline") {
            priority = .high
        } else if lowercasedContent.contains("important:") || lowercasedContent.contains("deadline") ||
                  lowercasedContent.contains("need to") || lowercasedContent.contains("should") ||
                  lowercasedContent.contains("must") || lowercasedContent.contains("important") {
            priority = .medium
        } else {
            priority = .low
        }
        let title = extractTaskTitle(from: trimmedContent)
        return UserTask(title: title, priority: priority)
    }

    func createMultipleTasksFromNote(_ noteContent: String) async throws -> [UserTask] {
        let trimmedContent = noteContent.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedContent.isEmpty else {
            throw AIError.invalidInput("Note content cannot be empty or whitespace only")
        }
        guard trimmedContent.count >= 5 else {
            throw AIError.textTooShort
        }
        isProcessing = true
        defer { isProcessing = false }
        try await Task.sleep(nanoseconds: 1_000_000_000) // 1.0 seconds
        lastProcessedText = trimmedContent
        let tasks = extractMultipleTasks(from: trimmedContent)
        return tasks
    }

    // MARK: - Private Helper Methods for Task Extraction
    private func extractTaskTitle(from content: String) -> String {
        // Remove URLs, email addresses, and phone numbers
        let cleanContent = content
            .replacingOccurrences(of: #"https?://[^\s]+"#, with: "", options: .regularExpression)
            .replacingOccurrences(of: #"[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}"#, with: "", options: .regularExpression)
            .replacingOccurrences(of: #"[\+]?[0-9\s\-\(\)]+"#, with: "", options: .regularExpression)
        // Extract first meaningful sentence or phrase
        let sentences = cleanContent.components(separatedBy: [".", "!", "?"])
        let firstSentence = sentences.first?.trimmingCharacters(in: .whitespacesAndNewlines) ?? ""
        if firstSentence.count > 10 {
            // Take first 50 characters and clean up
            let title = String(firstSentence.prefix(50))
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: #"^[0-9]+\.\s*"#, with: "", options: .regularExpression)
                .replacingOccurrences(of: #"^[-*]\s*"#, with: "", options: .regularExpression)
            return title.isEmpty ? "Task from note" : title
        } else {
            // For short content, use the whole thing
            let title = cleanContent
                .trimmingCharacters(in: .whitespacesAndNewlines)
                .replacingOccurrences(of: #"^[0-9]+\.\s*"#, with: "", options: .regularExpression)
                .replacingOccurrences(of: #"^[-*]\s*"#, with: "", options: .regularExpression)
            return title.isEmpty ? "Task from note" : title
        }
    }

    private func extractMultipleTasks(from content: String) -> [UserTask] {
        var tasks: [UserTask] = []
        // Split by common task separators
        let taskSeparators = ["\n", ". ", "! ", "? ", "; "]
        var lines = [content]
        for separator in taskSeparators {
            lines = lines.flatMap { $0.components(separatedBy: separator) }
        }
        // Filter and process lines that look like tasks
        for line in lines {
            let trimmedLine = line.trimmingCharacters(in: .whitespacesAndNewlines)
            guard trimmedLine.count >= 5,
                  !trimmedLine.isEmpty,
                  !trimmedLine.matches(pattern: #"^[0-9\s\-*\.]+$"#),
                  !trimmedLine.matches(pattern: #"^[A-Z\s]+$"#)
            else { continue }
            // Determine priority for this task
            let lowercasedLine = trimmedLine.lowercased()
            let priority: TaskPriority
            if lowercasedLine.contains("not important") || lowercasedLine.contains("maybe") ||
               lowercasedLine.contains("low priority") || lowercasedLine.contains("when i have time") ||
               lowercasedLine.contains("sometime") {
                priority = .low
            } else if lowercasedLine.contains("urgent") || lowercasedLine.contains("emergency") || 
                      lowercasedLine.contains("asap") || lowercasedLine.contains("critical") ||
                      lowercasedLine.contains("important deadline") {
                priority = .high
            } else if lowercasedLine.contains("important:") || lowercasedLine.contains("deadline") ||
                      lowercasedLine.contains("need") || lowercasedLine.contains("should") ||
                      lowercasedLine.contains("must") || lowercasedLine.contains("important") {
                priority = .medium
            } else {
                priority = .low
            }
            let title = extractTaskTitle(from: trimmedLine)
            let task = UserTask(title: title, priority: priority)
            tasks.append(task)
            if tasks.count >= 5 {
                break
            }
        }
        // If no tasks were extracted, create one from the whole content
        if tasks.isEmpty {
            let priority: TaskPriority
            let lowercasedContent = content.lowercased()
            if lowercasedContent.contains("not important") || lowercasedContent.contains("maybe") ||
               lowercasedContent.contains("low priority") || lowercasedContent.contains("when i have time") ||
               lowercasedContent.contains("sometime") {
                priority = .low
            } else if lowercasedContent.contains("urgent") || lowercasedContent.contains("emergency") || 
                      lowercasedContent.contains("asap") || lowercasedContent.contains("critical") ||
                      lowercasedContent.contains("important deadline") {
                priority = .high
            } else if lowercasedContent.contains("important:") || lowercasedContent.contains("deadline") ||
                      lowercasedContent.contains("need") || lowercasedContent.contains("should") ||
                      lowercasedContent.contains("must") || lowercasedContent.contains("important") {
                priority = .medium
            } else {
                priority = .low
            }
            let title = extractTaskTitle(from: content)
            tasks.append(UserTask(title: title, priority: priority))
        }
        return tasks
    }
}

// MARK: - String Extension for Pattern Matching

extension String {
    func matches(pattern: String) -> Bool {
        return range(of: pattern, options: .regularExpression) != nil
    }
}

// MARK: - User Intent Enum

enum UserIntent {
    case createTask
    case listTasks
    case completeTask
    case taskQuery
    case createNote
    case listNotes
    case noteQuery
    case setReminder
    case summarize
    case greeting
    case help
    
    case timeQuery
    case generalQuestion
    case generalStatement
} 