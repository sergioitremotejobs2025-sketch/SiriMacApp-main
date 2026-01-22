# 📝 Adding New App Intents Guide

**Date**: 2025-01-22  
**Purpose**: Step-by-step guide for adding new App Intents to SiriMacApp

---

## Table of Contents

1. [Prerequisites](#prerequisites)
2. [Step-by-Step Process](#step-by-step-process)
3. [Code Template](#code-template)
4. [Registration Steps](#registration-steps)
5. [Testing Checklist](#testing-checklist)

---

## Prerequisites

Before adding a new intent, ensure:
- ✅ You understand the functionality to expose
- ✅ The manager method exists and is thread-safe (`@MainActor`)
- ✅ You have reviewed existing intents for patterns
- ✅ You understand the user use case

---

## Step-by-Step Process

### Step 1: Implement the Intent

**Location**: `Sources/SiriMacApp/AppIntents.swift`

Use the [Code Template](#code-template) below as a starting point.

### Step 2: Register in Info.plist

**Location**: `Sources/SiriMacApp/Info.plist`

Add your intent to the `NSAppIntents` array.

### Step 3: Add App Shortcut

**Location**: `Sources/SiriMacApp/AppIntents.swift` → `SiriMacAppShortcuts`

Add an `AppShortcut` entry with phrases.

### Step 4: Update Documentation

- Update `INTENT_API_DOCUMENTATION.md`
- Add examples if needed

### Step 5: Test

- Test manually in Shortcuts app
- Verify Siri phrases work
- Test error scenarios

---

## Code Template

### Basic Intent Template

```swift
@available(macOS 13.0, *)
struct MyNewIntent: AppIntent {
    // 1. Title and Description
    static let title = LocalizedStringResource("My New Intent")
    static let description = IntentDescription("Brief description of what this intent does")
    
    // 2. Parameters
    @Parameter(
        title: "Parameter Name",
        description: "Description of what this parameter is for"
    )
    var parameterName: ParameterType
    
    // Add more parameters as needed
    @Parameter(
        title: "Optional Parameter",
        description: "Optional parameter description"
    )
    var optionalParam: String?
    
    // 3. Initializers
    init() {
        self.parameterName = ""
        self.optionalParam = nil
    }
    
    init(parameterName: ParameterType, optionalParam: String? = nil) {
        self.parameterName = parameterName
        self.optionalParam = optionalParam
    }
    
    // 4. Perform Function
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        // Step 1: Validate inputs
        guard !parameterName.isEmpty else {
            throw $parameterName.needsValueError(
                "Parameter cannot be empty. Please provide a value."
            )
        }
        
        // Step 2: Perform business logic
        let result = await Manager.shared.operation(parameter: parameterName)
        
        // Step 3: Return result
        return .result(
            value: "Operation completed: \(result)",
            dialog: IntentDialog("Successfully completed operation: \(result)")
        )
    }
}
```

### Example: Creating a New Intent

Let's create a `GetTaskDetailsIntent`:

```swift
@available(macOS 13.0, *)
struct GetTaskDetailsIntent: AppIntent {
    static let title = LocalizedStringResource("Get Task Details")
    static let description = IntentDescription("Get detailed information about a specific task")
    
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
        // Validate input
        guard !taskTitle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            throw $taskTitle.needsValueError(
                "Task title cannot be empty. Please provide a task title."
            )
        }
        
        // Find the task
        let tasks = await TaskManager.shared.tasks
        let trimmedTitle = taskTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        guard let task = tasks.first(where: { 
            $0.title.lowercased() == trimmedTitle.lowercased() 
        }) else {
            throw $taskTitle.needsValueError(
                "Task '\(taskTitle)' not found. Please check the task title or list tasks to see available tasks."
            )
        }
        
        // Format details
        let details = """
        Title: \(task.title)
        Description: \(task.description ?? "No description")
        Priority: \(task.priority.displayName)
        Status: \(task.isCompleted ? "Completed" : "Pending")
        Created: \(task.createdAt.formatted(date: .abbreviated, time: .shortened))
        ID: \(task.id)
        """
        
        return .result(
            value: details,
            dialog: IntentDialog("Task details for: \(task.title)")
        )
    }
}
```

---

## Registration Steps

### Step 1: Add to Info.plist

**File**: `Sources/SiriMacApp/Info.plist`

Find the `NSAppIntents` array and add a new dictionary:

```xml
<dict>
    <key>NSAppIntentsName</key>
    <string>GetTaskDetailsIntent</string>
    <key>NSAppIntentsTitle</key>
    <string>Get Task Details</string>
    <key>NSAppIntentsDescription</key>
    <string>Get detailed information about a specific task</string>
</dict>
```

**Important**: Add entries in alphabetical order or at the end of the array for consistency.

### Step 2: Add App Shortcut

**File**: `Sources/SiriMacApp/AppIntents.swift`

Find the `appShortcuts` array in `SiriMacAppShortcuts` and add:

```swift
AppShortcut(
    intent: GetTaskDetailsIntent(),
    phrases: [
        "Get task details in ${applicationName}",
        "Show task information in ${applicationName}",
        "Task details in ${applicationName}",
        "View task in ${applicationName}"
    ],
    shortTitle: "Get Task Details",
    systemImageName: "info.circle"
),
```

**Phrase Guidelines:**
- Use action verbs (Get, Show, View, List, etc.)
- Include `${applicationName}` for context
- Provide 3-5 natural variations
- Test with Siri to ensure recognition

**System Image Guidelines:**
- Use SF Symbols (e.g., `info.circle`, `doc.text`, `magnifyingglass`)
- Match the intent's purpose
- Keep consistent with existing intents

---

## Testing Checklist

### Pre-Commit Testing

- [ ] **Compilation**: Code compiles without errors
- [ ] **Linter**: No linter warnings or errors
- [ ] **Parameter Validation**: All validations work correctly
- [ ] **Error Messages**: Error messages are clear and helpful

### Shortcuts App Testing

- [ ] **Discovery**: Intent appears in Shortcuts app library
- [ ] **Adding**: Can add intent to a shortcut
- [ ] **Parameters**: Parameters are visible and configurable
- [ ] **Execution**: Intent executes successfully
- [ ] **Return Values**: Return values are accessible in workflow

### Siri Testing

- [ ] **Phrase Recognition**: Siri recognizes at least one phrase
- [ ] **Voice Command**: Can execute via voice command
- [ ] **Parameter Input**: Can provide parameters via voice

### Error Scenario Testing

- [ ] **Empty Parameters**: Appropriate error for empty required parameters
- [ ] **Invalid Values**: Appropriate error for invalid values
- [ ] **Not Found**: Appropriate error when item not found
- [ ] **Recovery**: Error messages suggest how to fix issues

### Edge Cases

- [ ] **Empty Lists**: Handles empty data gracefully
- [ ] **Special Characters**: Handles special characters in input
- [ ] **Long Text**: Handles long text input appropriately
- [ ] **Unicode**: Handles Unicode characters correctly

---

## Common Patterns

### Pattern 1: Finding by Title (Case-Insensitive)

```swift
let items = await Manager.shared.items
let trimmedTitle = title.trimmingCharacters(in: .whitespacesAndNewlines)
guard let item = items.first(where: { 
    $0.title.lowercased() == trimmedTitle.lowercased() 
}) else {
    throw $title.needsValueError("Item '\(title)' not found. ...")
}
```

### Pattern 2: Validating Length

```swift
let trimmed = input.trimmingCharacters(in: .whitespacesAndNewlines)
guard trimmed.count <= maxLength else {
    throw $input.needsValueError("Input must be \(maxLength) characters or less.")
}
```

### Pattern 3: Checking for Duplicates

```swift
let existing = await Manager.shared.items
if existing.contains(where: { $0.name.lowercased() == trimmedName.lowercased() }) {
    throw $name.needsValueError("Item '\(name)' already exists. ...")
}
```

### Pattern 4: Formatting Statistics

```swift
let statsText = """
Item: \(item.name)
Total: \(stats.total)
Completed: \(stats.completed)
Completion: \(String(format: "%.1f", stats.percentage))%
"""
```

---

## Troubleshooting

### Intent Not Appearing in Library
**Possible Causes:**
- Not registered in Info.plist
- Info.plist format incorrect
- App needs to be reinstalled
- Shortcuts app cache needs clearing

**Solution:**
1. Verify Info.plist entry matches intent struct name exactly
2. Rebuild and reinstall app
3. Restart Shortcuts app

### Siri Not Recognizing Phrases
**Possible Causes:**
- Phrases not natural enough
- Missing `${applicationName}` context
- Too many variations
- Siri needs time to index

**Solution:**
1. Simplify phrases to be more natural
2. Test with direct app name instead of variable
3. Wait 24 hours for Siri to index
4. Try different phrase patterns

### Parameters Not Configurable
**Possible Causes:**
- Parameter type not supported
- Missing parameter description
- Parameter validation too strict

**Solution:**
1. Check parameter type is supported
2. Ensure description is provided
3. Review validation logic

---

## Example: Complete Implementation

Here's a complete example of adding a new intent from scratch:

### Intent: UpdateTaskDescriptionIntent

**1. Implement Intent:**
```swift
@available(macOS 13.0, *)
struct UpdateTaskDescriptionIntent: AppIntent {
    static let title = LocalizedStringResource("Update Task Description")
    static let description = IntentDescription("Update the description of a task")
    
    @Parameter(
        title: "Task Title",
        description: "The title of the task to update"
    )
    var taskTitle: String
    
    @Parameter(
        title: "New Description",
        description: "The new description for the task"
    )
    var newDescription: String
    
    init() {
        self.taskTitle = ""
        self.newDescription = ""
    }
    
    init(taskTitle: String, newDescription: String) {
        self.taskTitle = taskTitle
        self.newDescription = newDescription
    }
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String> {
        guard !taskTitle.isEmpty else {
            throw $taskTitle.needsValueError("Task title cannot be empty")
        }
        
        let tasks = await TaskManager.shared.tasks
        guard let task = tasks.first(where: { 
            $0.title.lowercased() == taskTitle.lowercased() 
        }) else {
            throw $taskTitle.needsValueError("Task '\(taskTitle)' not found")
        }
        
        let result = await TaskManager.shared.updateTaskAsync(
            id: task.id,
            title: nil,
            description: newDescription,
            priority: nil
        )
        
        guard result.success else {
            throw $taskTitle.needsValueError("Failed to update task description")
        }
        
        return .result(
            value: "Updated description for task '\(task.title)'",
            dialog: IntentDialog("Updated description for task '\(task.title)'")
        )
    }
}
```

**2. Add to Info.plist:**
```xml
<dict>
    <key>NSAppIntentsName</key>
    <string>UpdateTaskDescriptionIntent</string>
    <key>NSAppIntentsTitle</key>
    <string>Update Task Description</string>
    <key>NSAppIntentsDescription</key>
    <string>Update the description of a task</string>
</dict>
```

**3. Add App Shortcut:**
```swift
AppShortcut(
    intent: UpdateTaskDescriptionIntent(),
    phrases: [
        "Update task description in ${applicationName}",
        "Change task description in ${applicationName}",
        "Edit task description in ${applicationName}"
    ],
    shortTitle: "Update Task Description",
    systemImageName: "text.bubble"
),
```

**4. Update Documentation:**
Add entry to `INTENT_API_DOCUMENTATION.md` with:
- Parameters
- Return value
- Example usage
- Error scenarios

---

## Next Steps

After adding your intent:
1. ✅ Test thoroughly in Shortcuts app
2. ✅ Test with Siri voice commands
3. ✅ Update API documentation
4. ✅ Consider adding unit tests
5. ✅ Document any special considerations

---

**Last Updated**: 2025-01-22  
**Version**: 1.0

