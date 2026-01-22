## Phase 1G Progress Review (2025-08-09)

### Overview
Phase 1G focuses on systematically re-enabling simpler, non-UI tests and removing unused/problematic functionality, while delivering incremental UX improvements aligned with TDD and accessibility best practices.

### Completed Work
- **Speech: task list behavior**
  - **No priority/status in spoken output**: Updated `TaskListSpeechManager` to speak only the task order and title, plus optional subtask summary.
  - **Toggle speak/stop**: Implemented `toggleSpeak(with:)` to act as a speak/stop toggle and ensured immediate stopping via cooperative cancel with `cancelRequested` and delegate-driven state updates.
  - **Filter fallback**: When filters exclude all tasks but `allTasks` exists, we now announce fallback and speak all tasks.

- **Tasks tab: creation UI and layout**
  - **Add Task UI**: Added `TextField` (Enter-to-add), `Priority` `Picker`, and an **Add Task** button with `.keyboardShortcut(.defaultAction)`.
  - **Reset priority**: After adding a task, selected priority resets to `.medium`.
  - **Layout**: Moved the task creation section to the bottom of the `Tasks` tab.
  - **Accessibility identifiers**: `NewTaskTitleField`, `PriorityPicker`, `AddTaskButton`, `TaskList`, `TaskCreationSection`.

- **Speak controls in UI**
  - **Main Speak button toggles** between Speak/Stop based on `TaskListSpeechManager.isSpeaking`.
  - **Extra Stop Speaking button** appears only while speaking (`StopSpeakingButton`) and stops speech when tapped.

- **Feature removals / cleanup**
  - **Weather**: Removed intents, UI hooks, notifications, and documentation references.
  - **Analyze Sentiment**: Removed intents, routes, and references in `AIManager`, `AIFunction`, `AppIntents`, and docs.
  - **Conversational AI intents**: Removed intent artifacts and registrations.
  - **Info.plist**: Removed intent entries for Weather, Analyze Sentiment, and Conversational AI.
  - **Tests**: Removed `Tests/SiriMacAppTests/SentimentAnalysisTests.swift` and `Tests/SiriMacAppTests/FloatingMenuTests.swift` (stale or out-of-scope).
  - **Docs**: Pruned Weather/Sentiment content from user and technical guides.

### Notable Code Changes (high-level)
- **Speech**: `Sources/SiriMacApp/TaskListSpeechManager.swift`
  - Removed priority/status from `createTaskDescription`.
  - Implemented cancel-aware `toggleSpeak(with:)` and cooperative `stopSpeaking()` using `AVSpeechSynthesizerDelegate` for state.
  - Added filter fallback and test-only announcement capture helpers used by tests.
- **UI**: `Sources/SiriMacApp/ContentView.swift`
  - Added bottom-aligned task creation section with accessibility IDs and keyboard shortcut.
  - Speak button toggles; extra Stop button appears only while speaking.
- **AI/Intents Cleanup**
  - `Sources/SiriMacApp/AIManager.swift`: Removed Sentiment logic.
  - `Sources/SiriMacApp/AIFunction.swift`: Removed `.sentiment` and `.conversational` cases.
  - `Sources/SiriMacApp/AppIntents.swift`: Removed Weather, Analyze Sentiment, Conversational AI intents and shortcut registrations.
  - `Sources/SiriMacApp/SiriMacAppApp.swift`: Removed `weatherManager` injection.
  - `Sources/SiriMacApp/NotificationNames.swift` + `NotificationSystem.swift`: Removed weather feature entries.
  - `Sources/SiriMacApp/Info.plist`: Removed intent entries.

### Tests (TDD)
- **Unit tests**: `Tests/SiriMacAppTests/TaskListSpeechManagerTests.swift`
  - `testSpeakTaskList_WithFiltersExcludingAll_Tasks_FallsBackToAllTasks()`
  - `testSpeakTaskList_DoesNotIncludePriorityOrStatus()`
  - `testToggleSpeak_StopsSpeakingImmediatelyAndResetsState()`

- **UI tests**: `SiriMacAppUITestRunnerUITests/SiriMacAppUITestRunnerUITests.swift`
  - `testTaskCreationSectionIsAtBottomOfTasksTab()`
  - `testExtraStopSpeakingButtonAppearsAndStopsSpeech()`

These tests cover the new behavior and guard against regressions in speech announcements, toggle handling, and Tasks tab layout/controls.

### Accessibility
- Ensured new controls use clear `accessibilityIdentifier`s for UI testing and improved screen reader navigation.
- Speak content trimmed to essential information for cognitive clarity.

### Open Items / Next Steps
- **Phase 1G goal**: Continue re-enabling simpler, non-UI tests that don't require actor isolation. Identify candidates under `Tests/SiriMacAppTests/**.disabled`, convert or re-enable incrementally with TDD.
- **AI Assistant UI**: Confirm removal of the "Summarize Note" option from the AI Assistant tab if still present; remove related code paths if any remain.
- **Stability**: Add stress tests around rapid speak/stop toggling and ensure no race conditions with `AVSpeechSynthesizerDelegate` callbacks.
- **Data**: Add tests for task creation persistence and priority reset behaviors.

### Risks and Mitigations
- **Concurrency in speech control**: Toggle/stop rely on cooperative cancellation and delegate callbacks. Mitigate with targeted unit tests and UI tests covering rapid user interactions.
- **Legacy references**: After removals, ensure no dead references remain by running a project-wide build and symbol search.

### Build/CI
- Recommend a full clean build and running the entire test suite locally and on CI to validate recent removals and new tests across environments.

### Impact
- Cleaner AI feature set (removed Weather and Sentiment), reduced surface area.
- Improved Tasks UX with keyboard support and clearer layout.
- More predictable and accessible speech experience with robust toggle/stop behavior.


