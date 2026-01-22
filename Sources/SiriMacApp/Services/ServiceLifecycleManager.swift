import Foundation
import SwiftUI

// MARK: - Service Lifecycle Manager

/// Service lifecycle management implementation
@MainActor
public final class ServiceLifecycleManager: ObservableObject {
    
    // MARK: - Properties
    
    /// Published property for service status updates
    @Published public private(set) var serviceStatuses: [String: ServiceStatus] = [:]
    
    /// Published property for active services count
    @Published public private(set) var activeServicesCount: Int = 0
    
    /// Published property for total services count
    @Published public private(set) var totalServicesCount: Int = 0
    
    /// Service registry for tracking all services
    private var serviceRegistry: [String: Any] = [:]
    
    /// Service configurations
    private var serviceConfigurations: [String: ServiceConfiguration] = [:]
    
    /// Service dependencies mapping
    private var serviceDependencies: [String: Set<String>] = [:]
    
    /// Service startup times for performance monitoring
    private var serviceStartupTimes: [String: Date] = [:]
    
    /// Service uptime tracking
    private var serviceUptimes: [String: TimeInterval] = [:]
    
    /// Service error counts for monitoring
    private var serviceErrorCounts: [String: Int] = [:]
    
    /// Service health status
    private var serviceHealthStatus: [String: Bool] = [:]
    
    /// Service lifecycle event handlers
    private var lifecycleEventHandlers: [String: [ServiceLifecycleEventHandler]] = [:]
    
    /// Service metrics collection
    private var serviceMetrics: [String: ServiceMetrics] = [:]
    
    // MARK: - Initialization
    
    public init() {
        setupDefaultConfigurations()
    }
    
    // MARK: - Public Methods
    
    /// Start a service of the specified type
    public func startService<T>(_ serviceType: T.Type) async -> ServiceStartResult {
        let serviceKey = String(describing: serviceType)
        
        // Check if service is already running
        if let currentStatus = serviceStatuses[serviceKey], currentStatus == .running {
            return ServiceStartResult(success: false, error: .serviceAlreadyRegistered)
        }
        
        // Validate dependencies
        if let dependencies = serviceDependencies[serviceKey] {
            for dependency in dependencies {
                if serviceStatuses[dependency] != .running {
                    return ServiceStartResult(success: false, error: .dependencyNotFound)
                }
            }
        }
        
        // Start the service
        do {
            let startTime = Date()
            serviceStartupTimes[serviceKey] = startTime
            
            // Update status to starting
            serviceStatuses[serviceKey] = .starting
            
            // Simulate service startup (in real implementation, this would start the actual service)
            try await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
            
            // Update status to running
            serviceStatuses[serviceKey] = .running
            activeServicesCount += 1
            
            // Record startup time
            let startupDuration = Date().timeIntervalSince(startTime)
            serviceMetrics[serviceKey] = ServiceMetrics(
                startupTime: startupDuration,
                uptime: 0,
                errorCount: 0,
                lastStartTime: startTime
            )
            
            // Notify lifecycle event handlers
            notifyLifecycleEventHandlers(for: serviceKey, event: .started)
            
            return ServiceStartResult(success: true, error: nil)
            
        } catch {
            serviceStatuses[serviceKey] = .error
            serviceErrorCounts[serviceKey, default: 0] += 1
            return ServiceStartResult(success: false, error: .operationFailed)
        }
    }
    
    /// Stop a service of the specified type
    public func stopService<T>(_ serviceType: T.Type) async -> ServiceStopResult {
        let serviceKey = String(describing: serviceType)
        
        // Check if service is running
        guard let currentStatus = serviceStatuses[serviceKey], currentStatus == .running else {
            return ServiceStopResult(success: false, error: .serviceNotRunning)
        }
        
        // Check for dependent services
        let dependentServices = findDependentServices(for: serviceKey)
        if !dependentServices.isEmpty {
            return ServiceStopResult(success: false, error: .dependencyNotFound)
        }
        
        // Stop the service
        do {
            // Update status to stopping
            serviceStatuses[serviceKey] = .stopping
            
            // Simulate service shutdown (in real implementation, this would stop the actual service)
            try await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
            
            // Update status to stopped
            serviceStatuses[serviceKey] = .stopped
            activeServicesCount -= 1
            
            // Update uptime
            if let startTime = serviceStartupTimes[serviceKey] {
                let uptime = Date().timeIntervalSince(startTime)
                serviceUptimes[serviceKey] = uptime
                
                // Update metrics
                if var metrics = serviceMetrics[serviceKey] {
                    metrics.uptime = uptime
                    serviceMetrics[serviceKey] = metrics
                }
            }
            
            // Notify lifecycle event handlers
            notifyLifecycleEventHandlers(for: serviceKey, event: .stopped)
            
            return ServiceStopResult(success: true, error: nil)
            
        } catch {
            serviceStatuses[serviceKey] = .error
            serviceErrorCounts[serviceKey, default: 0] += 1
            return ServiceStopResult(success: false, error: .operationFailed)
        }
    }
    
    /// Get the status of a service
    public func getServiceStatus<T>(_ serviceType: T.Type) async -> ServiceStatus {
        let serviceKey = String(describing: serviceType)
        return serviceStatuses[serviceKey] ?? .stopped
    }
    
    /// Restart a service of the specified type
    public func restartService<T>(_ serviceType: T.Type) async -> ServiceRestartResult {
        // Stop the service first
        let stopResult = await stopService(serviceType)
        if !stopResult.success {
            return ServiceRestartResult(success: false, error: stopResult.error)
        }
        
        // Wait a bit before restarting
        try? await Task.sleep(nanoseconds: 200_000_000) // 0.2 seconds
        
        // Start the service again
        let startResult = await startService(serviceType)
        if !startResult.success {
            return ServiceRestartResult(success: false, error: startResult.error)
        }
        
        return ServiceRestartResult(success: true, error: nil)
    }
    
    /// Register a service with the lifecycle manager
    public func registerService<T>(_ serviceType: T.Type, configuration: ServiceConfiguration? = nil, dependencies: [String] = []) {
        let serviceKey = String(describing: serviceType)
        
        // Register the service
        serviceRegistry[serviceKey] = serviceType
        
        // Set default configuration if none provided
        if let config = configuration {
            serviceConfigurations[serviceKey] = config
        } else {
            serviceConfigurations[serviceKey] = ServiceConfiguration()
        }
        
        // Set dependencies
        if !dependencies.isEmpty {
            serviceDependencies[serviceKey] = Set(dependencies)
        }
        
        // Initialize status
        serviceStatuses[serviceKey] = .stopped
        totalServicesCount += 1
        
        // Initialize metrics
        serviceMetrics[serviceKey] = ServiceMetrics(
            startupTime: 0,
            uptime: 0,
            errorCount: 0,
            lastStartTime: nil
        )
        
        // Initialize error count
        serviceErrorCounts[serviceKey] = 0
        
        // Initialize health status
        serviceHealthStatus[serviceKey] = true
    }
    
    /// Unregister a service from the lifecycle manager
    public func unregisterService<T>(_ serviceType: T.Type) async -> ServiceStopResult {
        let serviceKey = String(describing: serviceType)
        
        // Stop the service if it's running
        if serviceStatuses[serviceKey] == .running {
            let stopResult = await stopService(serviceType)
            if !stopResult.success {
                return stopResult
            }
        }
        
        // Remove from registry
        serviceRegistry.removeValue(forKey: serviceKey)
        serviceStatuses.removeValue(forKey: serviceKey)
        serviceConfigurations.removeValue(forKey: serviceKey)
        serviceDependencies.removeValue(forKey: serviceKey)
        serviceStartupTimes.removeValue(forKey: serviceKey)
        serviceUptimes.removeValue(forKey: serviceKey)
        serviceErrorCounts.removeValue(forKey: serviceKey)
        serviceHealthStatus.removeValue(forKey: serviceKey)
        serviceMetrics.removeValue(forKey: serviceKey)
        lifecycleEventHandlers.removeValue(forKey: serviceKey)
        
        totalServicesCount -= 1
        
        return ServiceStopResult(success: true, error: nil)
    }
    
    /// Get service metrics
    public func getServiceMetrics<T>(_ serviceType: T.Type) -> ServiceMetrics? {
        let serviceKey = String(describing: serviceType)
        return serviceMetrics[serviceKey]
    }
    
    /// Get all service metrics
    public func getAllServiceMetrics() -> [String: ServiceMetrics] {
        return serviceMetrics
    }
    
    /// Add lifecycle event handler
    public func addLifecycleEventHandler<T>(_ serviceType: T.Type, handler: ServiceLifecycleEventHandler) {
        let serviceKey = String(describing: serviceType)
        lifecycleEventHandlers[serviceKey, default: []].append(handler)
    }
    
    /// Remove lifecycle event handler
    public func removeLifecycleEventHandler<T>(_ serviceType: T.Type, handler: ServiceLifecycleEventHandler) {
        let serviceKey = String(describing: serviceType)
        lifecycleEventHandlers[serviceKey]?.removeAll { $0.id == handler.id }
    }
    
    /// Get service health status
    public func getServiceHealthStatus<T>(_ serviceType: T.Type) -> Bool {
        let serviceKey = String(describing: serviceType)
        return serviceHealthStatus[serviceKey] ?? false
    }
    
    /// Set service health status
    public func setServiceHealthStatus<T>(_ serviceType: T.Type, isHealthy: Bool) {
        let serviceKey = String(describing: serviceType)
        serviceHealthStatus[serviceKey] = isHealthy
        
        if !isHealthy {
            serviceErrorCounts[serviceKey, default: 0] += 1
        }
    }
    
    /// Get service dependencies
    public func getServiceDependencies<T>(_ serviceType: T.Type) -> Set<String> {
        let serviceKey = String(describing: serviceType)
        return serviceDependencies[serviceKey] ?? []
    }
    
    /// Set service dependencies
    public func setServiceDependencies<T>(_ serviceType: T.Type, dependencies: [String]) {
        let serviceKey = String(describing: serviceType)
        serviceDependencies[serviceKey] = Set(dependencies)
    }
    
    /// Get service configuration
    public func getServiceConfiguration<T>(_ serviceType: T.Type) -> ServiceConfiguration? {
        let serviceKey = String(describing: serviceType)
        return serviceConfigurations[serviceKey]
    }
    
    /// Update service configuration
    public func updateServiceConfiguration<T>(_ serviceType: T.Type, configuration: ServiceConfiguration) {
        let serviceKey = String(describing: serviceType)
        serviceConfigurations[serviceKey] = configuration
    }
    
    // MARK: - Private Methods
    
    private func setupDefaultConfigurations() {
        // Set up default configurations for common services
        let defaultConfig = ServiceConfiguration(
            timeout: 30.0,
            retryCount: 3,
            enableLogging: true,
            maxConcurrentOperations: 10,
            enableMetrics: true
        )
        
        // Register common services with default configurations
        registerService(TaskManager.self, configuration: defaultConfig)
        registerService(NoteManager.self, configuration: defaultConfig)
        registerService(ProjectManager.self, configuration: defaultConfig)
        registerService(SubtaskManager.self, configuration: defaultConfig)
        registerService(FileAttachmentManager.self, configuration: defaultConfig)
        registerService(TimeTrackingManager.self, configuration: defaultConfig)
    }
    
    private func findDependentServices(for serviceKey: String) -> Set<String> {
        var dependentServices: Set<String> = []
        
        for (key, dependencies) in serviceDependencies {
            if dependencies.contains(serviceKey) && serviceStatuses[key] == .running {
                dependentServices.insert(key)
            }
        }
        
        return dependentServices
    }
    
    private func notifyLifecycleEventHandlers(for serviceKey: String, event: ServiceLifecycleEvent) {
        guard let handlers = lifecycleEventHandlers[serviceKey] else { return }
        
        for handler in handlers {
            Task {
                await handler.handle(event: event, for: serviceKey)
            }
        }
    }
}

// MARK: - Supporting Types

/// Service lifecycle event
public enum ServiceLifecycleEvent: String, CaseIterable {
    case started = "started"
    case stopped = "stopped"
    case restarted = "restarted"
    case error = "error"
    case healthChanged = "healthChanged"
}

/// Service lifecycle event handler
public protocol ServiceLifecycleEventHandler: AnyObject {
    var id: UUID { get }
    func handle(event: ServiceLifecycleEvent, for serviceKey: String) async
}

/// Service metrics
public struct ServiceMetrics: Equatable {
    public var startupTime: TimeInterval
    public var uptime: TimeInterval
    public var errorCount: Int
    public var lastStartTime: Date?
    
    public init(startupTime: TimeInterval, uptime: TimeInterval, errorCount: Int, lastStartTime: Date?) {
        self.startupTime = startupTime
        self.uptime = uptime
        self.errorCount = errorCount
        self.lastStartTime = lastStartTime
    }
}

// MARK: - Default Event Handler Implementation

/// Default lifecycle event handler
public class DefaultLifecycleEventHandler: ServiceLifecycleEventHandler {
    public let id = UUID()
    
    public init() {}
    
    public func handle(event: ServiceLifecycleEvent, for serviceKey: String) async {
        // Default implementation - can be overridden by subclasses
        print("Service lifecycle event: \(event.rawValue) for service: \(serviceKey)")
    }
}
