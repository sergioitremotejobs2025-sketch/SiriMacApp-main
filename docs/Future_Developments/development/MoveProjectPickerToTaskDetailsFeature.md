# Move Project Picker to Task Details Feature

## Overview
This feature moves the project picker from the task list view to the task details view to create a cleaner, more organized interface. Project assignment functionality is now available in the dedicated task details view where users can focus on task-specific settings.

## TDD Implementation

### Phase 1: Red - Write Failing Test
- Created `MoveProjectPickerToTaskDetailsUITests.swift` with tests:
  - `testProjectPicker_ShouldNotBeDisplayedInTaskList()` - Verifies project picker is not displayed in task list
  - `testProjectPicker_ShouldBeAvailableInTaskDetails()` - Verifies project picker is available in task details
  - `testTaskList_ShouldShowOnlyEssentialInformation()` - Verifies only essential information is shown in task list
- Tests ensure project assignment functionality remains available in task details
- Tests verify cleaner task list interface

### Phase 2: Green - Implement Feature
- Modified `TaskRowView` in `ContentView.swift`:
  - Removed project picker HStack with label and picker
  - Removed project picker state variables (`selectedProjectForTask`, `previousProjectForTask`)
  - Removed `onAppear` logic for project picker initialization
  - Removed `onChange` logic for project picker updates
- Modified `TaskDetailsView.swift`:
  - Added `ProjectManager` environment object
  - Added project picker state variables (`selectedProjectForTask`, `previousProjectForTask`)
  - Replaced static project display with interactive project picker
  - Added project picker initialization logic
  - Added project picker change handling logic
  - Updated preview to include `ProjectManager` environment object

### Phase 3: Refactor - Clean Up and Document
- Verified build success with no compilation errors
- Created comprehensive documentation
- Clean, maintainable code structure
- Preserved all accessibility features

## Changes Made

### `Sources/SiriMacApp/ContentView.swift`
- **Removed from `TaskRowView`:**
  - Project picker HStack with "Project:" label
  - Project picker with menu style
  - Project picker state variables
  - Project picker initialization and change handling logic
- **Maintained:**
  - Task completion checkbox
  - Task name editing functionality
  - Error handling for task name validation
  - All accessibility identifiers
  - Subtask functionality

### `Sources/SiriMacApp/TaskDetailsView.swift`
- **Added:**
  - `@EnvironmentObject var projectManager: ProjectManager`
  - `@State private var selectedProjectForTask: Project? = nil`
  - `@State private var previousProjectForTask: Project? = nil`
- **Modified:**
  - Replaced static project display with interactive project picker
  - Added project picker initialization in `onAppear`
  - Added project picker change handling with `onChange`
  - Added accessibility identifier for project picker
- **Updated:**
  - Preview to include `ProjectManager` environment object

### `SiriMacAppUITestRunnerUITests/MoveProjectPickerToTaskDetailsUITests.swift`
- **New test file created:**
  - `testProjectPicker_ShouldNotBeDisplayedInTaskList()` - Verifies project picker is not displayed in task list
  - `testProjectPicker_ShouldBeAvailableInTaskDetails()` - Verifies project picker is available in task details
  - `testTaskList_ShouldShowOnlyEssentialInformation()` - Verifies only essential information is shown

## User Experience Impact

### Before:
- Project picker was displayed in each task row in the task list
- Interface was cluttered with project selection controls
- Project assignment was mixed with task list display
- Users could change project assignment directly from task list

### After:
- Project picker is only available in the task details view
- Task list shows only essential information (task name, completion status)
- Project assignment is organized in dedicated task details view
- Users need to click on a task to access project assignment
- Cleaner, more focused task list interface

## Technical Details

### Removed from TaskRowView:
```swift
// Project picker HStack
HStack(spacing: 8) {
    Text("Project:")
        .font(.caption)
    Picker("Project", selection: $selectedProjectForTask) {
        Text("No Project").tag(nil as Project?)
        ForEach(projectManager.getActiveProjects()) { project in
            Text(project.name).tag(project as Project?)
        }
    }
    .pickerStyle(MenuPickerStyle())
    .frame(minWidth: 100, maxWidth: 200)
    .onChange(of: selectedProjectForTask) { newValue in
        // Project change handling logic
    }
}
.onAppear {
    // Project picker initialization logic
}

// State variables
@State private var selectedProjectForTask: Project? = nil
@State private var previousProjectForTask: Project? = nil
```

### Added to TaskDetailsView:
```swift
// Environment object
@EnvironmentObject var projectManager: ProjectManager

// State variables
@State private var selectedProjectForTask: Project? = nil
@State private var previousProjectForTask: Project? = nil

// Interactive project picker
HStack {
    Text("Project:")
        .bold()
    Picker("Project", selection: $selectedProjectForTask) {
        Text("No Project").tag(nil as Project?)
        ForEach(projectManager.getActiveProjects()) { project in
            Text(project.name).tag(project as Project?)
        }
    }
    .pickerStyle(MenuPickerStyle())
    .frame(minWidth: 150, maxWidth: 250)
    .onChange(of: selectedProjectForTask) { newValue in
        // Project change handling logic
    }
    .accessibilityIdentifier("TaskDetailsProjectPicker")
}
.onAppear {
    // Project picker initialization logic
}
```

### Maintained Functionality:
- Task completion toggle
- Task name editing (double-click to edit)
- Error handling for empty task names
- Accessibility support
- Project assignment functionality (moved to task details)
- Subtask management

## Testing

### UI Tests:
- Verify project picker is not displayed in task list
- Verify project picker is available in task details
- Verify project assignment functionality works in task details
- Verify task list shows only essential information
- Verify all existing functionality remains available

### Manual Testing:
- Create tasks and verify clean task list interface
- Click on tasks to open details view
- Test project assignment in task details
- Verify project changes are saved correctly
- Test all existing task functionality

## Benefits

1. **Cleaner Interface**: Reduced visual clutter in the main task list
2. **Better Organization**: Project assignment is now in dedicated task details view
3. **Improved Focus**: Users can focus on task completion in the list
4. **Better UX**: Logical separation of concerns between list and details
5. **Maintained Functionality**: All project assignment features still available

## Future Considerations

- Consider adding a quick project indicator in the task list (icon or badge)
- Evaluate if project assignment should be available from other locations
- Monitor user feedback on the new project assignment workflow
- Consider adding project assignment keyboard shortcuts
- Evaluate if project picker should be more prominent in task details 