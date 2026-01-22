import Foundation

// MARK: - Main Workflow Guide Model

struct TDDWorkflowGuide {
    let id: String
    let title: String
    let overview: String
    let steps: [WorkflowStep]
    let prerequisites: [String]
    let estimatedDuration: TimeInterval
    let version: String
    let lastUpdated: Date
    let tableOfContents: [String]
}

// MARK: - Workflow Step Model

struct WorkflowStep {
    let title: String
    let description: String
    let actionItems: [String]
    let estimatedTime: TimeInterval
}

// MARK: - Supporting Types

enum TDDWorkflowType {
    case redGreenRefactor
    case redPhase
    case greenPhase
    case refactorPhase
    case invalid
}

enum TDDWorkflowGuideError: Error, Equatable {
    case invalidWorkflowType
    case generationFailed
    case validationFailed
}

// MARK: - Validation Types

struct GuideValidationResult {
    let isValid: Bool
    let errors: [String]
    let warnings: [String]
}

// MARK: - Accessibility Features

struct AccessibilityFeatures {
    let supportsVoiceOver: Bool
    let supportsKeyboardNavigation: Bool
    let supportsHighContrast: Bool
}

// MARK: - Reference Types

struct BestPracticeReference {
    let title: String
    let section: String
    let relevance: String
}

struct TrainingMaterialReference {
    let title: String
    let section: String
    let moduleId: String
}