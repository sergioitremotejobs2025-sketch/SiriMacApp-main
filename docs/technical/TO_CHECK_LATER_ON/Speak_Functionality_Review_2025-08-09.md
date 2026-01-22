### Speak functionality: code and tests review (2025-08-09)

#### Overview
This document reviews the implementation and tests of the Tasks tab “Speak” functionality. It covers behavior, architecture, test coverage, and known limitations.

#### Key files
- Implementation
  - `Sources/SiriMacApp/TaskListSpeechManager.swift`
  - `Sources/SiriMacApp/ContentView.swift` (Tasks tab UI wiring)
- Tests
  - `Tests/SiriMacAppTests/TaskListSpeechManagerTests.swift`

#### Responsibilities and behavior
- `TaskListSpeechManager` (marked `@MainActor`):
  - Manages speech synthesis via `AVSpeechSynthesizer`.
  - Public APIs:
    - `speakTaskList()` – speak all tasks.
    - `speakTaskList(with filters: SpeechFilters)` – speak filtered tasks.
    - `speakTaskList(filteredBy priority: TaskPriority)` – convenience filter.
    - `speakTaskList(for project: Project)` – project-specific.
    - `toggleSpeak(with filters: SpeechFilters)` – Speak/Stop toggle.
    - `stopSpeaking()` – immediate stop; clears queue and state.
  - Test mode support:
    - `enableTestMode()` / `disableTestMode()`
    - Captures utterances and announcements in `testAnnouncements` for deterministic assertions.
  - Fallback logic when filters exclude all:
    - If filtered tasks are empty but tasks exist, announces fallback and speaks all tasks.
  - Utterance formatting:
    - Says: "Task N of M: <title>".
    - Priority and status are intentionally not spoken.
    - Includes optional subtask summary: "Has <count> subtasks, <completed> completed" when present.
  - Cancellation (Stop) behavior:
    - Internal `cancelRequested` flag is set by `stopSpeaking()`.
    - Runtime loop checks `cancelRequested` to interrupt between or during utterances, stops the synthesizer, resets state, and suppresses the finish announcement when canceled.
    - Test mode loop also respects `cancelRequested` and records a "Speech stopped" entry.

- Tasks tab UI wiring (`ContentView.swift` > `TaskView.headerView`):
  - Speak button triggers `taskListSpeechManager.toggleSpeak(with: speechFilterManager.filters)`.
  - Label toggles between “Speak” and “Stop” via `isSpeaking`.
  - Accessibility:
    - Identifier: `SpeakTaskListButton`
    - Hint/value update with state.

#### Tests
- `TaskListSpeechManagerTests.swift`
  - `testSpeakTaskList_WithFiltersExcludingAll_Tasks_FallsBackToAllTasks()`
    - Ensures filtered-empty fallback speaks existing tasks and avoids "No tasks found".
  - `testSpeakTaskList_DoesNotIncludePriorityOrStatus()`
    - Verifies spoken content excludes priority and status.
  - `testToggleSpeak_StopsWhenAlreadySpeaking()`
    - Starts speaking, then calls `toggleSpeak` to assert speech stops (covers Stop-on-toggle path). Uses test mode announcements and `isSpeaking`.

#### Concurrency and isolation
- `TaskListSpeechManager` is `@MainActor` to interact with UI state safely.
- `AVSpeechSynthesizer` delegate methods are `nonisolated` and update state via `Task { @MainActor in ... }` where needed.

#### Accessibility
- Start and finish announcements are sent through `VoiceOverManager` during runtime; in test mode, messages are appended to `testAnnouncements`.

#### Edge cases handled
- Filters exclude all but tasks exist → fallback to all tasks.
- Empty task list → clearly announces empty state; test mode records both empty messages.
- Stop pressed while speaking → immediate stop, queue cleared, and state reset.

#### Known limitations / notes
- UI test for the Speak/Stop toggle has not been added yet; current coverage is at unit level via `TaskListSpeechManagerTests`.
- Many unrelated tests in the repository are disabled; they do not affect speak functionality.

#### Manual QA checklist
- With at least one task:
  - Tap “Speak” → app announces “Speaking N tasks” and begins task utterances.
  - Tap “Stop” while speaking → speech halts immediately; button returns to “Speak”.
- With filters that exclude all but tasks exist:
  - Tap “Speak” → fallback announcement and tasks are spoken.
- Validate that utterances include only titles (plus optional subtask summaries) and exclude priority/status.

#### How to run tests
- From project root:
  - `swift test`
  - Unit tests covering speak functionality are in `TaskListSpeechManagerTests`.
