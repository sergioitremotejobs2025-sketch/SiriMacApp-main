import Foundation

@MainActor
class TDDWorkflowGuideManager {
    
    // MARK: - Properties
    
    private var guideCache: [TDDWorkflowType: TDDWorkflowGuide] = [:]
    private let cacheQueue = DispatchQueue(label: "guide.cache", attributes: .concurrent)
    
    // MARK: - Initialization
    
    init() {
        setupInitialCache()
    }
    
    // MARK: - Public Methods
    
    func generateWorkflowGuide(for workflowType: TDDWorkflowType) throws -> TDDWorkflowGuide {
        guard workflowType != .invalid else {
            throw TDDWorkflowGuideError.invalidWorkflowType
        }
        
        // Check cache first for performance
        if let cachedGuide = guideCache[workflowType] {
            return cachedGuide
        }
        
        // Generate new guide
        let guide = createGuide(for: workflowType)
        
        // Cache the generated guide
        guideCache[workflowType] = guide
        
        return guide
    }
    
    func validateBestPracticesIntegration(_ guide: TDDWorkflowGuide) -> Bool {
        // Validate that the guide properly integrates with TDD best practices
        return !guide.steps.isEmpty && 
               guide.estimatedDuration > 0 &&
               !guide.overview.isEmpty
    }
    
    func getBestPracticesReferences(for guide: TDDWorkflowGuide) -> [BestPracticeReference] {
        // Return relevant best practices references for the guide
        return [
            BestPracticeReference(
                title: "Test-Driven Development Fundamentals",
                section: "Red-Green-Refactor Cycle",
                relevance: "High"
            ),
            BestPracticeReference(
                title: "Writing Effective Tests",
                section: "Test Structure and Assertions",
                relevance: "High"
            ),
            BestPracticeReference(
                title: "Refactoring Best Practices",
                section: "Code Quality and Maintainability",
                relevance: "Medium"
            )
        ]
    }
    
    func getTrainingMaterialReferences(for guide: TDDWorkflowGuide) -> [TrainingMaterialReference] {
        // Return relevant training material references for the guide
        return [
            TrainingMaterialReference(
                title: "TDD Training Materials",
                section: "Basic TDD Concepts",
                moduleId: "tdd-5.6.1"
            ),
            TrainingMaterialReference(
                title: "TDD Workflow Documentation",
                section: "Step-by-Step Procedures",
                moduleId: "tdd-5.6.3"
            ),
            TrainingMaterialReference(
                title: "Mock Training Environment",
                section: "Hands-On Practice",
                moduleId: "tdd-5.6.4"
            )
        ]
    }
    
    func getAccessibilityFeatures(for guide: TDDWorkflowGuide) -> AccessibilityFeatures {
        // Return accessibility features supported by the guide
        return AccessibilityFeatures(
            supportsVoiceOver: true,
            supportsKeyboardNavigation: true,
            supportsHighContrast: true
        )
    }
    
    func getSearchableContent(for guide: TDDWorkflowGuide) -> [String] {
        // Extract searchable content from the guide
        var searchableContent: [String] = []
        
        searchableContent.append(guide.title)
        searchableContent.append(guide.overview)
        searchableContent.append(contentsOf: guide.prerequisites)
        searchableContent.append(contentsOf: guide.tableOfContents)
        
        for step in guide.steps {
            searchableContent.append(step.title)
            searchableContent.append(step.description)
            searchableContent.append(contentsOf: step.actionItems)
        }
        
        return searchableContent.filter { !$0.isEmpty }
    }
    
    func validateGuideContent(_ guide: TDDWorkflowGuide) -> GuideValidationResult {
        var errors: [String] = []
        var warnings: [String] = []
        
        // Validate required fields
        if guide.title.isEmpty {
            errors.append("Guide title cannot be empty")
        }
        
        if guide.overview.isEmpty {
            errors.append("Guide overview cannot be empty")
        }
        
        if guide.steps.isEmpty {
            errors.append("Guide must contain at least one step")
        }
        
        if guide.estimatedDuration <= 0 {
            errors.append("Guide estimated duration must be positive")
        }
        
        if guide.version.isEmpty {
            warnings.append("Guide version is empty")
        }
        
        // Validate step content
        for (index, step) in guide.steps.enumerated() {
            if step.title.isEmpty {
                errors.append("Step \(index + 1) title cannot be empty")
            }
            
            if step.description.isEmpty {
                errors.append("Step \(index + 1) description cannot be empty")
            }
            
            if step.actionItems.isEmpty {
                warnings.append("Step \(index + 1) has no action items")
            }
        }
        
        return GuideValidationResult(
            isValid: errors.isEmpty,
            errors: errors,
            warnings: warnings
        )
    }
    
    // MARK: - Private Helper Methods
    
    private func setupInitialCache() {
        // Initialize cache with empty state
        guideCache.removeAll()
    }
    
    private func createGuide(for workflowType: TDDWorkflowType) -> TDDWorkflowGuide {
        switch workflowType {
        case .redGreenRefactor:
            return createRedGreenRefactorGuide()
        case .redPhase:
            return createRedPhaseGuide()
        case .greenPhase:
            return createGreenPhaseGuide()
        case .refactorPhase:
            return createRefactorPhaseGuide()
        case .invalid:
            fatalError("Invalid workflow type should be handled before calling this method")
        }
    }
    
    private func createRedGreenRefactorGuide() -> TDDWorkflowGuide {
        let steps = [
            WorkflowStep(
                title: "Write Failing Test (Red Phase)",
                description: "Create a test that fails because the functionality doesn't exist yet",
                actionItems: [
                    "Identify the functionality to implement",
                    "Write a test that exercises the new functionality",
                    "Run the test to ensure it fails",
                    "Verify the failure is for the expected reason"
                ],
                estimatedTime: 600 // 10 minutes
            ),
            WorkflowStep(
                title: "Implement Minimal Code (Green Phase)",
                description: "Write the minimum code necessary to make the test pass",
                actionItems: [
                    "Write the simplest code that makes the test pass",
                    "Avoid over-engineering or adding extra features",
                    "Run the test to ensure it passes",
                    "Verify all existing tests still pass"
                ],
                estimatedTime: 900 // 15 minutes
            ),
            WorkflowStep(
                title: "Refactor and Optimize (Refactor Phase)",
                description: "Improve the code quality while keeping tests passing",
                actionItems: [
                    "Identify opportunities for code improvement",
                    "Refactor code for better structure and readability",
                    "Run all tests to ensure nothing breaks",
                    "Update documentation as needed"
                ],
                estimatedTime: 600 // 10 minutes
            )
        ]
        
        return TDDWorkflowGuide(
            id: "red-green-refactor-guide",
            title: "Complete Red-Green-Refactor TDD Workflow",
            overview: "This comprehensive guide covers the complete TDD cycle, from writing failing tests to implementing minimal code and refactoring for quality.",
            steps: steps,
            prerequisites: [
                "Basic understanding of unit testing",
                "Familiarity with testing framework (XCTest)",
                "Knowledge of Swift programming language"
            ],
            estimatedDuration: 2100, // 35 minutes total
            version: "1.0.0",
            lastUpdated: Date(),
            tableOfContents: [
                "Red Phase: Write Failing Test",
                "Green Phase: Implement Minimal Code",
                "Refactor Phase: Improve Code Quality"
            ]
        )
    }
    
    private func createRedPhaseGuide() -> TDDWorkflowGuide {
        let steps = [
            WorkflowStep(
                title: "Write Failing Test First",
                description: "Create a test that exercises the desired functionality before implementing it",
                actionItems: [
                    "Define the expected behavior",
                    "Write a test that would pass if the feature existed",
                    "Run the test to see it fail",
                    "Confirm the failure reason is correct"
                ],
                estimatedTime: 600 // 10 minutes
            )
        ]
        
        return TDDWorkflowGuide(
            id: "red-phase-guide",
            title: "Red Phase: Write Failing Tests",
            overview: "The Red phase is about writing failing tests that define the desired behavior before any implementation exists.",
            steps: steps,
            prerequisites: [
                "Understanding of test structure",
                "Knowledge of assertion methods"
            ],
            estimatedDuration: 600,
            version: "1.0.0",
            lastUpdated: Date(),
            tableOfContents: ["Write Failing Test First"]
        )
    }
    
    private func createGreenPhaseGuide() -> TDDWorkflowGuide {
        let steps = [
            WorkflowStep(
                title: "Implement Minimal Solution",
                description: "Write the simplest code that makes the failing test pass",
                actionItems: [
                    "Focus on making the test pass",
                    "Use minimal implementation approach",
                    "Avoid adding unnecessary features",
                    "Verify test passes with implementation"
                ],
                estimatedTime: 900 // 15 minutes
            )
        ]
        
        return TDDWorkflowGuide(
            id: "green-phase-guide",
            title: "Green Phase: Minimal Implementation",
            overview: "The Green phase focuses on writing minimal code to pass the failing test, avoiding over-engineering.",
            steps: steps,
            prerequisites: [
                "Red phase completion",
                "Failing test available"
            ],
            estimatedDuration: 900,
            version: "1.0.0",
            lastUpdated: Date(),
            tableOfContents: ["Implement Minimal Solution"]
        )
    }
    
    private func createRefactorPhaseGuide() -> TDDWorkflowGuide {
        let steps = [
            WorkflowStep(
                title: "Optimize and Clean Code",
                description: "Improve code quality while maintaining functionality and test coverage",
                actionItems: [
                    "Review code for optimization opportunities",
                    "Refactor for better structure and readability",
                    "Ensure all tests continue to pass",
                    "Update documentation and comments"
                ],
                estimatedTime: 600 // 10 minutes
            )
        ]
        
        return TDDWorkflowGuide(
            id: "refactor-phase-guide",
            title: "Refactor Phase: Code Optimization",
            overview: "The Refactor phase is about improving code quality and structure while maintaining all existing functionality.",
            steps: steps,
            prerequisites: [
                "Green phase completion",
                "Passing tests available"
            ],
            estimatedDuration: 600,
            version: "1.0.0",
            lastUpdated: Date(),
            tableOfContents: ["Optimize and Clean Code"]
        )
    }
}