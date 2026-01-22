# 🔗 Manager to Intent Mapping

**Date**: 2025-01-22  
**Phase**: 1.2 - Requirements Gathering

---

## Executive Summary

This document maps all manager classes to their corresponding App Intent implementations and identifies gaps where intents are missing.

---

## 1. Core Manager Classes Inventory

### 1.1 Data Management Managers

| Manager | Location | Intent Coverage | Status |
|---------|----------|----------------|--------|
| `TaskManager` | `AppIntents.swift:975` | ✅ 8 intents | Complete |
| `ProjectManager` | `AppIntents.swift:2208` | ❌ 0 intents | **NEEDS IMPLEMENTATION** |
| `NoteManager` | `AppIntents.swift:1651` | ✅ 9 intents | Complete |
| `SubtaskManager` | `AppIntents.swift:2947` | ❌ 0 intents | Low Priority |
| `FileAttachmentManager` | `FileAttachmentManager.swift` | ❌ 0 intents | **NEEDS IMPLEMENTATION** |

### 1.2 Feature-Specific Managers

| Manager | Location | Intent Coverage | Status |
|---------|----------|----------------|--------|
| `AIManager` | `AIModule/AIManager.swift` | ✅ 3 intents | Complete |
| `ChatGPTManager` | `AIModule/ChatGPTManager.swift` | ❌ 0 intents | Low Priority |
| `TextSummarizationManager` | `TextSummarizationManager.swift` | ✅ 1 intent | Complete |
| `WeatherManager` | **NOT FOUND** | ❌ 0 intents | **NEEDS VERIFICATION** |
| `FileDownloadManager` | `FileDownloadManager.swift` | ❌ 0 intents | Low Priority |

### 1.3 System/Utility Managers

| Manager | Location | Intent Coverage | Priority |
|---------|----------|----------------|----------|
| `TimeTrackingManager` | `TimeTrackingManager.swift` | ❌ 0 intents | Low |
| `TaskExportManager` | `ImportExport/TaskExportManager.swift` | ❌ 0 intents | Low |
| `TaskImportManager` | `ImportExport/TaskImportManager.swift` | ❌ 0 intents | Low |
| `SavedSearchManager` | `SavedSearchManager.swift` | ❌ 0 intents | Low |
| `UserPreferencesManager` | `UserPreferences/UserPreferencesManager.swift` | ❌ 0 intents | Low |

---

## 2. Detailed Manager-to-Intent Mapping

### 2.1 TaskManager ✅ Complete

**Location**: `AppIntents.swift:975`  
**Intent Coverage**: 8/8 possible intents ✅

| Manager Method | Intent | Status |
|---------------|--------|--------|
| `createTask(title:priority:)` | `CreateTaskIntent` | ✅ Implemented |
| `createTask(title:priority:)` | `CreateTodoIntent` | ✅ Implemented |
| `tasks` (property) | `ListTasksIntent` | ✅ Implemented |
| `completeTask(id:)` | `CompleteTaskIntent` | ✅ Implemented |
| `createTask()` + AI | `CreateSmartTaskIntent` | ✅ Implemented |
| AI suggestions | `GetTaskSuggestionsIntent` | ✅ Implemented |
| AI title generation | `GenerateTaskTitleIntent` | ✅ Implemented |
| AI categorization | `CategorizeTaskIntent` | ✅ Implemented |
| `deleteTask(_:)` | `DeleteTaskIntent` | ❌ **MISSING** (Phase 5) |
| `editTaskName()` | `UpdateTaskIntent` | ❌ Not planned |
| `tasks.filter()` | `SearchTasksIntent` | ❌ **MISSING** (Phase 5) |
| Priority update | `UpdateTaskPriorityIntent` | ❌ **MISSING** (Phase 5) |

**Missing Intent Methods:**
- `deleteTask(_:)` → `DeleteTaskIntent`
- Search/filter functionality → `SearchTasksIntent`
- Priority update → `UpdateTaskPriorityIntent`

---

### 2.2 ProjectManager ❌ No Intents

**Location**: `AppIntents.swift:2208`  
**Intent Coverage**: 0/5 required intents ❌

| Manager Method | Potential Intent | Priority | Phase |
|---------------|-----------------|----------|-------|
| `createProject(name:description:)` | `CreateProjectIntent` | HIGH | Phase 2 |
| `projects` (property) | `ListProjectsIntent` | HIGH | Phase 2 |
| `addTaskToProject(_:project:)` | `AddTaskToProjectIntent` | HIGH | Phase 2 |
| `getProjectStatistics(_:)` | `GetProjectStatisticsIntent` | HIGH | Phase 2 |
| `deleteProject(_:)` | `DeleteProjectIntent` | MEDIUM | Phase 2 |
| `archiveProject(_:)` | `ArchiveProjectIntent` | LOW | Future |
| `getTasksForProject(_:)` | `GetProjectTasksIntent` | LOW | Future |
| `updateProject(_:name:description:)` | `UpdateProjectIntent` | LOW | Future |

**Required Implementation (Phase 2):**
1. `CreateProjectIntent` - Create new project
2. `ListProjectsIntent` - List all projects
3. `AddTaskToProjectIntent` - Add task to project
4. `GetProjectStatisticsIntent` - Get project stats
5. `DeleteProjectIntent` - Delete project (optional)

---

### 2.3 NoteManager ✅ Complete

**Location**: `AppIntents.swift:1651`  
**Intent Coverage**: 9/9 intents ✅

| Manager Method | Intent | Status |
|---------------|--------|--------|
| `createNote(title:content:)` | `CreateNoteIntent` | ✅ Implemented |
| `searchNotes(query:)` | `SearchNotesIntent` | ✅ Implemented |
| `notes` (property) | `ViewNotesIntent` | ✅ Implemented |
| `updateNote(id:title:content:)` | `EditNoteIntent` | ✅ Implemented |
| `getNoteById(_:)` | `GetNoteDetailsIntent` | ✅ Implemented |
| AI summarization | `SummarizeNoteIntent` | ✅ Implemented |
| AI summary + create | `CreateNoteFromSummaryIntent` | ✅ Implemented |
| AI task extraction | `CreateTaskFromNoteIntent` | ✅ Implemented |
| AI multiple tasks | `CreateMultipleTasksFromNoteIntent` | ✅ Implemented |

**Status**: All note management operations have intents ✅

---

### 2.4 FileAttachmentManager ❌ No Intents

**Location**: `FileAttachmentManager.swift`  
**Intent Coverage**: 0/3 required intents ❌

| Manager Method | Potential Intent | Priority | Phase |
|---------------|-----------------|----------|-------|
| `addFileToTask(fileName:filePath:fileSize:task:)` | `AttachFileToTaskIntent` | HIGH | Phase 4 |
| `getAttachmentsForTask(_:)` | `ListAttachedFilesIntent` | HIGH | Phase 4 |
| `addFileToNoteAsync()` (not found) | `AttachFileToNoteIntent` | MEDIUM | Phase 4 |
| `removeFileFromTask(_:task:)` | `RemoveFileFromTaskIntent` | LOW | Future |
| `getTaskFileStatistics(_:)` | `GetFileStatisticsIntent` | LOW | Future |

**Note**: FileAttachmentManager only handles task attachments. Note attachments would need separate handling or manager extension.

**Required Implementation (Phase 4):**
1. `AttachFileToTaskIntent` - Attach file to task
2. `ListAttachedFilesIntent` - List files attached to task/note
3. `AttachFileToNoteIntent` - Attach file to note (if supported)

---

### 2.5 AIManager ✅ Complete

**Location**: `AIModule/AIManager.swift`  
**Intent Coverage**: 3/3 core intents ✅

| Manager Method | Intent | Status |
|---------------|--------|--------|
| `summarizeText(_:)` | `SummarizeTextIntent` | ✅ Implemented |
| `conversationalAIResponse(_:)` | `ConversationalAIIntent` | ✅ Implemented |
| `suggestReminderTime(_:)` | `SuggestReminderIntent` | ✅ Implemented |
| `generateTaskSuggestions(context:)` | `GetTaskSuggestionsIntent` | ✅ Implemented |
| `generateTaskTitle(_:)` | `GenerateTaskTitleIntent` | ✅ Implemented |
| `categorizeTask(_:)` | `CategorizeTaskIntent` | ✅ Implemented |

**Status**: All AI operations have intents ✅

---

### 2.6 WeatherManager ❓ Needs Verification

**Location**: **NOT FOUND** - Referenced in documentation but no file exists  
**Intent Coverage**: 0/2 required intents ❌

| Potential Method | Potential Intent | Priority | Phase |
|-----------------|-----------------|----------|-------|
| `getWeather(for:)` | `GetWeatherIntent` | MEDIUM | Phase 3 |
| `getForecast(for:days:)` | `GetWeatherForecastIntent` | MEDIUM | Phase 3 |

**Action Required:**
- ⚠️ **VERIFY**: Does WeatherManager exist?
- If missing, determine if weather functionality is needed
- If needed, implement WeatherManager first, then intents

**Required Implementation (Phase 3):**
1. Verify/create WeatherManager
2. `GetWeatherIntent` - Get current weather
3. `GetWeatherForecastIntent` - Get weather forecast

---

## 3. Intent Gap Analysis

### 3.1 Critical Gaps (Must Implement)

| Category | Missing Intents | Manager | Phase |
|----------|----------------|---------|-------|
| Project Management | 4 intents | ProjectManager | Phase 2 |
| File Management | 3 intents | FileAttachmentManager | Phase 4 |
| Advanced Tasks | 3 intents | TaskManager | Phase 5 |
| Weather | 2 intents | WeatherManager | Phase 3 |

**Total Critical Missing**: 12 intents

### 3.2 Low Priority Gaps (Future)

| Category | Missing Intents | Manager | Priority |
|----------|----------------|---------|----------|
| Subtasks | Multiple intents | SubtaskManager | Low |
| Export/Import | 2 intents | TaskExport/ImportManager | Low |
| Time Tracking | Multiple intents | TimeTrackingManager | Low |
| Search | Multiple intents | SavedSearchManager | Low |

---

## 4. Manager Method Details

### 4.1 ProjectManager Methods

**Public Methods Available:**
```swift
// Creation
func createProject(name: String, description: String) -> Project
func createProjectAsync(name: String, description: String) async -> Project

// Retrieval
var projects: [Project] { get }
func getAllProjectsAsync() async -> [Project]
func getProjectAsync(id: String) async -> Project?
func getActiveProjects() -> [Project]
func getArchivedProjects() -> [Project]

// Task Association
func addTaskToProject(_ task: UserTask, project: Project)
func removeTaskFromProject(_ task: UserTask, project: Project)
func getTasksForProject(_ project: Project) -> [UserTask]
func getProjectForTask(_ task: UserTask) -> Project?

// Statistics
func getProjectStatistics(_ project: Project) -> ProjectStatistics

// Modification
func updateProject(_ project: Project, name: String, description: String)
func deleteProject(_ project: Project)
func archiveProject(_ project: Project)
func unarchiveProject(_ project: Project)
```

**Thread Safety**: ✅ `@MainActor` - Safe for async intent use

### 4.2 FileAttachmentManager Methods

**Public Methods Available:**
```swift
// File Management
func addFileToTask(fileName: String, filePath: String, fileSize: Int, task: UserTask) -> FileAttachment
func addFileToTaskAsync(...) async -> FileAttachment
func removeFileFromTask(_ attachment: FileAttachment, task: UserTask)
func getAttachmentsForTask(_ task: UserTask) -> [FileAttachment]
func getAttachmentsForTaskAsync(_ task: UserTask) async -> [FileAttachment]

// Statistics
func getTaskFileStatistics(_ task: UserTask) -> FileAttachmentStatistics
func getStatistics() -> FileAttachmentStatistics
```

**Thread Safety**: ✅ `@MainActor` - Safe for async intent use  
**Note Attachment Support**: ❌ Only tasks, not notes

### 4.3 TaskManager Additional Methods

**Methods Not Yet Exposed via Intents:**
```swift
func deleteTask(_ task: UserTask)  // → DeleteTaskIntent
func editTaskName(task: UserTask, newName: String)  // Not planned
func editTaskDescription(task: UserTask, newDescription: String)  // Not planned
// Search functionality missing - needs implementation
```

---

## 5. Parameter Requirements

### 5.1 Project Intents (Phase 2)

#### CreateProjectIntent
**Parameters:**
- `projectName: String` - Required, non-empty
- `description: String` - Optional, defaults to empty

**Return Value:** `String` - Project name or ID

#### ListProjectsIntent
**Parameters:**
- None

**Return Value:** `[String]` - Array of project names

#### AddTaskToProjectIntent
**Parameters:**
- `taskTitle: String` - Required, must match existing task
- `projectName: String` - Required, must match existing project

**Return Value:** `String` - Confirmation message

#### GetProjectStatisticsIntent
**Parameters:**
- `projectName: String` - Required, must match existing project

**Return Value:** `String` - Formatted statistics text

### 5.2 File Management Intents (Phase 4)

#### AttachFileToTaskIntent
**Parameters:**
- `taskTitle: String` - Required, must match existing task
- `filePath: String` - Required, must be valid file path
- `fileName: String?` - Optional, defaults to path basename

**Return Value:** `String` - Confirmation with attachment ID

#### ListAttachedFilesIntent
**Parameters:**
- `itemTitle: String` - Required, task or note title
- `itemType: AttachmentItemType` - Required, `.task` or `.note`

**Return Value:** `[String]` - Array of file names/paths

### 5.3 Advanced Task Intents (Phase 5)

#### DeleteTaskIntent
**Parameters:**
- `taskTitle: String` - Required, must match existing task

**Return Value:** `String` - Confirmation message

#### UpdateTaskPriorityIntent
**Parameters:**
- `taskTitle: String` - Required, must match existing task
- `priority: TaskPriority` - Required, enum value

**Return Value:** `String` - Confirmation message

#### SearchTasksIntent
**Parameters:**
- `query: String` - Required, search term
- `filter: TaskFilter?` - Optional, all/active/completed (future enhancement)

**Return Value:** `[String]` - Array of matching task titles

---

## 6. Return Value Design

### 6.1 Current Pattern
Most intents return simple `String` or `[String]` values. This limits workflow capabilities.

### 6.2 Recommended Enhancements (Phase 7)

**Structured Return Values:**
```swift
// Instead of: String
// Return: TaskInfo (contains id, title, priority, status)

// Instead of: [String]
// Return: [TaskInfo] or ProjectInfo

// Benefits:
// - Chain shortcuts better
// - Access IDs in subsequent actions
// - Include metadata
```

**Implementation Approach:**
1. Create `AppEntity` types for tasks, projects, notes
2. Return structured data instead of strings
3. Maintain backward compatibility with simple string returns

---

## 7. Thread Safety Analysis

### 7.1 Manager Thread Safety

| Manager | Thread Safety | Notes |
|---------|--------------|-------|
| TaskManager | ✅ `@MainActor` | Safe for async intents |
| ProjectManager | ✅ `@MainActor` | Safe for async intents |
| NoteManager | ✅ `@MainActor` | Safe for async intents |
| FileAttachmentManager | ✅ `@MainActor` | Safe for async intents |
| AIManager | ✅ `@MainActor` | Safe for async intents |

**Conclusion**: ✅ All managers are thread-safe for intent use

### 7.2 Async Method Availability

All managers provide async methods:
- ✅ `ProjectManager.createProjectAsync()`
- ✅ `FileAttachmentManager.addFileToTaskAsync()`
- ✅ Manager properties accessed via `await`

**Ready for Intent Implementation**: ✅ Yes

---

## 8. Implementation Priority

### Phase 2: Project Management (HIGH PRIORITY)
**Estimated Time**: 1 week
1. CreateProjectIntent
2. ListProjectsIntent
3. AddTaskToProjectIntent
4. GetProjectStatisticsIntent
5. DeleteProjectIntent (optional)

### Phase 3: Weather Integration (MEDIUM PRIORITY)
**Estimated Time**: 1 week
1. Verify/create WeatherManager
2. GetWeatherIntent
3. GetWeatherForecastIntent

### Phase 4: File Management (MEDIUM PRIORITY)
**Estimated Time**: 1 week
1. AttachFileToTaskIntent
2. AttachFileToNoteIntent (if supported)
3. ListAttachedFilesIntent

### Phase 5: Advanced Tasks (LOW PRIORITY)
**Estimated Time**: 1 week
1. DeleteTaskIntent
2. UpdateTaskPriorityIntent
3. SearchTasksIntent (needs search implementation)

---

## 9. Recommendations

### Immediate Actions
1. ✅ **Complete Manager Mapping** (This document)
2. ⏭️ **Design Parameter Structures** (Phase 1.2)
3. ⏭️ **Design Return Value Structures** (Phase 1.2)
4. ⏭️ **Verify WeatherManager** (Phase 3 prep)

### Code Quality
- All managers properly marked `@MainActor` ✅
- Async methods available ✅
- Ready for intent implementation ✅

### Missing Functionality
- Task search functionality (needed for SearchTasksIntent)
- Note file attachments (needed for AttachFileToNoteIntent)
- WeatherManager may not exist (needs verification)

---

**Document Status**: ✅ Complete  
**Next Steps**: Define parameter and return value structures  
**Phase**: 1.2 Requirements Gathering

