import Foundation

// MARK: - User Acceptance Testing Models
// Created for Task 5.2: User Acceptance Testing
// These models support the UAT framework for scenario-based testing

// MARK: - Protocols for Dependency Injection

/// Protocol for user simulation (for testing)
public protocol UserSimulatorProtocol: Sendable {
    var simulateRetries: Bool { get }
    var simulateError: Bool { get }
    func simulate(scenario: UserScenario) async -> ScenarioExecutionResult
}

/// Protocol for feedback collection
public protocol FeedbackCollectorProtocol: Sendable {
    func collect(for scenarioId: String) async -> UserFeedback
    func showPrompt(for scenarioId: String, timing: PromptTiming) async
}

/// Prompt timing options for feedback collection
public enum PromptTiming: String, Codable, Sendable {
    case immediate = "immediate"
    case afterScenarioCompletion = "after_completion"
    case deferred = "deferred"
}

/// User scenario for acceptance testing
public struct UserScenario: Codable, Equatable, Sendable {
    public let id: String
    public let name: String
    public let description: String
    public let steps: [String]
    public let expectedOutcome: String
    public let acceptanceCriteria: [String]
    public let estimatedDuration: TimeInterval
    
    public init(
        id: String,
        name: String,
        description: String,
        steps: [String],
        expectedOutcome: String,
        acceptanceCriteria: [String],
        estimatedDuration: TimeInterval
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.steps = steps
        self.expectedOutcome = expectedOutcome
        self.acceptanceCriteria = acceptanceCriteria
        self.estimatedDuration = estimatedDuration
    }
}

// MARK: - Common Scenarios
extension UserScenario {
    public static let newUserOnboarding = UserScenario(
        id: "new-user-onboarding",
        name: "New User Onboarding",
        description: "First-time user completes onboarding flow",
        steps: [
            "Launch application",
            "View welcome screen",
            "Grant permissions",
            "Complete tutorial",
            "Reach main interface"
        ],
        expectedOutcome: "User successfully completes onboarding and reaches main interface",
        acceptanceCriteria: [
            "Onboarding completes in under 2 minutes",
            "All permissions are requested clearly",
            "Tutorial is easy to follow",
            "User can skip optional steps"
        ],
        estimatedDuration: 120
    )
    
    public static let hotkeyConfiguration = UserScenario(
        id: "hotkey-configuration",
        name: "Hotkey Configuration",
        description: "User configures a custom hotkey",
        steps: [
            "Open settings",
            "Navigate to hotkeys",
            "Select action to configure",
            "Record new hotkey combination",
            "Save configuration",
            "Test hotkey works"
        ],
        expectedOutcome: "User successfully configures and tests a custom hotkey",
        acceptanceCriteria: [
            "Hotkey configuration completes in under 1 minute",
            "Clear feedback during recording",
            "Conflict detection works",
            "Hotkey activates immediately"
        ],
        estimatedDuration: 60
    )
    
    public static let taskCreation = UserScenario(
        id: "task-creation",
        name: "Task Creation",
        description: "User creates a new task using hotkey",
        steps: [
            "Press configured hotkey",
            "Application activates",
            "Navigate to task section",
            "Enter task details",
            "Save task",
            "Verify task appears in list"
        ],
        expectedOutcome: "User successfully creates a task via hotkey activation",
        acceptanceCriteria: [
            "Task creation completes in under 30 seconds",
            "Hotkey activation is instant",
            "Task form is intuitive",
            "Task saves without errors"
        ],
        estimatedDuration: 30
    )
    
    public static let experiencedUserProductivity = UserScenario(
        id: "experienced-user-productivity",
        name: "Experienced User Productivity",
        description: "Power user leverages advanced features",
        steps: [
            "Use multiple hotkeys",
            "Navigate with keyboard shortcuts",
            "Customize settings",
            "Complete tasks efficiently"
        ],
        expectedOutcome: "User demonstrates high productivity with advanced features",
        acceptanceCriteria: [
            "Hotkeys work reliably",
            "Settings are easy to customize",
            "Workflow is efficient"
        ],
        estimatedDuration: 300
    )
    
    public static let errorRecovery = UserScenario(
        id: "error-recovery",
        name: "Error Recovery",
        description: "User encounters and recovers from an error",
        steps: [
            "Trigger error condition",
            "View error message",
            "Follow recovery steps",
            "Successfully recover"
        ],
        expectedOutcome: "User successfully recovers from error",
        acceptanceCriteria: [
            "Error messages are clear",
            "Recovery steps are obvious",
            "No data loss occurs"
        ],
        estimatedDuration: 60
    )
    
    public static let accessibilityUser = UserScenario(
        id: "accessibility-user",
        name: "Accessibility User Experience",
        description: "User with accessibility needs uses the app",
        steps: [
            "Enable VoiceOver",
            "Navigate with keyboard",
            "Use accessibility hotkeys",
            "Complete tasks"
        ],
        expectedOutcome: "User successfully completes tasks using accessibility features",
        acceptanceCriteria: [
            "All features accessible via keyboard",
            "VoiceOver labels are clear",
            "High contrast mode works",
            "Keyboard navigation is logical"
        ],
        estimatedDuration: 180
    )
}

/// Acceptance criterion for validation
public struct AcceptanceCriterion: Codable, Equatable, Sendable {
    public let id: String
    public let description: String
    public let type: CriterionType
    public let threshold: Double?
    
    public init(id: String, description: String, type: CriterionType, threshold: Double? = nil) {
        self.id = id
        self.description = description
        self.type = type
        self.threshold = threshold
    }
}

/// Types of acceptance criteria
public enum CriterionType: String, Codable, Sendable {
    case performance  // Time-based criteria
    case usability    // User experience criteria
    case functional   // Feature functionality criteria
    case accessibility // Accessibility compliance
}

/// User feedback collected during testing
public struct UserFeedback: Codable, Equatable, Sendable {
    public let scenarioId: String
    public let satisfactionRating: Int  // 1-5
    public let completionTime: TimeInterval
    public let difficultyRating: Int  // 1-5
    public let comments: String
    public let timestamp: Date
    
    public init(
        scenarioId: String,
        satisfactionRating: Int,
        completionTime: TimeInterval,
        difficultyRating: Int,
        comments: String,
        timestamp: Date = Date()
    ) {
        self.scenarioId = scenarioId
        self.satisfactionRating = satisfactionRating
        self.completionTime = completionTime
        self.difficultyRating = difficultyRating
        self.comments = comments
        self.timestamp = timestamp
    }
}

/// Aggregated feedback metrics
public struct AggregatedFeedback: Codable, Equatable, Sendable {
    public let averageSatisfaction: Double
    public let averageCompletionTime: Double
    public let averageDifficulty: Double
    public let sampleSize: Int
    
    public init(
        averageSatisfaction: Double,
        averageCompletionTime: Double,
        averageDifficulty: Double,
        sampleSize: Int
    ) {
        self.averageSatisfaction = averageSatisfaction
        self.averageCompletionTime = averageCompletionTime
        self.averageDifficulty = averageDifficulty
        self.sampleSize = sampleSize
    }
}

/// User action tracking
public struct UserAction: Codable, Equatable, Sendable {
    public let type: ActionType
    public let timestamp: Date
    public let duration: TimeInterval?
    public let metadata: [String: String]
    
    public init(
        type: ActionType,
        timestamp: Date = Date(),
        duration: TimeInterval? = nil,
        metadata: [String: String] = [:]
    ) {
        self.type = type
        self.timestamp = timestamp
        self.duration = duration
        self.metadata = metadata
    }
}

/// Types of user actions
public enum ActionType: String, Codable, Sendable {
    case hotkeyPress = "hotkey_press"
    case navigationClick = "navigation_click"
    case formSubmission = "form_submission"
    case settingsChange = "settings_change"
    case taskCreation = "task_creation"
    case taskCompletion = "task_completion"
}

/// Scenario execution result
public struct ScenarioExecutionResult: Codable, Equatable, Sendable {
    public let success: Bool
    public let completedSteps: Int
    public let totalSteps: Int
    public let duration: TimeInterval
    public let errors: [String]
    public let meetsAcceptanceCriteria: Bool
    
    public init(
        success: Bool,
        completedSteps: Int,
        totalSteps: Int,
        duration: TimeInterval,
        errors: [String] = [],
        meetsAcceptanceCriteria: Bool = false
    ) {
        self.success = success
        self.completedSteps = completedSteps
        self.totalSteps = totalSteps
        self.duration = duration
        self.errors = errors
        self.meetsAcceptanceCriteria = meetsAcceptanceCriteria
    }
}

/// User interaction pattern
public struct UserInteractionPattern: Codable, Equatable, Sendable {
    public let type: PatternType
    public let frequency: Int
    public let averageDuration: TimeInterval
    public let description: String
    
    public init(type: PatternType, frequency: Int, averageDuration: TimeInterval, description: String) {
        self.type = type
        self.frequency = frequency
        self.averageDuration = averageDuration
        self.description = description
    }
}

/// Types of interaction patterns
public enum PatternType: String, Codable, Sendable {
    case frequentHotkeyUsage = "frequent_hotkey"
    case menuNavigation = "menu_navigation"
    case settingsAccess = "settings_access"
    case taskManagement = "task_management"
}

/// Usability issue
public struct UsabilityIssue: Codable, Equatable, Sendable {
    public let type: UsabilityIssueType
    public let description: String
    public let severity: UsabilityIssueSeverity
    public let affectedScenario: String?
    
    public init(type: UsabilityIssueType, description: String, severity: UsabilityIssueSeverity, affectedScenario: String? = nil) {
        self.type = type
        self.description = description
        self.severity = severity
        self.affectedScenario = affectedScenario
    }
}

/// Types of usability issues
public enum UsabilityIssueType: String, Codable, Sendable {
    case excessiveRetries = "excessive_retries"
    case confusingNavigation = "confusing_navigation"
    case unclearFeedback = "unclear_feedback"
    case accessibilityBarrier = "accessibility_barrier"
    case performanceIssue = "performance_issue"
}

/// Usability issue severity levels
public enum UsabilityIssueSeverity: String, Codable, Sendable {
    case critical
    case high
    case medium
    case low
}

/// User onboarding progress tracking
public struct UserOnboardingProgress: Codable, Equatable, Sendable {
    public let completedSteps: Int
    
    public init(completedSteps: Int) {
        self.completedSteps = completedSteps
    }
}

