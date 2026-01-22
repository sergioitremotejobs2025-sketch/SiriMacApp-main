# Cursor IDE Control Tab - Architecture Documentation

## Overview

The Cursor IDE Control Tab is a SwiftUI-based user interface that provides graphical controls for the Cursor IDE automation system. It follows Test-Driven Development (TDD) principles and the MVVM (Model-View-ViewModel) architecture pattern.

## Architecture

### Components

#### 1. CursorControlTabView (View Layer)
**Location**: `Sources/SiriMacApp/Views/CursorControlTabView.swift`

The main SwiftUI view component that renders the user interface.

**Responsibilities**:
- Rendering all UI sections (permissions, status, file operations, etc.)
- Handling user interactions (button taps, text input)
- Displaying error and success messages
- Managing view lifecycle (`onAppear`, `onDisappear`)

**Key Features**:
- ScrollView for handling long content
- GroupBox components for organized sections
- Conditional rendering based on ViewModel state
- Accessibility support (identifiers, hints, labels)

#### 2. CursorControlTabViewModel (ViewModel Layer)
**Location**: `Sources/SiriMacApp/ViewModels/CursorControlTabViewModel.swift`

The ViewModel that manages UI state and coordinates with the CursorManager.

**Responsibilities**:
- Managing `@Published` properties for UI state
- Coordinating operations with `CursorControlProtocol`
- Error handling and message mapping
- Status updates and periodic monitoring
- Permission management
- Context awareness updates

**Key Properties**:
- `isCursorInstalled`, `isCursorRunning`: Application status
- `hasPermission`: Accessibility permission status
- `currentWorkspacePath`, `currentFilePath`: Context information
- Operation state flags (`isLaunching`, `isOpeningFile`, etc.)
- Input fields for user operations
- `errorMessage`, `successMessage`: User feedback

**Key Methods**:
- `onAppear()`: Sets up status monitoring and initial checks
- `onDisappear()`: Cleans up timers and subscriptions
- `checkPermissionStatus()`: Checks and updates permission state
- `updateContext()`: Updates workspace and file context
- Operation methods: `launchCursor()`, `openFile()`, etc.

#### 3. Dependencies

**CursorManager** (`Sources/SiriMacApp/CursorControl/CursorManager.swift`):
- Primary dependency for all Cursor operations
- Provides `CursorControlProtocol` interface
- Manages application lifecycle and state

**CursorContextManager** (`Sources/SiriMacApp/CursorControl/Context/CursorContextManager.swift`):
- Provides workspace and file context awareness
- Detects current file and workspace root
- Used for intelligent path resolution

## Design Patterns

### MVVM (Model-View-ViewModel)
- **Model**: `CursorManager`, `CursorContextManager` (business logic)
- **View**: `CursorControlTabView` (UI presentation)
- **ViewModel**: `CursorControlTabViewModel` (state management)

### Observable Pattern
- Uses `@Published` properties and `ObservableObject` for reactive UI updates
- Combine framework for reactive programming (prepared but using Timer for simplicity)

### Singleton Pattern
- `CursorManager.shared`: Single instance for application-wide state
- `CursorContextManager.shared`: Single instance for context tracking

### Protocol-Oriented Design
- `CursorControlProtocol`: Defines interface for Cursor operations
- Allows dependency injection and testing with mocks

## State Management

### Published Properties
All UI-reactive state is managed through `@Published` properties:
- Status flags update automatically when changed
- UI reacts immediately to state changes
- No manual view updates required

### Periodic Updates
- Status updates every 2 seconds via Timer
- Checks: installation status, running status, permission, context
- Updates stop when view disappears

### Auto-Dismiss Messages
- Success messages: Auto-dismiss after 3 seconds
- Error messages: Auto-dismiss after 5 seconds
- Manual dismissal available via X button

## Error Handling

### Error Mapping
- `mapErrorToUserMessage()`: Converts `CursorControlError` to user-friendly messages
- Handles all error cases with specific messages
- Fallback to `localizedDescription` for unknown errors

### Error Display
- Visual error indicator (red background, warning icon)
- Accessible error messages
- Manual dismissal option

## Permission Management

### Permission Checking
- Checks permission status on view appearance
- Periodic checks every 2 seconds
- Visual indicator in Permission section

### Permission Request
- Button to open System Settings
- Fallback to direct ApplicationServices API if needed
- Status updates after request

## Context Awareness

### Workspace Detection
- Uses `CursorContextManager` to detect workspace root
- Supports common workspace markers (.git, package.json, etc.)
- Updates automatically when workspace changes

### Current File Detection
- Detects currently open file via Accessibility API
- Updates when file is switched
- Displays in Context section

## Testing

### Unit Tests
**Location**: `Tests/SiriMacAppTests/CursorControlTabViewModelTests.swift`

**Coverage**:
- Initialization and property binding
- Status checking methods
- All operation methods (file, text, command, navigation, window)
- Error handling
- Permission management
- Context awareness

**Mock Objects**:
- `MockCursorControlProtocol`: Mock implementation for testing
- Allows isolated ViewModel testing

### View Tests
**Location**: `Tests/SiriMacAppTests/CursorControlTabViewTests.swift`

**Coverage**:
- View rendering
- UI element presence
- Accessibility identifiers

### Integration Tests
**Location**: `Tests/SiriMacAppTests/CursorControlTabIntegrationTests.swift`

**Coverage**:
- End-to-end workflows
- Integration with CursorManager
- Real-world scenarios

## Integration Points

### NavigationViewComponent
The tab is integrated into the main navigation via `NavigationViewComponent`:
- Tab label: "Cursor IDE"
- Icon: `cursorarrow.click.2`
- Accessibility identifier: "CursorIDE"

### Environment
- Supports `userFontSizeScale` for accessibility
- Inherits from environment settings

## Performance Considerations

### Caching
- Status checks are cached for 1-2 seconds
- Reduces unnecessary API calls
- Improves UI responsiveness

### Debouncing
- Status updates use 2-second intervals
- Prevents excessive updates
- Balances responsiveness and efficiency

### Async Operations
- All operations are async/await
- Non-blocking UI updates
- Proper error handling with try/catch

## Accessibility

### VoiceOver Support
- All interactive elements have accessibility identifiers
- Descriptive labels and hints
- Keyboard navigation support

### Visual Design
- High contrast error/success messages
- Status indicators with colors
- Clear visual hierarchy

## Extension Points

### Adding New Operations
1. Add method to `CursorControlProtocol` (if needed)
2. Implement in `CursorManager`
3. Add ViewModel method in `CursorControlTabViewModel`
4. Add UI section in `CursorControlTabView`
5. Add tests in `CursorControlTabViewModelTests`

### Customizing UI
- Modify section views in `CursorControlTabView`
- Adjust styling and layout
- Add custom validation or behavior

## Future Enhancements

### Potential Improvements
- History and recent operations (cancelled in Phase 11)
- Keyboard shortcuts for common operations (cancelled)
- Custom command templates (cancelled)
- Real-time context updates via Combine publishers
- Operation queue for batch operations

## Code Quality

### Documentation
- SwiftDoc comments on all public APIs
- Inline comments for complex logic
- Clear method and property descriptions

### Error Handling
- Comprehensive error mapping
- User-friendly error messages
- Proper error propagation

### Code Style
- Follows Swift best practices
- Consistent naming conventions
- Proper separation of concerns

## Related Documentation

- [Cursor Control API Documentation](Cursor_Control_API_Documentation.md): Complete API reference
- [Cursor Control Guide](../user-guides/Cursor_Control_Guide.md): User-facing guide for voice commands
- [Cursor IDE Control Tab User Guide](../user-guides/Cursor_IDE_Control_Tab_Guide.md): User guide for the tab interface

