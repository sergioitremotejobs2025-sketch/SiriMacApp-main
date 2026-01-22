# 🏗️ App Intents Architecture Overview

**Date**: 2025-01-22  
**Purpose**: High-level architecture and design patterns for App Intents in SiriMacApp

---

## Table of Contents

1. [System Architecture](#system-architecture)
2. [Intent Categories](#intent-categories)
3. [Data Flow](#data-flow)
4. [Manager Integration](#manager-integration)
5. [Registration System](#registration-system)
6. [Thread Safety](#thread-safety)

---

## System Architecture

### High-Level Overview

```
┌─────────────────────────────────────────────────────────┐
│                  macOS Shortcuts App                     │
│                   /  Siri Voice                          │
└────────────────────┬────────────────────────────────────┘
                     │
                     ▼
┌─────────────────────────────────────────────────────────┐
│              App Intents Framework                       │
│  ┌──────────────────────────────────────────────────┐  │
│  │         AppShortcutsProvider                      │  │
│  │  - Defines natural language phrases              │  │
│  │  - Maps phrases to intents                       │  │
│  │  - Provides system images                        │  │
│  └──────────────────────────────────────────────────┘  │
│                                                          │
│  ┌──────────────────────────────────────────────────┐  │
│  │              Intent Implementations               │  │
│  │  ┌──────────┐  ┌──────────┐  ┌──────────┐       │  │
│  │  │ Task     │  │ Note     │  │ Project  │ ...   │  │
│  │  │ Intents  │  │ Intents  │  │ Intents  │       │  │
│  │  └────┬─────┘  └────┬─────┘  └────┬─────┘       │  │
│  └───────┼─────────────┼─────────────┼──────────────┘  │
└──────────┼─────────────┼─────────────┼─────────────────┘
           │             │             │
           ▼             ▼             ▼
┌─────────────────────────────────────────────────────────┐
│              Manager Layer (@MainActor)                 │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐             │
│  │ Task     │  │ Note     │  │ Project  │             │
│  │ Manager  │  │ Manager  │  │ Manager  │             │
│  └──────────┘  └──────────┘  └──────────┘             │
│                                                          │
│  ┌──────────┐  ┌──────────┐  ┌──────────┐             │
│  │ AI       │  │ File     │  │ Weather  │             │
│  │ Manager  │  │ Manager  │  │ Manager  │             │
│  └──────────┘  └──────────┘  └──────────┘             │
└─────────────────────────────────────────────────────────┘
           │
           ▼
┌─────────────────────────────────────────────────────────┐
│              Data Persistence Layer                     │
│         (UserDefaults, File System, etc.)               │
└─────────────────────────────────────────────────────────┘
```

### Component Responsibilities

**App Intents Layer:**
- Define user-facing actions
- Parameter validation
- Error handling
- Return value formatting
- Dialog messages

**Manager Layer:**
- Business logic
- Data management
- Persistence operations
- State management

**Registration System (Info.plist):**
- Intent discovery
- Metadata for Shortcuts app
- System integration

---

## Intent Categories

### 1. Task Management Intents (11 intents)

**Purpose**: Manage tasks and activities

**Intents:**
- `CreateTaskIntent` - Create new task
- `CreateTodoIntent` - Create todo (alias)
- `ListTasksIntent` - List all tasks
- `CompleteTaskIntent` - Mark task complete
- `DeleteTaskIntent` - Delete task
- `UpdateTaskPriorityIntent` - Update priority
- `SearchTasksIntent` - Search tasks
- `CreateSmartTaskIntent` - AI-powered task creation
- `GetTaskSuggestionsIntent` - AI task suggestions
- `GenerateTaskTitleIntent` - AI title generation
- `CategorizeTaskIntent` - AI categorization

**Manager**: `TaskManager`

### 2. Note Management Intents (9 intents)

**Purpose**: Manage notes

**Intents:**
- `CreateNoteIntent` - Create note
- `SearchNotesIntent` - Search notes
- `ViewNotesIntent` - View all notes
- `EditNoteIntent` - Edit note
- `GetNoteDetailsIntent` - Get note details
- `SummarizeNoteIntent` - AI summarize note
- `CreateNoteFromSummaryIntent` - Create from summary
- `CreateTaskFromNoteIntent` - Create task from note
- `CreateMultipleTasksFromNoteIntent` - Multiple tasks from note

**Manager**: `NoteManager`

### 3. Project Management Intents (4 intents)

**Purpose**: Manage projects and project-task relationships

**Intents:**
- `CreateProjectIntent` - Create project
- `ListProjectsIntent` - List projects
- `AddTaskToProjectIntent` - Add task to project
- `GetProjectStatisticsIntent` - Get project stats

**Manager**: `ProjectManager`

### 4. AI Feature Intents (3 intents)

**Purpose**: AI-powered features

**Intents:**
- `SummarizeTextIntent` - Summarize text
- `ConversationalAIIntent` - Chat with AI
- `SuggestReminderIntent` - AI reminder suggestion

**Manager**: `AIManager`

### 5. File Management Intents (2 intents)

**Purpose**: Manage file attachments

**Intents:**
- `AttachFileToTaskIntent` - Attach file to task
- `ListAttachedFilesIntent` - List attached files

**Manager**: `FileAttachmentManager`

---

## Data Flow

### Intent Execution Flow

```
1. User Action (Shortcuts/Siri)
   │
   ▼
2. App Intents Framework receives request
   │
   ▼
3. Intent's perform() method called
   │
   ▼
4. Parameter Validation
   ├─ Empty checks
   ├─ Length validation
   ├─ Format validation
   └─ Business rule validation
   │
   ▼
5. Manager Method Call (async)
   ├─ TaskManager.shared.operation()
   ├─ ProjectManager.shared.operation()
   └─ etc.
   │
   ▼
6. Data Operation
   ├─ Create/Read/Update/Delete
   ├─ Persistence
   └─ State update
   │
   ▼
7. Format Return Value
   ├─ Single value → String
   ├─ List → [String]
   └─ Statistics → Formatted String
   │
   ▼
8. Return Result with Dialog
   │
   ▼
9. Shortcuts App displays result
```

### Error Flow

```
Intent Validation Error
   │
   ▼
Throw needsValueError()
   │
   ▼
Error displayed to user
   │
   ▼
User can retry with corrected input
```

---

## Manager Integration

### Thread Safety Model

All managers are marked `@MainActor`:

```swift
@MainActor
class TaskManager: ObservableObject {
    static let shared = TaskManager()
    @Published var tasks: [UserTask] = []
    // ...
}
```

### Intent Access Pattern

Intents access managers using `await`:

```swift
func perform() async throws -> some IntentResult {
    // Access manager property
    let tasks = await TaskManager.shared.tasks
    
    // Call manager method
    let result = await TaskManager.shared.createTask(...)
    
    // Call async manager method
    let update = await TaskManager.shared.updateTaskAsync(...)
}
```

### Manager Method Availability

**All managers provide:**
- Async property access (`await manager.property`)
- Async method calls (`await manager.method()`)
- Thread-safe operations (`@MainActor`)

**Example:**
```swift
// TaskManager
let tasks = await TaskManager.shared.tasks
let task = await TaskManager.shared.createTask(...)

// ProjectManager
let projects = await ProjectManager.shared.projects
let project = ProjectManager.shared.createProject(...)

// FileAttachmentManager
let attachment = FileAttachmentManager.shared.addFileToTask(...)
```

---

## Registration System

### Info.plist Registration

**Purpose**: Make intents discoverable by system

**Structure:**
```xml
<key>NSAppIntents</key>
<array>
    <dict>
        <key>NSAppIntentsName</key>
        <string>IntentStructName</string>
        <key>NSAppIntentsTitle</key>
        <string>User-Friendly Title</string>
        <key>NSAppIntentsDescription</key>
        <string>Description for users</string>
    </dict>
    <!-- ... more intents ... -->
</array>
```

**Current Status**: 26/27 intents registered (96%)

### App Shortcuts Registration

**Purpose**: Enable Siri voice commands

**Location**: `SiriMacAppShortcuts` struct

**Structure:**
```swift
struct SiriMacAppShortcuts: AppShortcutsProvider {
    static var appShortcuts: [AppShortcut] {
        [
            AppShortcut(
                intent: IntentName(),
                phrases: [
                    "Phrase 1 in ${applicationName}",
                    "Phrase 2 in ${applicationName}"
                ],
                shortTitle: "Short Title",
                systemImageName: "icon.name"
            ),
            // ... more shortcuts ...
        ]
    }
}
```

**Current Status**: 27/27 high-priority intents (100%)

---

## Thread Safety

### Model

**Single Thread Model**: All managers are `@MainActor`

**Benefits:**
- ✅ No race conditions
- ✅ UI updates on main thread
- ✅ Simple async/await usage
- ✅ Swift concurrency guarantees

### Intent Execution

**All intents are async:**
```swift
func perform() async throws -> some IntentResult {
    // All manager access is async
    let data = await Manager.shared.property
    let result = await Manager.shared.method()
}
```

**No blocking operations:**
- ✅ No synchronous file I/O
- ✅ No synchronous network calls
- ✅ All operations are async

### Data Access Patterns

**Property Access:**
```swift
// ✅ Good - Async property access
let tasks = await TaskManager.shared.tasks

// ❌ Bad - Direct access (would fail compilation)
let tasks = TaskManager.shared.tasks
```

**Method Calls:**
```swift
// ✅ Good - Async method call
let task = await TaskManager.shared.createTask(...)

// ✅ Good - Manager handles MainActor
let project = ProjectManager.shared.createProject(...)
```

---

## Design Patterns

### Pattern 1: Validation-First

**All intents validate before execution:**

```swift
func perform() async throws -> some IntentResult {
    // 1. Validate
    guard !input.isEmpty else {
        throw $input.needsValueError(...)
    }
    
    // 2. Execute
    let result = await Manager.shared.operation(input)
    
    // 3. Return
    return .result(value: result, dialog: ...)
}
```

### Pattern 2: Case-Insensitive Matching

**For title/name lookups:**

```swift
let items = await Manager.shared.items
let searchTerm = input.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

guard let item = items.first(where: { 
    $0.name.lowercased() == searchTerm 
}) else {
    throw $input.needsValueError("Item not found")
}
```

### Pattern 3: Informative Errors

**All errors include recovery suggestions:**

```swift
throw $input.needsValueError(
    "Error description. Recovery suggestion."
)
```

### Pattern 4: Dialog Messages

**Always provide informative dialogs:**

```swift
dialog: IntentDialog("Action completed: \(result)")
```

---

## File Structure

### Intent File Organization

```
Sources/SiriMacApp/AppIntents.swift
├── Enums (TaskPriority, AttachmentItemType)
├── Models (UserTask, Project, ProjectStatistics)
├── Task Management Intents (11 intents)
├── Note Management Intents (9 intents)
├── AI Feature Intents (3 intents)
├── Project Management Intents (4 intents)
├── File Management Intents (2 intents)
├── App Shortcuts Provider
└── Manager Implementations
```

### Registration Files

```
Sources/SiriMacApp/Info.plist
└── NSAppIntents array (26 entries)

Sources/SiriMacApp/AppIntents.swift
└── SiriMacAppShortcuts.appShortcuts (27 entries)
```

---

## Future Enhancements

### Phase 7: Structured Return Values

**Current**: Simple strings and arrays

**Future**: Rich AppEntity objects

```swift
struct TaskEntity: AppEntity {
    var id: String
    var title: String
    var priority: TaskPriority
    var isCompleted: Bool
    
    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: title, subtitle: priority.displayName)
    }
}
```

### Dynamic Parameter Options

**Current**: Free text input

**Future**: Dynamic suggestions

```swift
@Parameter(title: "Project Name")
var projectName: String

// Future: Dynamic project name suggestions
static var parameterSummary: some ParameterSummary {
    WhenProvided(\\.$projectName) {
        Summary("Using project \(\.projectName)")
    }
}
```

---

## Statistics

- **Total Intents**: 27
- **Registered in Info.plist**: 26 (96%)
- **App Shortcuts**: 27 (100%)
- **Intent Categories**: 5
- **Manager Classes**: 5
- **Thread Safety**: 100% (@MainActor)

---

**Last Updated**: 2025-01-22  
**Version**: 1.0

