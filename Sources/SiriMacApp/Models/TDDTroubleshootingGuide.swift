import Foundation

// MARK: - Main Troubleshooting Guide Models

struct TDDTroubleshootingGuide {
    let id: String
    let version: String
    let problems: [TroubleshootingProblem]
    let solutions: [TroubleshootingSolution]
    let metadata: TroubleshootingMetadata
    let stepByStepInstructions: [GuidanceStep]
    let context: TroubleshootingContext
    let isContextSpecific: Bool
    let createdAt: Date
    let lastUpdated: Date
}

struct TroubleshootingProblem {
    let id: String
    let type: ProblemType
    let description: String
    let code: String?
    let context: TroubleshootingContext
    let severity: ProblemSeverity
    let confidence: Double
    let detectedAt: Date
    
    init(type: ProblemType, description: String, code: String, context: TroubleshootingContext) {
        self.id = UUID().uuidString
        self.type = type
        self.description = description
        self.code = code
        self.context = context
        self.severity = .medium
        self.confidence = 0.8
        self.detectedAt = Date()
    }
}

struct TroubleshootingSolution {
    let id: String
    let type: SolutionType
    let title: String
    let description: String
    let steps: [SolutionStep]
    let estimatedEffort: TimeInterval
    let priority: SolutionPriority
    let impact: Double
    let successProbability: Double
    let effort: Double
    let priorityReason: String?
    let isWorkflowAligned: Bool
    
    init(type: SolutionType, title: String, description: String, priority: SolutionPriority) {
        self.id = UUID().uuidString
        self.type = type
        self.title = title
        self.description = description
        self.steps = []
        self.estimatedEffort = 1800 // 30 minutes default
        self.priority = priority
        self.impact = 0.8
        self.successProbability = 0.8
        self.effort = 0.5
        self.priorityReason = nil
        self.isWorkflowAligned = true
    }
}

struct TroubleshootingMetadata {
    let problemsDetected: Int
    let solutionsGenerated: Int
    let analysisDepth: AnalysisDepth
    let estimatedTime: TimeInterval
    let complexity: ComplexityLevel
    let tags: [String]
}

// MARK: - Scenario and Context Models

struct TroubleshootingScenario {
    let code: String
    let problemType: ProblemType
    let context: TroubleshootingContext
    let metadata: [String: String]
    
    init(code: String, problemType: ProblemType, context: TroubleshootingContext) {
        self.code = code
        self.problemType = problemType
        self.context = context
        self.metadata = [:]
    }
}

struct CodebaseContext {
    let type: CodebaseType
    let characteristics: [String]
    let constraints: [String]
    let preferences: [String]
    
    init(type: CodebaseType, characteristics: [String]) {
        self.type = type
        self.characteristics = characteristics
        self.constraints = []
        self.preferences = []
    }
}

// MARK: - Root Cause Analysis Models

struct RootCause {
    let id: String
    let category: RootCauseCategory
    let explanation: String
    let likelihood: Double
    let relatedPatterns: [String]
    let contributingFactors: [String]
}

struct DiagnosticAccuracy {
    let truePositiveRate: Double
    let falsePositiveRate: Double
    let precision: Double
    let recall: Double
    let f1Score: Double
}

// MARK: - Solution and Guidance Models

struct SolutionStep {
    let id: String
    let instruction: String
    let verification: String
    let order: Int
    let hasCodeExample: Bool
    let codeExample: String?
    let expectedOutcome: String?
    let estimatedTime: TimeInterval
}

struct StepByStepGuidance {
    let id: String
    let steps: [GuidanceStep]
    let prerequisites: [String]
    let estimatedTime: TimeInterval
    let successCriteria: [String]
    let troubleshootingTips: [String]
}

struct GuidanceStep {
    let instruction: String
    let verification: String
    let order: Int
    let hasCodeExample: Bool
    let codeExample: String?
    let expectedOutcome: String?
}

// MARK: - Pattern Recognition Models

struct RecognizedPattern {
    let id: String
    let name: String
    let description: String
    let confidence: Double
    let relatedProblems: [ProblemType]
    let frequency: Int
    let lastSeen: Date
}

struct PatternStatistics {
    let totalPatternsRecognized: Int
    let uniquePatterns: Int
    let averageConfidence: Double
    let mostCommonPattern: String
    let patternFrequencies: [String: Int]
}

struct AntiPattern {
    let id: String
    let type: AntiPatternType
    let explanation: String
    let refactoringAdvice: String
    let severity: Double
    let alternatives: [String]
    let examples: [String]
}

struct PatternLearningData {
    let code: String
    let actualPattern: ProblemType
    let confidence: Double
    let metadata: [String: String]
    
    init(code: String, actualPattern: ProblemType, confidence: Double) {
        self.code = code
        self.actualPattern = actualPattern
        self.confidence = confidence
        self.metadata = [:]
    }
}

struct PatternLearningStatistics {
    let trainingDataPoints: Int
    let modelAccuracy: Double
    let lastUpdated: Date
    let improvementRate: Double
}

// MARK: - Integration Models

// Using canonical WorkflowIntegration from TDDCodeReviewChecklist.swift

struct WorkflowReference {
    let id: String
    let title: String
    let description: String
    let url: String?
    let relevance: Double
}

struct TrainingReference {
    let id: String
    let title: String
    let type: TrainingType
    let url: String?
    let applicability: Double
}

struct BestPracticeLink {
    let id: String
    let title: String
    let category: String
    let description: String
    let priority: Int
}

// MARK: - Diagnostic Models

struct ContextualDiagnostics {
    let id: String
    let context: CodebaseType
    let isContextSpecific: Bool
    let contextualRecommendations: [String]
    let considersConstraints: Bool
    let adaptations: [String]
}

struct RealTimeTroubleshooting {
    let id: String
    let problems: [TroubleshootingProblem]
    let quickFixes: [QuickFix]
    let immediateGuidance: String
    let responseTime: TimeInterval
    let isRealTimeCapable: Bool
    let timestamp: Date
}

struct QuickFix {
    let id: String
    let title: String
    let description: String
    let codeExample: String?
    let estimatedTime: TimeInterval
    let confidence: Double
}

// MARK: - Unknown Problem Handling

struct UnknownProblemResult {
    let problemType: ProblemType
    let fallbackSolutions: [TroubleshootingSolution]
    let learningOpportunity: LearningOpportunity
    let requiresHumanReview: Bool
    let similarPatterns: [RecognizedPattern]
}

struct LearningOpportunity {
    let id: String
    let description: String
    let suggestedClassification: ProblemType?
    let confidence: Double
    let trainingValue: Double
}

// MARK: - Version Management

struct VersionInfo {
    let current: String
    let previous: String?
    let releaseNotes: [String]
    let breakingChanges: [String]
    let migrationSteps: [String]
}

struct UpgradeInfo {
    let fromVersion: String
    let toVersion: String
    let isCompatible: Bool
    let migrationRequired: Bool
    let steps: [String]
    let estimatedTime: TimeInterval
}

// MARK: - Enums

enum ProblemType: String, CaseIterable {
    case missingTests = "missing_tests"
    case failingTest = "failing_test"
    case greenPhaseViolation = "green_phase_violation"
    case redPhaseViolation = "red_phase_violation"
    case implementationBeforeTests = "implementation_before_tests"
    case incompleteTest = "incomplete_test"
    case wrongExpectation = "wrong_expectation"
    case meaninglessTest = "meaningless_test"
    case complexImplementation = "complex_implementation"
    case unknown = "unknown"
}

enum TroubleshootingContext: String, CaseIterable {
    case unitTesting = "unit_testing"
    case integrationTesting = "integration_testing"
    case tddCycle = "tdd_cycle"
    case asyncTesting = "async_testing"
    case general = "general"
}

enum ProblemSeverity: String, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case critical = "critical"
}

enum SolutionType: String, CaseIterable {
    case createUnitTests = "create_unit_tests"
    case followTDDCycle = "follow_tdd_cycle"
    case fixTestStructure = "fix_test_structure"
    case improveAssertion = "improve_assertion"
    case refactorImplementation = "refactor_implementation"
    case addEdgeCases = "add_edge_cases"
}

enum SolutionPriority: String, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case critical = "critical"
}

enum RootCauseCategory: String, CaseIterable {
    case timingIssues = "timing_issues"
    case asyncPatterns = "async_patterns"
    case testStructure = "test_structure"
    case implementationDesign = "implementation_design"
    case environmentSetup = "environment_setup"
    case dependencies = "dependencies"
}

enum CodebaseType: String, CaseIterable {
    case legacy = "legacy"
    case greenfield = "greenfield"
    case microservice = "microservice"
    case monolith = "monolith"
    case library = "library"
}

enum AntiPatternType: String, CaseIterable {
    case implementationBeforeTests = "implementation_before_tests"
    case complexImplementation = "complex_implementation"
    case meaninglessTests = "meaningless_tests"
    case oneGiantTest = "one_giant_test"
    case testingImplementationDetails = "testing_implementation_details"
}

// Using canonical AnalysisDepth and ComplexityLevel from TDDCodeReviewChecklist.swift

enum TrainingType: String, CaseIterable {
    case tutorial = "tutorial"
    case documentation = "documentation"
    case video = "video"
    case interactive = "interactive"
    case reference = "reference"
}

// MARK: - Error Types

enum TroubleshootingError: Error, Equatable {
    case invalidCodeInput
    case analysisFailure
    case solutionGenerationFailure
    case patternRecognitionFailure
    case workflowIntegrationFailure
    case realTimeProcessingFailure
    case unknownProblemType
}