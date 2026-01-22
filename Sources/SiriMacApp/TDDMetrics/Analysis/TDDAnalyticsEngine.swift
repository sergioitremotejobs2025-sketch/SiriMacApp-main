import Foundation

/// Statistical analysis of TDD adoption rates, cycle compliance, and quality improvements
public class TDDAnalyticsEngine: ObservableObject {
    
    // MARK: - Properties
    
    @Published public var isProcessing: Bool = false
    @Published public var lastAnalysisTime: Date?
    
    // MARK: - Initialization
    
    public init() {}
    
    // MARK: - Analytics Methods
    
    /// Perform comprehensive TDD analytics
    public func performAnalysis(on metrics: ComprehensiveMetrics) async throws -> AnalyticsResult {
        isProcessing = true
        defer {
            isProcessing = false
            lastAnalysisTime = Date()
        }
        
        // Simulate analysis processing
        try await Task.sleep(nanoseconds: 500_000_000) // 0.5 seconds
        
        let trendAnalysis = calculateTrends(from: metrics)
        let complianceAnalysis = calculateCompliance(from: metrics)
        let qualityAnalysis = calculateQuality(from: metrics)
        let velocityAnalysis = calculateVelocity(from: metrics)
        
        return AnalyticsResult(
            trendAnalysis: trendAnalysis,
            complianceAnalysis: complianceAnalysis,
            qualityAnalysis: qualityAnalysis,
            velocityAnalysis: velocityAnalysis,
            overallScore: calculateOverallScore(
                trend: trendAnalysis.score,
                compliance: complianceAnalysis.score,
                quality: qualityAnalysis.score,
                velocity: velocityAnalysis.score
            ),
            analysisTimestamp: Date()
        )
    }
    
    // MARK: - Trend Analysis
    
    private func calculateTrends(from metrics: ComprehensiveMetrics) -> TrendAnalysisResult {
        // Simulate trend calculation
        let tddAdoptionTrend = metrics.gitMetrics.tddCompliantCommits > 150 ? 0.85 : 0.65
        let qualityTrend = metrics.codeQualityMetrics.maintainabilityIndex
        let velocityTrend = Double(metrics.velocityMetrics.storyPointsCompleted) / 100.0
        
        let overallTrend = (tddAdoptionTrend + qualityTrend + velocityTrend) / 3.0
        
        return TrendAnalysisResult(
            tddAdoptionTrend: tddAdoptionTrend,
            qualityTrend: qualityTrend,
            velocityTrend: velocityTrend,
            score: overallTrend,
            direction: overallTrend >= 0.7 ? .improving : .stable,
            projectedImprovement: overallTrend * 0.15
        )
    }
    
    // MARK: - Compliance Analysis
    
    private func calculateCompliance(from metrics: ComprehensiveMetrics) -> ComplianceAnalysisResult {
        // Simulate compliance calculation
        let gitCompliance = Double(metrics.gitMetrics.tddCompliantCommits) / Double(metrics.gitMetrics.totalCommits)
        let testCompliance = metrics.testMetrics.testSuccessRate
        let qualityCompliance = min(1.0, metrics.testMetrics.testCoverage + 0.1)
        
        let overallCompliance = (gitCompliance + testCompliance + qualityCompliance) / 3.0
        
        return ComplianceAnalysisResult(
            gitCompliance: gitCompliance,
            testCompliance: testCompliance,
            qualityCompliance: qualityCompliance,
            score: overallCompliance,
            complianceLevel: overallCompliance >= 0.8 ? .high : (overallCompliance >= 0.6 ? .medium : .low),
            recommendations: generateComplianceRecommendations(overallCompliance)
        )
    }
    
    // MARK: - Quality Analysis
    
    private func calculateQuality(from metrics: ComprehensiveMetrics) -> QualityAnalysisResult {
        // Simulate quality calculation
        let codeQuality = metrics.codeQualityMetrics.maintainabilityIndex
        let testQuality = metrics.testMetrics.testCoverage
        let technicalDebtImpact = 1.0 - metrics.codeQualityMetrics.technicalDebtRatio
        
        let overallQuality = (codeQuality + testQuality + technicalDebtImpact) / 3.0
        
        return QualityAnalysisResult(
            codeQuality: codeQuality,
            testQuality: testQuality,
            technicalDebtImpact: technicalDebtImpact,
            score: overallQuality,
            qualityGrade: gradeQuality(overallQuality),
            improvementAreas: identifyQualityImprovementAreas(metrics)
        )
    }
    
    // MARK: - Velocity Analysis
    
    private func calculateVelocity(from metrics: ComprehensiveMetrics) -> VelocityAnalysisResult {
        // Simulate velocity calculation
        let deliveryVelocity = min(1.0, Double(metrics.velocityMetrics.storyPointsCompleted) / 100.0)
        let cycleTime = max(0.0, 1.0 - (metrics.velocityMetrics.averageCycleTime / 10.0))
        let deploymentFrequency = min(1.0, metrics.velocityMetrics.deploymentFrequency / 5.0)
        
        let overallVelocity = (deliveryVelocity + cycleTime + deploymentFrequency) / 3.0
        
        return VelocityAnalysisResult(
            deliveryVelocity: deliveryVelocity,
            cycleTime: cycleTime,
            deploymentFrequency: deploymentFrequency,
            score: overallVelocity,
            velocityRating: rateVelocity(overallVelocity),
            optimizationOpportunities: identifyVelocityOptimizations(metrics)
        )
    }
    
    // MARK: - Helper Methods
    
    private func calculateOverallScore(trend: Double, compliance: Double, quality: Double, velocity: Double) -> Double {
        return (trend * 0.3 + compliance * 0.3 + quality * 0.25 + velocity * 0.15)
    }
    
    private func generateComplianceRecommendations(_ score: Double) -> [String] {
        if score < 0.6 {
            return ["Increase TDD training", "Implement pair programming", "Set up automated testing"]
        } else if score < 0.8 {
            return ["Improve test coverage", "Enhance code review process"]
        } else {
            return ["Maintain current practices", "Consider advanced TDD techniques"]
        }
    }
    
    private func gradeQuality(_ score: Double) -> QualityGrade {
        if score >= 0.9 { return .excellent }
        if score >= 0.8 { return .good }
        if score >= 0.6 { return .fair }
        return .poor
    }
    
    private func identifyQualityImprovementAreas(_ metrics: ComprehensiveMetrics) -> [String] {
        var areas: [String] = []
        
        if metrics.codeQualityMetrics.codeSmellCount > 20 {
            areas.append("Reduce code smells")
        }
        if metrics.testMetrics.testCoverage < 0.8 {
            areas.append("Improve test coverage")
        }
        if metrics.codeQualityMetrics.technicalDebtRatio > 0.15 {
            areas.append("Address technical debt")
        }
        
        return areas.isEmpty ? ["Continue current practices"] : areas
    }
    
    private func rateVelocity(_ score: Double) -> VelocityRating {
        if score >= 0.8 { return .high }
        if score >= 0.6 { return .medium }
        return .low
    }
    
    private func identifyVelocityOptimizations(_ metrics: ComprehensiveMetrics) -> [String] {
        var optimizations: [String] = []
        
        if metrics.velocityMetrics.averageCycleTime > 5.0 {
            optimizations.append("Reduce cycle time")
        }
        if metrics.velocityMetrics.deploymentFrequency < 1.0 {
            optimizations.append("Increase deployment frequency")
        }
        if metrics.velocityMetrics.changeFailureRate > 0.05 {
            optimizations.append("Improve deployment reliability")
        }
        
        return optimizations.isEmpty ? ["Optimize current workflow"] : optimizations
    }
}

// MARK: - Analytics Result Models

public struct AnalyticsResult: Codable {
    let trendAnalysis: TrendAnalysisResult
    let complianceAnalysis: ComplianceAnalysisResult
    let qualityAnalysis: QualityAnalysisResult
    let velocityAnalysis: VelocityAnalysisResult
    let overallScore: Double
    let analysisTimestamp: Date
    
    public var overallGrade: OverallGrade {
        if overallScore >= 0.9 { return .excellent }
        if overallScore >= 0.8 { return .good }
        if overallScore >= 0.6 { return .satisfactory }
        return .needsImprovement
    }
}

public struct TrendAnalysisResult: Codable {
    let tddAdoptionTrend: Double
    let qualityTrend: Double
    let velocityTrend: Double
    let score: Double
    let direction: TrendDirection
    let projectedImprovement: Double
}

public struct ComplianceAnalysisResult: Codable {
    let gitCompliance: Double
    let testCompliance: Double
    let qualityCompliance: Double
    let score: Double
    let complianceLevel: ComplianceLevel
    let recommendations: [String]
}

public struct QualityAnalysisResult: Codable {
    let codeQuality: Double
    let testQuality: Double
    let technicalDebtImpact: Double
    let score: Double
    let qualityGrade: QualityGrade
    let improvementAreas: [String]
}

public struct VelocityAnalysisResult: Codable {
    let deliveryVelocity: Double
    let cycleTime: Double
    let deploymentFrequency: Double
    let score: Double
    let velocityRating: VelocityRating
    let optimizationOpportunities: [String]
}

// MARK: - Supporting Enums

public enum ComplianceLevel: String, Codable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
}

public enum QualityGrade: String, Codable {
    case poor = "Poor"
    case fair = "Fair"
    case good = "Good"
    case excellent = "Excellent"
}

public enum VelocityRating: String, Codable {
    case low = "Low"
    case medium = "Medium"
    case high = "High"
}

public enum OverallGrade: String, Codable {
    case needsImprovement = "Needs Improvement"
    case satisfactory = "Satisfactory"
    case good = "Good"
    case excellent = "Excellent"
}