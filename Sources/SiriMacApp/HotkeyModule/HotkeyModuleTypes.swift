import Foundation
import SwiftUI

// MARK: - Hotkey Module Status

/// Status of the hotkey module
public enum HotkeyModuleStatus: Equatable {
    case initializing
    case initialized
    case starting
    case running
    case stopping
    case stopped
    case failed(Error)
    
    public static func == (lhs: HotkeyModuleStatus, rhs: HotkeyModuleStatus) -> Bool {
        switch (lhs, rhs) {
        case (.initializing, .initializing),
             (.initialized, .initialized),
             (.starting, .starting),
             (.running, .running),
             (.stopping, .stopping),
             (.stopped, .stopped):
            return true
        case (.failed, .failed):
            return true
        default:
            return false
        }
    }
}

// MARK: - Hotkey Module Health

/// Health status of the hotkey module
public enum HotkeyModuleHealth: Equatable {
    case unknown
    case healthy
    case degraded(String)
    case unhealthy(Error)
    
    public static func == (lhs: HotkeyModuleHealth, rhs: HotkeyModuleHealth) -> Bool {
        switch (lhs, rhs) {
        case (.unknown, .unknown),
             (.healthy, .healthy):
            return true
        case (.degraded(let lhsReason), .degraded(let rhsReason)):
            return lhsReason == rhsReason
        case (.unhealthy, .unhealthy):
            return true
        default:
            return false
        }
    }
    
    /// Determine overall health from multiple health statuses
    public static func determineOverallHealth(_ healths: [HotkeyModuleHealth]) -> HotkeyModuleHealth {
        if healths.contains(where: { if case .unhealthy = $0 { return true }; return false }) {
            return .unhealthy(HotkeyModuleError.multipleUnhealthyComponents)
        }
        
        let degradedReasons = healths.compactMap { health in
            if case .degraded(let reason) = health { return reason }
            return nil
        }
        
        if !degradedReasons.isEmpty {
            return .degraded(degradedReasons.joined(separator: ", "))
        }
        
        if healths.allSatisfy({ $0 == .healthy }) {
            return .healthy
        }
        
        return .unknown
    }
}

// MARK: - Hotkey Module Configuration

/// Configuration for the hotkey module
public struct HotkeyModuleConfiguration {
    public let hotkeyManagerConfig: HotkeyManagerConfiguration
    public let persistenceConfig: HotkeyPersistenceConfiguration
    public let validationConfig: HotkeyValidationConfiguration
    public let inputHandlerConfig: HotkeyInputHandlerConfiguration
    public let systemManagerConfig: HotkeySystemConfiguration
    public let enabledFeatures: Set<HotkeyModuleFeature>
    public let performanceSettings: HotkeyModulePerformanceSettings
    
    public init(
        hotkeyManagerConfig: HotkeyManagerConfiguration = HotkeyManagerConfiguration(),
        persistenceConfig: HotkeyPersistenceConfiguration = HotkeyPersistenceConfiguration(),
        validationConfig: HotkeyValidationConfiguration = HotkeyValidationConfiguration(),
        inputHandlerConfig: HotkeyInputHandlerConfiguration = HotkeyInputHandlerConfiguration(),
        systemManagerConfig: HotkeySystemConfiguration = HotkeySystemConfiguration(),
        enabledFeatures: Set<HotkeyModuleFeature> = Set(HotkeyModuleFeature.allCases),
        performanceSettings: HotkeyModulePerformanceSettings = HotkeyModulePerformanceSettings()
    ) {
        self.hotkeyManagerConfig = hotkeyManagerConfig
        self.persistenceConfig = persistenceConfig
        self.validationConfig = validationConfig
        self.inputHandlerConfig = inputHandlerConfig
        self.systemManagerConfig = systemManagerConfig
        self.enabledFeatures = enabledFeatures
        self.performanceSettings = performanceSettings
    }
}

// MARK: - Hotkey Module Feature

/// Features available in the hotkey module
public enum HotkeyModuleFeature: String, CaseIterable {
    case hotkeyRegistration = "hotkey_registration"
    case conflictDetection = "conflict_detection"
    case persistence = "persistence"
    case validation = "validation"
    case inputCapture = "input_capture"
    case systemIntegration = "system_integration"
    case menuIntegration = "menu_integration"
    case performanceMonitoring = "performance_monitoring"
    case healthChecking = "health_checking"
    case configurationManagement = "configuration_management"
}

// MARK: - Hotkey Module Performance Settings

/// Performance settings for the hotkey module
public struct HotkeyModulePerformanceSettings {
    public let maxResponseTime: TimeInterval
    public let maxMemoryUsage: Int
    public let maxCPUUsage: Double
    public let enablePerformanceLogging: Bool
    public let performanceMonitoringInterval: TimeInterval
    
    public init(
        maxResponseTime: TimeInterval = 0.1,
        maxMemoryUsage: Int = 50 * 1024 * 1024, // 50MB
        maxCPUUsage: Double = 5.0, // 5%
        enablePerformanceLogging: Bool = false,
        performanceMonitoringInterval: TimeInterval = 30.0
    ) {
        self.maxResponseTime = maxResponseTime
        self.maxMemoryUsage = maxMemoryUsage
        self.maxCPUUsage = maxCPUUsage
        self.enablePerformanceLogging = enablePerformanceLogging
        self.performanceMonitoringInterval = performanceMonitoringInterval
    }
}

// MARK: - Configuration Types

/// Configuration for hotkey manager
public struct HotkeyManagerConfiguration {
    public let enableConflictDetection: Bool
    public let enableSystemHotkeyValidation: Bool
    public let maxRegisteredHotkeys: Int
    public let enablePerformanceTracking: Bool
    
    public init(
        enableConflictDetection: Bool = true,
        enableSystemHotkeyValidation: Bool = true,
        maxRegisteredHotkeys: Int = 20,
        enablePerformanceTracking: Bool = true
    ) {
        self.enableConflictDetection = enableConflictDetection
        self.enableSystemHotkeyValidation = enableSystemHotkeyValidation
        self.maxRegisteredHotkeys = maxRegisteredHotkeys
        self.enablePerformanceTracking = enablePerformanceTracking
    }
}

/// Configuration for hotkey persistence
public struct HotkeyPersistenceConfiguration {
    public let enableAutoSave: Bool
    public let autoSaveInterval: TimeInterval
    public let maxSavedConfigurations: Int
    public let enableBackup: Bool
    
    public init(
        enableAutoSave: Bool = true,
        autoSaveInterval: TimeInterval = 300.0, // 5 minutes
        maxSavedConfigurations: Int = 50,
        enableBackup: Bool = true
    ) {
        self.enableAutoSave = enableAutoSave
        self.autoSaveInterval = autoSaveInterval
        self.maxSavedConfigurations = maxSavedConfigurations
        self.enableBackup = enableBackup
    }
}

/// Configuration for hotkey validation
public struct HotkeyValidationConfiguration {
    public let enableStrictValidation: Bool
    public let allowSystemHotkeyOverride: Bool
    public let enableAccessibilityValidation: Bool
    public let maxValidationTime: TimeInterval
    
    public init(
        enableStrictValidation: Bool = true,
        allowSystemHotkeyOverride: Bool = false,
        enableAccessibilityValidation: Bool = true,
        maxValidationTime: TimeInterval = 1.0
    ) {
        self.enableStrictValidation = enableStrictValidation
        self.allowSystemHotkeyOverride = allowSystemHotkeyOverride
        self.enableAccessibilityValidation = enableAccessibilityValidation
        self.maxValidationTime = maxValidationTime
    }
}

/// Configuration for hotkey input handler
public struct HotkeyInputHandlerConfiguration {
    public let enableRealTimeCapture: Bool
    public let captureTimeout: TimeInterval
    public let enableKeyTranslation: Bool
    public let enablePermissionChecking: Bool
    
    public init(
        enableRealTimeCapture: Bool = true,
        captureTimeout: TimeInterval = 10.0,
        enableKeyTranslation: Bool = true,
        enablePermissionChecking: Bool = true
    ) {
        self.enableRealTimeCapture = enableRealTimeCapture
        self.captureTimeout = captureTimeout
        self.enableKeyTranslation = enableKeyTranslation
        self.enablePermissionChecking = enablePermissionChecking
    }
}

/// Configuration for hotkey system
public struct HotkeySystemConfiguration {
    public let enableMenuIntegration: Bool
    public let enableAnimationSystem: Bool
    public let menuToggleTimeout: TimeInterval
    public let enableStateTracking: Bool
    
    public init(
        enableMenuIntegration: Bool = true,
        enableAnimationSystem: Bool = true,
        menuToggleTimeout: TimeInterval = 2.0,
        enableStateTracking: Bool = true
    ) {
        self.enableMenuIntegration = enableMenuIntegration
        self.enableAnimationSystem = enableAnimationSystem
        self.menuToggleTimeout = menuToggleTimeout
        self.enableStateTracking = enableStateTracking
    }
}

// MARK: - Result Types

/// Result of hotkey module health check
public struct HotkeyModuleHealthResult {
    public let overall: HotkeyModuleHealth
    public let managerHealth: HotkeyModuleHealth
    public let persistenceHealth: HotkeyModuleHealth
    public let validationHealth: HotkeyModuleHealth
    public let inputHealth: HotkeyModuleHealth
    public let systemHealth: HotkeyModuleHealth
    public let timestamp: Date
    
    public init(
        overall: HotkeyModuleHealth,
        managerHealth: HotkeyModuleHealth,
        persistenceHealth: HotkeyModuleHealth,
        validationHealth: HotkeyModuleHealth,
        inputHealth: HotkeyModuleHealth,
        systemHealth: HotkeyModuleHealth
    ) {
        self.overall = overall
        self.managerHealth = managerHealth
        self.persistenceHealth = persistenceHealth
        self.validationHealth = validationHealth
        self.inputHealth = inputHealth
        self.systemHealth = systemHealth
        self.timestamp = Date()
    }
}

// Intentionally using the canonical `HotkeyValidationResult` defined in `Models/HotkeyValidationResult.swift`

// MARK: - Error Extensions

extension HotkeyModuleError {
    static let multipleUnhealthyComponents = HotkeyModuleError.managerInitializationFailed(
        NSError(domain: "HotkeyModule", code: 1001, userInfo: [NSLocalizedDescriptionKey: "Multiple components are unhealthy"])
    )
}
