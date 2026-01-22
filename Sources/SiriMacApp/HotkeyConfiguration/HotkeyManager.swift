import Foundation
import AppKit
import Carbon

/// Hotkey Manager - TDD GREEN PHASE Implementation
/// Production implementation designed to pass all comprehensive tests
/// Implements complete hotkey configuration workflow with validation, conflict detection, and persistence
public class HotkeyManager {
    
    private let validator: HotkeyValidatorProtocol
    private let conflictDetector: SystemConflictDetectorProtocol  
    private let persistence: HotkeyPersistenceProtocol
    
    // MARK: - State Management
    private var activeConfigurations: [HotkeyAction: HotkeyConfiguration] = [:]
    private var registeredHotkeys: [HotkeyAction: EventHotKeyRef] = [:]
    private var hotkeyEventHandler: EventHandlerRef?
    
    // MARK: - Performance Monitoring
    private var performanceStartTime: CFAbsoluteTime = 0
    private var lastOperationDuration: TimeInterval = 0
    
    // MARK: - Initialization
    
    public init(
        validator: HotkeyValidatorProtocol,
        conflictDetector: SystemConflictDetectorProtocol,
        persistence: HotkeyPersistenceProtocol
    ) {
        self.validator = validator
        self.conflictDetector = conflictDetector
        self.persistence = persistence
        
        // Initialize Carbon event handler for hotkey events
        setupHotkeyEventHandler()
    }
    
    /// Call this method before deallocation to ensure proper cleanup on the main actor.
    public func shutdown() async {
        // Clean up Carbon event handler
        if let handler = hotkeyEventHandler {
            RemoveEventHandler(handler)
            hotkeyEventHandler = nil
        }
        // Unregister all hotkeys
        await unregisterAllHotkeys()
    }
    
    deinit {
        // WARNING: Do not access main actor properties here. App must call shutdown() before deallocation.
        // Optionally, log a warning if needed.
    }
    
    // MARK: - Hotkey Configuration (Production - REFACTOR PHASE)
    
    /// Configure hotkey - REFACTOR PHASE: Enhanced with analytics and improved error handling
    /// This method orchestrates the complete hotkey configuration workflow:
    /// 1. Validation, 2. Conflict detection, 3. Persistence, 4. System registration
    public func configureHotkey(_ configuration: HotkeyConfiguration) async -> HotkeyConfigurationResult {
        let operationId = await HotkeyAnalytics.shared.trackOperationStart("configure_hotkey")
        performanceStartTime = CFAbsoluteTimeGetCurrent()
        
        // Step 1: Validate configuration
        if let validationError = await validateConfiguration(configuration, operationId: operationId) {
            return validationError
        }
        
        // Step 2: Check for conflicts
        if let conflictError = await checkAllConflicts(configuration, operationId: operationId) {
            return conflictError
        }
        
        // Step 3: Persist configuration
        if let persistenceError = await persistConfiguration(configuration, operationId: operationId) {
            return persistenceError
        }
        
        // Step 4: Register with system
        if let registrationError = await registerConfigurationWithSystem(configuration, operationId: operationId) {
            return registrationError
        }
        
        // Step 5: Finalize configuration
        return await finalizeConfiguration(configuration, operationId: operationId)
    }
    
    // MARK: - Configuration Workflow Steps (Refactored for Maintainability)
    
    /// Validates the hotkey configuration and returns an error result if validation fails
    private func validateConfiguration(_ configuration: HotkeyConfiguration, operationId: String) async -> HotkeyConfigurationResult? {
        let validationResult = await validator.validate(configuration)
        guard validationResult.isValid else {
            let error = validationResult.error ?? .invalidKeyCode
            await HotkeyAnalytics.shared.trackValidationFailure(error, configuration: configuration)
            await HotkeyAnalytics.shared.trackOperationEnd(operationId, success: false, error: error)
            return createUserFriendlyFailureResult(from: error)
        }
        return nil
    }
    
    /// Checks for both system and application conflicts
    private func checkAllConflicts(_ configuration: HotkeyConfiguration, operationId: String) async -> HotkeyConfigurationResult? {
        // Check system conflicts
        let systemConflictResult = await conflictDetector.checkSystemConflict(for: configuration)
        if systemConflictResult.hasConflict {
            let conflictError = HotkeyError.systemConflict(systemConflictResult.conflictingEntity ?? "System")
            await HotkeyAnalytics.shared.trackConflictDetected(.system, conflictingEntity: systemConflictResult.conflictingEntity)
            await HotkeyAnalytics.shared.trackOperationEnd(operationId, success: false, error: conflictError)
            return createUserFriendlyFailureResult(from: conflictError)
        }
        
        // Check application conflicts
        let appConflictResult = await conflictDetector.checkApplicationConflict(for: configuration)
        if appConflictResult.hasConflict {
            let conflictError = HotkeyError.applicationConflict(appConflictResult.conflictingAction ?? configuration.action)
            await HotkeyAnalytics.shared.trackConflictDetected(.application, conflictingEntity: appConflictResult.conflictingAction?.rawValue)
            await HotkeyAnalytics.shared.trackOperationEnd(operationId, success: false, error: conflictError)
            return createUserFriendlyFailureResult(from: conflictError)
        }
        
        return nil
    }
    
    /// Persists the configuration and returns an error result if persistence fails
    private func persistConfiguration(_ configuration: HotkeyConfiguration, operationId: String) async -> HotkeyConfigurationResult? {
        let persistenceResult = await persistence.save(configuration)
        guard persistenceResult.success else {
            let persistenceError = persistenceResult.error ?? .persistenceFailure
            await HotkeyAnalytics.shared.trackOperationEnd(operationId, success: false, error: persistenceError)
            return createUserFriendlyFailureResult(from: persistenceError)
        }
        return nil
    }
    
    /// Registers the configuration with the system and returns an error result if registration fails
    private func registerConfigurationWithSystem(_ configuration: HotkeyConfiguration, operationId: String) async -> HotkeyConfigurationResult? {
        let registrationSuccess = await registerHotkeyWithSystem(configuration)
        guard registrationSuccess else {
            let activationError = HotkeyError.activationFailure
            await HotkeyAnalytics.shared.trackOperationEnd(operationId, success: false, error: activationError)
            return createUserFriendlyFailureResult(from: activationError)
        }
        return nil
    }
    
    /// Finalizes the configuration by updating active configurations and recording analytics
    private func finalizeConfiguration(_ configuration: HotkeyConfiguration, operationId: String) async -> HotkeyConfigurationResult {
        activeConfigurations[configuration.action] = configuration
        
        recordOperationDuration()
        await HotkeyAnalytics.shared.trackHotkeyConfigured(configuration, duration: lastOperationDuration / 1000)
        await HotkeyAnalytics.shared.trackOperationEnd(operationId, success: true)
        
        return HotkeyConfigurationResult(
            isSuccess: true,
            error: nil
        )
    }
    
    /// Load hotkey configurations - GREEN PHASE: Real persistence loading
    public func loadHotkeyConfigurations() async -> [HotkeyConfiguration] {
        let loadResult = await persistence.load()
        guard loadResult.success else {
            return []
        }
        
        // Update active configurations
        for config in loadResult.configurations {
            activeConfigurations[config.action] = config
            // Re-register hotkeys with system
            await registerHotkeyWithSystem(config)
        }
        
        return loadResult.configurations
    }
    
    /// Remove hotkey - GREEN PHASE: Complete removal implementation
    public func removeHotkey(for action: HotkeyAction) async -> HotkeyConfigurationResult {
        performanceStartTime = CFAbsoluteTimeGetCurrent()
        
        // Remove from persistence
        let persistenceResult = await persistence.remove(for: action)
        guard persistenceResult.success else {
            return HotkeyConfigurationResult(
                isSuccess: false,
                error: persistenceResult.error ?? .persistenceFailure
            )
        }
        
        // Unregister from system
        await unregisterHotkeyFromSystem(action)
        
        // Remove from active configurations
        activeConfigurations.removeValue(forKey: action)
        
        recordOperationDuration()
        
        return HotkeyConfigurationResult(
            isSuccess: true,
            error: nil
        )
    }
    
    /// Check if hotkey is active - GREEN PHASE: Real activation status
    public func isHotkeyActive(for action: HotkeyAction) async -> Bool {
        return activeConfigurations[action] != nil && registeredHotkeys[action] != nil
    }
    
    /// Get active configuration - GREEN PHASE: Real configuration retrieval
    public func getActiveConfiguration(for action: HotkeyAction) async -> HotkeyConfiguration? {
        return activeConfigurations[action]
    }
    
    /// Configure bulk hotkeys - GREEN PHASE: Efficient bulk operations
    public func configureBulkHotkeys(_ configurations: [HotkeyConfiguration]) async -> [HotkeyConfigurationResult] {
        var results: [HotkeyConfigurationResult] = []
        
        for configuration in configurations {
            let result = await configureHotkey(configuration)
            results.append(result)
        }
        
        return results
    }
    
    /// Configure hotkey with retry - REFACTOR PHASE: Enhanced retry mechanism with exponential backoff
    /// Attempts to configure a hotkey with automatic retry on failure
    /// - Parameters:
    ///   - configuration: The hotkey configuration to apply
    ///   - maxRetries: Maximum number of retry attempts (defaults to constant value)
    /// - Returns: Result indicating success or failure after all retry attempts
    public func configureHotkeyWithRetry(_ configuration: HotkeyConfiguration, maxRetries: Int = HotkeyConstants.defaultMaxRetries) async -> HotkeyConfigurationResult {
        var retryCount = 0
        
        while retryCount <= maxRetries {
            let result = await configureHotkey(configuration)
            
            if result.isSuccess {
                return result
            }
            
            retryCount += 1
            
            // Exponential backoff with maximum delay cap
            if retryCount <= maxRetries {
                let delayMs = calculateRetryDelay(for: retryCount)
                try? await Task.sleep(nanoseconds: UInt64(delayMs * 1_000_000))
            }
        }
        
        return HotkeyConfigurationResult(
            isSuccess: false,
            error: .persistenceFailure
        )
    }
    
    /// Calculates the retry delay using exponential backoff
    /// - Parameter retryCount: The current retry attempt number
    /// - Returns: Delay in milliseconds, capped at the maximum retry delay
    private func calculateRetryDelay(for retryCount: Int) -> Int {
        let baseDelay = 100 // Base delay in milliseconds
        let exponentialDelay = baseDelay * (1 << retryCount) // Exponential backoff: 100ms, 200ms, 400ms, etc.
        let maxDelayMs = Int(HotkeyConstants.maxRetryDelay * 1000) // Convert to milliseconds
        return min(exponentialDelay, maxDelayMs)
    }
    
    // MARK: - System Integration
    
    private func setupHotkeyEventHandler() {
        let eventTypes: [EventTypeSpec] = [
            EventTypeSpec(eventClass: OSType(kEventClassKeyboard), eventKind: UInt32(kEventHotKeyPressed))
        ]
        
        let callback: EventHandlerProcPtr = { (_, event, userData) in
            // Handle hotkey events
            return noErr
        }
        
        InstallEventHandler(
            GetApplicationEventTarget(),
            callback,
            1,
            eventTypes,
            nil,
            &hotkeyEventHandler
        )
    }
    
    private func registerHotkeyWithSystem(_ configuration: HotkeyConfiguration) async -> Bool {
        // Convert HotkeyConfiguration to Carbon EventHotKeyRef
        let modifiers = convertToSystemModifiers(configuration.modifiers)
        let keyCode = UInt32(configuration.keyCode)
        
        var hotkeyRef: EventHotKeyRef?
        let hotkeyId = EventHotKeyID(signature: HotkeyConstants.fourCharCode("SRMP"), id: UInt32(configuration.action.hashValue))
        
        let result = RegisterEventHotKey(
            keyCode,
            modifiers,
            hotkeyId,
            GetApplicationEventTarget(),
            0,
            &hotkeyRef
        )
        
        if result == noErr, let hotkey = hotkeyRef {
            registeredHotkeys[configuration.action] = hotkey
            return true
        }
        
        return false
    }
    
    private func unregisterHotkeyFromSystem(_ action: HotkeyAction) async {
        if let hotkeyRef = registeredHotkeys[action] {
            UnregisterEventHotKey(hotkeyRef)
            registeredHotkeys.removeValue(forKey: action)
        }
    }
    
    private func unregisterAllHotkeys() async {
        for (_, hotkeyRef) in registeredHotkeys {
            UnregisterEventHotKey(hotkeyRef)
        }
        registeredHotkeys.removeAll()
    }
    
    // MARK: - Helper Methods (Refactored for Maintainability)
    
    /// Converts application modifier flags to Carbon system modifier flags
    /// - Parameter modifiers: Set of application-level hotkey modifiers
    /// - Returns: Carbon-compatible modifier flags as UInt32
    private func convertToSystemModifiers(_ modifiers: Set<HotkeyModifier>) -> UInt32 {
        var systemModifiers: UInt32 = 0
        
        if modifiers.contains(.command) {
            systemModifiers |= UInt32(cmdKey)
        }
        if modifiers.contains(.option) {
            systemModifiers |= UInt32(optionKey)
        }
        if modifiers.contains(.shift) {
            systemModifiers |= UInt32(shiftKey)
        }
        if modifiers.contains(.control) {
            systemModifiers |= UInt32(controlKey)
        }
        
        return systemModifiers
    }
    
    /// Creates a user-friendly failure result with enhanced error messaging
    /// This method centralizes error result creation and ensures consistent error handling
    /// - Parameter error: The hotkey error to convert to a result
    /// - Returns: A HotkeyConfigurationResult with the error and user-friendly message
    private func createUserFriendlyFailureResult(from error: HotkeyError) -> HotkeyConfigurationResult {
        // Log user-friendly error message from constants if available
        if let userMessage = HotkeyConstants.errorMessages[error] {
            print("Hotkey Configuration Error: \(userMessage)")
        }
        
        return HotkeyConfigurationResult(
            isSuccess: false,
            error: error
        )
    }
    
    /// Records the duration of the current operation for performance monitoring
    /// Converts the time difference to milliseconds for consistent reporting
    private func recordOperationDuration() {
        let endTime = CFAbsoluteTimeGetCurrent()
        lastOperationDuration = (endTime - performanceStartTime) * 1000 // Convert to milliseconds
    }
    
    // MARK: - Performance Monitoring
    
    public func getLastOperationDuration() -> TimeInterval {
        return lastOperationDuration
    }
}