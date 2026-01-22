import Foundation

// MARK: - User Preferences Protocols (Task 4.3 - RED PHASE)

/// Protocol for user preferences persistence
public protocol UserPreferencesPersistenceProtocol: Sendable {
    /// Save user preferences
    func save(_ preferences: UserPreferences) async -> Result<Void, UserPreferencesError>
    
    /// Load user preferences
    func load() async -> Result<UserPreferences, UserPreferencesError>
    
    /// Get stored preferences version
    func getVersion() async -> String
    
    /// Clear all saved preferences
    func clear() async -> Result<Void, UserPreferencesError>
}

/// Protocol for preference validation
public protocol UserPreferencesValidatorProtocol {
    /// Validate a preference value
    func validate(key: PreferenceKey, value: Any) async -> PreferenceValidationResult
    
    /// Validate complete preferences
    func validateAll(_ preferences: UserPreferences) async -> PreferenceValidationResult
}

