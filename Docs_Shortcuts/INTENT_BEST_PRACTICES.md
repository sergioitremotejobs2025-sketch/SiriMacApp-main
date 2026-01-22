# 📘 App Intents Best Practices Guide

**Date**: 2025-01-22  
**Purpose**: Guidelines for implementing and maintaining App Intents in SiriMacApp

---

## Table of Contents

1. [Intent Structure](#intent-structure)
2. [Parameter Design](#parameter-design)
3. [Error Handling](#error-handling)
4. [Return Values](#return-values)
5. [Performance](#performance)
6. [Testing](#testing)
7. [Documentation](#documentation)

---

## Intent Structure

### Basic Structure

Every App Intent should follow this structure:

```swift
@available(macOS 13.0, *)
struct MyIntent: AppIntent {
    // 1. Title and Description
    static let title = LocalizedStringResource("Intent Title")
    static let description = IntentDescription("Clear description of what the intent does")
    
    // 2. Parameters with descriptions
    @Parameter(
        title: "Parameter Name",
        description: "Helpful description of the parameter"
    )
    var parameterName: ParameterType
    
    // 3. Initializers
    init() {
        // Default values
    }
    
    init(parameterName: ParameterType) {
        self.parameterName = parameterName
    }
    
    // 4. Perform function
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<ReturnType> {
        // Validation
        // Business logic
        // Return result
    }
}
```

### Required Components

1. ✅ **Availability Check**: Always use `@available(macOS 13.0, *)`
2. ✅ **Title**: Use `LocalizedStringResource` for internationalization
3. ✅ **Description**: Clear, concise description for users
4. ✅ **Parameter Descriptions**: Help users understand each parameter
5. ✅ **Error Handling**: Always validate inputs

---

## Parameter Design

### Parameter Types

**Use appropriate types:**
- `String` - For text input
- `AppEnum` - For fixed options (Priority, ItemType)
- `Int/Double` - For numeric values
- `Optional` types - For optional parameters

### Parameter Naming

**Best Practices:**
- ✅ Use clear, descriptive names
- ✅ Use camelCase
- ✅ Avoid abbreviations

**Examples:**
```swift
@Parameter(title: "Task Title")  // ✅ Good
var taskTitle: String

@Parameter(title: "TT")  // ❌ Bad - too abbreviated
var tt: String
```

### Parameter Descriptions

**Always include descriptions:**
```swift
@Parameter(
    title: "Project Name",
    description: "The name of the project (max 100 characters)"
)
var projectName: String
```

**Description Guidelines:**
- Explain what the parameter is for
- Include validation rules (max length, format, etc.)
- Mention case-sensitivity if relevant
- Note if it's optional (or use Optional type)

### Default Values

**Use defaults where appropriate:**
```swift
@Parameter(title: "Priority", default: .medium)
var priority: TaskPriority

@Parameter(title: "Item Type", default: AttachmentItemType.task)
var itemType: AttachmentItemType
```

**When to use defaults:**
- ✅ Common values (e.g., medium priority)
- ✅ Non-critical optional parameters
- ✅ Fallback values

---

## Error Handling

### Error Message Standards

**Format:** `"[Error description]. [Recovery suggestion]."`

**Examples:**
```swift
// ✅ Good - Includes recovery suggestion
throw $taskTitle.needsValueError(
    "Task '\(taskTitle)' not found. Please check the task title or list tasks to see available tasks."
)

// ❌ Bad - No recovery suggestion
throw $taskTitle.needsValueError("Task not found")
```

### Validation Patterns

**Always validate required parameters:**
```swift
// Check for empty values
guard !parameter.isEmpty else {
    throw $parameter.needsValueError("Parameter cannot be empty. Please provide a value.")
}

// Check length limits
guard parameter.count <= maxLength else {
    throw $parameter.needsValueError("Parameter must be \(maxLength) characters or less.")
}

// Check minimum length
guard parameter.count >= minLength else {
    throw $parameter.needsValueError("Parameter must be at least \(minLength) characters.")
}
```

### Common Error Scenarios

**Not Found:**
```swift
guard let item = findItem(by: identifier) else {
    throw $identifier.needsValueError(
        "Item '\(identifier)' not found. Please check the identifier or list items to see available options."
    )
}
```

**Duplicate:**
```swift
if exists(itemName: name) {
    throw $name.needsValueError(
        "Item '\(name)' already exists. Please use a different name."
    )
}
```

**Invalid Format:**
```swift
guard isValidFormat(input) else {
    throw $input.needsValueError(
        "Invalid format. Expected: [format description]. Got: \(input)."
    )
}
```

---

## Return Values

### Return Value Types

**Current Pattern (Simple):**
- Single result: `String`
- List results: `[String]`

**Future Pattern (Structured):**
- Use `AppEntity` for rich data structures
- Return objects with multiple properties

### Dialog Messages

**Always provide informative dialogs:**
```swift
// ✅ Good - Specific and informative
dialog: IntentDialog("Created project '\(project.name)'")

// ✅ Good - Includes count
dialog: IntentDialog("Found \(projects.count) project\(projects.count == 1 ? "" : "s")")

// ❌ Bad - Too generic
dialog: IntentDialog("Success")
```

### Return Value Format

**Single Value:**
```swift
return .result(
    value: "Created activity: \(title)",
    dialog: IntentDialog("Created activity: \(title)")
)
```

**List Value:**
```swift
return .result(
    value: taskTitles,
    dialog: IntentDialog("Found \(tasks.count) task\(tasks.count == 1 ? "" : "s")")
)
```

**Formatted Statistics:**
```swift
let statisticsText = """
Project: \(project.name)
Total Tasks: \(stats.totalTasks)
Completed: \(stats.completedTasks)
Completion: \(String(format: "%.1f", stats.completionPercentage))%
"""

return .result(
    value: statisticsText,
    dialog: IntentDialog("Project '\(project.name)': \(stats.completedTasks)/\(stats.totalTasks) tasks completed")
)
```

---

## Performance

### Async Operations

**Always use async/await:**
```swift
func perform() async throws -> some IntentResult {
    // ✅ Good - Proper async
    let tasks = await TaskManager.shared.tasks
    
    // ✅ Good - Async manager calls
    let result = await Manager.shared.operation()
}
```

### MainActor Usage

**Access @MainActor managers:**
```swift
// ✅ Good - Direct async access
let tasks = await TaskManager.shared.tasks

// ✅ Good - Manager methods are async
let project = await ProjectManager.shared.createProject(name: name)
```

### Caching Considerations

**For expensive operations:**
- Cache results where appropriate
- Invalidate cache when data changes
- Consider memory usage

---

## Testing

### Unit Testing

**Test all validation paths:**
```swift
func testEmptyTitle() {
    let intent = CreateTaskIntent(title: "")
    // Assert error thrown
}

func testInvalidLength() {
    let intent = CreateProjectIntent(projectName: String(repeating: "a", count: 101))
    // Assert error thrown
}
```

### Integration Testing

**Test with actual managers:**
```swift
func testCreateProject() async {
    let intent = CreateProjectIntent(projectName: "Test")
    let result = try await intent.perform()
    // Verify project created
    let projects = await ProjectManager.shared.projects
    XCTAssertTrue(projects.contains { $0.name == "Test" })
}
```

### Error Scenario Testing

**Test all error cases:**
- Empty parameters
- Invalid formats
- Not found scenarios
- Duplicate entries
- Permission errors

---

## Documentation

### Intent Documentation

**Each intent should have:**
1. Clear title and description
2. Parameter documentation
3. Return value documentation
4. Error scenarios documented
5. Example usage

### Code Comments

**Comment complex logic:**
```swift
// Check for duplicate project name (case-insensitive)
let projects = await ProjectManager.shared.projects
if projects.contains(where: { $0.name.lowercased() == trimmedName.lowercased() }) {
    throw $projectName.needsValueError("Duplicate project name")
}
```

### API Documentation

**Keep INTENT_API_DOCUMENTATION.md updated:**
- Add new intents immediately
- Document all parameters
- Include examples
- Document error scenarios

---

## App Shortcuts Configuration

### Natural Language Phrases

**Provide multiple variations:**
```swift
phrases: [
    // Preferred phrasing
    "Create a project in ${applicationName}",
    "Add a new project in ${applicationName}",
    // Alternative phrasing
    "New project in ${applicationName}",
    "Make a project in ${applicationName}"
]
```

**Phrase Guidelines:**
- Start with action verbs (Create, Add, Get, List, etc.)
- Include "${applicationName}" for context
- Provide 3-5 variations
- Use natural, conversational language

### System Images

**Choose appropriate SF Symbols:**
- Tasks: `checkmark.circle`, `list.bullet`
- Projects: `folder`, `folder.badge.plus`
- Files: `paperclip`, `doc.on.doc`
- Search: `magnifyingglass`
- AI: `brain.head.profile`, `lightbulb`
- Stats: `chart.bar`

---

## Code Quality Checklist

Before submitting an intent:

- [ ] Availability check (`@available(macOS 13.0, *)`)
- [ ] Title and description are clear
- [ ] Parameters have descriptions
- [ ] All inputs validated
- [ ] Error messages include recovery suggestions
- [ ] Dialog messages are informative
- [ ] Return values are properly formatted
- [ ] Intent registered in Info.plist
- [ ] App Shortcut added with phrases
- [ ] Documentation updated
- [ ] No linter errors

---

## Common Pitfalls

### ❌ Avoid

1. **Missing validation:**
   ```swift
   // ❌ Bad - No validation
   let task = await TaskManager.shared.createTask(title: title, priority: priority)
   ```

2. **Vague error messages:**
   ```swift
   // ❌ Bad
   throw $name.needsValueError("Error")
   ```

3. **Missing parameter descriptions:**
   ```swift
   // ❌ Bad
   @Parameter(title: "Name")
   var name: String
   ```

4. **Poor dialog messages:**
   ```swift
   // ❌ Bad
   dialog: IntentDialog("Done")
   ```

### ✅ Do Instead

1. **Validate inputs:**
   ```swift
   // ✅ Good
   guard !title.isEmpty else {
       throw $title.needsValueError("Title cannot be empty")
   }
   ```

2. **Helpful error messages:**
   ```swift
   // ✅ Good
   throw $name.needsValueError("Project '\(name)' not found. Please check the name or list projects.")
   ```

3. **Descriptive parameters:**
   ```swift
   // ✅ Good
   @Parameter(
       title: "Project Name",
       description: "The name of the project (max 100 characters)"
   )
   var projectName: String
   ```

4. **Informative dialogs:**
   ```swift
   // ✅ Good
   dialog: IntentDialog("Created project '\(project.name)'")
   ```

---

## Maintenance Guidelines

### When Adding New Intents

1. Follow the structure template
2. Add to Info.plist
3. Add App Shortcut with phrases
4. Update API documentation
5. Test manually in Shortcuts app

### When Modifying Existing Intents

1. Maintain backward compatibility
2. Update documentation
3. Test all scenarios
4. Check Info.plist registration

### Version Management

- Document breaking changes
- Maintain deprecation warnings
- Keep migration guides for major changes

---

**Last Updated**: 2025-01-22  
**Version**: 1.0

