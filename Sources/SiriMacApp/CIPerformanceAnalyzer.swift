// Subtask 3.10: CI Performance Analyzer
import Foundation

// MARK: - Performance Analysis Results

struct PerformanceAnalysisResult {
    let benchmarkResults: [BenchmarkResult]
    let performanceMetrics: PerformanceMetrics
    let regressionDetected: Bool
    let recommendations: [String]
    let timestamp: Date
}

struct BenchmarkResult {
    let animationType: AnimationSystem.AnimationType
    let frameRate: Double
    let cpuUsage: Double
    let memoryUsage: Double
    let duration: TimeInterval
    let passed: Bool
    let threshold: PerformanceThreshold
}

struct PerformanceThreshold {
    let targetFrameRate: Double
    let maxCPUUsage: Double
    let maxMemoryUsage: Double
    let maxDuration: TimeInterval
}

// MARK: - CI Performance Analyzer

@MainActor
final class CIPerformanceAnalyzer {
    private let animationSystem: AnimationSystem
    private let performanceMonitor: AnimationPerformanceMonitor
    private let qualityAssurance: AnimationQualityAssurance
    
    init(
        animationSystem: AnimationSystem,
        performanceMonitor: AnimationPerformanceMonitor,
        qualityAssurance: AnimationQualityAssurance
    ) {
        self.animationSystem = animationSystem
        self.performanceMonitor = performanceMonitor
        self.qualityAssurance = qualityAssurance
    }
    
    // MARK: - Main Performance Analysis
    
    func runPerformanceAnalysis() async -> PerformanceAnalysisResult {
        // Run performance benchmarks
        let benchmarkResults = await runPerformanceBenchmarks()
        
        // Calculate performance metrics
        let performanceMetrics = calculatePerformanceMetrics(from: benchmarkResults)
        
        // Check for performance regression
        let regressionDetected = await detectPerformanceRegression(performanceMetrics)
        
        // Generate recommendations
        let recommendations = generateRecommendations(benchmarkResults: benchmarkResults, metrics: performanceMetrics, regression: regressionDetected)
        
        return PerformanceAnalysisResult(
            benchmarkResults: benchmarkResults,
            performanceMetrics: performanceMetrics,
            regressionDetected: regressionDetected,
            recommendations: recommendations,
            timestamp: Date()
        )
    }
    
    // MARK: - Performance Benchmarks
    
    private func runPerformanceBenchmarks() async -> [BenchmarkResult] {
        var results: [BenchmarkResult] = []
        
        let animationTypes: [AnimationSystem.AnimationType] = [
            .menuAppearance,
            .menuDisappearance,
            .menuItemHover,
            .menuItemUnhover
        ]
        
        for animationType in animationTypes {
            let result = await runBenchmark(for: animationType)
            results.append(result)
        }
        
        return results
    }
    
    private func runBenchmark(for animationType: AnimationSystem.AnimationType) async -> BenchmarkResult {
        let threshold = getThreshold(for: animationType)
        
        // Record performance before animation
        performanceMonitor.recordAnimationStart(animationType)
        
        // Perform animation
        await performAnimation(animationType)
        
        // Record performance after animation
        performanceMonitor.recordAnimationEnd(animationType)
        
        // Get performance metrics
        guard let metrics = performanceMonitor.getCurrentMetrics() else {
            return BenchmarkResult(
                animationType: animationType,
                frameRate: 0,
                cpuUsage: 0,
                memoryUsage: 0,
                duration: 0,
                passed: false,
                threshold: threshold
            )
        }
        
        // Check if benchmark passed
        let passed = checkBenchmarkPassed(metrics: metrics, threshold: threshold)
        
        return BenchmarkResult(
            animationType: animationType,
            frameRate: metrics.frameRate,
            cpuUsage: metrics.cpuUsage,
            memoryUsage: metrics.memoryUsage,
            duration: metrics.animationDuration,
            passed: passed,
            threshold: threshold
        )
    }
    
    private func performAnimation(_ animationType: AnimationSystem.AnimationType) async {
        switch animationType {
        case .menuAppearance:
            await animationSystem.startMenuAppearanceAnimation()
        case .menuDisappearance:
            await animationSystem.startMenuDisappearanceAnimation()
        case .menuItemHover:
            await animationSystem.startMenuItemHoverAnimation()
        case .menuItemUnhover:
            await animationSystem.startMenuItemUnhoverAnimation()
        default:
            break
        }
    }
    
    private func getThreshold(for animationType: AnimationSystem.AnimationType) -> PerformanceThreshold {
        switch animationType {
        case .menuAppearance:
            return PerformanceThreshold(
                targetFrameRate: 60.0,
                maxCPUUsage: 80.0,
                maxMemoryUsage: 85.0,
                maxDuration: 0.3
            )
        case .menuDisappearance:
            return PerformanceThreshold(
                targetFrameRate: 60.0,
                maxCPUUsage: 80.0,
                maxMemoryUsage: 85.0,
                maxDuration: 0.2
            )
        case .menuItemHover:
            return PerformanceThreshold(
                targetFrameRate: 60.0,
                maxCPUUsage: 80.0,
                maxMemoryUsage: 85.0,
                maxDuration: 0.15
            )
        case .menuItemUnhover:
            return PerformanceThreshold(
                targetFrameRate: 60.0,
                maxCPUUsage: 80.0,
                maxMemoryUsage: 85.0,
                maxDuration: 0.15
            )
        default:
            return PerformanceThreshold(
                targetFrameRate: 60.0,
                maxCPUUsage: 80.0,
                maxMemoryUsage: 85.0,
                maxDuration: 0.3
            )
        }
    }
    
    private func checkBenchmarkPassed(metrics: AnimationPerformanceMetrics, threshold: PerformanceThreshold) -> Bool {
        let frameRatePassed = metrics.frameRate >= threshold.targetFrameRate
        let cpuPassed = metrics.cpuUsage <= threshold.maxCPUUsage
        let memoryPassed = metrics.memoryUsage <= threshold.maxMemoryUsage
        let durationPassed = metrics.animationDuration <= threshold.maxDuration
        
        return frameRatePassed && cpuPassed && memoryPassed && durationPassed
    }
    
    // MARK: - Performance Metrics Calculation
    
    private func calculatePerformanceMetrics(from benchmarkResults: [BenchmarkResult]) -> PerformanceMetrics {
        guard !benchmarkResults.isEmpty else {
            return PerformanceMetrics(
                responseTime: 0,
                cpuUsage: 0,
                frameRate: 0,
                throughput: 0
            )
        }
        let avgResponseTime = benchmarkResults.map { $0.duration }.reduce(0, +) / Double(benchmarkResults.count)
        let avgCPU = benchmarkResults.map { $0.cpuUsage }.reduce(0, +) / Double(benchmarkResults.count)
        let avgFrameRate = benchmarkResults.map { $0.frameRate }.reduce(0, +) / Double(benchmarkResults.count)
        let avgThroughput = 0.0 // Placeholder, update if throughput is available
        return PerformanceMetrics(
            responseTime: avgResponseTime,
            cpuUsage: avgCPU,
            frameRate: avgFrameRate,
            throughput: avgThroughput
        )
    }
    
    private func determinePerformanceTrend(benchmarkResults: [BenchmarkResult]) -> TrendDirection {
        // This would require historical data comparison
        // For now, return .stable
        return .stable
    }
    
    // MARK: - Performance Regression Detection
    
    private func detectPerformanceRegression(_ metrics: PerformanceMetrics) async -> Bool {
        // Check against historical performance data
        let qualityHistory = qualityAssurance.qualityHistory
        
        guard qualityHistory.count >= 5 else {
            return false // Not enough historical data
        }
        
        // Get recent performance scores
        let recentScores = qualityHistory.suffix(5).map { $0.performanceScore }
        let averageRecentScore = recentScores.reduce(0, +) / Double(recentScores.count)
        
        // Calculate current performance score from metrics
        let currentScore = calculatePerformanceScore(
            frameRate: metrics.frameRate,
            cpuUsage: metrics.cpuUsage,
            memoryUsage: 0, // PerformanceMetrics doesn't have memoryUsage
            duration: metrics.responseTime
        )
        
        // Check if current performance is significantly worse
        let performanceDrop = averageRecentScore - currentScore
        let regressionThreshold = 10.0 // 10% performance drop
        
        return performanceDrop > regressionThreshold
    }
    
    private func calculatePerformanceScore(frameRate: Double, cpuUsage: Double, memoryUsage: Double, duration: TimeInterval) -> Double {
        let frameRateScore = min(frameRate / 60.0, 1.0) * 40.0
        let cpuScore = max(0, (100.0 - cpuUsage) / 100.0) * 30.0
        let memoryScore = max(0, (100.0 - memoryUsage) / 100.0) * 20.0
        let durationScore = max(0, (0.3 - duration) / 0.3) * 10.0
        
        return frameRateScore + cpuScore + memoryScore + durationScore
    }
    
    // MARK: - Recommendations Generation
    
    private func generateRecommendations(benchmarkResults: [BenchmarkResult], metrics: PerformanceMetrics, regression: Bool) -> [String] {
        var recommendations: [String] = []
        
        // Check frame rate issues
        if metrics.frameRate < 30 {
            recommendations.append("Optimize animation performance to improve frame rate above 30 FPS")
        }
        
        // Check CPU usage issues
        if metrics.cpuUsage > 80 {
            recommendations.append("Reduce CPU usage during animations to stay below 80%")
        }
        
        // Check response time issues
        if metrics.responseTime > 0.3 {
            recommendations.append("Reduce animation response time to improve responsiveness")
        }
        
        // Check failed benchmarks
        let failedBenchmarks = benchmarkResults.filter { !$0.passed }
        if !failedBenchmarks.isEmpty {
            recommendations.append("Fix performance issues in \(failedBenchmarks.count) animation types")
        }
        
        // Check for regression
        if regression {
            recommendations.append("Performance regression detected - investigate recent changes")
        }
        
        return recommendations
    }
    
    // MARK: - Report Generation
    
    func generatePerformanceReport() async -> String {
        let analysis = await runPerformanceAnalysis()
        
        var report = """
        # Animation System Performance Report
        
        **Generated:** \(analysis.timestamp)
        **Performance Score:** \(String(format: "%.1f", calculatePerformanceScore(frameRate: analysis.performanceMetrics.frameRate, cpuUsage: analysis.performanceMetrics.cpuUsage, memoryUsage: 0, duration: analysis.performanceMetrics.responseTime)))
        **Regression Detected:** \(analysis.regressionDetected ? "Yes" : "No")
        
        ## Performance Metrics
        
        - **Frame Rate:** \(String(format: "%.1f", analysis.performanceMetrics.frameRate)) FPS
        - **CPU Usage:** \(String(format: "%.1f", analysis.performanceMetrics.cpuUsage))%
        - **Response Time:** \(String(format: "%.3f", analysis.performanceMetrics.responseTime))s
        - **Throughput:** \(String(format: "%.1f", analysis.performanceMetrics.throughput))
        
        ## Benchmark Results
        
        """
        
        for result in analysis.benchmarkResults {
            let status = result.passed ? "✅ PASS" : "❌ FAIL"
            report += """
            
        ### \(result.animationType.rawValue) - \(status)
        - Frame Rate: \(String(format: "%.1f", result.frameRate)) FPS (target: \(result.threshold.targetFrameRate))
        - CPU Usage: \(String(format: "%.1f", result.cpuUsage))% (max: \(result.threshold.maxCPUUsage))
        - Memory Usage: \(String(format: "%.1f", result.memoryUsage))% (max: \(result.threshold.maxMemoryUsage))
        - Duration: \(String(format: "%.3f", result.duration))s (max: \(result.threshold.maxDuration))
        
        """
        }
        
        report += """
        
        ## Recommendations
        
        """
        
        for recommendation in analysis.recommendations {
            report += "- \(recommendation)\n"
        }
        
        return report
    }
    
    func exportPerformanceReport() async -> Data {
        let analysis = await runPerformanceAnalysis()
        
        let reportData = PerformanceReportData(
            benchmarkResults: analysis.benchmarkResults.map { result in
                BenchmarkResultData(
                    animationType: result.animationType.rawValue,
                    frameRate: result.frameRate,
                    cpuUsage: result.cpuUsage,
                    memoryUsage: result.memoryUsage,
                    duration: result.duration,
                    passed: result.passed,
                    threshold: ThresholdData(
                        targetFrameRate: result.threshold.targetFrameRate,
                        maxCPUUsage: result.threshold.maxCPUUsage,
                        maxMemoryUsage: result.threshold.maxMemoryUsage,
                        maxDuration: result.threshold.maxDuration
                    )
                )
            },
            performanceMetrics: MetricsData(
                responseTime: analysis.performanceMetrics.responseTime,
                cpuUsage: analysis.performanceMetrics.cpuUsage,
                frameRate: analysis.performanceMetrics.frameRate,
                throughput: analysis.performanceMetrics.throughput,
                performanceScore: calculatePerformanceScore(frameRate: analysis.performanceMetrics.frameRate, cpuUsage: analysis.performanceMetrics.cpuUsage, memoryUsage: 0, duration: analysis.performanceMetrics.responseTime),
                trend: "Stable" // Default trend since PerformanceMetrics doesn't have trend
            ),
            regressionDetected: analysis.regressionDetected,
            recommendations: analysis.recommendations,
            timestamp: analysis.timestamp
        )
        
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        encoder.outputFormatting = .prettyPrinted
        
        do {
            return try encoder.encode(reportData)
        } catch {
            return Data()
        }
    }
}

// MARK: - Report Data Structures

struct BenchmarkResultData: Codable {
    let animationType: String
    let frameRate: Double
    let cpuUsage: Double
    let memoryUsage: Double
    let duration: TimeInterval
    let passed: Bool
    let threshold: ThresholdData
}

struct ThresholdData: Codable {
    let targetFrameRate: Double
    let maxCPUUsage: Double
    let maxMemoryUsage: Double
    let maxDuration: TimeInterval
}

struct MetricsData: Codable {
    let responseTime: Double
    let cpuUsage: Double
    let frameRate: Double
    let throughput: Double
    let performanceScore: Double
    let trend: String
}

struct PerformanceReportData: Codable {
    let benchmarkResults: [BenchmarkResultData]
    let performanceMetrics: MetricsData
    let regressionDetected: Bool
    let recommendations: [String]
    let timestamp: Date
} 