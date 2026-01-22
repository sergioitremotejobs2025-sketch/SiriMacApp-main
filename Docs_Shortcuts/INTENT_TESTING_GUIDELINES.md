# 🧪 App Intents Testing Guidelines

**Date**: 2025-01-22  
**Purpose**: Comprehensive testing guidelines for App Intents in SiriMacApp

---

## Table of Contents

1. [Testing Overview](#testing-overview)
2. [Unit Testing](#unit-testing)
3. [Integration Testing](#integration-testing)
4. [Manual Testing](#manual-testing)
5. [Error Scenario Testing](#error-scenario-testing)
6. [Performance Testing](#performance-testing)
7. [Siri Testing](#siri-testing)
8. [Test Checklist](#test-checklist)

---

## Testing Overview

### Testing Pyramid

```
        /\
       /  \
      / E2E \
     /--------\
    /          \
   / Integration \
  /---------------\
 /                 \
/    Unit Tests     \
---------------------
```

**Unit Tests**: Test individual intent logic in isolation  
**Integration Tests**: Test intents with actual managers  
**E2E Tests**: Test complete workflows in Shortcuts app

### Test Coverage Goals

- ✅ **Parameter Validation**: 100% coverage
- ✅ **Error Scenarios**: All error paths tested
- ✅ **Success Paths**: Core functionality verified
- ✅ **Edge Cases**: Boundary conditions tested

---

## Unit Testing

### Test Structure

```swift
@available(macOS 13.0, *)
final class CreateProjectIntentTests: XCTestCase {
    var intent: CreateProjectIntent!
    
    override func setUp() {
        super.setUp()
        intent = CreateProjectIntent()
    }
    
    override func tearDown() {
        intent = nil
        super.tearDown()
    }
    
    func testEmptyProjectName() async {
        // Test implementation
    }
}
```

### Test Categories

#### 1. Parameter Validation Tests

**Empty Parameter Tests:**
```swift
func testEmptyProjectNameThrowsError() async throws {
    let intent = CreateProjectIntent()
    intent.projectName = ""
    intent.description = ""
    
    do {
        _ = try await intent.perform()
        XCTFail("Expected error for empty project name")
    } catch {
        XCTAssertTrue(error.localizedDescription.contains("cannot be empty"))
    }
}
```

**Length Validation Tests:**
```swift
func testProjectNameTooLongThrowsError() async throws {
    let intent = CreateProjectIntent()
    intent.projectName = String(repeating: "a", count: 101)
    
    do {
        _ = try await intent.perform()
        XCTFail("Expected error for name too long")
    } catch {
        XCTAssertTrue(error.localizedDescription.contains("100 characters"))
    }
}
```

**Format Validation Tests:**
```swift
func testInvalidSearchQueryThrowsError() async throws {
    let intent = SearchTasksIntent()
    intent.query = "a" // Too short
    
    do {
        _ = try await intent.perform()
        XCTFail("Expected error for query too short")
    } catch {
        XCTAssertTrue(error.localizedDescription.contains("at least 2 characters"))
    }
}
```

#### 2. Business Logic Tests

**Duplicate Detection:**
```swift
func testDuplicateProjectNameThrowsError() async throws {
    // Create first project
    let intent1 = CreateProjectIntent()
    intent1.projectName = "Test Project"
    _ = try await intent1.perform()
    
    // Try to create duplicate
    let intent2 = CreateProjectIntent()
    intent2.projectName = "Test Project"
    
    do {
        _ = try await intent2.perform()
        XCTFail("Expected error for duplicate project")
    } catch {
        XCTAssertTrue(error.localizedDescription.contains("already exists"))
    }
}
```

**Case-Insensitive Matching:**
```swift
func testCaseInsensitiveTaskMatching() async throws {
    // Create task with mixed case
    let createIntent = CreateTaskIntent()
    createIntent.title = "Test Task"
    _ = try await createIntent.perform()
    
    // Find with different case
    let deleteIntent = DeleteTaskIntent()
    deleteIntent.taskTitle = "test task" // lowercase
    
    let result = try await deleteIntent.perform()
    XCTAssertTrue(result.contains("Deleted task"))
}
```

#### 3. Return Value Tests

**String Return Tests:**
```swift
func testCreateProjectReturnsCorrectValue() async throws {
    let intent = CreateProjectIntent()
    intent.projectName = "Test Project"
    
    let result = try await intent.perform()
    
    XCTAssertTrue(result.contains("Created project: Test Project"))
}
```

**Array Return Tests:**
```swift
func testListProjectsReturnsAllProjects() async throws {
    // Create test projects
    let intent1 = CreateProjectIntent()
    intent1.projectName = "Project 1"
    _ = try await intent1.perform()
    
    let intent2 = CreateProjectIntent()
    intent2.projectName = "Project 2"
    _ = try await intent2.perform()
    
    // List projects
    let listIntent = ListProjectsIntent()
    let projects = try await listIntent.perform()
    
    XCTAssertEqual(projects.count, 2)
    XCTAssertTrue(projects.contains("Project 1"))
    XCTAssertTrue(projects.contains("Project 2"))
}
```

---

## Integration Testing

### Testing with Actual Managers

**Setup:**
```swift
class IntentIntegrationTests: XCTestCase {
    var taskManager: TaskManager!
    var projectManager: ProjectManager!
    
    override func setUp() {
        super.setUp()
        // Use test instances or reset shared
        taskManager = TaskManager.shared
        projectManager = ProjectManager.shared
        
        // Clear test data
        taskManager.tasks.removeAll()
        projectManager.projects.removeAll()
    }
    
    override func tearDown() {
        // Cleanup
        taskManager.tasks.removeAll()
        projectManager.projects.removeAll()
        super.tearDown()
    }
}
```

### Integration Test Examples

**Create and Verify:**
```swift
func testCreateProjectAndVerifyInManager() async throws {
    let intent = CreateProjectIntent()
    intent.projectName = "Integration Test Project"
    
    _ = try await intent.perform()
    
    // Verify in manager
    let projects = await projectManager.projects
    XCTAssertEqual(projects.count, 1)
    XCTAssertEqual(projects[0].name, "Integration Test Project")
}
```

**Workflow Tests:**
```swift
func testTaskToProjectWorkflow() async throws {
    // 1. Create task
    let createTask = CreateTaskIntent()
    createTask.title = "Test Task"
    _ = try await createTask.perform()
    
    // 2. Create project
    let createProject = CreateProjectIntent()
    createProject.projectName = "Test Project"
    _ = try await createProject.perform()
    
    // 3. Add task to project
    let addTask = AddTaskToProjectIntent()
    addTask.taskTitle = "Test Task"
    addTask.projectName = "Test Project"
    _ = try await addTask.perform()
    
    // 4. Verify
    let projects = await projectManager.projects
    let project = projects.first { $0.name == "Test Project" }
    XCTAssertNotNil(project)
    XCTAssertEqual(project!.taskIds.count, 1)
}
```

**Persistence Tests:**
```swift
func testDataPersistence() async throws {
    // Create data
    let intent = CreateProjectIntent()
    intent.projectName = "Persist Test"
    _ = try await intent.perform()
    
    // Create new manager instance (simulates app restart)
    let newManager = ProjectManager.shared
    
    // Verify data persisted
    let projects = await newManager.projects
    XCTAssertTrue(projects.contains { $0.name == "Persist Test" })
}
```

---

## Manual Testing

### Shortcuts App Testing

**Test Procedure:**
1. Open Shortcuts app
2. Create new shortcut
3. Search for app name or intent
4. Add intent to workflow
5. Configure parameters
6. Run shortcut
7. Verify result

**Checklist:**
- [ ] Intent appears in library
- [ ] Intent can be added to shortcut
- [ ] Parameters are visible
- [ ] Parameters can be configured
- [ ] Default values work correctly
- [ ] Intent executes successfully
- [ ] Return values are accessible
- [ ] Error messages are clear

### Parameter Testing

**Test Each Parameter Type:**
- [ ] String parameters accept text
- [ ] Enum parameters show options
- [ ] Optional parameters can be empty
- [ ] Default values are applied
- [ ] Parameter descriptions are visible

### Return Value Testing

**Test Return Value Usage:**
- [ ] String returns can be displayed
- [ ] Array returns can be looped
- [ ] Returns can be used in subsequent actions
- [ ] Returns format correctly

---

## Error Scenario Testing

### Error Test Matrix

| Error Type | Test Method | Expected Behavior |
|------------|-------------|-------------------|
| Empty required | Set to "" | Error with recovery suggestion |
| Too long | Exceed max length | Error with limit info |
| Too short | Below min length | Error with minimum info |
| Not found | Use invalid ID | Error with list suggestion |
| Duplicate | Use existing name | Error with alternative suggestion |
| Invalid format | Use wrong format | Error with format description |
| Permission denied | Access restricted | Error with permission info |

### Error Message Validation

**Template Check:**
- ✅ Error description present
- ✅ Recovery suggestion included
- ✅ Actionable guidance provided
- ✅ Clear and understandable

**Example Error Test:**
```swift
func testTaskNotFoundErrorIsHelpful() async {
    let intent = DeleteTaskIntent()
    intent.taskTitle = "Nonexistent Task"
    
    do {
        _ = try await intent.perform()
        XCTFail("Expected error")
    } catch {
        let errorMsg = error.localizedDescription
        XCTAssertTrue(errorMsg.contains("not found"))
        XCTAssertTrue(errorMsg.contains("list tasks")) // Recovery suggestion
    }
}
```

---

## Performance Testing

### Execution Time Tests

```swift
func testIntentExecutionTime() async throws {
    let intent = ListTasksIntent()
    
    let startTime = Date()
    _ = try await intent.perform()
    let duration = Date().timeIntervalSince(startTime)
    
    // Should complete quickly (< 1 second)
    XCTAssertLessThan(duration, 1.0, "Intent took too long: \(duration)s")
}
```

### Large Dataset Tests

```swift
func testListTasksWithLargeDataset() async throws {
    // Create many tasks
    for i in 0..<1000 {
        let intent = CreateTaskIntent()
        intent.title = "Task \(i)"
        _ = try await intent.perform()
    }
    
    // Test listing
    let listIntent = ListTasksIntent()
    let startTime = Date()
    let tasks = try await listIntent.perform()
    let duration = Date().timeIntervalSince(startTime)
    
    XCTAssertEqual(tasks.count, 1000)
    XCTAssertLessThan(duration, 2.0, "Large dataset listing too slow")
}
```

### Concurrent Execution Tests

```swift
func testConcurrentIntentExecution() async throws {
    await withTaskGroup(of: String.self) { group in
        for i in 0..<10 {
            group.addTask {
                let intent = CreateTaskIntent()
                intent.title = "Concurrent Task \(i)"
                return try! await intent.perform()
            }
        }
        
        var results: [String] = []
        for await result in group {
            results.append(result)
        }
        
        XCTAssertEqual(results.count, 10)
    }
}
```

---

## Siri Testing

### Voice Command Testing

**Test Procedure:**
1. Activate Siri
2. Speak the phrase
3. Wait for recognition
4. Verify intent executes
5. Check result

**Phrase Variants to Test:**
- Primary phrase (first in array)
- Alternative phrases
- With app name
- Without app name
- Natural variations

### Siri Recognition Checklist

- [ ] Primary phrase recognized
- [ ] At least one alternative recognized
- [ ] Parameters can be provided via voice
- [ ] Siri asks for missing parameters
- [ ] Results are read aloud
- [ ] Error messages are audible

### Common Siri Issues

**Phrase Not Recognized:**
- Simplify phrase
- Remove special characters
- Use natural language
- Test with app name explicitly

**Wrong Intent Triggered:**
- Make phrase more unique
- Add distinguishing words
- Review phrase list for conflicts

---

## Test Checklist

### Pre-Commit Checklist

- [ ] All validation tests pass
- [ ] Integration tests pass
- [ ] Error scenarios tested
- [ ] Edge cases covered
- [ ] Performance acceptable
- [ ] No memory leaks
- [ ] Thread safety verified

### Release Checklist

- [ ] Manual testing in Shortcuts app
- [ ] All intents discoverable
- [ ] Parameters configurable
- [ ] Return values usable
- [ ] Error handling verified
- [ ] Siri phrases tested
- [ ] Documentation updated

### Test Coverage Report

**Intent Coverage:**
- Task Intents: [X/Y tested]
- Note Intents: [X/Y tested]
- Project Intents: [X/Y tested]
- AI Intents: [X/Y tested]
- File Intents: [X/Y tested]

**Scenario Coverage:**
- Success paths: [X%]
- Error paths: [X%]
- Edge cases: [X%]
- Performance: [X%]

---

## Test Tools and Utilities

### Mock Data Helpers

```swift
class TestDataHelper {
    static func createTestTasks(count: Int) async {
        for i in 0..<count {
            let intent = CreateTaskIntent()
            intent.title = "Test Task \(i)"
            _ = try? await intent.perform()
        }
    }
    
    static func createTestProject(name: String) async throws {
        let intent = CreateProjectIntent()
        intent.projectName = name
        _ = try await intent.perform()
    }
    
    static func clearAllData() async {
        // Clear managers
        await TaskManager.shared.tasks.removeAll()
        await ProjectManager.shared.projects.removeAll()
    }
}
```

### Test Assertion Helpers

```swift
extension XCTestCase {
    func XCTAssertIntentError(
        _ error: Error,
        contains message: String,
        file: StaticString = #filePath,
        line: UInt = #line
    ) {
        let errorMsg = error.localizedDescription
        XCTAssertTrue(
            errorMsg.contains(message),
            "Expected error to contain '\(message)', got: \(errorMsg)",
            file: file,
            line: line
        )
    }
}
```

---

## Continuous Testing

### Automated Test Runs

**Recommended:**
- Run unit tests on every commit
- Run integration tests on PR
- Run performance tests nightly
- Run full suite before release

### Test Maintenance

**When to Update Tests:**
- New intent added
- Intent behavior changed
- New error scenario identified
- Performance regression found
- User-reported issues

---

## Debugging Failed Tests

### Common Issues

**Test Fails: "Task not found"**
- Check test data setup
- Verify cleanup between tests
- Check for race conditions

**Test Fails: "Timeout"**
- Verify async/await usage
- Check for blocking operations
- Increase timeout if needed

**Test Fails: "Thread safety"**
- Verify @MainActor usage
- Check for concurrent access
- Use proper async access patterns

---

**Last Updated**: 2025-01-22  
**Version**: 1.0

