# 📚 App Intents API Documentation

**Date**: 2025-01-22  
**Total Intents**: 27  
**Version**: 1.0

---

## Table of Contents

1. [Overview](#overview)
2. [Task Management Intents](#task-management-intents)
3. [Note Management Intents](#note-management-intents)
4. [Project Management Intents](#project-management-intents)
5. [AI Feature Intents](#ai-feature-intents)
6. [File Management Intents](#file-management-intents)
7. [Advanced Task Intents](#advanced-task-intents)
8. [Error Handling](#error-handling)
9. [Return Values](#return-values)

---

## Overview

This document provides comprehensive API documentation for all App Intents implemented in SiriMacApp. All intents are available for use in macOS Shortcuts app and Siri voice commands.

### Availability
- **Platform**: macOS 13.0+
- **Framework**: AppIntents
- **Registration**: All intents registered in Info.plist
- **Siri Support**: All high-priority intents have AppShortcuts configured

---

## Task Management Intents

### CreateTaskIntent

Creates a new task with a title and priority.

**Parameters:**
- `title: String` - Activity title (required, non-empty)
- `priority: TaskPriority` - Priority level (default: .medium)

**Return Value:** `String` - Confirmation message with task title

**Example:**
```swift
let intent = CreateTaskIntent(title: "Review code", priority: .high)
let result = try await intent.perform()
// Returns: "Created activity: Review code"
```

**Siri Phrases:**
- "Create an activity in SiriMacApp"
- "Add a task in SiriMacApp"
- "New activity in SiriMacApp"

---

### CreateTodoIntent

Creates a new todo item (alias for CreateTaskIntent).

**Parameters:**
- `title: String` - Todo title (required, non-empty)
- `priority: TaskPriority` - Priority level (default: .medium)

**Return Value:** `String` - Confirmation message

**Siri Phrases:**
- "Create a todo in SiriMacApp"
- "Add a todo in SiriMacApp"

---

### ListTasksIntent

Lists all tasks.

**Parameters:** None

**Return Value:** `[String]` - Array of task titles

**Example:**
```swift
let intent = ListTasksIntent()
let result = try await intent.perform()
// Returns: ["Task 1", "Task 2", ...]
```

**Siri Phrases:**
- "Show my activities in SiriMacApp"
- "List tasks in SiriMacApp"

---

### CompleteTaskIntent

Marks a task as completed by ID.

**Parameters:**
- `taskId: String` - Task ID (required)

**Return Value:** `String` - Confirmation message

**Example:**
```swift
let intent = CompleteTaskIntent(taskId: "task-123")
let result = try await intent.perform()
// Returns: "Completed activity: Task Name"
```

**Siri Phrases:**
- "Complete activity in SiriMacApp"
- "Mark task as done in SiriMacApp"

---

### CreateSmartTaskIntent

Creates a task with AI-determined priority.

**Parameters:**
- `description: String` - Task description (required)

**Return Value:** `String` - Confirmation with AI-determined priority

---

### GetTaskSuggestionsIntent

Gets AI-powered task suggestions based on context.

**Parameters:**
- `context: String` - Context for suggestions (required)

**Return Value:** `[String]` - Array of suggested task titles

---

### GenerateTaskTitleIntent

Generates a concise task title from a long description using AI.

**Parameters:**
- `description: String` - Long description (required)

**Return Value:** `String` - Generated concise title

---

### CategorizeTaskIntent

Suggests a category for a task using AI.

**Parameters:**
- `taskDescription: String` - Task description (required)

**Return Value:** `String` - Suggested category

---

### DeleteTaskIntent ⭐ NEW

Deletes a task by title.

**Parameters:**
- `taskTitle: String` - Task title (required, must match existing task)

**Return Value:** `String` - Confirmation message

**Example:**
```swift
let intent = DeleteTaskIntent(taskTitle: "Old Task")
let result = try await intent.perform()
// Returns: "Deleted task 'Old Task'"
```

**Siri Phrases:**
- "Delete task in SiriMacApp"
- "Remove activity in SiriMacApp"

---

### UpdateTaskPriorityIntent ⭐ NEW

Updates the priority of a task.

**Parameters:**
- `taskTitle: String` - Task title (required)
- `priority: TaskPriority` - New priority (required)

**Return Value:** `String` - Confirmation message

**Example:**
```swift
let intent = UpdateTaskPriorityIntent(taskTitle: "Important Task", priority: .high)
let result = try await intent.perform()
// Returns: "Updated task 'Important Task' priority to High"
```

**Siri Phrases:**
- "Update task priority in SiriMacApp"
- "Change task priority in SiriMacApp"

---

### SearchTasksIntent ⭐ NEW

Searches for tasks by query.

**Parameters:**
- `query: String` - Search query (required, minimum 2 characters)

**Return Value:** `[String]` - Array of matching task titles

**Search Scope:** Task titles and descriptions (case-insensitive)

**Example:**
```swift
let intent = SearchTasksIntent(query: "meeting")
let result = try await intent.perform()
// Returns: ["Meeting notes", "Schedule meeting"]
```

**Siri Phrases:**
- "Search tasks in SiriMacApp"
- "Find tasks in SiriMacApp"

---

## Note Management Intents

### CreateNoteIntent

Creates a new note with title and content.

**Parameters:**
- `title: String` - Note title (required)
- `content: String` - Note content (required)

**Return Value:** `String` - Confirmation message

**Siri Phrases:**
- "Create a note in SiriMacApp"
- "Add a note in SiriMacApp"

---

### SearchNotesIntent

Searches notes by query.

**Parameters:**
- `query: String` - Search query (required)

**Return Value:** `[String]` - Array of matching note titles

**Siri Phrases:**
- "Search notes in SiriMacApp"
- "Find notes in SiriMacApp"

---

### ViewNotesIntent

Views all notes.

**Parameters:** None

**Return Value:** `[String]` - Array of note titles with creation dates

**Siri Phrases:**
- "View notes in SiriMacApp"
- "Show my notes in SiriMacApp"

---

### EditNoteIntent

Edits a note's title and content.

**Parameters:**
- `noteId: String` - Note ID (required)
- `newTitle: String` - New title (required)
- `newContent: String` - New content (required)

**Return Value:** `String` - Confirmation message

---

### GetNoteDetailsIntent

Gets detailed information about a specific note.

**Parameters:**
- `noteId: String` - Note ID (required)

**Return Value:** `String` - Formatted note details

---

### SummarizeNoteIntent

Summarizes note content using AI.

**Parameters:**
- `noteId: String` - Note ID (required)

**Return Value:** `String` - AI-generated summary

**Siri Phrases:**
- "Summarize note in SiriMacApp"
- "AI summarize note in SiriMacApp"

---

### CreateNoteFromSummaryIntent

Creates a note from summarized text with AI-generated title.

**Parameters:**
- `summary: String` - Summary text (required)
- `originalText: String` - Original text (required)

**Return Value:** `String` - Created note title

---

### CreateTaskFromNoteIntent

Creates a task from note content using AI analysis.

**Parameters:**
- `noteContent: String` - Note content (required)

**Return Value:** `String` - Created task details

---

### CreateMultipleTasksFromNoteIntent

Creates multiple tasks from note content using AI analysis.

**Parameters:**
- `noteContent: String` - Note content (required)

**Return Value:** `String` - Number of tasks created

---

## Project Management Intents ⭐ NEW

### CreateProjectIntent

Creates a new project with name and description.

**Parameters:**
- `projectName: String` - Project name (required, max 100 chars, no duplicates)
- `description: String` - Project description (optional, max 500 chars)

**Return Value:** `String` - Confirmation with project name

**Validation:**
- Project name trimmed and validated for length
- Duplicate name checking (case-insensitive)
- Description length validation

**Example:**
```swift
let intent = CreateProjectIntent(projectName: "iOS App", description: "Main iOS project")
let result = try await intent.perform()
// Returns: "Created project: iOS App"
```

**Siri Phrases:**
- "Create a project in SiriMacApp"
- "Add a new project in SiriMacApp"

---

### ListProjectsIntent

Lists all projects.

**Parameters:** None

**Return Value:** `[String]` - Array of project names

**Example:**
```swift
let intent = ListProjectsIntent()
let result = try await intent.perform()
// Returns: ["Project 1", "Project 2", ...]
```

**Siri Phrases:**
- "List projects in SiriMacApp"
- "Show my projects in SiriMacApp"

---

### AddTaskToProjectIntent

Adds an existing task to a project.

**Parameters:**
- `taskTitle: String` - Task title (required, must match existing task)
- `projectName: String` - Project name (required, must match existing project)

**Return Value:** `String` - Confirmation message

**Features:**
- Case-insensitive matching for both task and project
- Duplicate prevention with informative message
- Clear error messages if task/project not found

**Example:**
```swift
let intent = AddTaskToProjectIntent(taskTitle: "Implement feature", projectName: "iOS App")
let result = try await intent.perform()
// Returns: "Added task 'Implement feature' to project 'iOS App'"
```

**Siri Phrases:**
- "Add task to project in SiriMacApp"
- "Assign task to project in SiriMacApp"

---

### GetProjectStatisticsIntent

Gets statistics for a project.

**Parameters:**
- `projectName: String` - Project name (required)

**Return Value:** `String` - Formatted statistics including:
- Total tasks
- Completed tasks
- Pending tasks
- Completion percentage

**Example:**
```swift
let intent = GetProjectStatisticsIntent(projectName: "iOS App")
let result = try await intent.perform()
// Returns: Multi-line formatted statistics
```

**Siri Phrases:**
- "Get project statistics in SiriMacApp"
- "Show project progress in SiriMacApp"

---

## AI Feature Intents

### SummarizeTextIntent

Summarizes long text using AI.

**Parameters:**
- `text: String` - Text to summarize (required, minimum 10 characters)

**Return Value:** `String` - AI-generated summary

**Siri Phrases:**
- "Summarize this text in SiriMacApp"
- "AI summarize in SiriMacApp"

---

### ConversationalAIIntent

Provides natural language AI interaction.

**Parameters:**
- `userInput: String` - User question or command (required)

**Return Value:** `String` - AI response

**Siri Phrases:**
- "Ask AI in SiriMacApp"
- "AI assistant in SiriMacApp"

---

### SuggestReminderIntent

Suggests a reminder time based on content using AI.

**Parameters:**
- `text: String` - Text to analyze (required)

**Return Value:** `String` - Suggested reminder time

**Siri Phrases:**
- "Suggest reminder in SiriMacApp"
- "AI suggest reminder in SiriMacApp"

---

## File Management Intents ⭐ NEW

### AttachFileToTaskIntent

Attaches a file to a task.

**Parameters:**
- `taskTitle: String` - Task title (required, must match existing task)
- `filePath: String` - File path (required, must exist and be readable)
- `fileName: String?` - File name (optional, defaults to path basename)

**Return Value:** `String` - Confirmation message

**Validation:**
- File existence check
- File size validation (max 100MB)
- File permissions check
- Task existence check

**Example:**
```swift
let intent = AttachFileToTaskIntent(
    taskTitle: "Review document",
    filePath: "/Users/user/Documents/report.pdf",
    fileName: nil
)
let result = try await intent.perform()
// Returns: "Attached file 'report.pdf' to task 'Review document'"
```

**Siri Phrases:**
- "Attach file to task in SiriMacApp"
- "Add file to task in SiriMacApp"

---

### ListAttachedFilesIntent

Lists files attached to a task or note.

**Parameters:**
- `itemTitle: String` - Task or note title (required)
- `itemType: AttachmentItemType` - Item type: `.task` or `.note` (default: .task)

**Return Value:** `[String]` - Array of file names

**Note:** Note attachments not yet supported - returns empty list with message.

**Example:**
```swift
let intent = ListAttachedFilesIntent(itemTitle: "Review document", itemType: .task)
let result = try await intent.perform()
// Returns: ["report.pdf", "notes.txt"]
```

**Siri Phrases:**
- "List attached files in SiriMacApp"
- "Show files attached to task in SiriMacApp"

---

## Error Handling

### Standard Error Pattern

All intents use consistent error handling:

```swift
guard !parameter.isEmpty else {
    throw $parameter.needsValueError("Parameter cannot be empty")
}
```

### Common Error Types

1. **Missing Parameter**
   - Error: `needsValueError("Parameter cannot be empty")`
   - User Action: Provide the required parameter

2. **Not Found**
   - Error: `needsValueError("Task 'X' not found")`
   - User Action: Check task/project name or create it first

3. **Invalid Value**
   - Error: `needsValueError("Value must be between X and Y")`
   - User Action: Provide a valid value

4. **File Issues**
   - Error: `needsValueError("File not found at path: X")`
   - User Action: Check file path and permissions

---

## Return Values

### Current Pattern

**Simple Returns:**
- Single result: `String` - Human-readable confirmation
- List results: `[String]` - Array of items (titles, names, etc.)

**Example Return Values:**
```swift
// Single value
"Created project: iOS App"

// Array value
["Task 1", "Task 2", "Task 3"]

// Formatted statistics
"""
Project: iOS App
Total Tasks: 10
Completed: 7
Pending: 3
Completion: 70.0%
"""
```

### Future Enhancement (Phase 7)

Structured return types using `AppEntity`:
- `TaskInfo` - Task with ID, title, priority, status
- `ProjectInfo` - Project with ID, name, task count
- `FileAttachmentInfo` - File with ID, name, size

---

## Intent Summary Table

| Intent | Category | Parameters | Returns | Shortcut |
|--------|----------|------------|---------|----------|
| CreateTaskIntent | Task | title, priority | String | ✅ |
| CreateTodoIntent | Task | title, priority | String | ✅ |
| ListTasksIntent | Task | - | [String] | ✅ |
| CompleteTaskIntent | Task | taskId | String | ✅ |
| DeleteTaskIntent | Task | taskTitle | String | ✅ |
| UpdateTaskPriorityIntent | Task | taskTitle, priority | String | ✅ |
| SearchTasksIntent | Task | query | [String] | ✅ |
| CreateSmartTaskIntent | Task | description | String | ✅ |
| GetTaskSuggestionsIntent | Task | context | [String] | ✅ |
| GenerateTaskTitleIntent | Task | description | String | ✅ |
| CategorizeTaskIntent | Task | taskDescription | String | ✅ |
| CreateNoteIntent | Note | title, content | String | ✅ |
| SearchNotesIntent | Note | query | [String] | ✅ |
| ViewNotesIntent | Note | - | [String] | ✅ |
| EditNoteIntent | Note | noteId, newTitle, newContent | String | ❌ |
| GetNoteDetailsIntent | Note | noteId | String | ❌ |
| SummarizeNoteIntent | Note | noteId | String | ✅ |
| CreateNoteFromSummaryIntent | Note | summary, originalText | String | ❌ |
| CreateTaskFromNoteIntent | Note | noteContent | String | ❌ |
| CreateMultipleTasksFromNoteIntent | Note | noteContent | String | ❌ |
| CreateProjectIntent | Project | projectName, description | String | ✅ |
| ListProjectsIntent | Project | - | [String] | ✅ |
| AddTaskToProjectIntent | Project | taskTitle, projectName | String | ✅ |
| GetProjectStatisticsIntent | Project | projectName | String | ✅ |
| SummarizeTextIntent | AI | text | String | ✅ |
| ConversationalAIIntent | AI | userInput | String | ✅ |
| SuggestReminderIntent | AI | text | String | ✅ |
| AttachFileToTaskIntent | File | taskTitle, filePath, fileName? | String | ✅ |
| ListAttachedFilesIntent | File | itemTitle, itemType | [String] | ✅ |

**Total**: 27 intents  
**With Shortcuts**: 21 intents (78%)  
**Without Shortcuts**: 6 intents (low-priority operations)

---

## Usage in Shortcuts App

### Adding Intents to Shortcuts

1. Open Shortcuts app
2. Create new shortcut
3. Search for "SiriMacApp" or intent name
4. Add intent to workflow
5. Configure parameters
6. Connect to other actions using return values

### Parameter Configuration

**Static Values:**
- Enter text directly in parameter field
- Select from enum options (Priority, ItemType)

**Dynamic Values:**
- Use variables from previous actions
- Use shortcut input
- Chain multiple intents together

### Example Workflow

**Morning Routine:**
```
1. List Projects → Get project names
2. For Each Project → Loop through projects
   3. Get Project Statistics → Show progress
4. List Tasks → Get today's tasks
5. Get Task Suggestions → AI suggestions
```

---

## Best Practices

### Parameter Validation
- Always validate required parameters
- Provide helpful error messages
- Check for duplicates where applicable

### Error Messages
- Be specific about what went wrong
- Suggest how to fix the issue
- Include the invalid value in the message

### Return Values
- Keep messages concise but informative
- Include relevant identifiers (task titles, project names)
- Format statistics for readability

---

**Document Status**: ✅ Complete  
**Last Updated**: 2025-01-22  
**Coverage**: 27/27 intents documented

