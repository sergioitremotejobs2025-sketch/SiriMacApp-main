import Foundation

// MARK: - Main Checklist Models

struct TDDCodeReviewChecklist {
    let id: String
    let items: [ChecklistItem]
    let metadata: ChecklistMetadata
    let version: String
    let teamConfiguration: TDDChecklistConfiguration
    let strictModeItems: [ChecklistItem]
    let createdAt: Date
    let lastUpdated: Date
}

struct ChecklistItem {
    let id: String
    let title: String
    let description: String
    let category: ChecklistCategory
    let priority: ChecklistPriority
    let weight: Double
    let validationRules: [CodeReviewValidationRule]
    let isRequired: Bool
}

struct ChecklistMetadata {
    let codeType: CodeAnalysisType
    let analysisDepth: AnalysisDepth
    let estimatedCompletionTime: TimeInterval
    let complexity: ComplexityLevel
    let tags: [String]
}

// MARK: - Configuration Models

struct TDDChecklistConfiguration {
    let teamName: String
    let projectType: ProjectType
    let strictMode: Bool
    let customRules: [CustomRule]
    let preferences: TeamPreferences
    
    init(teamName: String, projectType: ProjectType, strictMode: Bool) {
        self.teamName = teamName
        self.projectType = projectType
        self.strictMode = strictMode
        self.customRules = []
        self.preferences = TeamPreferences()
    }
}

struct TeamPreferences {
    let namingConventions: NamingConventions
    let codeOrganizationRules: CodeOrganizationRules
    let testingStandards: TestingStandards
    
    init() {
        self.namingConventions = NamingConventions()
        self.codeOrganizationRules = CodeOrganizationRules()
        self.testingStandards = TestingStandards()
    }
}

struct NamingConventions {
    let testMethodPrefix: String
    let testClassSuffix: String
    let minimumDescriptiveness: Int
    
    init() {
        self.testMethodPrefix = "test"
        self.testClassSuffix = "Tests"
        self.minimumDescriptiveness = 3
    }
}

struct CodeOrganizationRules {
    let maxFileSize: Int
    let maxMethodLength: Int
    let requiredTestToCodeRatio: Double
    
    init() {
        self.maxFileSize = 300
        self.maxMethodLength = 50
        self.requiredTestToCodeRatio = 1.0
    }
}

struct TestingStandards {
    let requiresSetupTeardown: Bool
    let minimumTestCoverage: Double
    let requiresEdgeCaseTesting: Bool
    
    init() {
        self.requiresSetupTeardown = true
        self.minimumTestCoverage = 0.8
        self.requiresEdgeCaseTesting = true
    }
}

struct CustomRule {
    let id: String
    let name: String
    let description: String
    let pattern: String
    let severity: RuleSeverity
}

// MARK: - Analysis Input Models

struct CodeAnalysisInput {
    let productionCode: String
    let testCode: String
    let metadata: AnalysisMetadata?
    
    init(productionCode: String, testCode: String) {
        self.productionCode = productionCode
        self.testCode = testCode
        self.metadata = nil
    }
}

struct AnalysisMetadata {
    let fileName: String
    let fileSize: Int
    let lastModified: Date
    let author: String
}

struct TestStructureInput {
    let testClasses: [String]
    let testMethods: [String]
    let setupMethods: [String]
    let helperMethods: [String]
}

struct CodeOrganizationInput {
    let fileCount: Int
    let averageFileSize: Int
    let testToCodeRatio: Double
    let duplicatedCodePercentage: Double
}

struct ComplianceAnalysisInput {
    let redPhaseCompliance: Double
    let greenPhaseCompliance: Double
    let refactorPhaseCompliance: Double
    let testCoverage: Double
    let namingConventions: Double
}

// MARK: - Analysis Result Models

struct TDDComplianceResult {
    let hasRedPhase: Bool
    let hasGreenPhase: Bool
    let hasRefactorPhase: Bool
    let complianceScore: Double
    let detectedPatterns: [TDDPattern]
    let missedOpportunities: [String]
}

struct TestCoverageAnalysis {
    let coveragePercentage: Double
    let uncoveredMethods: [String]
    let hasEdgeCaseTests: Bool
    let coveredLines: Int
    let totalLines: Int
    let recommendations: [String]
}

struct TDDPatternAnalysis {
    let detectedPatterns: [TDDPattern]
    let hasAntiPatterns: Bool
    let goodPatterns: [TDDPattern]
    let antiPatterns: [TDDPattern]
    let recommendations: [String]
    let confidenceScore: Double
}

struct TestNamingAnalysis {
    let goodNames: [String]
    let badNames: [String]
    let suggestions: [NamingSuggestion]
    let overallScore: Double
}

struct NamingSuggestion {
    let originalName: String
    let suggestedName: String
    let reason: String
    let priority: SuggestionPriority
}

struct TestStructureAnalysis {
    let hasProperOrganization: Bool
    let hasSetupTeardown: Bool
    let organizationScore: Double
    let improvements: [StructureImprovement]
    let strengths: [String]
}

struct StructureImprovement {
    let area: String
    let suggestion: String
    let impact: ImpactLevel
    let effort: EffortLevel
}

struct CodeOrganizationAssessment {
    let maintainabilityScore: Double
    let recommendations: [String]
    let testRatioEvaluation: TestRatioEvaluation
    let duplicateCodeIssues: [DuplicateCodeIssue]
}

struct TestRatioEvaluation {
    let currentRatio: Double
    let targetRatio: Double
    let isAdequate: Bool
    let improvementNeeded: Double
}

struct DuplicateCodeIssue {
    let location: String
    let duplicateCount: Int
    let severity: IssueSeverity
    let refactoringAdvice: String
}

// MARK: - Scoring Models

struct ComplianceScore {
    let overallScore: Double
    let weightedComponents: [WeightedComponent]
    let grade: LetterGrade
    let percentile: Int
    let breakdown: ScoreBreakdown
}

struct WeightedComponent {
    let component: String
    let score: Double
    let weight: Double
    let contribution: Double
}

struct ScoreBreakdown {
    let redPhaseScore: Double
    let greenPhaseScore: Double
    let refactorPhaseScore: Double
    let testCoverageScore: Double
    let namingScore: Double
}

// MARK: - Feedback Models

struct TDDFeedback {
    let suggestions: [FeedbackSuggestion]
    let criticalIssues: [CriticalIssue]
    let nextSteps: NextStepsGuide
    let estimatedImprovementTime: TimeInterval
    let prioritizedActions: [PrioritizedAction]
}

struct FeedbackSuggestion {
    let title: String
    let description: String
    let category: FeedbackCategory
    let priority: FeedbackPriority
    let estimatedEffort: TimeInterval
}

struct CriticalIssue {
    let issue: String
    let severity: IssueSeverity
    let impact: String
    let resolution: String
    let urgency: UrgencyLevel
}

struct NextStepsGuide {
    let immediateActions: [String]
    let shortTermGoals: [String]
    let longTermObjectives: [String]
    let resources: [Resource]
}

struct Resource {
    let title: String
    let type: ResourceType
    let url: String?
    let description: String
}

struct PrioritizedAction {
    let action: String
    let rationale: String
    let priority: Int
    let dependencies: [String]
}

// MARK: - Trend Analysis Models

struct TrendDataPoint {
    let date: Date
    let score: Double
    let metadata: [String: String]
    
    init(date: Date, score: Double) {
        self.date = date
        self.score = score
        self.metadata = [:]
    }
}

struct TrendAnalysis {
    let isImproving: Bool
    let improvementRate: Double
    let projections: [TrendProjection]
    let insights: [TrendInsight]
    let recommendations: [String]
}

struct TrendProjection {
    let futureDate: Date
    let projectedScore: Double
    let confidence: Double
}

struct TrendInsight {
    let insight: String
    let supportingData: [String]
    let significance: SignificanceLevel
}

// MARK: - Integration Models

struct WorkflowIntegration {
    let hasWorkflowReferences: Bool
    let linkedGuides: [CodeReviewWorkflowGuideReference]
    let contextualHelp: ContextualHelp
    let crossReferences: [CrossReference]
}

struct CodeReviewWorkflowGuideReference {
    let guideId: String
    let title: String
    let relevantSections: [String]
    let applicability: Double
}

struct ContextualHelp {
    let helpText: String
    let examples: [HelpExample]
    let relatedTopics: [String]
}

struct HelpExample {
    let title: String
    let code: String
    let explanation: String
}

struct CrossReference {
    let referenceId: String
    let title: String
    let type: ReferenceType
    let relevance: Double
}

// MARK: - Export Models

struct ChecklistExport {
    let content: String
    let format: ExportFormat
    let metadata: ExportMetadata
    let isWebCompatible: Bool
    let isPrintable: Bool
}

struct ExportMetadata {
    let generatedAt: Date
    let version: String
    let checksum: String
    let fileSize: Int
}

// MARK: - Real-time Validation Models

struct RealTimeValidationResult {
    let responseTime: TimeInterval
    let issues: [ValidationIssue]
    let isComplete: Bool
    let suggestions: [QuickSuggestion]
}

struct ValidationIssue {
    let type: IssueType
    let severity: IssueSeverity
    let location: CodeLocation
    let message: String
    let quickFix: String?
}

struct CodeLocation {
    let line: Int
    let column: Int
    let length: Int
}

struct QuickSuggestion {
    let suggestion: String
    let applicableRange: CodeLocation
    let confidence: Double
}

// MARK: - Supporting Types and Enums

enum ChecklistCategory {
    case redPhase
    case greenPhase
    case refactorPhase
    case testCoverage
    case naming
    case organization
    case teamSpecific
    case performance
}

enum ChecklistPriority: Int, CaseIterable {
    case critical = 1
    case high = 2
    case medium = 3
    case low = 4
}

enum ProjectType {
    case mobileApp
    case webApp
    case desktopApp
    case library
    case framework
    case microservice
    case unknown
}

enum CodeAnalysisType {
    case unitTest
    case integrationTest
    case uiTest
    case performanceTest
    case securityTest
}

enum AnalysisDepth {
    case shallow
    case medium
    case deep
    case comprehensive
}

enum ComplexityLevel {
    case simple
    case moderate
    case complex
    case veryComplex
}

enum CodeReviewValidationRule {
    case hasTestPrefix
    case hasDescriptiveName
    case hasAssertions
    case hasProperSetup
    case followsNamingConvention
}

enum TDDPattern {
    case redGreenRefactor
    case testFirst
    case minimalistImplementation
    case continuousRefactoring
    case testDoubles
    case antiPattern(String)
}

enum ExportFormat {
    case json
    case html
    case pdf
    case markdown
    case xml
}

enum RuleSeverity {
    case error
    case warning
    case info
    case suggestion
}

enum SuggestionPriority {
    case immediate
    case soon
    case eventual
    case optional
}

enum ImpactLevel {
    case high
    case medium
    case low
}

// Removed local EffortLevel definition; use the canonical one from Models/EffortLevel.swift

enum IssueSeverity {
    case critical
    case major
    case minor
    case cosmetic
}

enum LetterGrade {
    case aPlus
    case a
    case aMinus
    case bPlus
    case b
    case bMinus
    case cPlus
    case c
    case cMinus
    case d
    case f
}

enum FeedbackCategory {
    case testStructure
    case naming
    case coverage
    case organization
    case performance
    case bestPractices
}

enum FeedbackPriority {
    case urgent
    case high
    case normal
    case low
}

enum UrgencyLevel {
    case immediate
    case thisWeek
    case thisMonth
    case whenPossible
}

enum ResourceType {
    case documentation
    case tutorial
    case bestPractice
    case tool
    case reference
}

enum SignificanceLevel {
    case high
    case medium
    case low
}

enum ReferenceType {
    case workflowGuide
    case bestPractice
    case trainingMaterial
    case documentation
}

enum IssueType {
    case syntax
    case structure
    case naming
    case coverage
    case performance
    case style
}

// MARK: - Error Types

enum TDDChecklistError: Error, Equatable {
    case invalidCodeInput
    case invalidConfiguration
    case analysisFailure
    case exportFailure
    case integrationFailure
    case performanceTimeout
    case unsupportedFormat
    case missingData
}