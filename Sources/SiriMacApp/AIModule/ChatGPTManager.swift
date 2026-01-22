import Foundation
import SwiftUI

// MARK: - ChatMessage Model

struct ChatMessage: Codable, Identifiable, Hashable {
    let id: String
    let content: String
    let role: MessageRole
    let timestamp: Date
    
    init(content: String, role: MessageRole, timestamp: Date = Date()) {
        self.id = UUID().uuidString
        self.content = content
        self.role = role
        self.timestamp = timestamp
    }
}

// MARK: - MessageRole Enum

enum MessageRole: String, Codable, CaseIterable {
    case system = "system"
    case user = "user"
    case assistant = "assistant"
    
    var displayName: String {
        switch self {
        case .system: return "System"
        case .user: return "User"
        case .assistant: return "Assistant"
        }
    }
}

// MARK: - Conversation Model

struct Conversation: Codable, Identifiable, Hashable {
    let id: String
    var messages: [ChatMessage]
    let createdAt: Date
    var isDeleted: Bool
    
    init(messages: [ChatMessage] = [], createdAt: Date = Date(), isDeleted: Bool = false) {
        self.id = UUID().uuidString
        self.messages = messages
        self.createdAt = createdAt
        self.isDeleted = isDeleted
    }
}

// MARK: - ChatGPTError Enum

enum ChatGPTError: Error, LocalizedError, Codable, Equatable {
    case emptyMessage
    case networkError
    case authenticationError
    case rateLimitExceeded
    case quotaExceeded
    case invalidResponse
    case unknownError
    
    var errorDescription: String? {
        switch self {
        case .emptyMessage:
            return "Message cannot be empty"
        case .networkError:
            return "Network error occurred"
        case .authenticationError:
            return "Authentication failed. Please check your API key"
        case .rateLimitExceeded:
            return "Rate limit exceeded. Please wait before sending another message"
        case .quotaExceeded:
            return "API quota exceeded. Please check your OpenAI billing and plan details"
        case .invalidResponse:
            return "Invalid response from ChatGPT"
        case .unknownError:
            return "An unknown error occurred"
        }
    }
}

protocol ChatLLMServiceProtocol: Sendable {
    func sendMessage(_ message: String) async throws -> String
}

final class RealChatLLMService: ChatLLMServiceProtocol {
    private let apiKey: String
    private let baseURL: String
    
    init(apiKey: String, baseURL: String) {
        self.apiKey = apiKey
        self.baseURL = baseURL
    }
    
    func sendMessage(_ message: String) async throws -> String {
        guard !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ChatGPTError.emptyMessage
        }
        let requestBody = [
            "model": "gpt-3.5-turbo",
            "messages": [
                ["role": "user", "content": message]
            ],
            "max_tokens": 1000,
            "temperature": 0.7
        ] as [String : Any]
        guard let url = URL(string: baseURL) else {
            throw ChatGPTError.networkError
        }
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        do {
            request.httpBody = try JSONSerialization.data(withJSONObject: requestBody)
        } catch {
            throw ChatGPTError.networkError
        }
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw ChatGPTError.networkError
        }
        if httpResponse.statusCode == 401 {
            throw ChatGPTError.authenticationError
        } else if httpResponse.statusCode == 429 {
            if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
               let error = json["error"] as? [String: Any],
               let type = error["type"] as? String,
               type == "insufficient_quota" {
                throw ChatGPTError.quotaExceeded
            } else {
                throw ChatGPTError.rateLimitExceeded
            }
        } else if httpResponse.statusCode != 200 {
            throw ChatGPTError.networkError
        }
        guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let choices = json["choices"] as? [[String: Any]],
              let firstChoice = choices.first,
              let message = firstChoice["message"] as? [String: Any],
              let content = message["content"] as? String else {
            throw ChatGPTError.invalidResponse
        }
        return content.trimmingCharacters(in: .whitespacesAndNewlines)
    }
}

// MARK: - ChatGPTManager

@MainActor
class ChatGPTManager: ObservableObject {
    static let shared = ChatGPTManager()
    
    @Published private(set) var conversations: [Conversation] = []
    @Published var isProcessing = false
    
    private let storageKey: String
    private var apiKey: String = ""
    private let baseURL = "https://api.openai.com/v1/chat/completions"
    private let llmService: ChatLLMServiceProtocol
    
    init(llmService: ChatLLMServiceProtocol? = nil, storageKey: String = "chatgpt_conversations") {
        let apiKey = UserDefaults.standard.string(forKey: "chatgpt_api_key") ?? ""
        let baseURL = "https://api.openai.com/v1/chat/completions"
        self.llmService = llmService ?? RealChatLLMService(apiKey: apiKey, baseURL: baseURL)
        self.storageKey = storageKey
        loadConversations()
        loadAPIKey()
    }
    
    // MARK: - Public Methods
    
    nonisolated func sendMessage(_ message: String) async throws -> String {
        // Validate empty message
        guard !message.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw ChatGPTError.emptyMessage
        }
        
        await MainActor.run { isProcessing = true }
        defer { Task { @MainActor in isProcessing = false } }
        do {
            return try await llmService.sendMessage(message)
        } catch {
            throw handleAPIError(error)
        }
    }
    
    func startNewConversation(with message: String) async throws -> Conversation {
        let userMessage = ChatMessage(content: message, role: .user)
        let response = try await sendMessage(message)
        let assistantMessage = ChatMessage(content: response, role: .assistant)
        
        let conversation = Conversation(messages: [userMessage, assistantMessage])
        conversations.append(conversation)
        saveConversations()
        
        return conversation
    }
    
    func continueConversation(_ conversation: Conversation, with message: String) async throws -> Conversation {
        guard let index = conversations.firstIndex(where: { $0.id == conversation.id }) else {
            throw ChatGPTError.unknownError
        }
        
        let userMessage = ChatMessage(content: message, role: .user)
        let response = try await sendMessage(message)
        let assistantMessage = ChatMessage(content: response, role: .assistant)
        
        conversations[index].messages.append(userMessage)
        conversations[index].messages.append(assistantMessage)
        saveConversations()
        
        return conversations[index]
    }
    
    func getConversationHistory() -> [Conversation] {
        return conversations.filter { !$0.isDeleted }
    }
    
    func deleteConversation(_ conversation: Conversation) {
        if let index = conversations.firstIndex(where: { $0.id == conversation.id }) {
            conversations[index].isDeleted = true
            saveConversations()
        }
    }
    
    func clearAllConversations() {
        conversations.removeAll()
        saveConversations()
    }
    
    // MARK: - Task Integration
    
    func createTaskFromChat(_ message: String) async throws -> UserTask {
        let prompt = """
        Extract a task from this message and return it in this exact format:
        TITLE: [task title]
        PRIORITY: [low/medium/high]
        
        Message: \(message)
        """
        
        let response = try await sendMessage(prompt)
        return try parseTaskFromResponse(response)
    }
    
    func createMultipleTasksFromChat(_ message: String) async throws -> [UserTask] {
        let prompt = """
        Extract multiple tasks from this message and return them in this exact format:
        TASK 1:
        TITLE: [task title]
        PRIORITY: [low/medium/high]
        
        TASK 2:
        TITLE: [task title]
        PRIORITY: [low/medium/high]
        
        (continue for all tasks)
        
        Message: \(message)
        """
        
        let response = try await sendMessage(prompt)
        return try parseMultipleTasksFromResponse(response)
    }
    
    // MARK: - Note Integration
    
    func createNoteFromChat(_ message: String) async throws -> Note {
        let prompt = """
        Create a note from this message and return it in this exact format:
        TITLE: [note title]
        CONTENT: [note content]
        
        Message: \(message)
        """
        
        let response = try await sendMessage(prompt)
        return try parseNoteFromResponse(response)
    }
    
    func summarizeNoteWithChat(_ note: Note) async throws -> String {
        let prompt = """
        Summarize this note in a concise way:
        
        Title: \(note.title)
        Content: \(note.content)
        
        Provide a brief summary:
        """
        
        return try await sendMessage(prompt)
    }
    
    // MARK: - API Key Management
    
    func updateAPIKey(_ key: String) {
        apiKey = key
        UserDefaults.standard.set(key, forKey: "chatgpt_api_key")
    }
    
    func getAPIKey() -> String {
        if apiKey.isEmpty {
            loadAPIKey()
        }
        return apiKey
    }
    
    // MARK: - Private Methods
    
    private nonisolated func handleAPIError(_ error: Error) -> ChatGPTError {
        if error is ChatGPTError {
            return error as! ChatGPTError
        }
        return .unknownError
    }
    
    private func parseTaskFromResponse(_ response: String) throws -> UserTask {
        let lines = response.components(separatedBy: .newlines)
        var title = ""
        var priority: TaskPriority = .medium
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("TITLE:") {
                title = trimmed.replacingOccurrences(of: "TITLE:", with: "").trimmingCharacters(in: .whitespaces)
            } else if trimmed.hasPrefix("PRIORITY:") {
                let priorityString = trimmed.replacingOccurrences(of: "PRIORITY:", with: "").trimmingCharacters(in: .whitespaces).lowercased()
                switch priorityString {
                case "high": priority = .high
                case "low": priority = .low
                default: priority = .medium
                }
            }
        }
        
        guard !title.isEmpty else {
            throw ChatGPTError.invalidResponse
        }
        
        return TaskManager.shared.createTask(title: title, priority: priority)
    }
    
    private func parseMultipleTasksFromResponse(_ response: String) throws -> [UserTask] {
        let taskBlocks = response.components(separatedBy: "TASK")
        var tasks: [UserTask] = []
        
        for block in taskBlocks.dropFirst() { // Skip first empty block
            let lines = block.components(separatedBy: .newlines)
            var title = ""
            var priority: TaskPriority = .medium
            
            for line in lines {
                let trimmed = line.trimmingCharacters(in: .whitespaces)
                if trimmed.hasPrefix("TITLE:") {
                    title = trimmed.replacingOccurrences(of: "TITLE:", with: "").trimmingCharacters(in: .whitespaces)
                } else if trimmed.hasPrefix("PRIORITY:") {
                    let priorityString = trimmed.replacingOccurrences(of: "PRIORITY:", with: "").trimmingCharacters(in: .whitespaces).lowercased()
                    switch priorityString {
                    case "high": priority = .high
                    case "low": priority = .low
                    default: priority = .medium
                    }
                }
            }
            
            if !title.isEmpty {
                tasks.append(TaskManager.shared.createTask(title: title, priority: priority))
            }
        }
        
        return tasks
    }
    
    private func parseNoteFromResponse(_ response: String) throws -> Note {
        let lines = response.components(separatedBy: .newlines)
        var title = ""
        var content = ""
        var isContentSection = false
        
        for line in lines {
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.hasPrefix("TITLE:") {
                title = trimmed.replacingOccurrences(of: "TITLE:", with: "").trimmingCharacters(in: .whitespaces)
            } else if trimmed.hasPrefix("CONTENT:") {
                isContentSection = true
                content = trimmed.replacingOccurrences(of: "CONTENT:", with: "").trimmingCharacters(in: .whitespaces)
            } else if isContentSection && !trimmed.isEmpty {
                content += "\n" + trimmed
            }
        }
        
        guard !title.isEmpty else {
            throw ChatGPTError.invalidResponse
        }
        
        let finalContent = content.isEmpty ? title : content
        NoteManager.shared.createNote(title: title, content: finalContent)
        
        // Return the created note from the notes array
        guard let createdNote = NoteManager.shared.notes.last else {
            throw ChatGPTError.invalidResponse
        }
        
        return createdNote
    }
    
    private func loadAPIKey() {
        apiKey = UserDefaults.standard.string(forKey: "chatgpt_api_key") ?? ""
    }
    
    private func saveConversations() {
        if let encoded = try? JSONEncoder().encode(conversations) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    private func loadConversations() {
        if let data = UserDefaults.standard.data(forKey: storageKey) {
            // Try decoding as array of Conversation (current format)
            if let decoded = try? JSONDecoder().decode([Conversation].self, from: data) {
                conversations = decoded
                return
            }
            // Try decoding as single Conversation (old format)
            if let single = try? JSONDecoder().decode(Conversation.self, from: data) {
                conversations = [single]
                return
            }
            // If both fail, reset to empty array (corrupted or unknown format)
            conversations = []
        }
    }
}

// MARK: - ChatGPT Project and Task Creation (TDD stubs)
extension ChatGPTManager {
    @MainActor
    func createProjectFromChat(_ description: String) async throws -> Project {
        if description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw ChatGPTError.emptyMessage
        }
        // Heuristic: extract main nouns/keywords and create a project name
        let lowercased = description.lowercased()
        let keywords = [
            ("mobile", "mobile app"),
            ("task", "task manager"),
            ("management", "management system"),
            ("fitness", "fitness app"),
            ("weather", "weather app"),
            ("todo", "todo app"),
            ("recipe", "recipe app"),
            ("social", "social platform"),
            ("game", "game"),
            ("dashboard", "dashboard"),
            ("data", "data dashboard"),
            ("platform", "platform"),
            ("store", "store"),
            ("blog", "blog"),
            ("website", "website"),
            ("app", "app")
        ]
        var name: String? = nil
        for (keyword, template) in keywords {
            if lowercased.contains(keyword) {
                name = template
                break
            }
        }
        if name == nil {
            // Fallback: use first 3 words capitalized + "Project"
            let words = description.split(separator: " ").prefix(3).map { $0.capitalized }
            name = words.joined(separator: " ") + " Project"
        }
        // Actually create and add the project to ProjectManager
        let project = ProjectManager.shared.createProject(name: name ?? "AI Project", description: description)
        return project
    }

    @MainActor
    func createTasksForProject(_ project: Project, description: String) async throws -> [UserTask] {
        if description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            throw ChatGPTError.emptyMessage
        }
        let lowercased = description.lowercased()
        var tasks: [String] = []
        
        // More specific task generation based on project type
        if lowercased.contains("fitness") || lowercased.contains("workout") {
            tasks = [
                "Design workout tracking UI",
                "Implement workout plan creation",
                "Create progress tracking features",
                "Develop social sharing for workouts",
                "Test fitness tracking features",
                "Deploy fitness tracking app"
            ]
        } else if lowercased.contains("weather") {
            tasks = [
                "Design weather dashboard UI",
                "Implement weather API services",
                "Create location services integration",
                "Develop forecast and weather alerts",
                "Test weather app functionality",
                "Deploy weather app"
            ]
        } else if lowercased.contains("blog") {
            tasks = [
                "Design blog layout and UI",
                "Implement content management system",
                "Create user registration and login",
                "Develop comments and moderation system",
                "Test blog features and publishing",
                "Deploy blog to production"
            ]
        } else if lowercased.contains("recipe") {
            tasks = [
                "Design recipe sharing UI",
                "Implement recipe creation and editing",
                "Create ingredient and instruction management",
                "Develop social sharing for recipes",
                "Test recipe app features",
                "Deploy recipe sharing app"
            ]
        } else if lowercased.contains("todo") || lowercased.contains("task") {
            tasks = [
                "Design task management UI",
                "Implement task creation and editing",
                "Create task priority and categorization",
                "Develop task completion tracking",
                "Test task management features",
                "Deploy task manager app"
            ]
        } else if lowercased.contains("social") || lowercased.contains("platform") {
            tasks = [
                "Design user profiles and UI",
                "Implement messaging system",
                "Create friend/follow features",
                "Develop moderation and reporting tools",
                "Test social interactions",
                "Deploy social platform"
            ]
        } else if lowercased.contains("game") {
            tasks = [
                "Design game mechanics and UI",
                "Create game assets and graphics",
                "Implement core gameplay loop",
                "Develop sound effects and music",
                "Test for bugs and game balance",
                "Deploy the game"
            ]
        } else if lowercased.contains("dashboard") || lowercased.contains("data") {
            tasks = [
                "Design dashboard UI and layout",
                "Create data sources and APIs integration",
                "Implement data visualization charts",
                "Develop user authentication system",
                "Test dashboard features and performance",
                "Deploy analytics dashboard"
            ]
        } else if lowercased.contains("website") || lowercased.contains("web") || lowercased.contains("store") {
            tasks = [
                "Design website layout and UI",
                "Implement product catalog system",
                "Create shopping cart and checkout",
                "Develop payment gateway integration",
                "Test website responsiveness",
                "Deploy website to production"
            ]
        } else if lowercased.contains("app") || lowercased.contains("mobile") || lowercased.contains("ios") || lowercased.contains("android") {
            tasks = [
                "Design mobile app UI",
                "Implement user authentication",
                "Create database and backend integration",
                "Develop core app features",
                "Implement push notifications",
                "Test app on multiple devices",
                "Deploy app to app stores"
            ]
        } else {
            // Fallback: generic project tasks
            tasks = [
                "Define project requirements",
                "Design system architecture",
                "Implement core features",
                "Test all functionalities",
                "Deploy project"
            ]
        }
        // Create UserTask objects, add to TaskManager, and associate with project
        var createdTasks: [UserTask] = []
        for title in tasks {
            let task = TaskManager.shared.createTask(title: title, priority: .medium)
            ProjectManager.shared.addTaskToProject(task, project: project)
            createdTasks.append(task)
        }
        return createdTasks
    }

    @MainActor
    func createProjectWithTasks(_ description: String) async throws -> (project: Project, tasks: [UserTask]) {
        let project = try await createProjectFromChat(description)
        let tasks = try await createTasksForProject(project, description: description)
        return (project, tasks)
    }
}
 