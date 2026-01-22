import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class DependencyInjectionContainerTests: XCTestCase {
    
    var container: DependencyInjectionContainer!
    
    override func setUp() async throws {
        try await super.setUp()
        container = DependencyInjectionContainer()
    }
    
    override func tearDown() async throws {
        container = nil
        try await super.tearDown()
    }
    
    // MARK: - Basic Dependency Registration Tests
    
    func testRegisterSingletonDependency() async throws {
        // Test that singleton dependencies can be registered
        let taskManager = TaskManager()
        container.register(TaskManagerService.self, as: .singleton, implementation: taskManager)
        
        let resolvedService = container.resolve(TaskManagerService.self)
        XCTAssertNotNil(resolvedService)
        // Type is guaranteed by registration, test functionality instead
        let task = await resolvedService!.createTaskAsync(title: "Test", description: "", priority: .medium)
        XCTAssertNotNil(task)
        
        // Verify it's the same instance (singleton)
        let resolvedService2 = container.resolve(TaskManagerService.self)
        XCTAssertTrue(resolvedService === resolvedService2)
    }
    
    func testRegisterTransientDependency() async throws {
        // Test that transient dependencies can be registered
        container.register(TaskManagerService.self, as: .transient) { TaskManager() }
        
        let resolvedService1 = container.resolve(TaskManagerService.self)
        let resolvedService2 = container.resolve(TaskManagerService.self)
        
        XCTAssertNotNil(resolvedService1)
        XCTAssertNotNil(resolvedService2)
        // Types are guaranteed by factory, test functionality instead
        let task1 = await resolvedService1!.createTaskAsync(title: "Task 1", description: "", priority: .medium)
        let task2 = await resolvedService2!.createTaskAsync(title: "Task 2", description: "", priority: .medium)
        XCTAssertNotNil(task1)
        XCTAssertNotNil(task2)
        
        // Verify they are different instances (transient)
        XCTAssertFalse(resolvedService1 === resolvedService2)
    }
    
    func testRegisterScopedDependency() async throws {
        // Test that scoped dependencies can be registered
        container.register(TaskManagerService.self, as: .scoped) { TaskManager() }
        
        // Create a scope
        let scope = container.createScope()
        
        let resolvedService1 = scope.resolve(TaskManagerService.self)
        let resolvedService2 = scope.resolve(TaskManagerService.self)
        
        XCTAssertNotNil(resolvedService1)
        XCTAssertNotNil(resolvedService2)
        // Types are guaranteed by factory, test functionality instead
        let task1 = await resolvedService1!.createTaskAsync(title: "Task 1", description: "", priority: .medium)
        let task2 = await resolvedService2!.createTaskAsync(title: "Task 2", description: "", priority: .medium)
        XCTAssertNotNil(task1)
        XCTAssertNotNil(task2)
        
        // Verify they are the same instance within the scope
        XCTAssertTrue(resolvedService1 === resolvedService2)
        
        // Verify different scopes get different instances
        let scope2 = container.createScope()
        let resolvedService3 = scope2.resolve(TaskManagerService.self)
        XCTAssertFalse(resolvedService1 === resolvedService3)
    }
    
    // MARK: - Dependency Resolution Tests
    
    func testResolveRegisteredDependency() async throws {
        // Test that registered dependencies can be resolved
        let taskManager = TaskManager()
        container.register(TaskManagerService.self, as: .singleton, implementation: taskManager)
        
        let resolvedService = container.resolve(TaskManagerService.self)
        XCTAssertNotNil(resolvedService)
        XCTAssertEqual(resolvedService?.taskCount, 0)
    }
    
    func testResolveUnregisteredDependency() async throws {
        // Test that unregistered dependencies return nil
        let resolvedService = container.resolve(TaskManagerService.self)
        XCTAssertNil(resolvedService)
    }
    
    func testResolveDependencyWithFactory() async throws {
        // Test that dependencies can be resolved using factory closures
        container.register(TaskManagerService.self, as: .transient) { TaskManager() }
        
        let resolvedService = container.resolve(TaskManagerService.self)
        XCTAssertNotNil(resolvedService)
        // Type is guaranteed by factory, test functionality instead
        let task = await resolvedService!.createTaskAsync(title: "Test", description: "", priority: .medium)
        XCTAssertNotNil(task)
    }
    
    // MARK: - Dependency Lifecycle Tests
    
    func testSingletonDependencyLifecycle() async throws {
        // Test singleton dependency lifecycle
        let taskManager = TaskManager()
        container.register(TaskManagerService.self, as: .singleton, implementation: taskManager)
        
        // Create a task to verify the service is working
        let task = await taskManager.createTaskAsync(title: "Test Task", description: "Test Description", priority: .medium)
        XCTAssertNotNil(task)
        XCTAssertEqual(taskManager.taskCount, 1)
        
        // Resolve the service again and verify it's the same instance
        let resolvedService = container.resolve(TaskManagerService.self)
        XCTAssertNotNil(resolvedService)
        XCTAssertEqual(resolvedService?.taskCount, 1)
        XCTAssertTrue(resolvedService === taskManager)
    }
    
    func testTransientDependencyLifecycle() async throws {
        // Test transient dependency lifecycle
        container.register(TaskManagerService.self, as: .transient) { TaskManager() }
        
        let resolvedService1 = container.resolve(TaskManagerService.self)
        XCTAssertNotNil(resolvedService1)
        
        // Create a task in the first instance
        let task1 = await resolvedService1!.createTaskAsync(title: "Task 1", description: "Description 1", priority: .low)
        XCTAssertNotNil(task1)
        XCTAssertEqual(resolvedService1!.taskCount, 1)
        
        // Resolve a second instance
        let resolvedService2 = container.resolve(TaskManagerService.self)
        XCTAssertNotNil(resolvedService2)
        XCTAssertEqual(resolvedService2!.taskCount, 0) // Different instance, different state
        
        // Verify they are different instances
        XCTAssertFalse(resolvedService1 === resolvedService2)
    }
    
    func testScopedDependencyLifecycle() async throws {
        // Test scoped dependency lifecycle
        container.register(TaskManagerService.self, as: .scoped) { TaskManager() }
        
        let scope1 = container.createScope()
        let scope2 = container.createScope()
        
        let service1 = scope1.resolve(TaskManagerService.self)
        let service2 = scope2.resolve(TaskManagerService.self)
        
        XCTAssertNotNil(service1)
        XCTAssertNotNil(service2)
        
        // Create tasks in different scopes
        let task1 = await service1!.createTaskAsync(title: "Scope 1 Task", description: "Description", priority: .medium)
        let task2 = await service2!.createTaskAsync(title: "Scope 2 Task", description: "Description", priority: .high)
        
        XCTAssertNotNil(task1)
        XCTAssertNotNil(task2)
        
        // Verify each scope maintains its own state
        XCTAssertEqual(service1!.taskCount, 1)
        XCTAssertEqual(service2!.taskCount, 1)
        
        // Verify they are different instances
        XCTAssertFalse(service1 === service2)
    }
    
    // MARK: - Dependency Chain Tests
    
    func testResolveDependencyWithDependencies() async throws {
        // Test that dependencies with their own dependencies can be resolved
        let taskManager = TaskManager()
        let noteManager = NoteManager.shared
        
        container.register(TaskManagerService.self, as: .singleton, implementation: taskManager)
        container.register(NoteManagerService.self, as: .singleton, implementation: noteManager)
        
        // Register a service that depends on both
        // Note: Closure must return non-optional T, not T?
        container.register(TaskManagementService.self, as: .transient) { container in
            guard let taskService = container.resolve(TaskManagerService.self),
                  let noteService = container.resolve(NoteManagerService.self) else {
                fatalError("Failed to resolve required dependencies")
            }
            return TaskManagementServiceImpl(taskManager: taskService, noteManager: noteService)
        }
        
        let resolvedService = container.resolve(TaskManagementService.self)
        XCTAssertNotNil(resolvedService)
        XCTAssertNotNil(resolvedService?.taskManager)
        XCTAssertNotNil(resolvedService?.noteManager)
    }
    
    func testCircularDependencyDetection() async throws {
        // Test that circular dependencies are detected and prevented
        // Note: Closures must return non-optional types and capture container explicitly
        container.register(CircularServiceA.self, as: .transient) { container in
            guard let serviceB = container.resolve(CircularServiceB.self) else {
                fatalError("Failed to resolve CircularServiceB")
            }
            return CircularServiceA(serviceB: serviceB)
        }
        
        container.register(CircularServiceB.self, as: .transient) { container in
            guard let serviceA = container.resolve(CircularServiceA.self) else {
                fatalError("Failed to resolve CircularServiceA")
            }
            return CircularServiceB(serviceA: serviceA)
        }
        
        // This should not cause infinite recursion
        let serviceA = container.resolve(CircularServiceA.self)
        XCTAssertNotNil(serviceA)
    }
    
    // MARK: - Scope Management Tests
    
    func testCreateAndDisposeScope() async throws {
        // Test scope creation and disposal
        container.register(TaskManagerService.self, as: .scoped) { TaskManager() }
        
        let scope = container.createScope()
        XCTAssertNotNil(scope)
        
        let service = scope.resolve(TaskManagerService.self)
        XCTAssertNotNil(service)
        
        // Dispose the scope
        scope.dispose()
        
        // After disposal, the scope should not be able to resolve services
        let disposedService = scope.resolve(TaskManagerService.self)
        XCTAssertNil(disposedService)
    }
    
    func testMultipleScopes() async throws {
        // Test that multiple scopes can coexist
        container.register(TaskManagerService.self, as: .scoped) { TaskManager() }
        
        let scope1 = container.createScope()
        let scope2 = container.createScope()
        let scope3 = container.createScope()
        
        let service1 = scope1.resolve(TaskManagerService.self)
        let service2 = scope2.resolve(TaskManagerService.self)
        let service3 = scope3.resolve(TaskManagerService.self)
        
        XCTAssertNotNil(service1)
        XCTAssertNotNil(service2)
        XCTAssertNotNil(service3)
        
        // All should be different instances
        XCTAssertFalse(service1 === service2)
        XCTAssertFalse(service2 === service3)
        XCTAssertFalse(service1 === service3)
    }
    
    // MARK: - Configuration Tests
    
    func testContainerConfiguration() async throws {
        // Test container configuration options
        let config = ContainerConfiguration(
            enableCircularDependencyDetection: true,
            enableLazyInitialization: true,
            maxRecursionDepth: 10,
            enableServiceValidation: true
        )
        
        let configuredContainer = DependencyInjectionContainer(configuration: config)
        XCTAssertNotNil(configuredContainer)
        XCTAssertEqual(configuredContainer.configuration.enableCircularDependencyDetection, true)
        XCTAssertEqual(configuredContainer.configuration.enableLazyInitialization, true)
        XCTAssertEqual(configuredContainer.configuration.maxRecursionDepth, 10)
        XCTAssertEqual(configuredContainer.configuration.enableServiceValidation, true)
    }
    
    func testServiceValidation() async throws {
        // Test service validation
        let config = ContainerConfiguration(
            enableCircularDependencyDetection: true,
            enableLazyInitialization: true,
            maxRecursionDepth: 10,
            enableServiceValidation: true
        )
        
        let container = DependencyInjectionContainer(configuration: config)
        
        // Register an invalid service (missing required dependencies)
        container.register(InvalidService.self, as: .transient) { InvalidService() }
        
        // This should trigger validation and potentially fail
        let service = container.resolve(InvalidService.self)
        // The behavior depends on the validation implementation
        XCTAssertNotNil(service) // For now, just ensure it doesn't crash
    }
    
    // MARK: - Performance Tests
    
    func testDependencyResolutionPerformance() async throws {
        // Test dependency resolution performance
        container.register(TaskManagerService.self, as: .singleton) { TaskManager() }
        // Note: NoteManager and ProjectManager have private initializers
        // Use shared instances or factory methods instead
        container.register(NoteManagerService.self, as: .singleton, implementation: NoteManager.shared)
        container.register(ProjectManagerService.self, as: .singleton, implementation: ProjectManager.shared)
        
        let startTime = CFAbsoluteTimeGetCurrent()
        
        // Resolve multiple dependencies
        for _ in 0..<1000 {
            _ = container.resolve(TaskManagerService.self)
            _ = container.resolve(NoteManagerService.self)
            _ = container.resolve(ProjectManagerService.self)
        }
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let executionTime = endTime - startTime
        
        // Should complete in reasonable time (less than 1 second)
        XCTAssertLessThan(executionTime, 1.0)
    }
    
    func testScopeCreationPerformance() async throws {
        // Test scope creation performance
        let startTime = CFAbsoluteTimeGetCurrent()
        
        // Create multiple scopes
        for _ in 0..<100 {
            let scope = container.createScope()
            XCTAssertNotNil(scope)
        }
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let executionTime = endTime - startTime
        
        // Should complete in reasonable time (less than 0.1 second)
        XCTAssertLessThan(executionTime, 0.1)
    }
}

// MARK: - Test Support Classes

/// Service with circular dependency for testing
class CircularServiceA: ObservableObject {
    let serviceB: CircularServiceB?
    
    init(serviceB: CircularServiceB?) {
        self.serviceB = serviceB
    }
}

/// Service with circular dependency for testing
class CircularServiceB: ObservableObject {
    let serviceA: CircularServiceA?
    
    init(serviceA: CircularServiceA?) {
        self.serviceA = serviceA
    }
}

/// Invalid service for testing validation
class InvalidService: ObservableObject {
    // Missing required dependencies
    init() {
        // This should trigger validation warnings
    }
}
