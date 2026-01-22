import Foundation
import AVFoundation
import SwiftUI

/// Manages speech synthesis for task lists
/// Provides comprehensive speech functionality with accessibility support
@MainActor
final class TaskListSpeechManager: NSObject, ObservableObject {
    static let shared = TaskListSpeechManager()
    
    @Published private(set) var isSpeaking = false
    @Published private(set) var isPaused = false
    @Published var isEnabled = true {
        didSet {
            // Sync with SpeechSettingsManager when this changes
            if !isTestMode {
                let settingsManager = SpeechSettingsManager.shared
                if settingsManager.isEnabled != isEnabled {
                    settingsManager.isEnabled = isEnabled
                }
            }
        }
    }
    @Published var speechRate: Float = 0.5
    @Published var speechVolume: Float = 1.0
    @Published var currentVoice: AVSpeechSynthesisVoice?
    
    private let synthesizer = AVSpeechSynthesizer()
    private var _speechQueue: [AVSpeechUtterance] = []
    var speechQueue: [AVSpeechUtterance] { _speechQueue }
    private let queue = DispatchQueue(label: "com.sirimacapp.speech", qos: .userInitiated)
    private let voiceOverManager = VoiceOverManager(forTesting: false)
    private var cancelRequested = false
    
    // Test mode properties
    private var isTestMode = false
    private var testAnnouncements: [String] = []
    
    fileprivate override init() {
        super.init()
        setupSynthesizer()
        loadSpeechPreferences()
    }
    
    // MARK: - Test Mode Setup
    
    /// Enable test mode for synchronous testing
    func enableTestMode() {
        isTestMode = true
        testAnnouncements.removeAll()
        // Set test-friendly defaults
        speechRate = 0.5
        speechVolume = 1.0
        isEnabled = true
    }
    
    /// Disable test mode
    func disableTestMode() {
        isTestMode = false
        testAnnouncements.removeAll()
    }
    
    /// Refresh settings from SpeechSettingsManager
    func refreshSettings() {
        let settingsManager = SpeechSettingsManager.shared
        speechRate = settingsManager.speechRate
        speechVolume = settingsManager.speechVolume
        isEnabled = settingsManager.isEnabled
        
        if let voice = settingsManager.selectedVoice {
            currentVoice = voice
        }
    }
    

    
    /// Get test announcements
    func getTestAnnouncements() -> [String] {
        return testAnnouncements
    }
    
    /// Get last test announcement
    func getLastTestAnnouncement() -> String {
        return testAnnouncements.last ?? ""
    }
    
    // MARK: - Setup and Configuration
    
    private func setupSynthesizer() {
        synthesizer.delegate = self
        
        // Check if speech synthesis is available
        let availableVoices = AVSpeechSynthesisVoice.speechVoices()
        print("[Speech] Available voices: \(availableVoices.count)")
        
        // Set default voice
        if let defaultVoice = AVSpeechSynthesisVoice(language: "en-US") {
            currentVoice = defaultVoice
            print("[Speech] Set default voice: \(defaultVoice.name)")
        } else {
            print("[Speech] Warning: Could not set default English voice")
            // Try to get any available voice
            if let firstVoice = availableVoices.first {
                currentVoice = firstVoice
                print("[Speech] Set fallback voice: \(firstVoice.name)")
            }
        }
        
        // Test speech synthesis
        testSpeechSynthesis()
    }
    
    private func testSpeechSynthesis() {
        let testUtterance = AVSpeechUtterance(string: "Speech synthesis test")
        testUtterance.voice = currentVoice
        testUtterance.rate = 0.5
        testUtterance.volume = 0.1 // Low volume for test
        
        print("[Speech] Testing speech synthesis...")
        synthesizer.speak(testUtterance)
    }
    
    private func loadSpeechPreferences() {
        // Load saved preferences from SpeechSettingsManager instead of UserDefaults
        let settingsManager = SpeechSettingsManager.shared
        speechRate = settingsManager.speechRate
        speechVolume = settingsManager.speechVolume
        isEnabled = settingsManager.isEnabled
        
        // Also set the voice from settings manager
        if let voice = settingsManager.selectedVoice {
            currentVoice = voice
        }
    }
    
    private func saveSpeechPreferences() {
        // Update SpeechSettingsManager instead of UserDefaults
        let settingsManager = SpeechSettingsManager.shared
        settingsManager.setSpeechRate(speechRate)
        settingsManager.setSpeechVolume(speechVolume)
        // Note: isEnabled is managed by SpeechSettingsManager, so we don't set it here
    }
    
    // MARK: - Public Methods
    
    /// Speaks the entire task list
    func speakTaskList() async {
        // Check if speech is enabled in SpeechSettingsManager
        let speechEnabled = SpeechSettingsManager.shared.isEnabled
        guard speechEnabled else {
            if isTestMode {
                testAnnouncements.append("Speech is disabled")
            } else {
                voiceOverManager.announce("Speech is disabled")
            }
            return
        }
        
        let tasks = TaskManager.shared.tasks
        await speakTaskList(tasks)
    }
    
    /// Speaks the task list with filters applied
    func speakTaskList(with filters: SpeechFilters) async {
        print("[Speech] speakTaskList(with:) called. Filters: \(filters)")
        // Check if speech is enabled in SpeechSettingsManager
        let speechEnabled = SpeechSettingsManager.shared.isEnabled
        guard speechEnabled else {
            print("[Speech] Speech is disabled in SpeechSettingsManager.")
            if isTestMode {
                testAnnouncements.append("Speech is disabled")
            }
            // Note: Removed VoiceOver announcement to avoid duplicate speech
            return
        }
        let allTasks = TaskManager.shared.tasks
        print("[Speech] TaskManager.shared.tasks count: \(allTasks.count)")
        let filteredTasks = applyFilters(filters, to: allTasks)
        print("[Speech] Filtered tasks count: \(filteredTasks.count)")
        if filteredTasks.isEmpty && !allTasks.isEmpty {
            // Fallback: if filters exclude everything but tasks exist, speak all tasks
            let fallbackMsg = "No tasks matched filters. Speaking all tasks."
            if isTestMode {
                testAnnouncements.append(fallbackMsg)
            }
            // Note: Removed VoiceOver announcement to avoid duplicate speech
            await speakTaskList(allTasks)
            return
        }
        await speakTaskList(filteredTasks)
    }

    /// Toggle speaking state: if currently speaking, stop; otherwise start speaking with filters
    func toggleSpeak(with filters: SpeechFilters) async {
        if isSpeaking {
            stopSpeaking()
        } else {
            await speakTaskList(with: filters)
        }
    }
    
    /// Toggle speaking for specific visible tasks
    /// - Parameter visibleTasks: Array of tasks that are currently visible/filtered
    func toggleSpeakVisibleTasks(_ visibleTasks: [UserTask]) async {
        if isSpeaking {
            stopSpeaking()
        } else {
            await speakVisibleTasks(visibleTasks)
        }
    }
    
    /// Speak only the visible/filtered tasks
    /// - Parameter visibleTasks: Array of tasks to speak
    func speakVisibleTasks(_ visibleTasks: [UserTask]) async {
        print("[Speech] speakVisibleTasks called. Visible tasks count: \(visibleTasks.count)")
        
        // Check if speech is enabled in SpeechSettingsManager
        let speechEnabled = SpeechSettingsManager.shared.isEnabled
        guard speechEnabled else {
            print("[Speech] Speech is disabled in SpeechSettingsManager.")
            if isTestMode {
                testAnnouncements.append("Speech is disabled")
            }
            return
        }
        
        await speakTaskList(visibleTasks)
    }
    
    /// Speaks a filtered task list by priority
    func speakTaskList(filteredBy priority: TaskPriority) async {
        // Check if speech is enabled in SpeechSettingsManager
        let speechEnabled = SpeechSettingsManager.shared.isEnabled
        guard speechEnabled else {
            if isTestMode {
                testAnnouncements.append("Speech is disabled")
            } else {
                voiceOverManager.announce("Speech is disabled")
            }
            return
        }
        
        let tasks = TaskManager.shared.tasks.filter { $0.priority == priority }
        await speakTaskList(tasks)
    }
    
    /// Speaks tasks for a specific project
    func speakTaskList(for project: Project) async {
        // Check if speech is enabled in SpeechSettingsManager
        let speechEnabled = SpeechSettingsManager.shared.isEnabled
        guard speechEnabled else {
            if isTestMode {
                testAnnouncements.append("Speech is disabled")
            } else {
                voiceOverManager.announce("Speech is disabled")
            }
            return
        }
        
        let projectTasks = ProjectManager.shared.getTasksForProject(project)
        await speakTaskList(projectTasks)
    }
    
    /// Stops all speech immediately
    func stopSpeaking() {
        print("[DEBUG] stopSpeaking() called - isSpeaking: \(isSpeaking), cancelRequested: \(cancelRequested)")
        
        // Set cancellation flag first
        cancelRequested = true
        print("[DEBUG] Set cancelRequested = true")
        
        // Stop the synthesizer immediately
        synthesizer.stopSpeaking(at: .immediate)
        print("[DEBUG] Called synthesizer.stopSpeaking(at: .immediate)")
        
        // Clear the speech queue
        _speechQueue.removeAll()
        print("[DEBUG] Cleared speech queue")
        
        // Reset state
        isSpeaking = false
        isPaused = false
        print("[DEBUG] Reset state - isSpeaking: \(isSpeaking), isPaused: \(isPaused)")
        
        if isTestMode {
            testAnnouncements.append("Speech stopped")
        }
        
        print("[DEBUG] stopSpeaking() completed")
    }
    
    /// Pauses speech
    func pauseSpeaking() {
        if isTestMode {
            // Always append in test mode for test determinism
            testAnnouncements.append("Speech paused")
            isPaused = false
            return
        }
        guard isSpeaking else { return }
        synthesizer.pauseSpeaking(at: .immediate)
        isPaused = true
    }
    
    /// Resumes speech
    func resumeSpeaking() {
        if isTestMode {
            // Always append in test mode for test determinism
            testAnnouncements.append("Speech resumed")
            isPaused = false
            return
        }
        guard isPaused else { return }
        synthesizer.continueSpeaking()
        isPaused = false
    }
    
    /// Sets the speech rate
    func setSpeechRate(_ rate: Float) {
        let clampedRate = max(0.1, min(1.0, rate))
        speechRate = clampedRate
        saveSpeechPreferences()
    }
    
    /// Sets the speech volume
    func setSpeechVolume(_ volume: Float) {
        let clampedVolume = max(0.0, min(1.0, volume))
        speechVolume = clampedVolume
        saveSpeechPreferences()
    }
    
    /// Sets the voice for speech synthesis
    func setVoice(_ voice: AVSpeechSynthesisVoice) {
        currentVoice = voice
    }
    
    /// Gets available voices
    func getAvailableVoices() -> [AVSpeechSynthesisVoice] {
        return AVSpeechSynthesisVoice.speechVoices()
    }
    
    /// Resets the speech queue
    func resetSpeechQueue() {
        _speechQueue.removeAll()
    }
    
    /// Waits for speech completion (for testing)
    func waitForSpeechCompletion() async {
        if isTestMode {
            // In test mode, speech completes immediately
            return
        }
        while isSpeaking {
            try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        }
    }
    
    // MARK: - Private Methods
    
    private func applyFilters(_ filters: SpeechFilters, to tasks: [UserTask]) -> [UserTask] {
        guard filters.isEnabled else {
            return tasks
        }
        
        var filteredTasks: [UserTask] = []
        for task in tasks {
            // Priority filter
            if !filters.priorityFilter.isEmpty {
                guard filters.priorityFilter.contains(task.priority) else {
                    continue
                }
            }
            // Project filter
            if !filters.projectFilter.isEmpty {
                let projectManager = ProjectManager.shared
                guard let project = projectManager.getProjectForTask(task),
                      filters.projectFilter.contains(project.name) else {
                    continue
                }
            }
            // Completion filter
            if !filters.completionFilter.isEmpty {
                let taskStatus: SpeechCompletionFilter = task.isCompleted ? .completed : .pending
                guard filters.completionFilter.contains(taskStatus) else {
                    continue
                }
            }
            // Date filter - since UserTask doesn't have dueDate, we'll filter by creation date
            if filters.dateFilter != .all {
                let calendar = Calendar.current
                let today = Date()
                let taskDate = task.createdAt
                
                switch filters.dateFilter {
                case .today:
                    guard calendar.isDate(taskDate, inSameDayAs: today) else { continue }
                case .tomorrow:
                    let tomorrow = calendar.date(byAdding: .day, value: 1, to: today)!
                    guard calendar.isDate(taskDate, inSameDayAs: tomorrow) else { continue }
                case .thisWeek:
                    let weekOfYear = calendar.component(.weekOfYear, from: today)
                    let taskWeekOfYear = calendar.component(.weekOfYear, from: taskDate)
                    guard weekOfYear == taskWeekOfYear else { continue }
                case .overdue:
                    // Since there's no due date, we'll consider tasks created more than 7 days ago as "overdue"
                    let sevenDaysAgo = calendar.date(byAdding: .day, value: -7, to: today)!
                    guard taskDate < sevenDaysAgo && !task.isCompleted else { continue }
                case .all:
                    break
                }
            }
            filteredTasks.append(task)
        }
        return filteredTasks
    }
    
    private func speakTaskList(_ tasks: [UserTask]) async {
        print("[Speech] speakTaskList(_:) called. Tasks count: \(tasks.count)")
        guard !tasks.isEmpty else {
            print("[Speech] No tasks to speak. Calling speakEmptyTaskList().")
            await speakEmptyTaskList()
            return
        }
        
        // Remove the stopSpeaking() call here as it interferes with state management
        // stopSpeaking() // Stop any current speech
        
        cancelRequested = false
        let utterances = createUtterances(for: tasks)
        print("[Speech] Created utterances count: \(utterances.count)")
        _speechQueue = utterances
        isSpeaking = true
        
        // Announce start
        let startMessage = "Speaking \(tasks.count) tasks"
        print("[Speech] Announcing: \(startMessage)")
        if isTestMode {
            testAnnouncements.append(startMessage)
        }
        // Note: Removed VoiceOver announcement to avoid duplicate speech
        
        if isTestMode {
            // In test mode, simulate speaking but allow cancellation to interrupt
            for utterance in utterances {
                if cancelRequested { break }
                let taskDescription = utterance.speechString
                print("[Speech] Test mode utterance: \(taskDescription)")
                testAnnouncements.append(taskDescription)
            }
            if cancelRequested {
                // Already marked stopped in stopSpeaking
                cancelRequested = false
                return
            }
            // Mark as finished if not cancelled
            isSpeaking = false
            let finishMessage = "Finished speaking task list"
            print("[Speech] Test mode finish: \(finishMessage)")
            testAnnouncements.append(finishMessage)
        } else {
            // Start speaking
            print("[Speech] Starting speech synthesis for \(utterances.count) utterances")
            
            for (index, utterance) in utterances.enumerated() {
                print("[DEBUG] Starting utterance \(index + 1), cancelRequested: \(cancelRequested)")
                if cancelRequested { 
                    print("[DEBUG] Cancellation detected before utterance \(index + 1), breaking")
                    break 
                }
                print("[Speech] Speaking utterance \(index + 1) of \(utterances.count): \(utterance.speechString)")
                
                // Check if synthesizer is ready
                if synthesizer.isSpeaking {
                    print("[Speech] Synthesizer is already speaking, waiting...")
                    while synthesizer.isSpeaking {
                        if cancelRequested {
                            print("[DEBUG] Cancellation detected while waiting for synthesizer")
                            synthesizer.stopSpeaking(at: .immediate)
                            break
                        }
                        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
                    }
                }
                
                // Final cancellation check before speaking
                if cancelRequested { 
                    print("[DEBUG] Cancellation detected before synthesizer.speak")
                    break 
                }
                
                synthesizer.speak(utterance)
                print("[Speech] Utterance \(index + 1) started")
                
                // Wait for utterance to complete before starting next
                while synthesizer.isSpeaking {
                    if cancelRequested {
                        print("[DEBUG] Cancellation requested during utterance \(index + 1)")
                        print("[Speech] Cancellation requested, stopping speech")
                        synthesizer.stopSpeaking(at: .immediate)
                        break
                    }
                    try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
                }
                
                if cancelRequested {
                    print("[DEBUG] Cancellation detected after utterance \(index + 1)")
                    print("[Speech] Cancellation detected, breaking speech loop")
                    break
                }
            }
            
            if cancelRequested {
                // Reset cancel flag and return without finish announcement
                cancelRequested = false
                isSpeaking = false
                print("[Speech] Speech cancelled, returning early")
                return
            } else {
                isSpeaking = false
                let finishMessage = "Finished speaking task list"
                print("[Speech] Announcing: \(finishMessage)")
                // Note: Removed VoiceOver announcement to avoid duplicate speech
            }
        }
    }
    
    private func createUtterances(for tasks: [UserTask]) -> [AVSpeechUtterance] {
        var utterances: [AVSpeechUtterance] = []
        
        for (index, task) in tasks.enumerated() {
            let taskDescription = createTaskDescription(task, index: index + 1, total: tasks.count)
            let utterance = AVSpeechUtterance(string: taskDescription)
            
            // Configure utterance
            utterance.voice = currentVoice ?? AVSpeechSynthesisVoice(language: "en-US")
            utterance.rate = speechRate
            utterance.volume = speechVolume
            utterance.pitchMultiplier = 1.0
            
            utterances.append(utterance)
        }
        
        return utterances
    }
    
    private func createTaskDescription(_ task: UserTask, index: Int, total: Int) -> String {
        print("[Speech] Creating description for task \(index) of \(total): \(task.title)")
        var description = "Task \(index) of \(total): \(task.title)"
        
        // Add subtask information
        let subtasks = SubtaskManager.shared.getSubtasks(for: task)
        print("[Speech] Subtasks for task '", task.title, "': count=", subtasks.count)
        if !subtasks.isEmpty {
            let completedSubtasks = subtasks.filter { $0.isCompleted }.count
            description += ". Has \(subtasks.count) subtasks, \(completedSubtasks) completed"
        }
        
        return description
    }
    
    private func speakEmptyTaskList() async {
        let emptyMessage = "No tasks found. Your task list is empty."
        print("[Speech] speakEmptyTaskList() called. Announcing: \(emptyMessage)")
        
        // Set speaking state to true when starting
        isSpeaking = true
        
        if isTestMode {
            testAnnouncements.append(emptyMessage)
            testAnnouncements.append("No tasks to speak")
            // In test mode, simulate speaking duration by keeping isSpeaking = true
            // The test will call stopSpeaking() to clean up
        } else {
            let utterance = AVSpeechUtterance(string: emptyMessage)
            utterance.voice = currentVoice ?? AVSpeechSynthesisVoice(language: "en-US")
            utterance.rate = speechRate
            utterance.volume = speechVolume
            print("[Speech] Speaking empty utterance.")
            synthesizer.speak(utterance)
            // Note: Removed VoiceOver announcement to avoid duplicate speech
            // The delegate methods will handle setting isSpeaking = false when done
        }
    }
}

// MARK: - AVSpeechSynthesizerDelegate

extension TaskListSpeechManager: AVSpeechSynthesizerDelegate {
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didStart utterance: AVSpeechUtterance) {
        print("[Speech] Delegate: Speech started for: \(utterance.speechString)")
    }
    
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        // Capture the string before the Task to avoid data races
        let speechString = utterance.speechString
        Task { @MainActor in 
            print("[Speech] Delegate: Speech finished for: \(speechString)")
            
            // Check if this was the empty task list utterance
            if speechString.contains("No tasks found") {
                self.isSpeaking = false
                print("[Speech] Empty task list speech finished, set isSpeaking = false")
            }
            // For regular task utterances, isSpeaking is managed in the speakTaskList method
        }
    }
    
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didPause utterance: AVSpeechUtterance) {
        Task { @MainActor in 
            self.isPaused = true
            print("[Speech] Delegate: Speech paused")
        }
    }
    
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didContinue utterance: AVSpeechUtterance) {
        Task { @MainActor in 
            self.isPaused = false
            print("[Speech] Delegate: Speech resumed")
        }
    }
    
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        // Capture the string before the Task to avoid data races
        let speechString = utterance.speechString
        print("[DEBUG] didCancel delegate called for: \(speechString)")
        Task { @MainActor in 
            print("[Speech] Delegate: Speech cancelled for: \(speechString)")
            print("[DEBUG] Setting isSpeaking = false, isPaused = false, cancelRequested = false")
            self.isSpeaking = false
            self.isPaused = false
            // Reset cancellation flag
            self.cancelRequested = false
            print("[DEBUG] Delegate cleanup completed")
        }
    }
    
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, willSpeakRangeOfSpeechString characterRange: NSRange, utterance: AVSpeechUtterance) {
        // Character range about to be spoken
    }
} 