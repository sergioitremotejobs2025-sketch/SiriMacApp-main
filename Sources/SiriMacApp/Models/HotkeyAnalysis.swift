import Foundation

/// Comprehensive analysis result for a hotkey input
public struct HotkeyAnalysis: Sendable {
    // MARK: - Input Information
    public let input: HotkeyInput
    public let timestamp: Date
    
    // MARK: - Validation Results
    public let isValid: Bool
    public let validationError: HotkeyValidationError?
    
    // MARK: - System Analysis
    public let isSystemReserved: Bool
    public let isUnsafe: Bool
    public let isAccessibilityShortcut: Bool
    public let isMissionControlKey: Bool
    public let isApplicationControlKey: Bool
    public let isSystemPowerCombination: Bool
    
    // MARK: - Conflict Analysis
    public let hasConflicts: Bool
    public let applicationConflicts: [String]
    public let systemConflicts: [String]
    
    // MARK: - Risk Assessment
    public let riskLevel: RiskLevel
    public let riskDescription: String
    public let riskFactors: [String]
    
    // MARK: - Suggestions
    public let suggestions: [HotkeyInput]
    public let alternativeModifiers: [HotkeyInput]
    public let alternativeKeys: [HotkeyInput]
    
    // MARK: - Metadata
    public let analysisVersion: String
    public let performanceMetrics: AnalysisPerformanceMetrics
    
    public init(
        input: HotkeyInput,
        timestamp: Date = Date(),
        isValid: Bool = false,
        validationError: HotkeyValidationError? = nil,
        isSystemReserved: Bool = false,
        isUnsafe: Bool = false,
        isAccessibilityShortcut: Bool = false,
        isMissionControlKey: Bool = false,
        isApplicationControlKey: Bool = false,
        isSystemPowerCombination: Bool = false,
        hasConflicts: Bool = false,
        applicationConflicts: [String] = [],
        systemConflicts: [String] = [],
        riskLevel: RiskLevel = .low,
        riskDescription: String = "",
        riskFactors: [String] = [],
        suggestions: [HotkeyInput] = [],
        alternativeModifiers: [HotkeyInput] = [],
        alternativeKeys: [HotkeyInput] = [],
        analysisVersion: String = "1.0.0",
        performanceMetrics: AnalysisPerformanceMetrics = AnalysisPerformanceMetrics()
    ) {
        self.input = input
        self.timestamp = timestamp
        self.isValid = isValid
        self.validationError = validationError
        self.isSystemReserved = isSystemReserved
        self.isUnsafe = isUnsafe
        self.isAccessibilityShortcut = isAccessibilityShortcut
        self.isMissionControlKey = isMissionControlKey
        self.isApplicationControlKey = isApplicationControlKey
        self.isSystemPowerCombination = isSystemPowerCombination
        self.hasConflicts = hasConflicts
        self.applicationConflicts = applicationConflicts
        self.systemConflicts = systemConflicts
        self.riskLevel = riskLevel
        self.riskDescription = riskDescription
        self.riskFactors = riskFactors
        self.suggestions = suggestions
        self.alternativeModifiers = alternativeModifiers
        self.alternativeKeys = alternativeKeys
        self.analysisVersion = analysisVersion
        self.performanceMetrics = performanceMetrics
    }
    
    // MARK: - Computed Properties
    
    /// Whether the hotkey has any blocking issues
    public var hasBlockingIssues: Bool {
        return !isValid || riskLevel.shouldBlockAssignment
    }
    
    /// Whether the hotkey is safe for most applications
    public var isSafeForMostApplications: Bool {
        return isValid && riskLevel.rawValue <= RiskLevel.medium.rawValue && !isSystemReserved
    }
    
    /// Overall safety score (0.0 to 1.0)
    public var safetyScore: Double {
        if !isValid { return 0.0 }
        
        let baseScore = 1.0
        let riskPenalty = Double(riskLevel.rawValue) * 0.2
        let conflictPenalty = hasConflicts ? 0.1 : 0.0
        let systemPenalty = isSystemReserved ? 0.5 : 0.0
        
        return max(0.0, baseScore - riskPenalty - conflictPenalty - systemPenalty)
    }
    
    /// Number of alternative suggestions available
    public var alternativeCount: Int {
        return suggestions.count
    }
    
    /// Whether the analysis provides actionable recommendations
    public var hasActionableRecommendations: Bool {
        return !suggestions.isEmpty || !riskFactors.isEmpty
    }
    
    /// Comprehensive summary for UI display
    public var summary: String {
        if !isValid {
            return validationError?.message ?? "Invalid hotkey combination"
        }
        
        switch riskLevel {
        case .low:
            return "Safe to use - no known conflicts"
        case .medium:
            return "May conflict with \(applicationConflicts.count) application(s)"
        case .high:
            return "High risk - may interfere with system functions"
        case .critical:
            return "Cannot be used - reserved by system"
        case .invalid:
            return "Invalid combination"
        }
    }
    
    /// Detailed report for advanced users
    public var detailedReport: String {
        var report = "Hotkey Analysis Report\n"
        report += "====================\n"
        report += "Input: \(input)\n"
        report += "Valid: \(isValid)\n"
        report += "Risk Level: \(riskLevel) (\(riskDescription))\n"
        report += "Safety Score: \(String(format: "%.1f", safetyScore * 100))%\n"
        
        if hasConflicts {
            report += "\nConflicts:\n"
            for conflict in applicationConflicts {
                report += "  - \(conflict)\n"
            }
        }
        
        if !suggestions.isEmpty {
            report += "\nAlternative Suggestions: \(suggestions.count)\n"
        }
        
        if !riskFactors.isEmpty {
            report += "\nRisk Factors:\n"
            for factor in riskFactors {
                report += "  - \(factor)\n"
            }
        }
        
        return report
    }
}

/// Performance metrics for hotkey analysis
public struct AnalysisPerformanceMetrics: Sendable {
    public let analysisTimeMS: Double
    public let cacheHit: Bool
    public let validationSteps: Int
    public let conflictChecks: Int
    public let suggestionGenerationTimeMS: Double
    
    public init(
        analysisTimeMS: Double = 0.0,
        cacheHit: Bool = false,
        validationSteps: Int = 0,
        conflictChecks: Int = 0,
        suggestionGenerationTimeMS: Double = 0.0
    ) {
        self.analysisTimeMS = analysisTimeMS
        self.cacheHit = cacheHit
        self.validationSteps = validationSteps
        self.conflictChecks = conflictChecks
        self.suggestionGenerationTimeMS = suggestionGenerationTimeMS
    }
    
    /// Total processing time in milliseconds
    public var totalTimeMS: Double {
        return analysisTimeMS + suggestionGenerationTimeMS
    }
    
    /// Whether analysis met performance targets
    public var meetsPerformanceTargets: Bool {
        return totalTimeMS < 10.0 // Target: sub-10ms analysis
    }
}