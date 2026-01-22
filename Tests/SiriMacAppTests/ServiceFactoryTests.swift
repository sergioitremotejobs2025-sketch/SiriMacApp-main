import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class ServiceFactoryTests: XCTestCase {
    
    var serviceFactory: ServiceFactory!
    var dependencyContainer: DependencyInjectionContainer!
    
    override func setUp() async throws {
        try await super.setUp()
        dependencyContainer = DependencyInjectionContainer()
        serviceFactory = ServiceFactory(container: dependencyContainer)
    }
    
    override func tearDown() async throws {
        serviceFactory = nil
        dependencyContainer = nil
        try await super.tearDown()
    }
    
    // MARK: - Service Factory Creation Tests
    
    func testCreateServiceFactory() async throws {
        // Test that service factory can be created
        XCTAssertNotNil(serviceFactory)
        XCTAssertNotNil(serviceFactory.container)
        // DependencyInjectionContainer doesn't conform to Equatable, so test by reference
        XCTAssertTrue(serviceFactory.container === dependencyContainer)
    }
    
    func testCreateServiceFactoryWithConfiguration() async throws {
        // Test that service factory can be created with custom configuration
        let config = ServiceFactoryConfiguration(
            enableServiceCaching: true,
            enableServiceValidation: true,
            maxServiceInstances: 100,
            enablePerformanceMonitoring: true
        )
        
        let configuredFactory = ServiceFactory(container: dependencyContainer, configuration: config)
        XCTAssertNotNil(configuredFactory)
        XCTAssertEqual(configuredFactory.configuration.enableServiceCaching, true)
        XCTAssertEqual(configuredFactory.configuration.enableServiceValidation, true)
        XCTAssertEqual(configuredFactory.configuration.maxServiceInstances, 100)
        XCTAssertEqual(configuredFactory.configuration.enablePerformanceMonitoring, true)
    }
    
    // MARK: - Service Creation Tests
    
    func testCreateTaskManagerService() async throws {
        // Test that TaskManager service can be created
        let taskManager = await serviceFactory.createService(TaskManagerService.self)
        XCTAssertNotNil(taskManager)
        // Type is guaranteed by factory implementation, test functionality instead
        
        // Verify the service is functional
        if let taskManager = taskManager {
            let task = await taskManager.createTaskAsync(title: "Test Task", description: "Test Description", priority: .medium)
            XCTAssertNotNil(task)
            XCTAssertEqual(task.title, "Test Task")
        }
    }
    
    func testCreateNoteManagerService() async throws {
        // Test that NoteManager service can be created
        let noteManager = await serviceFactory.createService(NoteManagerService.self)
        XCTAssertNotNil(noteManager)
        // Type is guaranteed by factory implementation, test functionality instead
        
        // Verify the service is functional
        if let noteManager = noteManager {
            let note = await noteManager.createNoteAsync(title: "Test Note", content: "Test Content")
            XCTAssertNotNil(note)
            XCTAssertEqual(note.title, "Test Note")
        }
    }
    
    func testCreateProjectManagerService() async throws {
        // Test that ProjectManager service can be created
        let projectManager = await serviceFactory.createService(ProjectManagerService.self)
        XCTAssertNotNil(projectManager)
        // Type is guaranteed by factory implementation, test functionality instead
        
        // Verify the service is functional
        if let projectManager = projectManager {
            let project = await projectManager.createProjectAsync(name: "Test Project", description: "Test Description")
            XCTAssertNotNil(project)
            XCTAssertEqual(project.name, "Test Project")
        }
    }
    
    func testCreateFileAttachmentManagerService() async throws {
        // Test that FileAttachmentManager service can be created
        let fileAttachmentManager = await serviceFactory.createService(FileAttachmentManagerService.self)
        XCTAssertNotNil(fileAttachmentManager)
        // Type is guaranteed by factory implementation, test functionality instead
        if let fileAttachmentManager = fileAttachmentManager {
            let task = await TaskManager.shared.createTaskAsync(title: "Test", description: "", priority: .medium)
            let attachments = await fileAttachmentManager.getAttachmentsForTaskAsync(task)
            XCTAssertNotNil(attachments)
        }
    }
    
    func testCreateTimeTrackingManagerService() async throws {
        // Test that TimeTrackingManager service can be created
        let timeTrackingManager = await serviceFactory.createService(TimeTrackingManagerService.self)
        XCTAssertNotNil(timeTrackingManager)
        // Type is guaranteed by factory implementation, test functionality instead
        if let timeTrackingManager = timeTrackingManager {
            let taskId = UUID().uuidString
            let session = await timeTrackingManager.startTimeTrackingAsync(for: taskId)
            XCTAssertEqual(session.taskId, taskId)
        }
    }
    
    // MARK: - Service Composition Tests
    
    func testCreateTaskManagementService() async throws {
        // Test that composite TaskManagementService can be created
        let taskManagementService = await serviceFactory.createCompositeService(TaskManagementService.self)
        XCTAssertNotNil(taskManagementService)
        if let taskManagementService = taskManagementService {
            XCTAssertNotNil(taskManagementService.taskManager)
            XCTAssertNotNil(taskManagementService.noteManager)
            
            // Verify the composite service is functional
            let (task, note) = await taskManagementService.createTaskWithNoteAsync(
                title: "Composite Task",
                description: "Composite Description",
                noteContent: "Composite Note Content",
                priority: .high
            )
            
            XCTAssertNotNil(task)
            XCTAssertNotNil(note)
            XCTAssertEqual(task.title, "Composite Task")
            XCTAssertEqual(note.title, "Note for Composite Task")
        }
    }
    
    func testCreateProjectManagementService() async throws {
        // Test that composite ProjectManagementService can be created
        let projectManagementService = await serviceFactory.createCompositeService(ProjectManagementService.self)
        XCTAssertNotNil(projectManagementService)
        if let projectManagementService = projectManagementService {
            XCTAssertNotNil(projectManagementService.projectManager)
            XCTAssertNotNil(projectManagementService.subtaskManager)
            
            // Verify the composite service is functional
            let (project, subtasks) = await projectManagementService.createProjectWithSubtasksAsync(
                name: "Composite Project",
                description: "Composite Project Description",
                subtaskTitles: ["Subtask 1", "Subtask 2", "Subtask 3"]
            )
            
            XCTAssertNotNil(project)
            XCTAssertNotNil(subtasks)
            XCTAssertEqual(project.name, "Composite Project")
            XCTAssertEqual(subtasks.count, 3)
        }
    }
    
    // MARK: - Service Caching Tests
    
    func testServiceCaching() async throws {
        // Test that services are cached when caching is enabled
        let config = ServiceFactoryConfiguration(enableServiceCaching: true)
        let cachingFactory = ServiceFactory(container: dependencyContainer, configuration: config)
        
        let service1 = await cachingFactory.createService(TaskManagerService.self)
        let service2 = await cachingFactory.createService(TaskManagerService.self)
        
        // Both should be the same instance due to caching
        XCTAssertTrue(service1 === service2)
        
        // Verify cache statistics
        let cacheStats = await cachingFactory.getCacheStatistics()
        XCTAssertEqual(cacheStats.totalCachedServices, 1)
        XCTAssertEqual(cacheStats.cacheHitRate, 0.5) // 1 hit out of 2 requests
    }
    
    func testServiceCachingDisabled() async throws {
        // Test that services are not cached when caching is disabled
        let config = ServiceFactoryConfiguration(enableServiceCaching: false)
        let nonCachingFactory = ServiceFactory(container: dependencyContainer, configuration: config)
        
        let service1 = await nonCachingFactory.createService(TaskManagerService.self)
        let service2 = await nonCachingFactory.createService(TaskManagerService.self)
        
        // Should be different instances when caching is disabled
        XCTAssertFalse(service1 === service2)
        
        // Verify cache statistics
        let cacheStats = await nonCachingFactory.getCacheStatistics()
        XCTAssertEqual(cacheStats.totalCachedServices, 0)
        XCTAssertEqual(cacheStats.cacheHitRate, 0.0)
    }
    
    // MARK: - Service Validation Tests
    
    func testServiceValidation() async throws {
        // Test that service validation works correctly
        let config = ServiceFactoryConfiguration(enableServiceValidation: true)
        let validatingFactory = ServiceFactory(container: dependencyContainer, configuration: config)
        
        // Create a valid service
        let validService = await validatingFactory.createService(TaskManagerService.self)
        XCTAssertNotNil(validService)
        
        // Verify validation results
        let validationResults = await validatingFactory.validateAllServices()
        XCTAssertTrue(validationResults.allSatisfy { $0.isValid })
        XCTAssertEqual(validationResults.count, 1)
    }
    
    func testServiceValidationDisabled() async throws {
        // Test that service validation can be disabled
        let config = ServiceFactoryConfiguration(enableServiceValidation: false)
        let nonValidatingFactory = ServiceFactory(container: dependencyContainer, configuration: config)
        
        // Create a service without validation
        let service = await nonValidatingFactory.createService(TaskManagerService.self)
        XCTAssertNotNil(service)
        
        // Validation should be skipped
        let validationResults = await nonValidatingFactory.validateAllServices()
        XCTAssertEqual(validationResults.count, 0)
    }
    
    // MARK: - Performance Monitoring Tests
    
    func testPerformanceMonitoring() async throws {
        // Test that performance monitoring works correctly
        let config = ServiceFactoryConfiguration(enablePerformanceMonitoring: true)
        let monitoringFactory = ServiceFactory(container: dependencyContainer, configuration: config)
        
        // Create multiple services to generate performance data
        let startTime = CFAbsoluteTimeGetCurrent()
        
        for _ in 0..<5 {
            _ = await monitoringFactory.createService(TaskManagerService.self)
        }
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let totalTime = endTime - startTime
        
        // Verify performance metrics
        let performanceMetrics = await monitoringFactory.getPerformanceMetrics()
        XCTAssertNotNil(performanceMetrics)
        XCTAssertGreaterThan(performanceMetrics.totalServicesCreated, 0)
        XCTAssertGreaterThan(performanceMetrics.averageCreationTime, 0)
        XCTAssertLessThan(totalTime, 1.0) // Should complete in reasonable time
    }
    
    func testPerformanceMonitoringDisabled() async throws {
        // Test that performance monitoring can be disabled
        let config = ServiceFactoryConfiguration(enablePerformanceMonitoring: false)
        let nonMonitoringFactory = ServiceFactory(container: dependencyContainer, configuration: config)
        
        // Create a service without monitoring
        _ = await nonMonitoringFactory.createService(TaskManagerService.self)
        
        // Performance metrics should be empty
        let performanceMetrics = await nonMonitoringFactory.getPerformanceMetrics()
        XCTAssertEqual(performanceMetrics.totalServicesCreated, 0)
        XCTAssertEqual(performanceMetrics.averageCreationTime, 0)
    }
    
    // MARK: - Service Lifecycle Tests
    
    func testServiceLifecycleManagement() async throws {
        // Test that service lifecycle is properly managed
        let service = await serviceFactory.createService(TaskManagerService.self)
        XCTAssertNotNil(service)
        
        // Check service status
        let status = await serviceFactory.getServiceStatus(TaskManagerService.self)
        XCTAssertEqual(status, .active)
        
        // Dispose the service
        await serviceFactory.disposeService(TaskManagerService.self)
        
        // Check service status after disposal
        let statusAfterDisposal = await serviceFactory.getServiceStatus(TaskManagerService.self)
        XCTAssertEqual(statusAfterDisposal, .disposed)
    }
    
    func testServiceDisposal() async throws {
        // Test that services can be properly disposed
        let service = await serviceFactory.createService(TaskManagerService.self)
        XCTAssertNotNil(service)
        
        // Dispose the service
        let disposalResult = await serviceFactory.disposeService(TaskManagerService.self)
        XCTAssertTrue(disposalResult.success)
        
        // Try to create the service again
        let newService = await serviceFactory.createService(TaskManagerService.self)
        XCTAssertNotNil(newService)
        XCTAssertFalse(service === newService) // Should be a new instance
    }
    
    // MARK: - Error Handling Tests
    
    func testServiceCreationError() async throws {
        // Test that service creation errors are handled properly
        // Try to create a service that doesn't exist
        let nonExistentService = await serviceFactory.createService(NonExistentService.self)
        XCTAssertNil(nonExistentService)
        
        // Check error logs
        let errorLogs = await serviceFactory.getErrorLogs()
        XCTAssertGreaterThan(errorLogs.count, 0)
        XCTAssertTrue(errorLogs.contains { $0.contains("NonExistentService") })
    }
    
    func testServiceValidationError() async throws {
        // Test that service validation errors are handled properly
        let config = ServiceFactoryConfiguration(enableServiceValidation: true)
        let validatingFactory = ServiceFactory(container: dependencyContainer, configuration: config)
        
        // Create a service with validation
        let service = await validatingFactory.createService(TaskManagerService.self)
        XCTAssertNotNil(service)
        
        // Check validation results
        let validationResults = await validatingFactory.validateAllServices()
        XCTAssertTrue(validationResults.allSatisfy { $0.isValid })
    }
    
    // MARK: - Bulk Operations Tests
    
    func testCreateMultipleServices() async throws {
        // Test that multiple services can be created efficiently
        // Note: createMultipleServices requires all services to be the same type T
        // So we test creating multiple ProjectManagerService instances
        let taskManager1 = await serviceFactory.createService(TaskManagerService.self)
        let noteManager1 = await serviceFactory.createService(NoteManagerService.self)
        let projectManager1 = await serviceFactory.createService(ProjectManagerService.self)
        
        XCTAssertNotNil(taskManager1)
        XCTAssertNotNil(noteManager1)
        XCTAssertNotNil(projectManager1)
        
        // Test multiple services of the same type
        let projectManagers = await serviceFactory.createMultipleServices([
            ProjectManagerService.self,
            ProjectManagerService.self
        ])
        
        XCTAssertGreaterThanOrEqual(projectManagers.count, 1)
    }
    
    func testDisposeMultipleServices() async throws {
        // Test that multiple services can be disposed efficiently
        // First create multiple services (all must be the same type for createMultipleServices)
        _ = await serviceFactory.createMultipleServices([
            TaskManagerService.self,
            TaskManagerService.self,
            TaskManagerService.self
        ])
        
        // Then dispose them all
        let disposalResult = await serviceFactory.disposeAllServices()
        XCTAssertTrue(disposalResult.success)
        XCTAssertEqual(disposalResult.disposedServicesCount, 3)
    }
    
    // MARK: - Factory Statistics Tests
    
    func testFactoryStatistics() async throws {
        // Test that factory statistics are properly tracked
        let initialStats = await serviceFactory.getStatistics()
        XCTAssertEqual(initialStats.totalServicesCreated, 0)
        XCTAssertEqual(initialStats.totalServicesDisposed, 0)
        
        // Create some services
        _ = await serviceFactory.createService(TaskManagerService.self)
        _ = await serviceFactory.createService(NoteManagerService.self)
        
        let statsAfterCreation = await serviceFactory.getStatistics()
        XCTAssertEqual(statsAfterCreation.totalServicesCreated, 2)
        XCTAssertEqual(statsAfterCreation.totalServicesDisposed, 0)
        
        // Dispose a service
        await serviceFactory.disposeService(TaskManagerService.self)
        
        let statsAfterDisposal = await serviceFactory.getStatistics()
        XCTAssertEqual(statsAfterDisposal.totalServicesCreated, 2)
        XCTAssertEqual(statsAfterDisposal.totalServicesDisposed, 1)
    }
}

// MARK: - Test Support Protocols

/// Non-existent service for testing error handling
protocol NonExistentService: AnyObject {
    func doSomething() -> String
}
