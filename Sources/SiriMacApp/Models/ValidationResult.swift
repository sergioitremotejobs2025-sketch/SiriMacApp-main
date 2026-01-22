import Foundation

// MARK: - Generic Validation Result

/// Generic validation result type used throughout the application
public struct ValidationResult: Codable, Equatable, Sendable {
    public let isValid: Bool
    public let errors: [ValidationError]
    public let warnings: [ValidationWarning]
    
    public init(isValid: Bool, errors: [ValidationError] = [], warnings: [ValidationWarning] = []) {
        self.isValid = isValid
        self.errors = errors
        self.warnings = warnings
    }
    
    /// Create successful validation result
    public static func success() -> ValidationResult {
        return ValidationResult(isValid: true)
    }
    
    /// Create failed validation result
    public static func failure(errors: [ValidationError]) -> ValidationResult {
        return ValidationResult(isValid: false, errors: errors)
    }
    
    /// Create validation result with warnings
    public static func withWarnings(warnings: [ValidationWarning]) -> ValidationResult {
        return ValidationResult(isValid: true, warnings: warnings)
    }
    
    /// Create validation result with both errors and warnings
    public static func mixed(errors: [ValidationError], warnings: [ValidationWarning]) -> ValidationResult {
        return ValidationResult(isValid: errors.isEmpty, errors: errors, warnings: warnings)
    }
}

// MARK: - Generic Validation Error

/// Generic validation error type
public enum ValidationError: Error, Codable, Equatable, Sendable {
    case missingRequiredField(String)
    case invalidFormat(String)
    case invalidValue(String)
    case conflictingValues([String])
    case systemError(String)
    case custom(String)
    case invalidMenuConfiguration(String)
    case invalidHotkeyFormat(String)
    case conflictingHotkeys([String])
    case invalidPerformanceSettings(String)

    public var localizedDescription: String {
        switch self {
        case .missingRequiredField(let field):
            return "Missing required field: \(field)"
        case .invalidFormat(let format):
            return "Invalid format: \(format)"
        case .invalidValue(let value):
            return "Invalid value: \(value)"
        case .conflictingValues(let values):
            return "Conflicting values: \(values.joined(separator: ", "))"
        case .systemError(let error):
            return "System error: \(error)"
        case .custom(let message):
            return message
        case .invalidMenuConfiguration(let config):
            return "Invalid menu configuration: \(config)"
        case .invalidHotkeyFormat(let format):
            return "Invalid hotkey format: \(format)"
        case .conflictingHotkeys(let hotkeys):
            return "Conflicting hotkeys: \(hotkeys.joined(separator: ", "))"
        case .invalidPerformanceSettings(let settings):
            return "Invalid performance settings: \(settings)"
        }
    }
}

// MARK: - Generic Validation Warning

/// Generic validation warning type
public enum ValidationWarning: Codable, Equatable, Sendable {
    case potentialIssue(String)
    case performanceImpact(String)
    case deprecated(String)
    case recommendation(String)
    case custom(String)
    case potentialHotkeyConflict(String)
    case deprecatedSetting(String)

    
    public var localizedDescription: String {
        switch self {
        case .potentialIssue(let issue):
            return "Potential issue: \(issue)"
        case .performanceImpact(let impact):
            return "Performance impact: \(impact)"
        case .deprecated(let feature):
            return "Deprecated: \(feature)"
        case .recommendation(let recommendation):
            return "Recommendation: \(recommendation)"
        case .custom(let message):
            return message
        case .potentialHotkeyConflict(let conflict):
            return "Potential hotkey conflict: \(conflict)"
        case .deprecatedSetting(let setting):
            return "Deprecated setting: \(setting)"
        }
    }
}