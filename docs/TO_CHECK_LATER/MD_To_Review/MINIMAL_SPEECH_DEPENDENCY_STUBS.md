# Minimal Speech Dependency Stubs

## Overview

To prevent crashes when using the "Speak" button in the Task tab, the following managers and models must exist with at least minimal implementations. These are required because the speech system depends on them for accessing tasks, projects, subtasks, and VoiceOver state.

---

## Required Managers and Models

### 1. TaskManager
- **Singleton:** `static let shared = TaskManager()`
- **Property:** `@Published var tasks: [UserTask] = []`
- **Why:** The speech system reads the list of tasks from here.

### 2. ProjectManager
- **Singleton:** `static let shared = ProjectManager()`
- **Property:** `@Published var projects: [Project] = []`
- **Why:** Used to fetch projects and their tasks.

### 3. SubtaskManager
- **Singleton:** `static let shared = SubtaskManager()`
- **Property:** `@Published private(set) var subtasksByTask: [String: [Subtask]] = [:]`
- **Method:** `func getSubtasks(for task: UserTask) -> [Subtask]`
- **Why:** Used to fetch subtasks for a given task.

### 4. VoiceOverManager
- **Singleton:** `static let shared = VoiceOverManager()`
- **Property:** `@Published var isVoiceOverRunning: Bool = false`
- **Why:** Used to check if VoiceOver is active for accessibility.

### 5. Models
- **UserTask:** Must have `id`, `title`, `priority`, `createdAt`, `isCompleted`.
- **Project:** Must have `id`, `name`, `description`, `taskIds`, `isArchived`, `createdAt`.
- **Subtask:** Must have `id`, `title`, `priority`, `createdAt`, `isCompleted`.
- **Why:** The speech system accesses these properties to generate spoken output.

---

## Example Minimal Stubs

```
// TaskManager
@MainActor
class TaskManager: ObservableObject {
    static let shared = TaskManager()
    @Published var tasks: [UserTask] = []
    private init() {}
}

// ProjectManager
@MainActor
class ProjectManager: ObservableObject {
    static let shared = ProjectManager()
    @Published var projects: [Project] = []
    private init() {}
}

// SubtaskManager
@MainActor
class SubtaskManager: ObservableObject {
    static let shared = SubtaskManager()
    @Published private(set) var subtasksByTask: [String: [Subtask]] = [:]
    private init() {}
    func getSubtasks(for task: UserTask) -> [Subtask] { return subtasksByTask[task.id] ?? [] }
}

// VoiceOverManager
@MainActor
final class VoiceOverManager: ObservableObject, VoiceOverManagerProtocol, VoiceOverManaging {
    static let shared = VoiceOverManager()
    @Published var isVoiceOverRunning: Bool = false
    @Published var currentFocus: AccessibilityElement? = nil
    var isVoiceOverEnabled: Bool = false
    var isReducedMotionEnabled: Bool = false
    var isFocusIndicatorVisible: Bool = false
    var focusIndicatorElement: String = ""
    var focusOrder: [AccessibilityElement] = []
    // Add any other required properties here

    // Internal initializer (not private)
    init() {}
    // For testing
    init(forTesting: Bool) {}

    // Empty stubs for required methods
    func setAccessibilityLabel(_ label: String, for element: AccessibilityElement) {}
    func getAccessibilityLabel(for element: AccessibilityElement) -> String? { return nil }
    func updateAccessibilityLabel(_ label: String, for element: AccessibilityElement) {}
    func setAccessibilityHint(_ hint: String, for element: AccessibilityElement) {}
    func getAccessibilityHint(for element: AccessibilityElement) -> String? { return nil }
    func setAccessibilityTraits(_ traits: Set<AccessibilityTrait>, for element: AccessibilityElement) {}
    func getAccessibilityTraits(for element: AccessibilityElement) -> Set<AccessibilityTrait> { return [] }
    func setFocus(_ element: AccessibilityElement) {}
    func clearFocus() {}
    func setFocusOrder(_ elements: [AccessibilityElement]) {}
    func moveToNextFocus() {}
    func moveToPreviousFocus() {}
    func announce(_ message: String) {}
    func updateDynamicContent(_ content: String, for element: AccessibilityElement) {}
    func makeInteractive(_ element: AccessibilityElement, withHint hint: String) {}
    // Legacy async methods and others as needed...
}

// UserTask model
struct UserTask: Identifiable, Codable {
    let id: String
    let title: String
    let priority: TaskPriority
    let createdAt: Date
    var isCompleted: Bool
}

// Project model
struct Project: Identifiable, Codable, Hashable {
    let id: String
    var name: String
    var description: String
    var taskIds: [String]
    var isArchived: Bool
    let createdAt: Date
}

// Subtask model
struct Subtask: Identifiable, Codable {
    let id: String
    let title: String
    let priority: TaskPriority
    let createdAt: Date
    var isCompleted: Bool
}
```

---

## Rationale

If any of these are missing, stubbed out, or commented, the speech system will crash when trying to access them. Restoring these minimal stubs ensures the app remains stable and the "Speak" button works (even if it only reads empty/default data). 

---

## VoiceOverManager Build Issues and Fixes

### Problem
- The minimal stub for `VoiceOverManager` caused build errors because:
  - The `init()` was `private`, but other code (previews, tests, managers) needs to instantiate it directly.
  - The class did not conform to required protocols (`VoiceOverManagerProtocol`, `VoiceOverManaging`).
  - Required methods and properties (e.g., `setAccessibilityLabel`, `getAccessibilityHint`, `focusOrder`, etc.) were missing.
  - Some code expects an initializer like `VoiceOverManager(forTesting: Bool)`.

### Solution
- Make the `init()` for `VoiceOverManager` internal (remove `private`).
- Add a `forTesting` initializer.
- Explicitly conform to the required protocols.
- Add empty stubs for all required methods and properties referenced elsewhere in the codebase.

### Example Minimal Fix
```swift
@MainActor
final class VoiceOverManager: ObservableObject, VoiceOverManagerProtocol, VoiceOverManaging {
    static let shared = VoiceOverManager()
    @Published var isVoiceOverRunning: Bool = false
    @Published var currentFocus: AccessibilityElement? = nil
    var isVoiceOverEnabled: Bool = false
    var isReducedMotionEnabled: Bool = false
    var isFocusIndicatorVisible: Bool = false
    var focusIndicatorElement: String = ""
    var focusOrder: [AccessibilityElement] = []
    // Add any other required properties here

    // Internal initializer (not private)
    init() {}
    // For testing
    init(forTesting: Bool) {}

    // Empty stubs for required methods
    func setAccessibilityLabel(_ label: String, for element: AccessibilityElement) {}
    func getAccessibilityLabel(for element: AccessibilityElement) -> String? { return nil }
    func updateAccessibilityLabel(_ label: String, for element: AccessibilityElement) {}
    func setAccessibilityHint(_ hint: String, for element: AccessibilityElement) {}
    func getAccessibilityHint(for element: AccessibilityElement) -> String? { return nil }
    func setAccessibilityTraits(_ traits: Set<AccessibilityTrait>, for element: AccessibilityElement) {}
    func getAccessibilityTraits(for element: AccessibilityElement) -> Set<AccessibilityTrait> { return [] }
    func setFocus(_ element: AccessibilityElement) {}
    func clearFocus() {}
    func setFocusOrder(_ elements: [AccessibilityElement]) {}
    func moveToNextFocus() {}
    func moveToPreviousFocus() {}
    func announce(_ message: String) {}
    func updateDynamicContent(_ content: String, for element: AccessibilityElement) {}
    func makeInteractive(_ element: AccessibilityElement, withHint hint: String) {}
    // Legacy async methods and others as needed...
}
```

### Rationale
These changes ensure that all code referencing `VoiceOverManager` can instantiate it and call required methods/properties, unblocking the build and allowing the speech feature to be tested. 