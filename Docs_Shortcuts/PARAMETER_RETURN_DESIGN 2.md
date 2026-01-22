# 📐 Parameter and Return Value Design

**Date**: 2025-01-22  
**Phase**: 1.2 - Parameter & Return Value Design

---

## Executive Summary

This document defines parameter requirements and return value structures for all new App Intents to be implemented in Phases 2-5.

---

## 1. Parameter Design Standards

### 1.1 Parameter Types

**Standard Parameter Types:**
- `String` - Text input (titles, descriptions, queries)
- `Int` - Numeric values (days, limits)
- `TaskPriority` - Enum (high, medium, low)
- `Bool` - Boolean flags
- Optional types - For non-required parameters

### 1.2 Parameter Validation Rules

**Common Validation Patterns:**
```swift
// Required string (non-empty)
guard !parameter.isEmpty else {
    throw $parameter.needsValueError("Parameter cannot be empty")
}

// Optional string
let value = parameter.isEmpty ? nil : parameter

// Numeric range
guard parameter >= minValue && parameter <= maxValue else {
    throw $parameter.needsValueError("Value must be between \(minValue) and \(maxValue)")
}

// Enum validation
guard TaskPriority.allCases.contains(priority) else {
    throw $priority.needsValueError("Invalid priority value")
}
```

### 1.3 Parameter Defaults

**Default Values:**
- Optional parameters should have sensible defaults
- Use `@Parameter(title: "...", default: value)` for defaults
- Document default behavior in description

---

## 2. Phase 2: Project Management Parameters

### 2.1 CreateProjectIntent

**Parameters:**
```swift
@Parameter(title: "Project Name")
var projectName: String  // Required, non-empty, max 100 chars

@Parameter(title: "Description")
var description: String  // Optional, defaults to "", max 500 chars
```

**Validation:**
- Project name: non-empty, trimmed, max 100 characters
- Description: optional, max 500 characters
- Check for duplicate project names (warn if exists)

**Return Value:**
```swift
// Current: String
return "Created project: \(projectName)"

// Future Enhancement (Phase 7): ProjectInfo
struct ProjectInfo {
    let id: String
    let name: String
    let description: String
    let taskCount: Int
}
```

---

### 2.2 ListProjectsIntent

**Parameters:**
```swift
// None - lists all projects
```

**Optional Future Parameters:**
```swift
@Parameter(title: "Include Archived", default: false)
var includeArchived: Bool  // Phase 7 enhancement

@Parameter(title: "Filter", default: .all)
var filter: ProjectFilter  // Phase 7 enhancement

enum ProjectFilter: String {
    case all
    case active
    case archived
}
```

**Return Value:**
```swift
// Current: [String]
return projects.map { $0.name }

// Future Enhancement (Phase 7): [ProjectInfo]
return projects.map { ProjectInfo(from: $0) }
```

---

### 2.3 AddTaskToProjectIntent

**Parameters:**
```swift
@Parameter(title: "Task Title")
var taskTitle: String  // Required, must match existing task

@Parameter(title: "Project Name")
var projectName: String  // Required, must match existing project
```

**Validation:**
- Task title: non-empty, must find exactly one task
- Project name: non-empty, must find exactly one project
- Check if task already in project (inform but don't error)

**Return Value:**
```swift
// Current: String
return "Added task '\(taskTitle)' to project '\(projectName)'"

// Future Enhancement: TaskProjectInfo
struct TaskProjectInfo {
    let taskId: String
    let taskTitle: String
    let projectId: String
    let projectName: String
}
```

---

### 2.4 GetProjectStatisticsIntent

**Parameters:**
```swift
@Parameter(title: "Project Name")
var projectName: String  // Required, must match existing project
```

**Validation:**
- Project name: non-empty, must find exactly one project

**Return Value:**
```swift
// Current: String (formatted)
let stats = projectManager.getProjectStatistics(project)
return """
Project: \(projectName)
Total Tasks: \(stats.totalTasks)
Completed: \(stats.completedTasks)
Pending: \(stats.pendingTasks)
Completion: \(String(format: "%.1f", stats.completionPercentage))%
"""

// Future Enhancement (Phase 7): ProjectStatisticsInfo
struct ProjectStatisticsInfo: Codable {
    let projectName: String
    let totalTasks: Int
    let completedTasks: Int
    let pendingTasks: Int
    let completionPercentage: Double
}
```

---

### 2.5 DeleteProjectIntent (Optional)

**Parameters:**
```swift
@Parameter(title: "Project Name")
var projectName: String  // Required, must match existing project

@Parameter(title: "Delete Tasks", default: false)
var deleteTasks: Bool  // Whether to delete associated tasks
```

**Validation:**
- Project name: non-empty, must find exactly one project
- Warning if project has tasks (unless deleteTasks = true)

**Return Value:**
```swift
return "Deleted project '\(projectName)' and \(taskCount) tasks"
```

---

## 3. Phase 3: Weather Parameters

### 3.1 GetWeatherIntent

**Parameters:**
```swift
@Parameter(title: "Location")
var location: String?  // Optional, uses device location if nil
```

**Validation:**
- Location: optional, validated format if provided
- Fallback to current location if nil

**Return Value:**
```swift
// Current: String
return """
Weather for \(location):
Temperature: \(weather.temperature)°F
Condition: \(weather.condition)
Humidity: \(weather.humidity)%
"""

// Future Enhancement: WeatherInfo
struct WeatherInfo: Codable {
    let location: String
    let temperature: Double
    let condition: String
    let humidity: Int
    let windSpeed: Double
}
```

---

### 3.2 GetWeatherForecastIntent

**Parameters:**
```swift
@Parameter(title: "Location")
var location: String?  // Optional, uses device location if nil

@Parameter(title: "Days", default: 3)
var days: Int  // Required, range 1-7, default 3
```

**Validation:**
- Location: optional, validated if provided
- Days: must be between 1 and 7, default 3

**Return Value:**
```swift
// Current: String (formatted forecast)
return formattedForecast(forecast)

// Future Enhancement: [WeatherInfo]
return forecast.days.map { WeatherInfo(from: $0) }
```

---

## 4. Phase 4: File Management Parameters

### 4.1 AttachFileToTaskIntent

**Parameters:**
```swift
@Parameter(title: "Task Title")
var taskTitle: String  // Required, must match existing task

@Parameter(title: "File Path")
var filePath: String  // Required, must be valid file path

@Parameter(title: "File Name")
var fileName: String?  // Optional, defaults to path basename
```

**Validation:**
- Task title: non-empty, must find exactly one task
- File path: must exist, must be readable
- File name: optional, extracts from path if not provided
- File size: validate reasonable limits (e.g., max 100MB)

**Return Value:**
```swift
// Current: String
return "Attached file '\(fileName)' to task '\(taskTitle)'"

// Future Enhancement: FileAttachmentInfo
struct FileAttachmentInfo: Codable {
    let attachmentId: String
    let fileName: String
    let filePath: String
    let fileSize: Int
    let taskId: String
    let taskTitle: String
}
```

---

### 4.2 AttachFileToNoteIntent

**Parameters:**
```swift
@Parameter(title: "Note Title")
var noteTitle: String  // Required, must match existing note

@Parameter(title: "File Path")
var filePath: String  // Required, must be valid file path

@Parameter(title: "File Name")
var fileName: String?  // Optional, defaults to path basename
```

**Note**: This requires FileAttachmentManager to support notes, or separate note attachment system.

**Return Value:**
```swift
return "Attached file '\(fileName)' to note '\(noteTitle)'"
```

---

### 4.3 ListAttachedFilesIntent

**Parameters:**
```swift
@Parameter(title: "Item Title")
var itemTitle: String  // Required, task or note title

@Parameter(title: "Item Type", default: .task)
var itemType: AttachmentItemType  // Enum: .task or .note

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
```

**Validation:**
- Item title: must match existing task or note
- Item type: determines which manager to use

**Return Value:**
```swift
// Current: [String]
return attachments.map { $0.fileName }

// Future Enhancement: [FileAttachmentInfo]
return attachments.map { FileAttachmentInfo(from: $0) }
```

---

## 5. Phase 5: Advanced Task Parameters

### 5.1 DeleteTaskIntent

**Parameters:**
```swift
@Parameter(title: "Task Title")
var taskTitle: String  // Required, must match existing task
```

**Validation:**
- Task title: non-empty, must find exactly one task
- Confirm deletion (future: could add confirmation parameter)

**Return Value:**
```swift
return "Deleted task '\(taskTitle)'"
```

---

### 5.2 UpdateTaskPriorityIntent

**Parameters:**
```swift
@Parameter(title: "Task Title")
var taskTitle: String  // Required, must match existing task

@Parameter(title: "Priority")
var priority: TaskPriority  // Required, enum value
```

**Validation:**
- Task title: non-empty, must find exactly one task
- Priority: must be valid TaskPriority enum value

**Return Value:**
```swift
return "Updated task '\(taskTitle)' priority to \(priority.displayName)"
```

---

### 5.3 SearchTasksIntent

**Parameters:**
```swift
@Parameter(title: "Search Query")
var query: String  // Required, non-empty, min 2 chars

@Parameter(title: "Filter", default: .all)
var filter: TaskFilter?  // Optional, Phase 7 enhancement

enum TaskFilter: String, AppEnum {
    case all
    case active
    case completed
    
    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "Task Filter")
    }
}
```

**Validation:**
- Query: non-empty, minimum 2 characters
- Filter: optional, defaults to all tasks

**Return Value:**
```swift
// Current: [String]
return matchingTasks.map { $0.title }

// Future Enhancement: [TaskInfo]
return matchingTasks.map { TaskInfo(from: $0) }
```

---

## 6. Return Value Structure Design

### 6.1 Current Pattern (Simple)

**Current Approach:**
- Simple `String` for single results
- `[String]` for lists
- Easy to display but limited functionality

**Pros:**
- Simple to implement
- Easy to display in Shortcuts
- Quick to read in dialogs

**Cons:**
- Cannot access IDs or metadata
- Limited chaining capabilities
- No structured data for complex workflows

---

### 6.2 Enhanced Pattern (Phase 7)

**Recommended Approach:**
- Structured types conforming to `AppEntity`
- Include IDs and metadata
- Support both simple and structured returns

**Example Structures:**

```swift
// Task Info
struct TaskInfoEntity: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "Task")
    }
    
    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(title)")
    }
    
    let id: String
    let title: String
    let priority: TaskPriority
    let isCompleted: Bool
    let createdAt: Date
    
    static var defaultQuery: TaskInfoEntityQuery {
        TaskInfoEntityQuery()
    }
}

// Project Info
struct ProjectInfoEntity: AppEntity {
    static var typeDisplayRepresentation: TypeDisplayRepresentation {
        TypeDisplayRepresentation(name: "Project")
    }
    
    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(name)")
    }
    
    let id: String
    let name: String
    let description: String
    let taskCount: Int
}
```

**Implementation Strategy:**
1. Start with simple strings (current)
2. Add structured types in Phase 7
3. Maintain backward compatibility
4. Allow intents to return either format

---

## 7. Error Handling Design

### 7.1 Standard Error Patterns

**Parameter Errors:**
```swift
// Missing value
throw $parameter.needsValueError("Parameter cannot be empty")

// Invalid value
throw $parameter.needsValueError("Invalid value: \(value)")

// Not found
throw $parameter.needsValueError("Task '\(title)' not found")

// Multiple matches
throw $parameter.needsValueError("Multiple tasks found with title '\(title)'. Please use task ID")
```

**Business Logic Errors:**
```swift
// Not implemented yet - Phase 7
enum AppIntentError: Error {
    case taskNotFound(String)
    case projectNotFound(String)
    case fileNotFound(String)
    case invalidOperation(String)
}
```

---

## 8. Parameter Enhancement Opportunities

### 8.1 Dynamic Parameter Options

**Project Name Selection:**
```swift
@Parameter(title: "Project Name", optionsProvider: ProjectNameOptionsProvider())
var projectName: String

struct ProjectNameOptionsProvider: DynamicOptionsProvider {
    func results() async throws -> [String] {
        let projects = await ProjectManager.shared.projects
        return projects.map { $0.name }
    }
}
```

**Task Title Selection:**
```swift
@Parameter(title: "Task Title", optionsProvider: TaskTitleOptionsProvider())
var taskTitle: String

struct TaskTitleOptionsProvider: DynamicOptionsProvider {
    func results() async throws -> [String] {
        let tasks = await TaskManager.shared.tasks
        return tasks.map { $0.title }
    }
}
```

**Benefits:**
- Auto-complete in Shortcuts app
- Reduced user errors
- Better discoverability

**Implementation:** Phase 7

---

## 9. Summary Tables

### 9.1 Parameter Requirements Summary

| Intent | Required Params | Optional Params | Return Type |
|--------|----------------|-----------------|-------------|
| CreateProjectIntent | projectName | description | String |
| ListProjectsIntent | - | includeArchived* | [String] |
| AddTaskToProjectIntent | taskTitle, projectName | - | String |
| GetProjectStatisticsIntent | projectName | - | String |
| GetWeatherIntent | - | location | String |
| GetWeatherForecastIntent | - | location | String (days: 3) |
| AttachFileToTaskIntent | taskTitle, filePath | fileName | String |
| AttachFileToNoteIntent | noteTitle, filePath | fileName | String |
| ListAttachedFilesIntent | itemTitle | itemType (.task) | [String] |
| DeleteTaskIntent | taskTitle | - | String |
| UpdateTaskPriorityIntent | taskTitle, priority | - | String |
| SearchTasksIntent | query | filter* | [String] |

*Phase 7 enhancements

### 9.2 Validation Rules Summary

| Parameter Type | Validation Rules |
|---------------|------------------|
| String (required) | Non-empty, trimmed |
| String (optional) | Can be empty or nil |
| String (title) | Max 100 chars |
| String (description) | Max 500 chars |
| String (filePath) | Must exist, readable |
| Int (days) | Range 1-7 |
| Enum | Must be valid case |

---

**Document Status**: ✅ Complete  
**Next Steps**: Begin Phase 2 implementation with these parameter designs

