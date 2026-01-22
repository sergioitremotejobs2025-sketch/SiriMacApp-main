import Foundation

/// User Preference Models - Task 4.0 GREEN PHASE
/// Individual user setting models with type-safe value handling
/// Production-ready preference management with conflict resolution

// MARK: - User Preference Structure

/// Individual user preference with type-safe value handling
public struct UserPreference: Codable, Equatable, Sendable {
    public let key: String
    public let value: PreferenceValue
    public let type: PreferenceType
    public let isUserModified: Bool
    public let createdAt: Date
    public let lastModified: Date
    public let metadata: PreferenceMetadata?
    
    public init(key: String,
         value: PreferenceValue,
         type: PreferenceType,
         isUserModified: Bool = false,
         createdAt: Date = Date(),
         lastModified: Date = Date(),
         metadata: PreferenceMetadata? = nil) {
        
        self.key = key
        self.value = value
        self.type = type
        self.isUserModified = isUserModified
        self.createdAt = createdAt
        self.lastModified = lastModified
        self.metadata = metadata
    }
    
    /// Create user preference with automatic user modification marking
    public static func userPreference(key: String, value: PreferenceValue, type: PreferenceType) -> UserPreference {
        return UserPreference(
            key: key,
            value: value,
            type: type,
            isUserModified: true,
            lastModified: Date()
        )
    }
    
    /// Create system default preference
    public static func systemDefault(key: String, value: PreferenceValue, type: PreferenceType) -> UserPreference {
        return UserPreference(
            key: key,
            value: value,
            type: type,
            isUserModified: false
        )
    }
    
    /// Update preference value and mark as user modified
    public func updatedValue(_ newValue: PreferenceValue) -> UserPreference {
        return UserPreference(
            key: key,
            value: newValue,
            type: type,
            isUserModified: true,
            createdAt: createdAt,
            lastModified: Date(),
            metadata: metadata
        )
    }
    
    /// Validate preference value matches declared type
    public func isValid() -> Bool {
        return value.isValidForType(type)
    }
}

// MARK: - Preference Value Types

/// Type-safe preference value container
public enum PreferenceValue: Codable, Equatable, Sendable {
    case string(String)
    case integer(Int)
    case double(Double)
    case boolean(Bool)
    case array([String])
    case dictionary([String: String])
    
    /// Check if value is valid for the specified type
    public func isValidForType(_ type: PreferenceType) -> Bool {
        switch (self, type) {
        case (.string(_), .string):
            return true
        case (.integer(_), .integer):
            return true
        case (.double(_), .double):
            return true
        case (.boolean(_), .boolean):
            return true
        case (.array(_), .array):
            return true
        case (.dictionary(_), .dictionary):
            return true
        default:
            return false
        }
    }
    
    /// Get string representation of value
    public var stringValue: String {
        switch self {
        case .string(let value):
            return value
        case .integer(let value):
            return "\(value)"
        case .double(let value):
            return "\(value)"
        case .boolean(let value):
            return "\(value)"
        case .array(let value):
            return value.joined(separator: ",")
        case .dictionary(let value):
            return value.map { "\($0.key):\($0.value)" }.joined(separator: ",")
        }
    }
    
    /// Get typed value accessors
    public var asString: String? {
        if case .string(let value) = self { return value }
        return nil
    }
    
    public var asInteger: Int? {
        if case .integer(let value) = self { return value }
        return nil
    }
    
    public var asDouble: Double? {
        if case .double(let value) = self { return value }
        return nil
    }
    
    public var asBoolean: Bool? {
        if case .boolean(let value) = self { return value }
        return nil
    }
    
    public var asArray: [String]? {
        if case .array(let value) = self { return value }
        return nil
    }
    
    public var asDictionary: [String: String]? {
        if case .dictionary(let value) = self { return value }
        return nil
    }
}

/// Preference type definitions
public enum PreferenceType: String, Codable, CaseIterable, Sendable {
    case string = "string"
    case integer = "integer"
    case double = "double"
    case boolean = "boolean"
    case array = "array"
    case dictionary = "dictionary"
    
    /// Default value for each type
    public var defaultValue: PreferenceValue {
        switch self {
        case .string:
            return .string("")
        case .integer:
            return .integer(0)
        case .double:
            return .double(0.0)
        case .boolean:
            return .boolean(false)
        case .array:
            return .array([])
        case .dictionary:
            return .dictionary([:])
        }
    }
    
    /// Validation rules for each type
    public func isValidValue(_ value: Any) -> Bool {
        switch (self, value) {
        case (.string, is String):
            return true
        case (.integer, let intVal as Int):
            return intVal >= Int.min && intVal <= Int.max
        case (.double, let doubleVal as Double):
            return doubleVal.isFinite
        case (.boolean, is Bool):
            return true
        case (.array, let arrayVal as [String]):
            return arrayVal.count <= 1000 // Reasonable limit
        case (.dictionary, let dictVal as [String: String]):
            return dictVal.count <= 1000 // Reasonable limit
        default:
            return false
        }
    }
}

// MARK: - Preference Metadata

/// Additional metadata for preferences
public struct PreferenceMetadata: Codable, Equatable, Sendable {
    public let category: PreferenceCategory
    public let description: String?
    public let validationRules: [UserPreferenceValidationRule]?
    public let defaultValue: PreferenceValue?
    public let isAdvanced: Bool
    public let requiresRestart: Bool
    
    public init(category: PreferenceCategory = .general,
         description: String? = nil,
         validationRules: [UserPreferenceValidationRule]? = nil,
         defaultValue: PreferenceValue? = nil,
         isAdvanced: Bool = false,
         requiresRestart: Bool = false) {
        
        self.category = category
        self.description = description
        self.validationRules = validationRules
        self.defaultValue = defaultValue
        self.isAdvanced = isAdvanced
        self.requiresRestart = requiresRestart
    }
}

// PreferenceCategory has been moved to UserPreferences/Models/UserPreferencesModels.swift
// Use that canonical version instead (defined in Task 4.3)

/// Validation rules for preferences
public struct UserPreferenceValidationRule: Codable, Equatable, Sendable {
    public let type: ValidationRuleType
    public let parameter: String?
    public let errorMessage: String
    
    public init(type: ValidationRuleType, parameter: String? = nil, errorMessage: String) {
        self.type = type
        self.parameter = parameter
        self.errorMessage = errorMessage
    }
    
    /// Apply validation rule to a value
    public func validate(_ value: PreferenceValue) -> Bool {
        switch type {
        case .minLength:
            guard let param = parameter, let minLength = Int(param),
                  let stringVal = value.asString else { return false }
            return stringVal.count >= minLength
            
        case .maxLength:
            guard let param = parameter, let maxLength = Int(param),
                  let stringVal = value.asString else { return false }
            return stringVal.count <= maxLength
            
        case .range:
            guard let param = parameter else { return false }
            let components = param.split(separator: "-")
            guard components.count == 2,
                  let min = Double(components[0]),
                  let max = Double(components[1]) else { return false }
            
            if let intVal = value.asInteger {
                return Double(intVal) >= min && Double(intVal) <= max
            } else if let doubleVal = value.asDouble {
                return doubleVal >= min && doubleVal <= max
            }
            return false
            
        case .pattern:
            guard let param = parameter, let stringVal = value.asString else { return false }
            return stringVal.range(of: param, options: .regularExpression) != nil
            
        case .required:
            switch value {
            case .string(let str):
                return !str.isEmpty
            case .array(let arr):
                return !arr.isEmpty
            case .dictionary(let dict):
                return !dict.isEmpty
            default:
                return true
            }
        }
    }
}

/// Types of validation rules
public enum ValidationRuleType: String, Codable, CaseIterable, Sendable {
    case minLength = "minLength"
    case maxLength = "maxLength"
    case range = "range"
    case pattern = "pattern"
    case required = "required"
}

// Add canonical definition for ValidationRule if missing
public enum ValidationRule: String, Codable, Sendable {
    case required
    case email
    case minLength
    case maxLength
    // Add other rules as needed
}

// MARK: - Preference Manager Helper

/// Helper for managing common preference operations
public struct PreferenceManager {
    
    /// Common preference keys used throughout the application
    public enum CommonKeys {
        public static let primaryHotkey = "primaryHotkey"
        public static let menuTheme = "menuTheme"
        public static let menuSize = "menuSize"
        public static let voiceOverEnabled = "voiceOverEnabled"
        public static let reduceMotion = "reduceMotion"
        public static let maxMemoryUsage = "maxMemoryUsage"
        public static let enableAnimations = "enableAnimations"
        public static let announceActions = "announceActions"
    }
    
    /// Create common preferences with proper metadata
    public static func createCommonPreferences() -> [UserPreference] {
        return [
            UserPreference.systemDefault(
                key: CommonKeys.primaryHotkey,
                value: .string("cmd+shift+space"),
                type: .string
            ),
            UserPreference.systemDefault(
                key: CommonKeys.menuTheme,
                value: .string("auto"),
                type: .string
            ),
            UserPreference.systemDefault(
                key: CommonKeys.menuSize,
                value: .string("medium"),
                type: .string
            ),
            UserPreference.systemDefault(
                key: CommonKeys.voiceOverEnabled,
                value: .boolean(false),
                type: .boolean
            ),
            UserPreference.systemDefault(
                key: CommonKeys.reduceMotion,
                value: .boolean(false),
                type: .boolean
            ),
            UserPreference.systemDefault(
                key: CommonKeys.maxMemoryUsage,
                value: .integer(100),
                type: .integer
            ),
            UserPreference.systemDefault(
                key: CommonKeys.enableAnimations,
                value: .boolean(true),
                type: .boolean
            ),
            UserPreference.systemDefault(
                key: CommonKeys.announceActions,
                value: .boolean(true),
                type: .boolean
            )
        ]
    }
    
    /// Validate a preference against its metadata rules
    // Temporarily commented out to fix visibility issues
    /*
    public static func validatePreference(_ preference: UserPreference) -> ConfigurationValidationResult {
        var errors: [ValidationError] = []
        var warnings: [ValidationWarning] = []
        
        // Basic type validation
        guard preference.isValid() else {
            errors.append(.missingRequiredField("Invalid preference value type"))
            return ConfigurationValidationResult.failure(errors: errors)
        }
        
        // Apply metadata validation rules
        if let metadata = preference.metadata,
           let rules = metadata.validationRules {
            
            for rule in rules {
                if !rule.validate(preference.value) {
                    errors.append(.invalidMenuConfiguration(rule.errorMessage))
                }
            }
        }
        
        // Add warnings for potential issues
        if preference.key.contains("hotkey") && preference.isUserModified {
            warnings.append(.potentialHotkeyConflict(preference.value.stringValue))
        }
        
        if errors.isEmpty {
            return warnings.isEmpty ? ConfigurationValidationResult.success() : ConfigurationValidationResult.withWarnings(warnings: warnings)
        } else {
            return ConfigurationValidationResult.failure(errors: errors)
        }
    }
    */
    
    /// Resolve conflicts between preferences (user preferences take precedence)
    public static func resolveConflict(existing: UserPreference, new: UserPreference) -> UserPreference {
        // User modifications always take precedence over system defaults
        if new.isUserModified && !existing.isUserModified {
            return new
        }
        
        // If both are user modifications, newer one wins
        if new.isUserModified && existing.isUserModified {
            return new.lastModified > existing.lastModified ? new : existing
        }
        
        // System defaults don't override user modifications
        if !new.isUserModified && existing.isUserModified {
            return existing
        }
        
        // Both are system defaults, newer one wins
        return new.lastModified > existing.lastModified ? new : existing
    }
}

// Note: ValidationError is defined in ValidationResult.swift to avoid duplication