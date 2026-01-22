import Foundation

// MARK: - Main Mentoring Program Models

public struct MentoringProgram {
    let id: String
    let name: String
    let configuration: MentoringProgramConfiguration
    let status: ProgramStatus
    let mentors: [Mentor]
    let mentees: [Mentee]
    let pairs: [MentorMenteePair]
    let createdAt: Date
    let lastUpdated: Date
    
    public init(id: String = UUID().uuidString, name: String, configuration: MentoringProgramConfiguration) {
        self.id = id
        self.name = name
        self.configuration = configuration
        self.status = .active
        self.mentors = []
        self.mentees = []
        self.pairs = []
        self.createdAt = Date()
        self.lastUpdated = Date()
    }
}

public struct MentoringProgramConfiguration {
    let name: String
    let maxMentorsPairs: Int
    let sessionDurationMinutes: Int
    let programDurationWeeks: Int
    
    public static func defaultConfig() -> MentoringProgramConfiguration {
        return MentoringProgramConfiguration(
            name: "Default TDD Mentoring Program",
            maxMentorsPairs: 50,
            sessionDurationMinutes: 60,
            programDurationWeeks: 12
        )
    }
}

// MARK: - Mentor Models

public struct Mentor {
    let id: String
    let profile: MentorProfile
    let skillAssessment: MentorSkillAssessment
    let availability: [AvailabilitySlot]
    let status: MentorStatus
    let registeredAt: Date
    
    public init(profile: MentorProfile) {
        self.id = UUID().uuidString
        self.profile = profile
        self.skillAssessment = MentorSkillAssessment(profile: profile)
        self.availability = AvailabilitySlot.generateDefault()
        self.status = .available
        self.registeredAt = Date()
    }
}

public struct MentorProfile {
    let name: String
    let email: String
    let tddExperienceYears: Int
    let availableHoursPerWeek: Int
    let specializations: [TDDSpecialization]
    let timezone: String
}

public struct MentorRegistrationData {
    let name: String
    let email: String
    let tddExperienceYears: Int
    let availableHoursPerWeek: Int
    let specializations: [TDDSpecialization]
    let timezone: String
}

public struct MentorSkillAssessment {
    let overallRating: SkillRating
    let specializations: [TDDSpecialization]
    let experienceLevel: ExperienceLevel
    let teachingAbility: TeachingAbility
    
    public init(profile: MentorProfile) {
        self.overallRating = profile.tddExperienceYears >= 5 ? .expert : .advanced
        self.specializations = profile.specializations
        self.experienceLevel = ExperienceLevel(years: profile.tddExperienceYears)
        self.teachingAbility = .good
    }
}

// MARK: - Mentee Models

public struct Mentee {
    let id: String
    let profile: MenteeProfile
    let learningPlan: LearningPlan
    let skillAssessment: MenteeSkillAssessment
    let status: MenteeStatus
    let enrolledAt: Date
    
    public init(profile: MenteeProfile, learningPlan: LearningPlan) {
        self.id = UUID().uuidString
        self.profile = profile
        self.learningPlan = learningPlan
        self.skillAssessment = MenteeSkillAssessment(profile: profile)
        self.status = .waitingForMatch
        self.enrolledAt = Date()
    }
}

public struct MenteeProfile {
    let name: String
    let email: String
    let currentTDDLevel: MentoringSkillLevel
    let availableHoursPerWeek: Int
    let preferredLearningStyle: LearningStyle
    let timezone: String
}

public struct MenteeEnrollmentData {
    let name: String
    let email: String
    let currentTDDLevel: MentoringSkillLevel
    let learningGoals: [LearningGoal]
    let availableHoursPerWeek: Int
    let preferredLearningStyle: LearningStyle
    let timezone: String
}

public struct MenteeSkillAssessment {
    let currentLevel: MentoringSkillLevel
    let skillGaps: [SkillGap]
    let learningPotential: LearningPotential
    let assessmentDate: Date
    
    public init(profile: MenteeProfile) {
        self.currentLevel = profile.currentTDDLevel
        self.skillGaps = SkillGap.generateForLevel(profile.currentTDDLevel)
        self.learningPotential = .high
        self.assessmentDate = Date()
    }
}

public struct LearningPlan {
    let goals: [LearningGoal]
    let targetLevel: MentoringSkillLevel
    let estimatedCompletionWeeks: Int
    let milestones: [LearningMilestone]
    
    public init(goals: [LearningGoal], currentLevel: MentoringSkillLevel) {
        self.goals = goals
        self.targetLevel = currentLevel.next()
        self.estimatedCompletionWeeks = 12
        self.milestones = LearningMilestone.generateFor(goals: goals)
    }
}

// MARK: - Matching Models

public struct MentorMenteePair {
    let id: String
    let mentor: Mentor
    let mentee: Mentee
    let compatibilityScore: Double
    let matchingReasoning: String
    let skillAlignment: Double
    let goalAlignment: [LearningGoal]
    let establishedAt: Date
    
    public init(mentor: Mentor, mentee: Mentee, compatibilityScore: Double) {
        self.id = UUID().uuidString
        self.mentor = mentor
        self.mentee = mentee
        self.compatibilityScore = compatibilityScore
        self.matchingReasoning = "High compatibility based on skills and availability"
        self.skillAlignment = 0.85
        self.goalAlignment = mentee.learningPlan.goals
        self.establishedAt = Date()
    }
}

public struct MatchingResult {
    let matches: [MentorMenteePair]
    let unmatched: UnmatchedParticipants
    let matchingAlgorithmUsed: MatchingAlgorithm
    let executionTime: TimeInterval
}

public struct UnmatchedParticipants {
    let mentors: [Mentor]
    let mentees: [Mentee]
    let reasons: [String]
}

public struct AvailabilityCompatibility {
    let mentor: Mentor
    let mentee: Mentee
    let compatible: Bool
    let reason: String
}

// MARK: - Session Models

public struct MentoringSession {
    let id: String
    let mentor: Mentor
    let mentee: Mentee
    let scheduledAt: Date
    let durationMinutes: Int
    let status: SessionStatus
    let activities: [SessionActivity]
    let feedback: SessionFeedback?
}

public struct SessionSchedulingRequest {
    let mentor: Mentor
    let mentee: Mentee
    let requestedTime: Date
    let durationMinutes: Int
    let sessionType: SessionType
    let location: SessionLocation
}

public struct SessionCompletionData {
    let sessionId: String
    let completedAt: Date
    let notes: String
    let rating: SessionRating
}

public struct SessionActivity {
    let id: String
    let sessionId: String
    let activityType: String
    let timestamp: Date
    let notes: String
}

public struct CollaborationTools {
    let codeSharing: Bool
    let screenSharing: Bool
    let whiteboard: Bool
    let recordingCapability: Bool
    
    public init() {
        self.codeSharing = true
        self.screenSharing = true
        self.whiteboard = true
        self.recordingCapability = false
    }
}

// MARK: - Progress Tracking Models

public struct LearningProgress {
    let mentee: Mentee
    let progressMilestones: [ProgressMilestone]
    let currentLevel: MentoringSkillLevel
    // TODO: Disabled code referencing LearningVelocity and ProgramSuccessMetrics to unblock build.
    // let velocity: LearningVelocity
}

public struct ProgressMilestone {
    let milestone: LearningMilestone
    let isCompleted: Bool
    let completedDate: Date?
    let evidenceProvided: Bool
}

public struct SkillDevelopmentMetrics {
    let mentee: Mentee
    let skillTrends: [SkillTrend]
    let overallImprovement: Double
}

public struct SkillTrend {
    let isImproving: Bool
    let improvementRate: Double
    let confidenceLevel: Double
}

public struct MilestoneAchievement {
    let milestone: ProgressMilestone
    let achievedAt: Date
    let evidence: [MilestoneEvidenceData]
}

public struct MilestoneEvidenceData {
    let sessionId: String
    let demonstratedSkills: [TDDSpecialization]
    let mentorValidation: Bool
    let codeExamples: [String]
}

public struct Certificate {
    let id: String
    let title: String
    let issuedDate: Date
    let validationCode: String
}

// MARK: - Feedback Models

public struct SessionFeedback {
    let sessionId: String
    let mentorFeedback: MentorFeedback?
    let menteeFeedback: MenteeFeedback?
    let isComplete: Bool
    let aggregatedRating: Double?
}

public struct MentorFeedback {
    let sessionRating: SessionRating
    let menteeEngagement: EngagementLevel
    let skillsImproved: [TDDSpecialization]
    let nextSessionRecommendations: [String]
    let overallNotes: String
}

public struct MenteeFeedback {
    let sessionRating: SessionRating
    let mentorHelpfulness: EngagementLevel
    let skillsLearned: [TDDSpecialization]
    let clarityOfExplanation: SessionRating
    let overallNotes: String
}

// MARK: - Skill Assessment Models

public struct TDDSkillAssessment {
    let overallLevel: MentoringSkillLevel
    let skillRatings: [TDDSpecialization: SkillRating]
    let gapAnalysis: SkillGapAnalysis
    let recommendedLearningPath: RecommendedLearningPath
    let assessmentDate: Date
    
    public init(mentee: Mentee) {
        self.overallLevel = mentee.profile.currentTDDLevel
        self.skillRatings = [
            .redGreenRefactor: .beginner,
            .testDesign: .beginner,
            .refactoring: .novice
        ]
        self.gapAnalysis = SkillGapAnalysis(currentLevel: mentee.profile.currentTDDLevel)
        self.recommendedLearningPath = RecommendedLearningPath(mentee: mentee)
        self.assessmentDate = Date()
    }
}

public struct SkillGapAnalysis {
    let identifiedGaps: [SkillGap]
    let prioritizedAreas: [TDDSpecialization]
    let recommendedFocus: [LearningGoal]
    
    public init(currentLevel: MentoringSkillLevel) {
        self.identifiedGaps = SkillGap.generateForLevel(currentLevel)
        self.prioritizedAreas = [.redGreenRefactor, .testDesign]
        self.recommendedFocus = [.masterRedGreenRefactor, .improveTestDesign]
    }
}

public struct RecommendedLearningPath {
    let estimatedCompletionWeeks: Int
    let phases: [LearningPhase]
    let targetSkillLevel: MentoringSkillLevel
    
    public init(mentee: Mentee) {
        self.estimatedCompletionWeeks = 12
        self.phases = [
            LearningPhase(name: "TDD Fundamentals", primarySkill: .redGreenRefactor, durationWeeks: 4),
            LearningPhase(name: "Test Design Mastery", primarySkill: .testDesign, durationWeeks: 4),
            LearningPhase(name: "Advanced Refactoring", primarySkill: .refactoring, durationWeeks: 4)
        ]
        self.targetSkillLevel = mentee.profile.currentTDDLevel.next()
    }
}

public struct PersonalizedLearningPath {
    let mentee: Mentee
    let recommendedPath: [LearningPhase]
    let targetLevel: MentoringSkillLevel
    let estimatedCompletionWeeks: Int
}

public struct LearningPhase {
    let name: String
    let primarySkill: TDDSpecialization
    let durationWeeks: Int
    let objectives: [String]
    let resources: [String]
    
    public init(name: String, primarySkill: TDDSpecialization, durationWeeks: Int) {
        self.name = name
        self.primarySkill = primarySkill
        self.durationWeeks = durationWeeks
        self.objectives = ["Master \(primarySkill.rawValue)", "Apply in practice"]
        self.resources = ["Training materials", "Practice exercises"]
    }
}

public struct SkillProgressData {
    let skillsImproved: [TDDSpecialization]
    let strugglingAreas: [TDDSpecialization]
    let sessionsFeedback: [String]
}

// MARK: - Integration Models

public struct TrainingMaterialsIntegration {
    let recommendedMaterials: [TrainingMaterial]
    let workflowGuideReferences: [MentoringWorkflowGuideReference]
    let assessmentLinks: [AssessmentLink]
    let troubleshootingGuideAccess: TroubleshootingGuideAccess
}

public struct TrainingMaterial {
    let id: String
    let title: String
    let type: MaterialType
    let difficulty: DifficultyLevel
    let estimatedTime: TimeInterval
}

public struct MentoringWorkflowGuideReference {
    let id: String
    let title: String
    let relevantSection: String
    let applicability: Double
}

public struct AssessmentLink {
    let id: String
    let title: String
    let type: AssessmentType
    let skillsAssessed: [TDDSpecialization]
}

public struct TroubleshootingGuideAccess {
    let hasAccess: Bool
    let relevantSections: [String]
    let quickAccessLinks: [String]
}

public struct TrainingAssignment {
    let id: String
    let mentee: Mentee
    let material: TrainingMaterial
    let assignedAt: Date
    let dueDate: Date
    let status: AssignmentStatus
}

// MARK: - Analytics Models

public struct ProgramAnalytics {
    let program: MentoringProgram
    let mentorCount: Int
    let menteeCount: Int
    let sessionCount: Int
    let averageSessionDuration: Double
    let averageSkillImprovement: Double
    // TODO: Disabled code referencing LearningVelocity and ProgramSuccessMetrics to unblock build.
    // let successMetrics: ProgramSuccessMetrics
}

public struct MenteeAnalytics {
    let mentee: Mentee
    let sessionCount: Int
    let averageSessionDuration: Double
    let skillImprovement: Double
    // TODO: Disabled code referencing LearningVelocity and ProgramSuccessMetrics to unblock build.
    // let velocity: LearningVelocity
}

// MARK: - Multi-level Mentoring Models

public struct MultiLevelMentoringSetup {
    let id: String
    let seniorMentorId: String
    let juniorMentorId: String
    let menteeId: String
    let guidanceSchedule: [GuidanceSession]
    let observationSessions: [ObservationSession]
    let hierarchy: MentoringHierarchy
}

public struct GuidanceSession {
    let id: String
    let seniorMentorId: String
    let juniorMentorId: String
    let scheduledDate: Date
    let focus: GuidanceFocus
}

public struct ObservationSession {
    let id: String
    let observerId: String
    let sessionId: String
    let observationType: ObservationType
    let feedback: String?
}

public struct MentoringHierarchy {
    let levels: [HierarchyLevel]
    let relationships: [MentorshipRelationship]
}

public struct HierarchyLevel {
    let level: Int
    let title: String
    let responsibilities: [String]
}

public struct MentorshipRelationship {
    let seniorId: String
    let juniorId: String
    let relationshipType: RelationshipType
}

// MARK: - Scalability Models

public struct ProgramScalingMetrics {
    let maxSupportedPairs: Int
    let matchingTimeComplexity: Double
    let resourceRequirements: ResourceRequirements
    let optimizationRecommendations: [String]
    let scalabilityScore: Double
}

public struct ResourceRequirements {
    let computationalResources: ComputationalResources
    let humanResources: HumanResources
    let infrastructureNeeds: [String]
}

public struct ComputationalResources {
    let cpuRequirement: CPURequirement
    let memoryRequirement: MemoryRequirement
    let storageRequirement: StorageRequirement
}

public struct HumanResources {
    let coordinatorsNeeded: Int
    let technicalSupportStaff: Int
    let trainingSpecialists: Int
}

public struct BatchMatchingResult {
    let matchedPairs: [MentorMenteePair]
    let unmatchedMentors: [Mentor]
    let unmatchedMentees: [Mentee]
    let executionTime: TimeInterval
}

// MARK: - Supporting Types and Enums

public enum ProgramStatus: String, CaseIterable {
    case active = "active"
    case paused = "paused"
    case completed = "completed"
    case cancelled = "cancelled"
}

public enum MentorStatus: String, CaseIterable {
    case available = "available"
    case matched = "matched"
    case busy = "busy"
    case inactive = "inactive"
}

public enum MenteeStatus: String, CaseIterable {
    case waitingForMatch = "waiting_for_match"
    case matched = "matched"
    case activeProgram = "active_program"
    case completed = "completed"
    case withdrawn = "withdrawn"
}

public enum TDDSpecialization: String, CaseIterable {
    case redGreenRefactor = "red_green_refactor"
    case testDesign = "test_design"
    case refactoring = "refactoring"
    case mocking = "mocking"
    case integration = "integration"
    case mentoring = "mentoring"
}

public enum MentoringSkillLevel: String, CaseIterable {
    case novice = "novice"
    case beginner = "beginner"
    case intermediate = "intermediate"
    case advanced = "advanced"
    case expert = "expert"
    
    public func next() -> MentoringSkillLevel {
        switch self {
        case .novice: return .beginner
        case .beginner: return .intermediate
        case .intermediate: return .advanced
        case .advanced: return .expert
        case .expert: return .expert
        }
    }
}

public enum SkillRating: String, CaseIterable {
    case novice = "novice"
    case beginner = "beginner"
    case intermediate = "intermediate"
    case advanced = "advanced"
    case expert = "expert"
}

public enum LearningGoal: String, CaseIterable {
    case masterRedGreenRefactor = "master_red_green_refactor"
    case improveTestDesign = "improve_test_design"
    case learnRefactoring = "learn_refactoring"
    case learnMocking = "learn_mocking"
    case masterRefactoring = "master_refactoring"
}

public enum LearningStyle: String, CaseIterable {
    case handsonCoding = "hands_on_coding"
    case theoryFirst = "theory_first"
    case visual = "visual"
    case collaborative = "collaborative"
}

public enum SessionType: String, CaseIterable {
    case codeReview = "code_review"
    case pairProgramming = "pair_programming"
    case mentoring = "mentoring"
    case workshop = "workshop"
}

public enum SessionLocation: String, CaseIterable {
    case virtual = "virtual"
    case inPerson = "in_person"
    case hybrid = "hybrid"
}

public enum SessionStatus: String, CaseIterable {
    case scheduled = "scheduled"
    case inProgress = "in_progress"
    case completed = "completed"
    case cancelled = "cancelled"
}

public enum SessionDuration {
    case minutes(Int)
    
    public var timeInterval: TimeInterval {
        switch self {
        case .minutes(let minutes):
            return TimeInterval(minutes * 60)
        }
    }
}

public enum PerformanceRating: String, CaseIterable {
    case poor = "poor"
    case fair = "fair"
    case good = "good"
    case excellent = "excellent"
}

public enum SessionRating: String, CaseIterable {
    case poor = "poor"
    case fair = "fair"
    case good = "good"
    case excellent = "excellent"
}

public enum EngagementLevel: String, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case veryHigh = "very_high"
}

public enum AchievementMilestone: String, CaseIterable {
    case firstSuccessfulTDDCycle = "first_successful_tdd_cycle"
    case tenSuccessfulTests = "ten_successful_tests"
    case successfulRefactoring = "successful_refactoring"
    case independentTDD = "independent_tdd"
}

public enum TimezoneCompatibility: String, CaseIterable {
    case excellent = "excellent"
    case good = "good"
    case fair = "fair"
    case poor = "poor"
}

public enum MatchingAlgorithm: String, CaseIterable {
    case skillBased = "skill_based"
    case availabilityBased = "availability_based"
    case hybrid = "hybrid"
    case aiOptimized = "ai_optimized"
}

public enum ExperienceLevel {
    case junior
    case mid
    case senior
    case expert
    
    public init(years: Int) {
        switch years {
        case 0...2: self = .junior
        case 3...5: self = .mid
        case 6...8: self = .senior
        default: self = .expert
        }
    }
}

public enum TeachingAbility: String, CaseIterable {
    case poor = "poor"
    case fair = "fair"
    case good = "good"
    case excellent = "excellent"
}

public enum LearningPotential: String, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case exceptional = "exceptional"
}

public enum MaterialType: String, CaseIterable {
    case video = "video"
    case article = "article"
    case tutorial = "tutorial"
    case exercise = "exercise"
    case book = "book"
}

public enum DifficultyLevel: String, CaseIterable {
    case beginner = "beginner"
    case intermediate = "intermediate"
    case advanced = "advanced"
    case expert = "expert"
}

public enum AssessmentType: String, CaseIterable {
    case quiz = "quiz"
    case practical = "practical"
    case project = "project"
    case peer_review = "peer_review"
}

public enum AssignmentStatus: String, CaseIterable {
    case assigned = "assigned"
    case inProgress = "in_progress"
    case completed = "completed"
    case overdue = "overdue"
}

public enum VelocityTrend: String, CaseIterable {
    case accelerating = "accelerating"
    case steady = "steady"
    case slowing = "slowing"
    case stalled = "stalled"
}

public enum GuidanceFocus: String, CaseIterable {
    case mentoringSkills = "mentoring_skills"
    case technicalGuidance = "technical_guidance"
    case sessionPlanning = "session_planning"
    case feedbackTechniques = "feedback_techniques"
}

public enum ObservationType: String, CaseIterable {
    case live = "live"
    case recorded = "recorded"
    case structured = "structured"
    case casual = "casual"
}

public enum RelationshipType: String, CaseIterable {
    case directSupervision = "direct_supervision"
    case guidance = "guidance"
    case peer = "peer"
    case collaboration = "collaboration"
}

public enum CPURequirement: String, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case veryHigh = "very_high"
}

public enum MemoryRequirement: String, CaseIterable {
    case low = "low"
    case medium = "medium"
    case high = "high"
    case veryHigh = "very_high"
}

public enum StorageRequirement: String, CaseIterable {
    case minimal = "minimal"
    case moderate = "moderate"
    case substantial = "substantial"
    case extensive = "extensive"
}

public enum ScalabilityRating: String, CaseIterable {
    case poor = "poor"
    case fair = "fair"
    case good = "good"
    case excellent = "excellent"
}

// MARK: - Helper Extensions

public extension SkillGap {
    static func generateForLevel(_ level: MentoringSkillLevel) -> [SkillGap] {
        switch level {
        case .novice, .beginner:
            return [
                SkillGap(skill: .redGreenRefactor, currentLevel: .novice, targetLevel: .intermediate),
                SkillGap(skill: .testDesign, currentLevel: .novice, targetLevel: .beginner)
            ]
        case .intermediate:
            return [
                SkillGap(skill: .refactoring, currentLevel: .beginner, targetLevel: .advanced),
                SkillGap(skill: .mocking, currentLevel: .novice, targetLevel: .intermediate)
            ]
        case .advanced:
            return [
                SkillGap(skill: .mentoring, currentLevel: .beginner, targetLevel: .advanced)
            ]
        case .expert:
            return []
        }
    }
}

public extension LearningMilestone {
    static func generateFor(goals: [LearningGoal]) -> [LearningMilestone] {
        return goals.map { goal in
            LearningMilestone(
                id: UUID().uuidString,
                title: goal.rawValue.replacingOccurrences(of: "_", with: " ").capitalized,
                goal: goal,
                estimatedWeeks: 4,
                isCompleted: false
            )
        }
    }
}

public extension AvailabilitySlot {
    static func generateDefault() -> [AvailabilitySlot] {
        return [
            AvailabilitySlot(dayOfWeek: 1, startTime: "09:00", endTime: "17:00", timezone: "UTC+0"),
            AvailabilitySlot(dayOfWeek: 2, startTime: "09:00", endTime: "17:00", timezone: "UTC+0"),
            AvailabilitySlot(dayOfWeek: 3, startTime: "09:00", endTime: "17:00", timezone: "UTC+0")
        ]
    }
}

// MARK: - Additional Supporting Structs

public struct SkillGap {
    let skill: TDDSpecialization
    let currentLevel: MentoringSkillLevel
    let targetLevel: MentoringSkillLevel
    let priority: Int
    
    public init(skill: TDDSpecialization, currentLevel: MentoringSkillLevel, targetLevel: MentoringSkillLevel) {
        self.skill = skill
        self.currentLevel = currentLevel
        self.targetLevel = targetLevel
        self.priority = 1
    }
}

public struct LearningMilestone {
    let id: String
    let title: String
    let goal: LearningGoal
    let estimatedWeeks: Int
    let isCompleted: Bool
}

public struct AvailabilitySlot {
    let dayOfWeek: Int
    let startTime: String
    let endTime: String
    let timezone: String
}

public struct TimeSlot {
    let startTime: Date
    let endTime: Date
    let dayOfWeek: Int
}

// MARK: - Error Types

public enum MentoringError: Error, Equatable {
    case invalidConfiguration
    case mentorRegistrationFailed
    case menteeEnrollmentFailed
    case matchingFailed
    case sessionSchedulingFailed
    case progressTrackingFailed
    case skillAssessmentFailed
    case integrationError
    case scalingLimitReached
    case unknownError
}

// Add canonical definition for WorkflowGuideReference if missing
public struct WorkflowGuideReference: Codable, Hashable {
    public let id: UUID
    public let title: String
    public let url: String?
    public init(id: UUID = UUID(), title: String, url: String? = nil) {
        self.id = id
        self.title = title
        self.url = url
    }
}