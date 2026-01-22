import Foundation
import SwiftUI

// MARK: - Service Mocking Framework

/// Service mocking framework for testing
@MainActor
public final class ServiceMockingFramework: ObservableObject {
    
    // MARK: - Properties
    
    /// Published property for mock service status
    @Published public private(set) var mockServiceStatuses: [String: MockServiceStatus] = [:]
    
    /// Published property for active mock services count
    @Published public private(set) var activeMockServicesCount: Int = 0
    
    /// Published property for total mock services count
    @Published public private(set) var totalMockServicesCount: Int = 0
    
    /// Mock service registry
    private var mockServiceRegistry: [String: Any] = [:]
    
    /// Mock service configurations
    private var mockServiceConfigurations: [String: MockServiceConfiguration] = [:]
    
    /// Mock service behavior overrides
    private var mockServiceBehaviors: [String: MockServiceBehavior] = [:]
    
    /// Mock service state tracking
    private var mockServiceStates: [String: MockServiceState] = [:]
    
    /// Mock service call tracking
    private var mockServiceCallLogs: [String: [MockServiceCallLog]] = [:]
    
    /// Mock service performance simulation
    private var mockServicePerformanceSimulation: [String: MockServicePerformanceSimulation] = [:]
    
    // MARK: - Initialization
    
    public init() {
        setupDefaultMockServices()
    }
    
    // MARK: - Public Methods
    
    /// Register a mock service
    public func registerMockService<T>(_ serviceType: T.Type, configuration: MockServiceConfiguration? = nil) {
        let serviceKey = String(describing: serviceType)
        
        // Register the mock service
        mockServiceRegistry[serviceKey] = serviceType
        
        // Set default configuration if none provided
        if let config = configuration {
            mockServiceConfigurations[serviceKey] = config
        } else {
            mockServiceConfigurations[serviceKey] = MockServiceConfiguration()
        }
        
        // Initialize mock service state
        mockServiceStates[serviceKey] = MockServiceState()
        
        // Initialize call logs
        mockServiceCallLogs[serviceKey] = []
        
        // Initialize performance simulation
        mockServicePerformanceSimulation[serviceKey] = MockServicePerformanceSimulation()
        
        // Initialize status
        mockServiceStatuses[serviceKey] = .registered
        totalMockServicesCount += 1
        
        // Initialize behavior
        mockServiceBehaviors[serviceKey] = MockServiceBehavior()
    }
    
    /// Unregister a mock service
    public func unregisterMockService<T>(_ serviceType: T.Type) {
        let serviceKey = String(describing: serviceType)
        
        // Remove from registry
        mockServiceRegistry.removeValue(forKey: serviceKey)
        mockServiceConfigurations.removeValue(forKey: serviceKey)
        mockServiceBehaviors.removeValue(forKey: serviceKey)
        mockServiceStates.removeValue(forKey: serviceKey)
        mockServiceCallLogs.removeValue(forKey: serviceKey)
        mockServicePerformanceSimulation.removeValue(forKey: serviceKey)
        mockServiceStatuses.removeValue(forKey: serviceKey)
        
        totalMockServicesCount -= 1
        if mockServiceStatuses[serviceKey] == .active {
            activeMockServicesCount -= 1
        }
    }
    
    /// Activate a mock service
    public func activateMockService<T>(_ serviceType: T.Type) {
        let serviceKey = String(describing: serviceType)
        
        guard mockServiceRegistry[serviceKey] != nil else { return }
        
        mockServiceStatuses[serviceKey] = .active
        activeMockServicesCount += 1
    }
    
    /// Deactivate a mock service
    public func deactivateMockService<T>(_ serviceType: T.Type) {
        let serviceKey = String(describing: serviceType)
        
        guard mockServiceStatuses[serviceKey] == .active else { return }
        
        mockServiceStatuses[serviceKey] = .registered
        activeMockServicesCount -= 1
    }
    
    /// Get mock service configuration
    public func getMockServiceConfiguration<T>(_ serviceType: T.Type) -> MockServiceConfiguration? {
        let serviceKey = String(describing: serviceType)
        return mockServiceConfigurations[serviceKey]
    }
    
    /// Update mock service configuration
    public func updateMockServiceConfiguration<T>(_ serviceType: T.Type, configuration: MockServiceConfiguration) {
        let serviceKey = String(describing: serviceType)
        mockServiceConfigurations[serviceKey] = configuration
    }
    
    /// Get mock service behavior
    public func getMockServiceBehavior<T>(_ serviceType: T.Type) -> MockServiceBehavior? {
        let serviceKey = String(describing: serviceType)
        return mockServiceBehaviors[serviceKey]
    }
    
    /// Update mock service behavior
    public func updateMockServiceBehavior<T>(_ serviceType: T.Type, behavior: MockServiceBehavior) {
        let serviceKey = String(describing: serviceType)
        mockServiceBehaviors[serviceKey] = behavior
    }
    
    /// Get mock service state
    public func getMockServiceState<T>(_ serviceType: T.Type) -> MockServiceState? {
        let serviceKey = String(describing: serviceType)
        return mockServiceStates[serviceKey]
    }
    
    /// Reset mock service state
    public func resetMockServiceState<T>(_ serviceType: T.Type) {
        let serviceKey = String(describing: serviceType)
        mockServiceStates[serviceKey] = MockServiceState()
    }
    
    /// Get mock service call logs
    public func getMockServiceCallLogs<T>(_ serviceType: T.Type) -> [MockServiceCallLog]? {
        let serviceKey = String(describing: serviceType)
        return mockServiceCallLogs[serviceKey]
    }
    
    /// Clear mock service call logs
    public func clearMockServiceCallLogs<T>(_ serviceType: T.Type) {
        let serviceKey = String(describing: serviceType)
        mockServiceCallLogs[serviceKey] = []
    }
    
    /// Log a mock service call
    public func logMockServiceCall<T>(_ serviceType: T.Type, method: String, parameters: [String: Any]? = nil, result: Any? = nil, error: Error? = nil, duration: TimeInterval = 0) {
        let serviceKey = String(describing: serviceType)
        
        let callLog = MockServiceCallLog(
            timestamp: Date(),
            method: method,
            parameters: parameters,
            result: result,
            error: error,
            duration: duration
        )
        
        mockServiceCallLogs[serviceKey, default: []].append(callLog)
    }
    
    /// Get mock service performance simulation
    public func getMockServicePerformanceSimulation<T>(_ serviceType: T.Type) -> MockServicePerformanceSimulation? {
        let serviceKey = String(describing: serviceType)
        return mockServicePerformanceSimulation[serviceKey]
    }
    
    /// Update mock service performance simulation
    public func updateMockServicePerformanceSimulation<T>(_ serviceType: T.Type, simulation: MockServicePerformanceSimulation) {
        let serviceKey = String(describing: serviceType)
        mockServicePerformanceSimulation[serviceKey] = simulation
    }
    
    /// Reset all mock services
    public func resetAllMockServices() {
        for serviceKey in mockServiceRegistry.keys {
            mockServiceStates[serviceKey] = MockServiceState()
            mockServiceCallLogs[serviceKey] = []
            mockServicePerformanceSimulation[serviceKey] = MockServicePerformanceSimulation()
            mockServiceStatuses[serviceKey] = .registered
        }
        activeMockServicesCount = 0
    }
    
    /// Get all mock service statuses
    public func getAllMockServiceStatuses() -> [String: MockServiceStatus] {
        return mockServiceStatuses
    }
    
    /// Get all mock service call logs
    public func getAllMockServiceCallLogs() -> [String: [MockServiceCallLog]] {
        return mockServiceCallLogs
    }
    
    // MARK: - Private Methods
    
    private func setupDefaultMockServices() {
        // Register default mock services
        registerMockService(TaskManager.self)
        registerMockService(NoteManager.self)
        registerMockService(ProjectManager.self)
        registerMockService(SubtaskManager.self)
        registerMockService(FileAttachmentManager.self)
        registerMockService(TimeTrackingManager.self)
        registerMockService(ServiceLifecycleManager.self)
    }
}

// MARK: - Supporting Types

/// Mock service status
public enum MockServiceStatus: String, CaseIterable {
    case registered = "registered"
    case active = "active"
    case inactive = "inactive"
    case error = "error"
}

/// Mock service configuration
public struct MockServiceConfiguration: Equatable {
    public let enableCallLogging: Bool
    public let enablePerformanceSimulation: Bool
    public let enableStateTracking: Bool
    public let defaultResponseDelay: TimeInterval
    public let enableRandomFailures: Bool
    public let failureRate: Double
    
    public init(
        enableCallLogging: Bool = true,
        enablePerformanceSimulation: Bool = true,
        enableStateTracking: Bool = true,
        defaultResponseDelay: TimeInterval = 0.1,
        enableRandomFailures: Bool = false,
        failureRate: Double = 0.0
    ) {
        self.enableCallLogging = enableCallLogging
        self.enablePerformanceSimulation = enablePerformanceSimulation
        self.enableStateTracking = enableStateTracking
        self.defaultResponseDelay = defaultResponseDelay
        self.enableRandomFailures = enableRandomFailures
        self.failureRate = failureRate
    }
}

/// Mock service behavior
public struct MockServiceBehavior {
    public let shouldFail: Bool
    public let failureError: Error?
    public let responseDelay: TimeInterval
    public let shouldThrow: Bool
    public let throwError: Error?
    public let customResponse: Any?
    
    public init(
        shouldFail: Bool = false,
        failureError: Error? = nil,
        responseDelay: TimeInterval = 0.0,
        shouldThrow: Bool = false,
        throwError: Error? = nil,
        customResponse: Any? = nil
    ) {
        self.shouldFail = shouldFail
        self.failureError = failureError
        self.responseDelay = responseDelay
        self.shouldThrow = shouldThrow
        self.throwError = throwError
        self.customResponse = customResponse
    }
}

/// Mock service state
public struct MockServiceState {
    public var callCount: Int = 0
    public var lastCallTime: Date?
    public var lastCallMethod: String?
    public var lastCallParameters: [String: Any]?
    public var lastCallResult: Any?
    public var lastCallError: Error?
    public var totalCallDuration: TimeInterval = 0
    public var averageCallDuration: TimeInterval = 0
    public var failureCount: Int = 0
    public var successCount: Int = 0
    
    public init() {}
}

/// Mock service call log
public struct MockServiceCallLog {
    public let timestamp: Date
    public let method: String
    public let parameters: [String: Any]?
    public let result: Any?
    public let error: Error?
    public let duration: TimeInterval
    
    public init(
        timestamp: Date,
        method: String,
        parameters: [String: Any]?,
        result: Any?,
        error: Error?,
        duration: TimeInterval
    ) {
        self.timestamp = timestamp
        self.method = method
        self.parameters = parameters
        self.result = result
        self.error = error
        self.duration = duration
    }
}

/// Mock service performance simulation
public struct MockServicePerformanceSimulation: Equatable {
    public var minResponseTime: TimeInterval = 0.0
    public var maxResponseTime: TimeInterval = 1.0
    public var averageResponseTime: TimeInterval = 0.5
    public var responseTimeVariation: TimeInterval = 0.1
    public var enableThrottling: Bool = false
    public var throttlingDelay: TimeInterval = 0.5
    public var enableLoadSimulation: Bool = false
    public var maxConcurrentCalls: Int = 10
    
    public init() {}
}

// MARK: - Mock Service Base Classes

/// Base class for mock services
open class MockServiceBase {
    public let serviceKey: String
    public var configuration: MockServiceConfiguration
    public var behavior: MockServiceBehavior
    public var state: MockServiceState
    public var callLogs: [MockServiceCallLog]
    
    public init(serviceKey: String, configuration: MockServiceConfiguration = MockServiceConfiguration()) {
        self.serviceKey = serviceKey
        self.configuration = configuration
        self.behavior = MockServiceBehavior()
        self.state = MockServiceState()
        self.callLogs = []
    }
    
    /// Log a service call
    public func logCall(method: String, parameters: [String: Any]? = nil, result: Any? = nil, error: Error? = nil, duration: TimeInterval = 0) {
        let callLog = MockServiceCallLog(
            timestamp: Date(),
            method: method,
            parameters: parameters,
            result: result,
            error: error,
            duration: duration
        )
        
        callLogs.append(callLog)
        state.callCount += 1
        state.lastCallTime = Date()
        state.lastCallMethod = method
        state.lastCallParameters = parameters
        state.lastCallResult = result
        state.lastCallError = error
        state.totalCallDuration += duration
        
        if state.callCount > 0 {
            state.averageCallDuration = state.totalCallDuration / Double(state.callCount)
        }
        
        if error != nil {
            state.failureCount += 1
        } else {
            state.successCount += 1
        }
    }
    
    /// Simulate response delay
    public func simulateResponseDelay() async throws {
        let delay = behavior.responseDelay > 0 ? behavior.responseDelay : configuration.defaultResponseDelay
        
        if delay > 0 {
            try await Task.sleep(nanoseconds: UInt64(delay * 1_000_000_000))
        }
    }
    
    /// Check if service should fail
    public func shouldFail() -> Bool {
        if behavior.shouldFail {
            return true
        }
        
        if configuration.enableRandomFailures {
            let randomValue = Double.random(in: 0...1)
            return randomValue < configuration.failureRate
        }
        
        return false
    }
    
    /// Reset service state
    public func resetState() {
        state = MockServiceState()
        callLogs = []
    }
    
    /// Get call statistics
    public func getCallStatistics() -> (total: Int, success: Int, failure: Int, averageDuration: TimeInterval) {
        return (
            total: state.callCount,
            success: state.successCount,
            failure: state.failureCount,
            averageDuration: state.averageCallDuration
        )
    }
}
