# SiriMacApp - Comprehensive API Documentation

## Table of Contents

1. [Architecture Overview](#architecture-overview)
2. [Core Managers](#core-managers)
3. [AI & Language Processing](#ai--language-processing)
4. [Accessibility & Input Management](#accessibility--input-management)
5. [UI Components](#ui-components)
6. [Data Models](#data-models)
7. [Protocols & Interfaces](#protocols--interfaces)
8. [Configuration & Settings](#configuration--settings)
9. [App Intents & Siri Integration](#app-intents--siri-integration)
10. [Usage Examples](#usage-examples)

## Architecture Overview

SiriMacApp is a comprehensive macOS application that provides AI-powered task management, text processing, and global accessibility features. The app follows MVVM architecture with SwiftUI for the UI layer and ObservableObject managers for business logic.

### Key Features
- Task and project management
- AI text summarization
- ChatGPT integration
- Global hotkey support
- Accessibility features
- File attachment management
- Weather integration
- Note-taking capabilities

## Core Managers

### TaskManager

A singleton manager for handling all task-related operations.

```swift
@MainActor
class TaskManager: ObservableObject {
    static let shared = TaskManager()
    @Published var tasks: [UserTask] = []
}
```

#### Public Methods

```swift
// Create a new task
func createTask(title: String, priority: TaskPriority) -> UserTask

// Toggle completion status
func toggleTaskCompletion(_ task: UserTask)

// Complete a task by ID
func completeTask(id: String) -> UserTask?

// Delete tasks at given offsets
func deleteTasks(at offsets: IndexSet)

// Delete a specific task
func deleteTask(_ task: UserTask)

// Persist tasks to storage
func saveTasks()
```

#### Usage Example

```swift
let taskManager = TaskManager.shared
let newTask = taskManager.createTask(title: "Complete documentation", priority: .high)
taskManager.toggleTaskCompletion(newTask)
```

### ProjectManager

Manages project creation, organization, and task relationships.

```swift
@MainActor
class ProjectManager: ObservableObject {
    static let shared = ProjectManager()
    @Published var projects: [Project] = []
}
```

#### Public Methods

```swift
// Create a new project
func createProject(name: String, description: String) -> Project

// Archive/unarchive projects
func archiveProject(_ project: Project)
func unarchiveProject(_ project: Project)

// Get project collections
func getActiveProjects() -> [Project]
func getArchivedProjects() -> [Project]

// Task-project relationships
func addTaskToProject(_ task: UserTask, project: Project)
func removeTaskFromProject(_ task: UserTask, project: Project)
func getTasksForProject(_ project: Project) -> [UserTask]
func getProjectForTask(_ task: UserTask) -> Project?

// Project statistics
func getProjectStatistics(_ project: Project) -> ProjectStatistics

// Project management
func updateProject(_ project: Project, name: String, description: String)
func deleteProject(_ project: Project)
```

#### Usage Example

```swift
let projectManager = ProjectManager.shared
let project = projectManager.createProject(name: "iOS App", description: "New mobile app project")
projectManager.addTaskToProject(task, project: project)
let stats = projectManager.getProjectStatistics(project)
```

### NoteManager

Handles note creation, storage, and search functionality.

```swift
@MainActor
class NoteManager: ObservableObject {
    static let shared = NoteManager()
    @Published var notes: [Note] = []
}
```

#### Public Methods

```swift
// Create a new note
func createNote(title: String, content: String)

// Search notes
func searchNotes(query: String) -> [Note]

// Delete notes
func deleteNotes(at offsets: IndexSet)

// Async operations
func getNoteById(_ id: String) async -> Note?
func updateNote(id: String, title: String, content: String) async -> Bool
```

#### Usage Example

```swift
let noteManager = NoteManager.shared
noteManager.createNote(title: "Meeting Notes", content: "Discussion points...")
let searchResults = noteManager.searchNotes(query: "meeting")
```

### WeatherManager

Provides weather data integration.

```swift
@MainActor
class WeatherManager: ObservableObject {
    static let shared = WeatherManager()
    @Published var currentWeather: Weather?
}
```

#### Public Methods

```swift
// Get weather for location
func getWeather(for location: String) async throws -> Weather
```

#### Usage Example

```swift
let weatherManager = WeatherManager.shared
do {
    let weather = try await weatherManager.getWeather(for: "San Francisco")
    print("Temperature: \(weather.temperature)°F")
} catch {
    print("Failed to get weather: \(error)")
}
```

### FileAttachmentManager

Manages file attachments for tasks.

```swift
@MainActor
class FileAttachmentManager: ObservableObject {
    static let shared = FileAttachmentManager()
    @Published private(set) var attachmentsByTask: [String: [FileAttachment]] = [:]
}
```

#### Public Methods

```swift
// Add file to task
@discardableResult
func addFileToTask(fileName: String, filePath: String, fileSize: Int, task: UserTask) -> FileAttachment

// Remove file from task
func removeFileFromTask(_ attachment: FileAttachment, task: UserTask)

// Get attachments
func getAttachmentsForTask(_ task: UserTask) -> [FileAttachment]

// Statistics
func getTaskFileStatistics(_ task: UserTask) -> FileAttachmentStatistics
func getStatistics() -> FileAttachmentStatistics

// Cleanup
func clearAllAttachments()
func removeAllAttachments(for task: UserTask)
```

### SubtaskManager

Handles subtask creation and management for tasks.

```swift
@MainActor
class SubtaskManager: ObservableObject {
    static let shared = SubtaskManager()
    @Published private(set) var subtasksByTask: [String: [Subtask]] = [:]
}
```

#### Public Methods

```swift
// Create subtasks
func createSubtask(title: String, priority: TaskPriority, for task: UserTask) -> Subtask
func createSubtaskWithValidation(title: String, priority: TaskPriority, for task: UserTask) throws -> Subtask

// Manage subtasks
func getSubtasks(for task: UserTask) -> [Subtask]
func toggleSubtaskCompletion(_ subtask: Subtask, for task: UserTask)
func deleteSubtask(_ subtask: Subtask, from task: UserTask)
func updateSubtask(_ subtask: Subtask, title: String, priority: TaskPriority, for task: UserTask)

// Statistics and organization
func getSubtaskStatistics(for task: UserTask) -> SubtaskStatistics
func reorderSubtasks(for task: UserTask, from sourceIndex: Int, to destinationIndex: Int)

// Cleanup
func clearAllSubtasks()
func removeSubtasksForTask(_ task: UserTask)
```

## AI & Language Processing

### AIManager

Core AI processing capabilities including text summarization and sentiment analysis.

```swift
@MainActor
class AIManager: ObservableObject {
    static let shared = AIManager()
    @Published var isProcessing = false
    @Published var lastProcessedText = ""
}
```

#### Public Methods

```swift
// Text processing
func summarizeText(_ text: String) async throws -> String
func analyzeSentiment(_ text: String) async throws -> String
func summarizeNoteContent(_ noteContent: String) async throws -> String

// Task assistance
func generateTaskSuggestions(context: String) async throws -> [String]
func createSmartTask(from description: String) async throws -> UserTask
func categorizeTask(_ description: String) async throws -> String
func suggestReminderTime(_ text: String) async throws -> String

// Conversational AI
func conversationalAIResponse(_ input: String) async throws -> String
```

#### Usage Example

```swift
let aiManager = AIManager.shared
do {
    let summary = try await aiManager.summarizeText("Long text content...")
    // Sentiment analysis removed
    let suggestions = try await aiManager.generateTaskSuggestions(context: "project deadline")
} catch {
    print("AI processing error: \(error)")
}
```

### ChatGPTManager

Integration with OpenAI's ChatGPT API for advanced conversational AI.

```swift
@MainActor
class ChatGPTManager: ObservableObject {
    static let shared = ChatGPTManager()
    @Published private(set) var conversations: [Conversation] = []
    @Published var isProcessing = false
}
```

#### Public Methods

```swift
// Core messaging
nonisolated func sendMessage(_ message: String) async throws -> String

// Conversation management
func startNewConversation(with message: String) async throws -> Conversation
func continueConversation(_ conversation: Conversation, with message: String) async throws -> Conversation
func getConversationHistory() -> [Conversation]
func deleteConversation(_ conversation: Conversation)
func clearAllConversations()

// Task integration
func createTaskFromChat(_ message: String) async throws -> UserTask
func createMultipleTasksFromChat(_ message: String) async throws -> [UserTask]
func createProjectFromChat(_ description: String) async throws -> Project
func createTasksForProject(_ project: Project, description: String) async throws -> [UserTask]

// Note integration
func createNoteFromChat(_ message: String) async throws -> Note
func summarizeNoteWithChat(_ note: Note) async throws -> String

// API key management
func updateAPIKey(_ key: String)
func getAPIKey() -> String
```

#### Usage Example

```swift
let chatGPT = ChatGPTManager.shared
chatGPT.updateAPIKey("your-api-key")

do {
    let response = try await chatGPT.sendMessage("Help me plan a project")
    let conversation = try await chatGPT.startNewConversation(with: "Create tasks for iOS app")
    let tasks = try await chatGPT.createMultipleTasksFromChat("I need to design UI, write code, and test")
} catch {
    print("ChatGPT error: \(error)")
}
```

### TextSummarizationManager

Advanced text summarization with multiple methods and evaluation metrics.

```swift
@MainActor
class TextSummarizationManager: ObservableObject {
    static let shared = TextSummarizationManager()
    @Published private(set) var summaries: [SummaryResult] = []
    @Published private(set) var comparisons: [SummaryComparison] = []
}
```

#### Public Methods

```swift
// Summarization methods
func extractiveSummarize(text: String, maxSentences: Int) -> String?
func abstractiveSummarize(text: String, maxWords: Int) -> String?
func hybridSummarize(text: String, maxLength: Int) -> String?
func generateSummary(text: String, method: SummarizationMethod, maxLength: Int) -> String?

// Comparison and evaluation
func compareSummarizationMethods(text: String, maxLength: Int) -> SummaryComparison?
func calculateROUGEScore(reference: String, candidate: String) -> Double
func calculateBLEUScore(reference: String, candidate: String) -> Double
func calculateBERTScore(reference: String, candidate: String) -> Double

// Text processing utilities
func preprocessText(_ text: String) -> String
func extractFeatures(from text: String) -> TextFeatures
func scoreSentences(_ sentences: [String]) -> [ScoredSentence]
```

#### Usage Example

```swift
let summarizer = TextSummarizationManager.shared
let text = "Long article content..."

let extractive = summarizer.extractiveSummarize(text: text, maxSentences: 3)
let abstractive = summarizer.abstractiveSummarize(text: text, maxWords: 50)
let hybrid = summarizer.hybridSummarize(text: text, maxLength: 200)

let comparison = summarizer.compareSummarizationMethods(text: text, maxLength: 150)
```

## Accessibility & Input Management

### GlobalAccessibilityManager

Thread-safe global hotkey management and floating menu functionality.

```swift
@MainActor
class GlobalAccessibilityManager: ObservableObject {
    @Published var showFloatingMenu = false
    @Published var hotkeyStatus = "Not Registered"
    @Published var showPermissionDialog = false
}
```

#### Public Methods

```swift
// Hotkey management
func registerHotkey(_ hotkey: GlobalHotkey) async -> Bool
func unregisterHotkey() async
func canRegisterHotkey(_ hotkey: GlobalHotkey) -> Bool
func validateHotkey(_ hotkey: GlobalHotkey) -> EventTapError?

// Callback management
func setHotkeyCallback(_ callback: @escaping (GlobalHotkey) -> Void)
func clearHotkeyCallback()
func simulateHotkeyEvent(_ hotkey: GlobalHotkey)

// Floating menu
func displayFloatingMenu()
func hideFloatingMenu()

// Feature activation
func activateAIChat()
func activateTaskManagement()
func activateTextSummarization()
func activateWeather()
func activateFileManagement()
func activateProjectManagement()
func activateNotes()
func activateSystemIntegration()

// Permission management
func checkAccessibilityPermission() -> Bool
func requestAccessibilityPermissions()
func showPermissionRequestDialog(message: String? = nil) -> Bool
func dismissPermissionDialog()

// App lifecycle
func initializeOnAppLaunch(completion: @escaping (Bool) -> Void)
func handleAppForeground(completion: @escaping (Bool) -> Void)
func cleanup() async
```

#### Usage Example

```swift
let accessibilityManager = GlobalAccessibilityManager()

// Register global hotkey
let hotkey = GlobalHotkey(keyCode: 49, modifierFlags: [.command, .shift], identifier: "MAIN_HOTKEY")
let success = await accessibilityManager.registerHotkey(hotkey)

// Set up callbacks
accessibilityManager.setHotkeyCallback { pressedHotkey in
    print("Hotkey pressed: \(pressedHotkey.identifier)")
}

// Initialize on app launch
accessibilityManager.initializeOnAppLaunch { success in
    print("Accessibility initialized: \(success)")
}
```

### AccessibilityPermissionManager

Manages accessibility permissions with fallback behavior.

```swift
@MainActor
class AccessibilityPermissionManager: ObservableObject {
    @Published var permissionStatus: PermissionStatus = .notDetermined
    @Published var showPermissionDialog = false
    @Published var errorMessage: String?
}
```

#### Public Methods

```swift
// Permission checking
func hasAccessibilityPermission() -> Bool
func getCurrentPermissionStatus() -> PermissionStatus
func requestPermission() async -> Bool

// Dialog management
func showPermissionRequestDialog(message: String? = nil) -> Bool
func showErrorDialog(message: String)
func showInformationDialog(message: String)
func handleUserResponse(_ response: UserResponse)
func dismissPermissionDialog()

// Fallback behavior
func showFallbackBehavior()
func hideFallbackInstructions()
func getAlternativeAccessMethods() -> [String]
func isFallbackModeActive() -> Bool

// Utilities
func openSystemSettings()
func getPermissionStatistics() -> PermissionStatistics
func resetPermissionStatistics()
```

## UI Components

### ContentView

Main container view that provides the tabbed interface.

```swift
struct ContentView: View {
    @EnvironmentObject var taskManager: TaskManager
    @EnvironmentObject var noteManager: NoteManager
    @EnvironmentObject var weatherManager: WeatherManager
    @EnvironmentObject var aiManager: AIManager
    @EnvironmentObject var projectManager: ProjectManager
    @EnvironmentObject var globalAccessibilityManager: GlobalAccessibilityManager
}
```

#### Features
- Tabbed interface with Tasks, Projects, Notes, Weather, AI Assistant, and ChatGPT tabs
- Hotkey status bar
- Dynamic font scaling support
- Accessibility features

### TaskView

Comprehensive task management interface.

#### Features
- Task creation with priority selection
- Project assignment
- File attachments
- Subtask management
- Statistics display
- Search and filtering

### Specialized Views

```swift
// Project management
struct ProjectsView: View
struct ProjectCreationView: View
struct ArchivedProjectsView: View

// Task components
struct TaskRowView: View
struct FileAttachmentDetailView: View

// AI interfaces
struct AIView: View
struct ChatGPTChatView: View
struct TextSummarizationView: View

// Other features
struct WeatherView: View
struct NoteView: View
struct SettingsView: View
```

## Data Models

### Core Models

```swift
// Task management
struct UserTask: Codable, Identifiable {
    let id: String
    var title: String
    var isCompleted: Bool
    let createdAt: Date
    let priority: TaskPriority
}

struct Project: Codable, Identifiable {
    let id: String
    var name: String
    var description: String
    var taskIds: [String]
    let createdAt: Date
    var isArchived: Bool
}

struct Subtask: Codable, Identifiable {
    let id: String
    var title: String
    var isCompleted: Bool
    let createdAt: Date
    let priority: TaskPriority
}

// Content management
struct Note: Codable, Identifiable {
    let id: String
    var title: String
    var content: String
    let createdAt: Date
}

struct FileAttachment: Codable, Identifiable {
    let id: String
    let fileName: String
    let filePath: String
    let fileSize: Int
    let attachedAt: Date
}

// Weather
struct Weather: Codable {
    let location: String
    let temperature: Int
    let condition: String
    let humidity: Int
    let windSpeed: Int
}
```

### AI Models

```swift
// ChatGPT
struct ChatMessage: Codable, Identifiable {
    let id: String
    let content: String
    let role: MessageRole
    let timestamp: Date
}

struct Conversation: Codable, Identifiable {
    let id: String
    var messages: [ChatMessage]
    let createdAt: Date
    var isDeleted: Bool
}

// Text summarization
struct SummaryResult: Codable, Identifiable {
    let id: String
    let originalText: String
    let summary: String
    let method: SummarizationMethod
    let maxLength: Int
    let processingTime: TimeInterval
    let createdAt: Date
}

struct TextFeatures: Codable {
    let keywords: [String]
    let entities: [String]
    let keyPhrases: [String]
    let sentenceCount: Int
    let wordCount: Int
}
```

### Enumerations

```swift
enum TaskPriority: String, CaseIterable, Codable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    
    var displayName: String
    var color: Color
}

enum MessageRole: String, Codable {
    case system = "system"
    case user = "user"
    case assistant = "assistant"
}

enum SummarizationMethod: String, CaseIterable, Codable {
    case extractive = "extractive"
    case abstractive = "abstractive"
    case hybrid = "hybrid"
}

enum PermissionStatus: String, CaseIterable, Codable {
    case granted = "granted"
    case denied = "denied"
    case notDetermined = "notDetermined"
    case error = "error"
}
```

## Protocols & Interfaces

### EventTapProtocol

Defines the interface for global hotkey event handling.

```swift
@MainActor
public protocol EventTapProtocol {
    var lastError: EventTapError? { get }
    var registeredHotkey: GlobalHotkey? { get }
    
    func enable() throws
    func disable()
    func registerHotkey(_ hotkey: GlobalHotkey) async -> Bool
    func unregisterHotkey() async
    func isHotkeyRegistered() -> Bool
    func canRegisterHotkey(_ hotkey: GlobalHotkey) -> Bool
    func validateHotkey(_ hotkey: GlobalHotkey) -> EventTapError?
    func setHotkeyCallback(_ callback: @escaping (GlobalHotkey) -> Void)
    func clearHotkeyCallback()
    func simulateHotkeyEvent(_ hotkey: GlobalHotkey)
}
```

### AppSettingsProtocol

Protocol for app configuration management.

```swift
@MainActor
protocol AppSettingsProtocol: AnyObject {
    // Permission settings
    var accessibilityPermissionStatus: PermissionStatus { get set }
    var autoCheckPermissionsOnLaunch: Bool { get set }
    var permissionCheckInterval: TimeInterval { get set }
    
    // UI settings
    var theme: AppTheme { get set }
    var accentColor: AccentColor { get set }
    var windowOpacity: Double { get set }
    var enableAnimations: Bool { get set }
    
    // Methods
    func updatePermissionStatus(_ status: PermissionStatus)
    func saveSettings()
    func loadSettings()
    func resetToDefaults()
}
```

### Notification Protocols

```swift
protocol NotificationCenterProtocol {
    func post(name: Notification.Name, object: Any?, userInfo: [AnyHashable: Any]?)
    func addObserver(forName name: Notification.Name?, object: Any?, queue: OperationQueue?, using block: @escaping (Notification) -> Void) -> Any
    func removeObserver(_ observer: Any)
}

protocol FeatureManagerProtocol {
    func activateFeature(_ feature: AppFeature) async -> Bool
    func deactivateFeature(_ feature: AppFeature) async -> Bool
    func isFeatureActive(_ feature: AppFeature) async -> Bool
}
```

## Configuration & Settings

### AppSettings

Comprehensive settings management with persistence.

```swift
@MainActor
class AppSettings: ObservableObject, AppSettingsProtocol {
    static let shared = AppSettings()
    
    // Permission settings
    @Published var accessibilityPermissionStatus: PermissionStatus = .notDetermined
    @Published var autoCheckPermissionsOnLaunch: Bool = true
    @Published var permissionCheckInterval: TimeInterval = 5.0
    
    // Global accessibility settings
    @Published var globalHotkeyEnabled: Bool = true
    @Published var defaultHotkey: GlobalHotkey
    @Published var floatingMenuEnabled: Bool = true
    @Published var menuAnimationDuration: Double = 0.2
    
    // UI settings
    @Published var theme: AppTheme = .system
    @Published var accentColor: AccentColor = .blue
    @Published var windowOpacity: Double = 1.0
    @Published var enableAnimations: Bool = true
    
    // Privacy settings
    @Published var allowAnalytics: Bool = false
    @Published var allowCrashReporting: Bool = false
}
```

### GlobalHotkey

Structure representing a global hotkey combination.

```swift
public struct GlobalHotkey: Equatable, Hashable, Codable {
    public let keyCode: UInt16
    public let modifierFlags: NSEvent.ModifierFlags
    public let identifier: String
    
    init(keyCode: UInt16, modifierFlags: NSEvent.ModifierFlags, identifier: String = UUID().uuidString)
}
```

### Notification System

Centralized notification management for app features.

```swift
@MainActor
final class NotificationSystem: ObservableObject {
    func initialize() async
    func cleanup() async
    func postFeatureActivationNotification(for feature: AppFeature, userInfo: [AnyHashable: Any]?) async -> Bool
    func activateFeature(_ feature: AppFeature) async -> Bool
}
```

## App Intents & Siri Integration

The app provides extensive Siri integration through App Intents:

### Available Intents

```swift
// Task management
struct CreateTaskIntent: AppIntent
struct CreateTodoIntent: AppIntent
struct ListTasksIntent: AppIntent
struct CreateSmartTaskIntent: AppIntent

// Note management
struct CreateNoteIntent: AppIntent

// AI features
struct SummarizeTextIntent: AppIntent
struct AnalyzeSentimentIntent: AppIntent
struct GetTaskSuggestionsIntent: AppIntent
struct ConversationalAIIntent: AppIntent

// Weather
struct GetWeatherIntent: AppIntent
```

### Shortcuts

Pre-configured shortcuts for common operations:

```swift
static var appShortcuts: [AppShortcut] = [
    AppShortcut(
        intent: CreateTaskIntent(),
        phrases: ["Create a task called ${applicationName}"],
        shortTitle: "Create Task"
    ),
    AppShortcut(
        intent: GetWeatherIntent(),
        phrases: ["What's the weather ${applicationName}"],
        shortTitle: "Get Weather"
    )
]
```

## Usage Examples

### Basic Task Management

```swift
// Initialize managers
let taskManager = TaskManager.shared
let projectManager = ProjectManager.shared

// Create a project
let project = projectManager.createProject(
    name: "iOS Development", 
    description: "Mobile app project"
)

// Create tasks
let task1 = taskManager.createTask(title: "Design UI", priority: .high)
let task2 = taskManager.createTask(title: "Implement features", priority: .medium)

// Associate tasks with project
projectManager.addTaskToProject(task1, project: project)
projectManager.addTaskToProject(task2, project: project)

// Get project statistics
let stats = projectManager.getProjectStatistics(project)
print("Completion: \(stats.completionPercentage)%")
```

### AI Integration

```swift
// Text summarization
let summarizer = TextSummarizationManager.shared
let text = "Long article content..."

let summary = summarizer.extractiveSummarize(text: text, maxSentences: 3)
let comparison = summarizer.compareSummarizationMethods(text: text, maxLength: 150)

// AI assistance
let aiManager = AIManager.shared
// Sentiment analysis removed
let suggestions = try await aiManager.generateTaskSuggestions(context: "project deadline")

// ChatGPT integration
let chatGPT = ChatGPTManager.shared
let response = try await chatGPT.sendMessage("Help me organize my tasks")
let tasks = try await chatGPT.createMultipleTasksFromChat("Create app, test features, deploy")
```

### Global Hotkey Setup

```swift
let accessibilityManager = GlobalAccessibilityManager()

// Create hotkey
let hotkey = GlobalHotkey(
    keyCode: 49, // Space key
    modifierFlags: [.command, .shift],
    identifier: "MAIN_HOTKEY"
)

// Register hotkey
let success = await accessibilityManager.registerHotkey(hotkey)

// Set callback
accessibilityManager.setHotkeyCallback { pressedHotkey in
    print("Global hotkey activated!")
    accessibilityManager.displayFloatingMenu()
}
```

### File Attachment Management

```swift
let fileManager = FileAttachmentManager.shared
let task = taskManager.createTask(title: "Review documents", priority: .medium)

// Add file attachment
let attachment = fileManager.addFileToTask(
    fileName: "requirements.pdf",
    filePath: "/path/to/file",
    fileSize: 1024000,
    task: task
)

// Get statistics
let stats = fileManager.getTaskFileStatistics(task)
print("Files: \(stats.totalFiles), Size: \(stats.totalSize) bytes")
```

### SwiftUI Integration

```swift
struct MyView: View {
    @EnvironmentObject var taskManager: TaskManager
    @EnvironmentObject var aiManager: AIManager
    @Environment(\.userFontSizeScale) var fontScale
    
    var body: some View {
        VStack {
            ForEach(taskManager.tasks) { task in
                TaskRowView(task: task, project: nil)
            }
        }
        .font(.system(size: 16 * fontScale))
        .dynamicTypeSize(.medium ... .accessibility5)
    }
}
```

### Error Handling

```swift
do {
    let summary = try await aiManager.summarizeText(text)
} catch AIError.textTooShort {
    print("Text is too short for summarization")
} catch AIError.networkError(let message) {
    print("Network error: \(message)")
} catch {
    print("Unexpected error: \(error)")
}
```

### Accessibility Features

```swift
// Check permissions
let permissionManager = AccessibilityPermissionManager()
let hasPermission = permissionManager.hasAccessibilityPermission()

if !hasPermission {
    // Request permission
    let granted = await permissionManager.requestPermission()
    
    if !granted {
        // Show fallback instructions
        permissionManager.showFallbackBehavior()
        let alternatives = permissionManager.getAlternativeAccessMethods()
    }
}
```

## Testing & Mocking

The app includes comprehensive testing support with mock implementations:

```swift
// Mock event tap for testing
let mockEventTap = MockEventTap()
mockEventTap.allowReservedHotkeys = true
let manager = GlobalAccessibilityManager(eventTap: mockEventTap)

// Mock ChatGPT service
class MockChatLLMService: ChatLLMServiceProtocol {
    func sendMessage(_ message: String) async throws -> String {
        return "Mock response"
    }
}
```

## Animation Theming API (3.0.4)

### AnimationTheme
- `id: String` – Unique identifier
- `name: String` – Display name
- `description: String` – Description for users
- `curve: AnimationCurve` – Animation curve (linear, easeIn, easeOut, easeInOut, spring)
- `duration: Double` – Animation duration in seconds
- `accessibilityAware: Bool` – If true, adapts to accessibility settings
- `highContrast: Bool` – If true, supports high contrast
- `reducedMotion: Bool` – If true, supports reduced motion

### AnimationThemeManager
- `availableThemes: [AnimationTheme]` – All registered themes
- `selectedTheme: AnimationTheme` – Currently selected theme
- `registerTheme(_:)` – Register a new theme
- `selectTheme(_:)` – Select a theme
- Persistence is handled via UserDefaults

This documentation covers the complete public API surface of the SiriMacApp, providing developers with comprehensive information about available functions, usage patterns, and integration examples.

## Animation Analytics API (3.0.5)

### AnimationAnalytics
- `sessionId: String` – Unique session identifier
- `timestamp: Date` – When the analytics was recorded
- `themeId: String` – Theme used for the animation
- `animationType: String` – Type of animation performed
- `duration: Double` – Animation duration in seconds
- `performanceMetrics: PerformanceMetrics` – Frame rate, CPU, memory usage
- `accessibilitySettings: AccessibilitySettings` – Current accessibility state
- `userActions: [UserAction]` – User interactions during the session

### AnimationAnalyticsManager
- `privacySettings: AnalyticsPrivacySettings` – Privacy configuration
- `analyticsData: [AnimationAnalytics]` – Collected analytics data
- `recordAnalytics(_:)` – Record new analytics entry
- `updatePrivacySettings(_:)` – Update privacy preferences

### AnimationPersonalizationEngine
- `recommendations: [PersonalizationRecommendation]` – Generated recommendations
- `generateRecommendations()` – Analyze data and generate suggestions
- Analyzes theme usage, performance patterns, and accessibility preferences

### PersonalizationRecommendation
- `type: RecommendationType` – Theme suggestion, performance optimization, accessibility
- `title: String` – Recommendation title
- `description: String` – Detailed explanation
- `priority: Priority` – Low, medium, or high priority
- `action: () -> Void` – Action to apply the recommendation