# 📱 macOS Shortcuts Integration Plan for SiriMacApp

## 📋 Table of Contents
1. [Executive Summary](#executive-summary)
2. [Current State Assessment](#current-state-assessment)
3. [Integration Goals](#integration-goals)
4. [Implementation Plan](#implementation-plan)
5. [App Intent Enhancements](#app-intent-enhancements)
6. [Shortcuts App Configuration](#shortcuts-app-configuration)
7. [Testing Strategy](#testing-strategy)
8. [User Experience Improvements](#user-experience-improvements)
9. [Implementation Timeline](#implementation-timeline)
10. [Success Metrics](#success-metrics)
11. [Risk Mitigation](#risk-mitigation)
12. [Documentation Requirements](#documentation-requirements)

---

## 🎯 Executive Summary

This document outlines a comprehensive plan to integrate **SiriMacApp** (AI macOS App) with macOS Shortcuts app, enabling users to create powerful automation workflows that leverage the app's AI-powered task management, note-taking, and text processing capabilities.

### Key Objectives
- Expose all major app features as App Intents
- Ensure seamless integration with macOS Shortcuts app
- Provide rich parameterization and return values for complex workflows
- Enable users to build custom automation shortcuts
- Support both Siri voice commands and Shortcuts visual builder

---

## 📊 Current State Assessment

### ✅ Already Implemented

#### App Intents Framework
- **Framework**: AppIntents framework properly imported and configured
- **AppShortcutsProvider**: `SiriMacAppShortcuts` struct implements `AppShortcutsProvider`
- **Info.plist Configuration**: Basic intents registered in `NSAppIntents` array

#### Existing App Intents (16 intents)

**Task Management (4 intents)**
- ✅ `CreateTaskIntent` - Create a task with title and priority
- ✅ `CreateTodoIntent` - Create a todo item
- ✅ `ListTasksIntent` - List all tasks
- ✅ `CompleteTaskIntent` - Mark task as completed
- ✅ `CreateSmartTaskIntent` - Create task with AI-determined priority
- ✅ `GetTaskSuggestionsIntent` - Get AI-powered task suggestions
- ✅ `GenerateTaskTitleIntent` - Generate concise title from description
- ✅ `CategorizeTaskIntent` - Suggest category using AI

**Note Management (6 intents)**
- ✅ `CreateNoteIntent` - Create note with title and content
- ✅ `SearchNotesIntent` - Search notes by query
- ✅ `ViewNotesIntent` - View all notes
- ✅ `EditNoteIntent` - Edit note title and content
- ✅ `GetNoteDetailsIntent` - Get detailed note information
- ✅ `SummarizeNoteIntent` - Summarize note content using AI
- ✅ `CreateNoteFromSummaryIntent` - Create note from summarized text
- ✅ `CreateTaskFromNoteIntent` - Create task from note content
- ✅ `CreateMultipleTasksFromNoteIntent` - Create multiple tasks from note

**AI Features (3 intents)**
- ✅ `SummarizeTextIntent` - Summarize long text using AI
- ✅ `ConversationalAIIntent` - Natural language AI interaction
- ✅ `SuggestReminderIntent` - Suggest reminder time based on content

### ❌ Missing App Intents

**Project Management (0 intents)** ⚠️ HIGH PRIORITY
- ❌ Create Project
- ❌ List Projects
- ❌ Add Task to Project
- ❌ Get Project Statistics
- ❌ Delete Project

**Weather Integration (0 intents)** ⚠️ MEDIUM PRIORITY
- ❌ Get Current Weather
- ❌ Get Weather Forecast
- ❌ Get Weather by Location

**File Management (0 intents)** ⚠️ MEDIUM PRIORITY
- ❌ Attach File to Task
- ❌ Attach File to Note
- ❌ Download File
- ❌ List Attached Files

**Advanced Task Operations (0 intents)** ⚠️ LOW PRIORITY
- ❌ Delete Task
- ❌ Update Task Priority
- ❌ Assign Task to Project
- ❌ Search Tasks

**System Integration (0 intents)** ⚠️ LOW PRIORITY
- ❌ Get App Statistics
- ❌ Export Tasks
- ❌ Import Tasks
- ❌ Backup Data

---

## 🎯 Integration Goals

### Primary Goals
1. **Feature Completeness**: Expose all major app features as App Intents
2. **Workflow Enablement**: Allow users to create complex multi-step shortcuts
3. **Parameter Richness**: Provide comprehensive parameter options for flexibility
4. **Return Value Clarity**: Return structured data for use in subsequent shortcut steps
5. **Error Handling**: Implement robust error handling and user feedback

### Secondary Goals
1. **Performance**: Ensure intents execute efficiently in background
2. **Accessibility**: Support Voice Control and accessibility features
3. **Localization**: Prepare for future internationalization
4. **Documentation**: Provide clear examples and use cases

---

## 📋 Implementation Plan

### Phase 1: Assessment & Preparation (Week 1)

#### 1.1 Current Implementation Review
- [ ] Audit all existing App Intents for completeness
- [ ] Review `AppIntents.swift` for code quality and patterns
- [ ] Verify `Info.plist` configuration matches implementations
- [ ] Test existing intents in Shortcuts app
- [ ] Document any issues or limitations

#### 1.2 Requirements Gathering
- [ ] Identify all manager classes that need intent coverage
- [ ] Map manager methods to potential intents
- [ ] Define parameter requirements for each intent
- [ ] Design return value structures

#### 1.3 Architecture Design
- [ ] Review manager interfaces for thread-safety
- [ ] Design intent parameter entities
- [ ] Plan error handling strategy
- [ ] Design return value structures

**Deliverables:**
- Current state audit report
- Gap analysis document
- Architecture design document

---

### Phase 2: Core Missing Intents - Projects (Week 2)

#### 2.1 Project Management Intents
Implement the following App Intents:

**CreateProjectIntent**
```swift
@available(macOS 13.0, *)
struct CreateProjectIntent: AppIntent {
    static let title = LocalizedStringResource("Create Project")
    static let description = IntentDescription("Create a new project with name and description")
    
    @Parameter(title: "Project Name")
    var projectName: String
    
    @Parameter(title: "Description")
    var description: String
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String>
}
```

**ListProjectsIntent**
```swift
@available(macOS 13.0, *)
struct ListProjectsIntent: AppIntent {
    static let title = LocalizedStringResource("List Projects")
    static let description = IntentDescription("List all projects")
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<[String]>
}
```

**AddTaskToProjectIntent**
```swift
@available(macOS 13.0, *)
struct AddTaskToProjectIntent: AppIntent {
    static let title = LocalizedStringResource("Add Task to Project")
    static let description = IntentDescription("Add an existing task to a project")
    
    @Parameter(title: "Task Title")
    var taskTitle: String
    
    @Parameter(title: "Project Name")
    var projectName: String
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String>
}
```

**GetProjectStatisticsIntent**
```swift
@available(macOS 13.0, *)
struct GetProjectStatisticsIntent: AppIntent {
    static let title = LocalizedStringResource("Get Project Statistics")
    static let description = IntentDescription("Get statistics for a project")
    
    @Parameter(title: "Project Name")
    var projectName: String
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String>
}
```

#### 2.2 Testing
- [ ] Unit tests for each intent
- [ ] Integration tests with ProjectManager
- [ ] Manual testing in Shortcuts app
- [ ] Error scenario testing

**Deliverables:**
- 4 new Project Management intents
- Complete test suite
- Documentation updates

---

### Phase 3: Weather Integration Intents (Week 3)

#### 3.1 Weather Intents
Verify WeatherManager integration and create intents:

**GetWeatherIntent** (may already exist - verify)
```swift
@available(macOS 13.0, *)
struct GetWeatherIntent: AppIntent {
    static let title = LocalizedStringResource("Get Weather")
    static let description = IntentDescription("Get current weather information")
    
    @Parameter(title: "Location")
    var location: String?
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String>
}
```

**GetWeatherForecastIntent**
```swift
@available(macOS 13.0, *)
struct GetWeatherForecastIntent: AppIntent {
    static let title = LocalizedStringResource("Get Weather Forecast")
    static let description = IntentDescription("Get weather forecast for location")
    
    @Parameter(title: "Location")
    var location: String?
    
    @Parameter(title: "Days", default: 3)
    var days: Int
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String>
}
```

#### 3.2 Testing
- [ ] Unit tests with mock weather data
- [ ] Integration tests with WeatherManager
- [ ] Network error handling tests
- [ ] Manual testing in Shortcuts app

**Deliverables:**
- 2 new Weather intents
- Complete test suite
- Error handling documentation

---

### Phase 4: File Management Intents (Week 4)

#### 4.1 File Management Intents

**AttachFileToTaskIntent**
```swift
@available(macOS 13.0, *)
struct AttachFileToTaskIntent: AppIntent {
    static let title = LocalizedStringResource("Attach File to Task")
    static let description = IntentDescription("Attach a file to a task")
    
    @Parameter(title: "Task Title")
    var taskTitle: String
    
    @Parameter(title: "File Path")
    var filePath: String
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String>
}
```

**AttachFileToNoteIntent**
```swift
@available(macOS 13.0, *)
struct AttachFileToNoteIntent: AppIntent {
    static let title = LocalizedStringResource("Attach File to Note")
    static let description = IntentDescription("Attach a file to a note")
    
    @Parameter(title: "Note Title")
    var noteTitle: String
    
    @Parameter(title: "File Path")
    var filePath: String
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String>
}
```

**ListAttachedFilesIntent**
```swift
@available(macOS 13.0, *)
struct ListAttachedFilesIntent: AppIntent {
    static let title = LocalizedStringResource("List Attached Files")
    static let description = IntentDescription("List files attached to a task or note")
    
    @Parameter(title: "Item Title")
    var itemTitle: String
    
    @Parameter(title: "Item Type", default: .task)
    var itemType: AttachmentItemType
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<[String]>
}
```

#### 4.2 Testing
- [ ] File permission tests
- [ ] File validation tests
- [ ] Large file handling tests
- [ ] Error scenario tests

**Deliverables:**
- 3 new File Management intents
- Complete test suite
- File handling documentation

---

### Phase 5: Advanced Task Operations (Week 5)

#### 5.1 Advanced Task Intents

**DeleteTaskIntent**
```swift
@available(macOS 13.0, *)
struct DeleteTaskIntent: AppIntent {
    static let title = LocalizedStringResource("Delete Task")
    static let description = IntentDescription("Delete a task by title")
    
    @Parameter(title: "Task Title")
    var taskTitle: String
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String>
}
```

**UpdateTaskPriorityIntent**
```swift
@available(macOS 13.0, *)
struct UpdateTaskPriorityIntent: AppIntent {
    static let title = LocalizedStringResource("Update Task Priority")
    static let description = IntentDescription("Update the priority of a task")
    
    @Parameter(title: "Task Title")
    var taskTitle: String
    
    @Parameter(title: "Priority")
    var priority: TaskPriority
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<String>
}
```

**SearchTasksIntent**
```swift
@available(macOS 13.0, *)
struct SearchTasksIntent: AppIntent {
    static let title = LocalizedStringResource("Search Tasks")
    static let description = IntentDescription("Search for tasks by query")
    
    @Parameter(title: "Search Query")
    var query: String
    
    func perform() async throws -> some IntentResult & ProvidesDialog & ReturnsValue<[String]>
}
```

#### 5.2 Testing
- [ ] Search functionality tests
- [ ] Update operation tests
- [ ] Delete confirmation tests
- [ ] Edge case handling

**Deliverables:**
- 3 new Advanced Task intents
- Complete test suite
- Search documentation

---

### Phase 6: App Shortcuts Configuration (Week 6)

#### 6.1 AppShortcutsProvider Enhancement
- [ ] Add all new intents to `appShortcuts` array
- [ ] Define natural language phrases for each intent
- [ ] Configure short titles and system images
- [ ] Optimize phrase variations for Siri recognition

#### 6.2 Info.plist Updates
- [ ] Register all new intents in `NSAppIntents` array
- [ ] Add proper titles and descriptions
- [ ] Configure intent categories

#### 6.3 Intent Categories
Organize intents into logical categories:
- **Task Management**: Create, list, complete, delete, update
- **Project Management**: Create, list, add task, statistics
- **Note Management**: Create, search, view, edit
- **AI Features**: Summarize, conversational, suggestions
- **File Management**: Attach, list
- **Weather**: Current, forecast

#### 6.4 Testing
- [ ] Verify all intents appear in Shortcuts app
- [ ] Test Siri phrase recognition
- [ ] Verify intent discoverability
- [ ] Test intent grouping

**Deliverables:**
- Updated AppShortcutsProvider
- Updated Info.plist
- Intent categorization
- Discovery testing report

---

### Phase 7: Advanced Features & Polish (Week 7)

#### 7.1 Intent Results Enhancement
- [ ] Ensure all intents return rich, structured data
- [ ] Add summary descriptions to return values
- [ ] Implement proper dialog messages
- [ ] Add progress indicators for long-running operations

#### 7.2 Parameter Enrichment
- [ ] Add default values where appropriate
- [ ] Implement parameter validation
- [ ] Add helpful parameter descriptions
- [ ] Support dynamic parameter options (e.g., project names)

#### 7.3 Error Handling
- [ ] Standardize error messages
- [ ] Add helpful error recovery suggestions
- [ ] Implement proper error types
- [ ] Test error scenarios

#### 7.4 Performance Optimization
- [ ] Profile intent execution times
- [ ] Optimize slow operations
- [ ] Implement caching where appropriate
- [ ] Ensure background execution support

**Deliverables:**
- Enhanced intent implementations
- Performance optimization report
- Error handling documentation

---

## 🔧 App Intent Enhancements

### Current Intent Improvements Needed

#### 1. Add Missing Parameter Options
Some existing intents could benefit from additional parameters:

**CreateTaskIntent Enhancement**
- [ ] Add optional `project` parameter
- [ ] Add optional `dueDate` parameter
- [ ] Add optional `tags` parameter

**ListTasksIntent Enhancement**
- [ ] Add optional `filter` parameter (all, active, completed)
- [ ] Add optional `sort` parameter (priority, date, title)
- [ ] Add optional `limit` parameter

#### 2. Return Value Enhancements
Improve return values to be more useful in Shortcuts:

**Task Intents**
- Return task IDs for use in subsequent actions
- Return structured task objects instead of just strings
- Include metadata (creation date, priority, status)

**Note Intents**
- Return note IDs
- Return structured note objects
- Include metadata (word count, last modified)

#### 3. Dynamic Parameter Options
Implement `DynamicOptionsProvider` for better UX:

**Project Selection**
```swift
@available(macOS 13.0, *)
struct ProjectNameOptionsProvider: DynamicOptionsProvider {
    func results() async throws -> [String] {
        let projects = await ProjectManager.shared.projects
        return projects.map { $0.name }
    }
}
```

**Task Selection**
```swift
@available(macOS 13.0, *)
struct TaskTitleOptionsProvider: DynamicOptionsProvider {
    func results() async throws -> [String] {
        let tasks = await TaskManager.shared.tasks
        return tasks.map { $0.title }
    }
}
```

---

## 📱 Shortcuts App Configuration

### Intent Discovery
Ensure intents are discoverable in Shortcuts app:

1. **Automatic Discovery**
   - Intents registered in `Info.plist` appear automatically
   - AppShortcutsProvider defines natural language phrases

2. **Manual Addition**
   - Users can search for app name in Shortcuts app
   - Intents appear under app name
   - Categories help organize actions

### Shortcut Examples to Provide

#### Example 1: Morning Productivity Routine
```
1. Get Weather → Display in notification
2. List Today's Tasks → Display list
3. Get Task Suggestions → Show suggestions
4. Create Task from Suggestion → Add to task list
```

#### Example 2: Meeting Notes Workflow
```
1. Create Note (from meeting transcript)
2. Summarize Note → Get summary
3. Create Tasks from Note → Extract action items
4. Add Tasks to Project → Organize by project
```

#### Example 3: Daily Review
```
1. List All Tasks → Get task list
2. Get Project Statistics → Show progress
3. Generate Daily Summary → AI summary
4. Create Note from Summary → Document progress
```

### Shortcuts App Integration Checklist
- [ ] All intents visible in Shortcuts app library
- [ ] Intents can be added to shortcuts
- [ ] Parameters can be configured
- [ ] Return values can be used in subsequent actions
- [ ] Error handling works correctly
- [ ] Long-running operations show progress
- [ ] Shortcuts can be run from Siri

---

## 🧪 Testing Strategy

### Unit Testing
Each intent should have comprehensive unit tests:

```swift
class CreateProjectIntentTests: XCTestCase {
    @MainActor
    func testCreateProjectIntent_Success() async throws {
        let intent = CreateProjectIntent(
            projectName: "Test Project",
            description: "Test Description"
        )
        let result = try await intent.perform()
        // Assertions
    }
    
    @MainActor
    func testCreateProjectIntent_EmptyName() async {
        let intent = CreateProjectIntent(
            projectName: "",
            description: "Test"
        )
        // Assert error thrown
    }
}
```

### Integration Testing
- [ ] Test intents with actual manager implementations
- [ ] Test data persistence
- [ ] Test concurrent access
- [ ] Test error scenarios

### UI Testing in Shortcuts App
- [ ] Manually create shortcuts using each intent
- [ ] Test parameter validation
- [ ] Test return value usage
- [ ] Test error handling
- [ ] Test Siri voice commands

### Performance Testing
- [ ] Measure intent execution time
- [ ] Test with large datasets
- [ ] Test concurrent intent execution
- [ ] Profile memory usage

### Test Coverage Goals
- **Unit Tests**: >90% coverage for all intent classes
- **Integration Tests**: All manager interactions
- **E2E Tests**: Critical user workflows

---

## 💡 User Experience Improvements

### 1. Natural Language Phrasing
Ensure AppShortcuts include natural variations:

```swift
phrases: [
    "Create a project in ${applicationName}",
    "Add a new project in ${applicationName}",
    "Make a project called \(.applicationName)",
    "New project in ${applicationName}"
]
```

### 2. Dialog Messages
Provide clear, actionable dialog messages:

```swift
return .result(
    value: projectId,
    dialog: IntentDialog("Created project '\(projectName)' with \(taskCount) tasks")
)
```

### 3. Progress Indicators
For long-running operations:

```swift
func perform() async throws -> some IntentResult {
    await updateProgress(0.3, message: "Analyzing text...")
    await updateProgress(0.6, message: "Generating summary...")
    // ...
}
```

### 4. Error Messages
Helpful error messages with recovery suggestions:

```swift
if project == nil {
    throw IntentError(
        "Project '\(projectName)' not found",
        suggestions: ["List available projects", "Create the project first"]
    )
}
```

---

## 📅 Implementation Timeline

### Week-by-Week Breakdown

**Week 1: Assessment & Preparation**
- Current state audit
- Requirements gathering
- Architecture design

**Week 2: Project Management Intents**
- Implement 4 project intents
- Unit and integration testing
- Documentation

**Week 3: Weather Integration**
- Implement weather intents
- Network testing
- Error handling

**Week 4: File Management**
- Implement file intents
- Permission testing
- File validation

**Week 5: Advanced Task Operations**
- Implement advanced task intents
- Search functionality
- Update operations

**Week 6: App Shortcuts Configuration**
- Update AppShortcutsProvider
- Update Info.plist
- Intent categorization
- Discovery testing

**Week 7: Polish & Optimization**
- Performance optimization
- Error handling improvements
- Documentation completion
- Final testing

**Total Estimated Time: 7 weeks (35-40 hours)**

---

## ✅ Success Metrics

### Quantitative Metrics
- **Intent Coverage**: 100% of major features exposed as intents
- **Test Coverage**: >90% unit test coverage
- **Performance**: All intents complete in <2 seconds (except AI operations)
- **Error Rate**: <1% error rate in production usage
- **Discoverability**: All intents appear in Shortcuts app within 24 hours of installation

### Qualitative Metrics
- **User Feedback**: Positive feedback on intent usefulness
- **Workflow Enablement**: Users successfully create complex shortcuts
- **Documentation Quality**: Clear examples and use cases provided
- **Error Messages**: Helpful and actionable error messages

---

## ⚠️ Risk Mitigation

### Technical Risks

**Risk 1: Thread Safety Issues**
- **Mitigation**: Ensure all manager operations are properly synchronized
- **Testing**: Stress test concurrent intent execution
- **Monitoring**: Add logging for thread-related issues

**Risk 2: Performance Issues**
- **Mitigation**: Profile all intents, optimize slow operations
- **Testing**: Performance benchmarks for all intents
- **Monitoring**: Track execution times in production

**Risk 3: Error Handling Gaps**
- **Mitigation**: Comprehensive error handling in all intents
- **Testing**: Test all error scenarios
- **Monitoring**: Log all errors with context

### User Experience Risks

**Risk 4: Intent Discovery Issues**
- **Mitigation**: Proper Info.plist configuration, clear naming
- **Testing**: Verify intents appear in Shortcuts app
- **Documentation**: Provide clear setup instructions

**Risk 5: Parameter Confusion**
- **Mitigation**: Clear parameter descriptions, helpful defaults
- **Testing**: User testing of parameter configuration
- **Documentation**: Provide parameter usage examples

---

## 📚 Documentation Requirements

### 1. Developer Documentation
- [ ] Intent architecture overview
- [ ] Adding new intents guide
- [ ] Testing guidelines
- [ ] Best practices document

### 2. User Documentation
- [ ] Shortcuts integration guide
- [ ] Example shortcuts
- [ ] Troubleshooting guide
- [ ] Video tutorials (optional)

### 3. API Documentation
- [ ] All intent signatures
- [ ] Parameter descriptions
- [ ] Return value structures
- [ ] Error types and handling

### Documentation Deliverables
- **ShortcutsIntegrationGuide.md** - User guide
- **IntentDevelopmentGuide.md** - Developer guide
- **IntentAPIDocumentation.md** - API reference
- **ExampleShortcuts.md** - Use case examples

---

## 🎯 Next Steps

### Immediate Actions (Week 1)
1. Review and approve this plan
2. Set up project tracking for implementation
3. Assign implementation tasks
4. Begin Phase 1 assessment

### Preparation Tasks
1. Review existing AppIntents.swift code
2. Audit all manager classes for intent candidates
3. Set up testing environment for Shortcuts app
4. Create example shortcuts for testing

### Communication
- Weekly progress updates
- Issue tracking and resolution
- User feedback collection
- Documentation updates

---

## 📝 Appendix

### A. Current Intent Inventory

**Task Management (8 intents)**
- CreateTaskIntent ✅
- CreateTodoIntent ✅
- ListTasksIntent ✅
- CompleteTaskIntent ✅
- CreateSmartTaskIntent ✅
- GetTaskSuggestionsIntent ✅
- GenerateTaskTitleIntent ✅
- CategorizeTaskIntent ✅

**Note Management (9 intents)**
- CreateNoteIntent ✅
- SearchNotesIntent ✅
- ViewNotesIntent ✅
- EditNoteIntent ✅
- GetNoteDetailsIntent ✅
- SummarizeNoteIntent ✅
- CreateNoteFromSummaryIntent ✅
- CreateTaskFromNoteIntent ✅
- CreateMultipleTasksFromNoteIntent ✅

**AI Features (3 intents)**
- SummarizeTextIntent ✅
- ConversationalAIIntent ✅
- SuggestReminderIntent ✅

**Missing (Estimated 15+ intents)**
- Project Management (4)
- Weather (2)
- File Management (3)
- Advanced Tasks (3)
- System Integration (3+)

### B. References
- [Apple App Intents Documentation](https://developer.apple.com/documentation/appintents)
- [macOS Shortcuts Integration Guide](https://developer.apple.com/documentation/appintents/creating-app-shortcuts)
- Current codebase: `Sources/SiriMacApp/AppIntents.swift`
- Current shortcuts: `Sources/SiriMacApp/AppIntents.swift` (line 863+)

### C. Technical Notes
- Minimum macOS version: 13.0 (already configured)
- AppIntents framework required
- Info.plist configuration required
- AppShortcutsProvider protocol implementation required

---

**Document Version**: 1.0  
**Last Updated**: 2025-01-22  
**Author**: AI Assistant  
**Status**: Draft - Pending Review

