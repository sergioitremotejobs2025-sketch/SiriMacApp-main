import Foundation
import SwiftUI

// MARK: - Service Factory Configuration

/// Configuration for the service factory
public struct ServiceFactoryConfiguration: Equatable {
    public let enableServiceCaching: Bool
    public let enableServiceValidation: Bool
    public let maxServiceInstances: Int
    public let enablePerformanceMonitoring: Bool
    
    public init(
        enableServiceCaching: Bool = true,
        enableServiceValidation: Bool = true,
        maxServiceInstances: Int = 50,
        enablePerformanceMonitoring: Bool = true
    ) {
        self.enableServiceCaching = enableServiceCaching
        self.enableServiceValidation = enableServiceValidation
        self.maxServiceInstances = maxServiceInstances
        self.enablePerformanceMonitoring = enablePerformanceMonitoring
    }
}

// MARK: - Service Factory

/// Comprehensive service factory for creating and managing services
@MainActor
public class ServiceFactory: ObservableObject {
    
    // MARK: - Properties
    
    public let container: DependencyInjectionContainer
    public let configuration: ServiceFactoryConfiguration
    
    private var serviceCache: [String: Any] = [:]
    private var serviceStatuses: [String: ServiceStatus] = [:]
    private var performanceMetrics: [String: PerformanceMetric] = [:]
    private var errorLogs: [String] = []
    private var statistics = FactoryStatistics()
    
    // MARK: - Initialization
    
    public init(container: DependencyInjectionContainer, configuration: ServiceFactoryConfiguration = ServiceFactoryConfiguration()) {
        self.container = container
        self.configuration = configuration
    }
    
    // MARK: - Service Creation
    
    /// Create a service instance
    public func createService<T>(_ serviceType: T.Type) async -> T? {
        let key = String(describing: serviceType)
        let startTime = CFAbsoluteTimeGetCurrent()
        
        // Check cache if caching is enabled
        if configuration.enableServiceCaching, let cachedService = serviceCache[key] {
            statistics.cacheHits += 1
            statistics.totalCacheRequests += 1
            return cachedService as? T
        }
        
        // Create new service instance
        guard let service = await createServiceInstance(serviceType) else {
            logError("Failed to create service: \(key)")
            return nil
        }
        
        // Cache the service if caching is enabled
        if configuration.enableServiceCaching {
            serviceCache[key] = service
        }
        
        // Update statistics
        statistics.totalServicesCreated += 1
        statistics.totalCacheRequests += 1
        
        // Update service status
        serviceStatuses[key] = .active
        
        // Record performance metrics if monitoring is enabled
        if configuration.enablePerformanceMonitoring {
            let creationTime = CFAbsoluteTimeGetCurrent() - startTime
            performanceMetrics[key] = PerformanceMetric(
                serviceType: key,
                creationTime: creationTime,
                timestamp: Date()
            )
        }
        
        // Validate service if validation is enabled
        if configuration.enableServiceValidation {
            await validateService(service, type: serviceType)
        }
        
        return service
    }
    
    /// Create a composite service that depends on multiple other services
    public func createCompositeService<T>(_ serviceType: T.Type) async -> T? {
        let key = String(describing: serviceType)
        let startTime = CFAbsoluteTimeGetCurrent()
        
        // Check cache if caching is enabled
        if configuration.enableServiceCaching, let cachedService = serviceCache[key] {
            statistics.cacheHits += 1
            statistics.totalCacheRequests += 1
            return cachedService as? T
        }
        
        // Create composite service based on type
        guard let service = await createCompositeServiceInstance(serviceType) else {
            logError("Failed to create composite service: \(key)")
            return nil
        }
        
        // Cache the service if caching is enabled
        if configuration.enableServiceCaching {
            serviceCache[key] = service
        }
        
        // Update statistics
        statistics.totalServicesCreated += 1
        statistics.totalCacheRequests += 1
        
        // Update service status
        serviceStatuses[key] = .active
        
        // Record performance metrics if monitoring is enabled
        if configuration.enablePerformanceMonitoring {
            let creationTime = CFAbsoluteTimeGetCurrent() - startTime
            performanceMetrics[key] = PerformanceMetric(
                serviceType: key,
                creationTime: creationTime,
                timestamp: Date()
            )
        }
        
        // Validate service if validation is enabled
        if configuration.enableServiceValidation {
            await validateService(service, type: serviceType)
        }
        
        return service
    }
    
    /// Create multiple services efficiently
    public func createMultipleServices<T>(_ serviceTypes: [T.Type]) async -> [String: T] {
        var services: [String: T] = [:]
        
        for serviceType in serviceTypes {
            let key = String(describing: serviceType)
            if let service = await createService(serviceType) {
                services[key] = service
            }
        }
        
        return services
    }
    
    // MARK: - Private Service Creation Methods
    
    private func createServiceInstance<T>(_ serviceType: T.Type) async -> T? {
        switch serviceType {
        case is TaskManagerService.Type:
            return TaskManager.shared as? T
        case is NoteManagerService.Type:
            return NoteManager.shared as? T
        case is ProjectManagerService.Type:
            return ProjectManager.shared as? T
        case is SubtaskManagerService.Type:
            return SubtaskManager.shared as? T
        case is FileAttachmentManagerService.Type:
            return FileAttachmentManager.shared as? T
        case is TimeTrackingManagerService.Type:
            return TimeTrackingManager.shared as? T
        default:
            return nil
        }
    }
    
    private func createCompositeServiceInstance<T>(_ serviceType: T.Type) async -> T? {
        switch serviceType {
        case is TaskManagementService.Type:
            let taskManager = await createServiceInstance(TaskManagerService.self)
            let noteManager = await createServiceInstance(NoteManagerService.self)
            
            if let taskManager = taskManager, let noteManager = noteManager {
                return TaskManagementServiceImpl(taskManager: taskManager, noteManager: noteManager) as? T
            }
            
        case is ProjectManagementService.Type:
            let projectManager = await createServiceInstance(ProjectManagerService.self)
            let subtaskManager = await createServiceInstance(SubtaskManagerService.self)
            
            if let projectManager = projectManager, let subtaskManager = subtaskManager {
                return ProjectManagementServiceImpl(projectManager: projectManager, subtaskManager: subtaskManager) as? T
            }
            
        default:
            return nil
        }
        
        return nil
    }
    
    // MARK: - Service Lifecycle Management
    
    /// Get the status of a service
    public func getServiceStatus<T>(_ serviceType: T.Type) async -> ServiceStatus {
        let key = String(describing: serviceType)
        return serviceStatuses[key] ?? .error
    }
    
    /// Dispose a specific service
    public func disposeService<T>(_ serviceType: T.Type) async -> ServiceDisposalResult {
        let key = String(describing: serviceType)
        
        // Remove from cache
        serviceCache.removeValue(forKey: key)
        
        // Update status
        serviceStatuses[key] = .disposed
        
        // Update statistics
        statistics.totalServicesDisposed += 1
        
        return ServiceDisposalResult(success: true, disposedServiceKey: key)
    }
    
    /// Dispose all services
    public func disposeAllServices() async -> BulkServiceDisposalResult {
        let disposedCount = serviceCache.count
        
        // Clear cache
        serviceCache.removeAll()
        
        // Update all statuses
        for key in serviceStatuses.keys {
            serviceStatuses[key] = .disposed
        }
        
        // Update statistics
        statistics.totalServicesDisposed += disposedCount
        
        return BulkServiceDisposalResult(success: true, disposedServicesCount: disposedCount)
    }
    
    // MARK: - Service Validation
    
    /// Validate a specific service
    private func validateService<T>(_ service: T, type: T.Type) async {
        let key = String(describing: type)
        
        serviceStatuses[key] = .validating
        
        // Perform validation (placeholder for actual validation logic)
        let isValid = true // In a real implementation, you'd perform actual validation
        
        if isValid {
            serviceStatuses[key] = .active
        }
    }
    
    /// Validate all services
    public func validateAllServices() async -> [ServiceValidationResult] {
        var results: [ServiceValidationResult] = []
        
        for (key, status) in serviceStatuses {
            let isValid = status == .active
            let result = ServiceValidationResult(
                serviceKey: key,
                isValid: isValid,
                status: status,
                validationTimestamp: Date()
            )
            results.append(result)
        }
        
        return results
    }
    
    // MARK: - Caching
    
    /// Get cache statistics
    public func getCacheStatistics() async -> CacheStatistics {
        let totalCached = serviceCache.count
        let hitRate = statistics.totalCacheRequests > 0 ? Double(statistics.cacheHits) / Double(statistics.totalCacheRequests) : 0.0
        
        return CacheStatistics(
            totalCachedServices: totalCached,
            cacheHitRate: hitRate,
            totalRequests: statistics.totalCacheRequests,
            totalHits: statistics.cacheHits
        )
    }
    
    /// Clear service cache
    public func clearCache() async -> CacheClearResult {
        let cachedCount = serviceCache.count
        serviceCache.removeAll()
        
        return CacheClearResult(success: true, clearedServicesCount: cachedCount)
    }
    
    // MARK: - Performance Monitoring
    
    /// Get performance metrics
    public func getPerformanceMetrics() async -> ServicePerformanceMetrics {
        let totalServices = performanceMetrics.count
        let totalCreationTime = performanceMetrics.values.reduce(0) { $0 + $1.creationTime }
        let averageCreationTime = totalServices > 0 ? totalCreationTime / Double(totalServices) : 0.0
        
        return ServicePerformanceMetrics(
            totalServicesCreated: statistics.totalServicesCreated,
            averageCreationTime: averageCreationTime,
            totalMetrics: totalServices,
            lastUpdate: Date()
        )
    }
    
    /// Clear performance metrics
    public func clearPerformanceMetrics() async -> PerformanceMetricsClearResult {
        let metricsCount = performanceMetrics.count
        performanceMetrics.removeAll()
        
        return PerformanceMetricsClearResult(success: true, clearedMetricsCount: metricsCount)
    }
    
    // MARK: - Error Handling
    
    /// Log an error
    private func logError(_ message: String) {
        let timestamp = Date()
        let errorMessage = "[\(timestamp)] ERROR: \(message)"
        errorLogs.append(errorMessage)
        
        // Keep only last 100 error logs
        if errorLogs.count > 100 {
            errorLogs.removeFirst(errorLogs.count - 100)
        }
    }
    
    /// Get error logs
    public func getErrorLogs() async -> [String] {
        return errorLogs
    }
    
    /// Clear error logs
    public func clearErrorLogs() async -> ErrorLogsClearResult {
        let logsCount = errorLogs.count
        errorLogs.removeAll()
        
        return ErrorLogsClearResult(success: true, clearedLogsCount: logsCount)
    }
    
    // MARK: - Statistics
    
    /// Get factory statistics
    public func getStatistics() async -> FactoryStatistics {
        return statistics
    }
    
    /// Reset factory statistics
    public func resetStatistics() async -> StatisticsResetResult {
        let oldStats = statistics
        statistics = FactoryStatistics()
        
        return StatisticsResetResult(success: true, oldStatistics: oldStats)
    }
}

// MARK: - Supporting Types

/// Performance metric for a service
private struct PerformanceMetric {
    let serviceType: String
    let creationTime: TimeInterval
    let timestamp: Date
}

/// Factory statistics
public struct FactoryStatistics: Equatable {
    var totalServicesCreated: Int = 0
    var totalServicesDisposed: Int = 0
    var totalCacheRequests: Int = 0
    var cacheHits: Int = 0
}

/// Service disposal result
public struct ServiceDisposalResult: Equatable {
    public let success: Bool
    public let disposedServiceKey: String
    public let errorMessage: String?
    
    public init(success: Bool, disposedServiceKey: String, errorMessage: String? = nil) {
        self.success = success
        self.disposedServiceKey = disposedServiceKey
        self.errorMessage = errorMessage
    }
}

/// Bulk service disposal result
public struct BulkServiceDisposalResult: Equatable {
    public let success: Bool
    public let disposedServicesCount: Int
    public let errorMessage: String?
    
    public init(success: Bool, disposedServicesCount: Int, errorMessage: String? = nil) {
        self.success = success
        self.disposedServicesCount = disposedServicesCount
        self.errorMessage = errorMessage
    }
}

/// Cache statistics
public struct CacheStatistics: Equatable {
    public let totalCachedServices: Int
    public let cacheHitRate: Double
    public let totalRequests: Int
    public let totalHits: Int
}

/// Cache clear result
public struct CacheClearResult: Equatable {
    public let success: Bool
    public let clearedServicesCount: Int
}

/// Service performance metrics
public struct ServicePerformanceMetrics: Equatable {
    public let totalServicesCreated: Int
    public let averageCreationTime: TimeInterval
    public let totalMetrics: Int
    public let lastUpdate: Date
}

/// Performance metrics clear result
public struct PerformanceMetricsClearResult: Equatable {
    public let success: Bool
    public let clearedMetricsCount: Int
}

/// Error logs clear result
public struct ErrorLogsClearResult: Equatable {
    public let success: Bool
    public let clearedLogsCount: Int
}

/// Statistics reset result
public struct StatisticsResetResult: Equatable {
    public let success: Bool
    public let oldStatistics: FactoryStatistics
}
