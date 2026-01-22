import XCTest
@testable import SiriMacApp

@MainActor
final class ServiceLifecycleManagerTests: XCTestCase {
    
    var lifecycleManager: ServiceLifecycleManager!
    
    override func setUp() async throws {
        try await super.setUp()
        lifecycleManager = ServiceLifecycleManager()
    }
    
    override func tearDown() async throws {
        lifecycleManager = nil
        try await super.tearDown()
    }
    
    // MARK: - Initialization Tests
    
    func testServiceLifecycleManagerInitialization() {
        XCTAssertNotNil(lifecycleManager)
        XCTAssertEqual(lifecycleManager.activeServicesCount, 0)
        XCTAssertGreaterThan(lifecycleManager.totalServicesCount, 0) // Default services should be registered
        XCTAssertTrue(lifecycleManager.serviceStatuses.isEmpty)
    }
    
    func testDefaultServicesAreRegistered() {
        // Check that default services are registered
        XCTAssertGreaterThan(lifecycleManager.totalServicesCount, 0)
        
        // Verify specific services are registered
        let taskManagerStatus = lifecycleManager.serviceStatuses["TaskManager"]
        XCTAssertNotNil(taskManagerStatus)
        XCTAssertEqual(taskManagerStatus, .stopped)
    }
    
    // MARK: - Service Registration Tests
    
    func testRegisterService() {
        let initialCount = lifecycleManager.totalServicesCount
        
        lifecycleManager.registerService(TestService.self)
        
        XCTAssertEqual(lifecycleManager.totalServicesCount, initialCount + 1)
        XCTAssertEqual(lifecycleManager.serviceStatuses["TestService"], .stopped)
    }
    
    func testRegisterServiceWithConfiguration() {
        let config = ServiceConfiguration(
            timeout: 60.0,
            retryCount: 5,
            enableLogging: false,
            maxConcurrentOperations: 20,
            enableMetrics: false
        )
        
        lifecycleManager.registerService(TestService.self, configuration: config)
        
        let retrievedConfig = lifecycleManager.getServiceConfiguration(TestService.self)
        XCTAssertNotNil(retrievedConfig)
        XCTAssertEqual(retrievedConfig?.timeout, 60.0)
        XCTAssertEqual(retrievedConfig?.retryCount, 5)
        XCTAssertFalse(retrievedConfig?.enableLogging ?? true)
        XCTAssertEqual(retrievedConfig?.maxConcurrentOperations, 20)
        XCTAssertFalse(retrievedConfig?.enableMetrics ?? true)
    }
    
    func testRegisterServiceWithDependencies() {
        lifecycleManager.registerService(TestService.self, dependencies: ["TaskManager", "NoteManager"])
        
        let dependencies = lifecycleManager.getServiceDependencies(TestService.self)
        XCTAssertEqual(dependencies.count, 2)
        XCTAssertTrue(dependencies.contains("TaskManager"))
        XCTAssertTrue(dependencies.contains("NoteManager"))
    }
    
    // MARK: - Service Start Tests
    
    func testStartService() async throws {
        lifecycleManager.registerService(TestService.self)
        
        let result = await lifecycleManager.startService(TestService.self)
        
        XCTAssertTrue(result.success)
        XCTAssertNil(result.error)
        let status = await lifecycleManager.getServiceStatus(TestService.self)
        XCTAssertEqual(status, .running)
        XCTAssertEqual(lifecycleManager.activeServicesCount, 1)
    }
    
    func testStartServiceAlreadyRunning() async throws {
        lifecycleManager.registerService(TestService.self)
        
        // Start the service first time
        let firstResult = await lifecycleManager.startService(TestService.self)
        XCTAssertTrue(firstResult.success)
        
        // Try to start it again
        let secondResult = await lifecycleManager.startService(TestService.self)
        XCTAssertFalse(secondResult.success)
        XCTAssertEqual(secondResult.error, .serviceAlreadyRegistered)
    }
    
    func testStartServiceWithDependencies() async throws {
        // Register services with dependencies
        lifecycleManager.registerService(TestService.self, dependencies: ["TaskManager"])
        
        // Try to start TestService before TaskManager
        let result = await lifecycleManager.startService(TestService.self)
        XCTAssertFalse(result.success)
        XCTAssertEqual(result.error, .dependencyNotFound)
        
        // Start TaskManager first
        let taskManagerResult = await lifecycleManager.startService(TaskManager.self)
        XCTAssertTrue(taskManagerResult.success)
        
        // Now start TestService
        let testServiceResult = await lifecycleManager.startService(TestService.self)
        XCTAssertTrue(testServiceResult.success)
    }
    
    // MARK: - Service Stop Tests
    
    func testStopService() async throws {
        lifecycleManager.registerService(TestService.self)
        
        // Start the service
        let startResult = await lifecycleManager.startService(TestService.self)
        XCTAssertTrue(startResult.success)
        
        // Stop the service
        let stopResult = await lifecycleManager.stopService(TestService.self)
        
        XCTAssertTrue(stopResult.success)
        XCTAssertNil(stopResult.error)
        let status = await lifecycleManager.getServiceStatus(TestService.self)
        XCTAssertEqual(status, .stopped)
        XCTAssertEqual(lifecycleManager.activeServicesCount, 0)
    }
    
    func testStopServiceNotRunning() async throws {
        lifecycleManager.registerService(TestService.self)
        
        let result = await lifecycleManager.stopService(TestService.self)
        
        XCTAssertFalse(result.success)
        XCTAssertEqual(result.error, .serviceNotRunning)
    }
    
    func testStopServiceWithDependentServices() async throws {
        // Register services with dependencies
        lifecycleManager.registerService(TestService.self, dependencies: ["TaskManager"])
        
        // Start both services
        let taskManagerResult = await lifecycleManager.startService(TaskManager.self)
        XCTAssertTrue(taskManagerResult.success)
        
        let testServiceResult = await lifecycleManager.startService(TestService.self)
        XCTAssertTrue(testServiceResult.success)
        
        // Try to stop TaskManager while TestService depends on it
        let stopResult = await lifecycleManager.stopService(TaskManager.self)
        XCTAssertFalse(stopResult.success)
        XCTAssertEqual(stopResult.error, .dependencyNotFound)
    }
    
    // MARK: - Service Restart Tests
    
    func testRestartService() async throws {
        lifecycleManager.registerService(TestService.self)
        
        // Start the service
        let startResult = await lifecycleManager.startService(TestService.self)
        XCTAssertTrue(startResult.success)
        
        // Restart the service
        let restartResult = await lifecycleManager.restartService(TestService.self)
        
        XCTAssertTrue(restartResult.success)
        XCTAssertNil(restartResult.error)
        let status = await lifecycleManager.getServiceStatus(TestService.self)
        XCTAssertEqual(status, .running)
        XCTAssertEqual(lifecycleManager.activeServicesCount, 1)
    }
    
    func testRestartServiceNotRunning() async throws {
        lifecycleManager.registerService(TestService.self)
        
        let result = await lifecycleManager.restartService(TestService.self)
        
        XCTAssertTrue(result.success) // Should start the service
        let status = await lifecycleManager.getServiceStatus(TestService.self)
        XCTAssertEqual(status, .running)
    }
    
    // MARK: - Service Status Tests
    
    func testGetServiceStatus() async throws {
        lifecycleManager.registerService(TestService.self)
        
        // Initial status should be stopped
        var status = await lifecycleManager.getServiceStatus(TestService.self)
        XCTAssertEqual(status, .stopped)
        
        // Start the service
        let startResult = await lifecycleManager.startService(TestService.self)
        XCTAssertTrue(startResult.success)
        
        // Status should be running
        status = await lifecycleManager.getServiceStatus(TestService.self)
        XCTAssertEqual(status, .running)
        
        // Stop the service
        let stopResult = await lifecycleManager.stopService(TestService.self)
        XCTAssertTrue(stopResult.success)
        
        // Status should be stopped
        status = await lifecycleManager.getServiceStatus(TestService.self)
        XCTAssertEqual(status, .stopped)
    }
    
    func testGetServiceStatusForUnregisteredService() async throws {
        let status = await lifecycleManager.getServiceStatus(UnregisteredService.self)
        XCTAssertEqual(status, .stopped) // Default status for unregistered services
    }
    
    // MARK: - Service Unregistration Tests
    
    func testUnregisterService() async throws {
        lifecycleManager.registerService(TestService.self)
        let initialCount = lifecycleManager.totalServicesCount
        
        // Start the service
        let startResult = await lifecycleManager.startService(TestService.self)
        XCTAssertTrue(startResult.success)
        
        // Unregister the service
        let unregisterResult = await lifecycleManager.unregisterService(TestService.self)
        
        XCTAssertTrue(unregisterResult.success)
        XCTAssertEqual(lifecycleManager.totalServicesCount, initialCount - 1)
        XCTAssertNil(lifecycleManager.serviceStatuses["TestService"])
        XCTAssertEqual(lifecycleManager.activeServicesCount, 0)
    }
    
    func testUnregisterServiceNotRunning() async throws {
        lifecycleManager.registerService(TestService.self)
        let initialCount = lifecycleManager.totalServicesCount
        
        let result = await lifecycleManager.unregisterService(TestService.self)
        
        XCTAssertTrue(result.success)
        XCTAssertEqual(lifecycleManager.totalServicesCount, initialCount - 1)
    }
    
    // MARK: - Service Metrics Tests
    
    func testGetServiceMetrics() async throws {
        lifecycleManager.registerService(TestService.self)
        
        // Initially, metrics should exist but with default values
        var metrics = lifecycleManager.getServiceMetrics(TestService.self)
        XCTAssertNotNil(metrics)
        XCTAssertEqual(metrics?.startupTime, 0)
        XCTAssertEqual(metrics?.uptime, 0)
        XCTAssertEqual(metrics?.errorCount, 0)
        XCTAssertNil(metrics?.lastStartTime)
        
        // Start the service
        let startResult = await lifecycleManager.startService(TestService.self)
        XCTAssertTrue(startResult.success)
        
        // Metrics should be updated
        metrics = lifecycleManager.getServiceMetrics(TestService.self)
        XCTAssertNotNil(metrics)
        XCTAssertGreaterThan(metrics?.startupTime ?? 0, 0)
        XCTAssertEqual(metrics?.uptime, 0) // Still running
        XCTAssertEqual(metrics?.errorCount, 0)
        XCTAssertNotNil(metrics?.lastStartTime)
        
        // Stop the service
        let stopResult = await lifecycleManager.stopService(TestService.self)
        XCTAssertTrue(stopResult.success)
        
        // Uptime should be updated
        metrics = lifecycleManager.getServiceMetrics(TestService.self)
        XCTAssertNotNil(metrics)
        XCTAssertGreaterThan(metrics?.uptime ?? 0, 0)
    }
    
    func testGetAllServiceMetrics() {
        lifecycleManager.registerService(TestService.self)
        
        let allMetrics = lifecycleManager.getAllServiceMetrics()
        XCTAssertGreaterThan(allMetrics.count, 0)
        XCTAssertNotNil(allMetrics["TestService"])
    }
    
    // MARK: - Service Health Tests
    
    func testServiceHealthStatus() {
        lifecycleManager.registerService(TestService.self)
        
        // Initially should be healthy
        var isHealthy = lifecycleManager.getServiceHealthStatus(TestService.self)
        XCTAssertTrue(isHealthy)
        
        // Set to unhealthy
        lifecycleManager.setServiceHealthStatus(TestService.self, isHealthy: false)
        isHealthy = lifecycleManager.getServiceHealthStatus(TestService.self)
        XCTAssertFalse(isHealthy)
        
        // Set back to healthy
        lifecycleManager.setServiceHealthStatus(TestService.self, isHealthy: true)
        isHealthy = lifecycleManager.getServiceHealthStatus(TestService.self)
        XCTAssertTrue(isHealthy)
    }
    
    // MARK: - Service Configuration Tests
    
    func testUpdateServiceConfiguration() {
        lifecycleManager.registerService(TestService.self)
        
        let newConfig = ServiceConfiguration(
            timeout: 120.0,
            retryCount: 10,
            enableLogging: false,
            maxConcurrentOperations: 50,
            enableMetrics: false
        )
        
        lifecycleManager.updateServiceConfiguration(TestService.self, configuration: newConfig)
        
        let retrievedConfig = lifecycleManager.getServiceConfiguration(TestService.self)
        XCTAssertNotNil(retrievedConfig)
        XCTAssertEqual(retrievedConfig?.timeout, 120.0)
        XCTAssertEqual(retrievedConfig?.retryCount, 10)
        XCTAssertFalse(retrievedConfig?.enableLogging ?? true)
        XCTAssertEqual(retrievedConfig?.maxConcurrentOperations, 50)
        XCTAssertFalse(retrievedConfig?.enableMetrics ?? true)
    }
    
    // MARK: - Lifecycle Event Handler Tests
    
    func testAddLifecycleEventHandler() {
        lifecycleManager.registerService(TestService.self)
        
        let handler = MockLifecycleEventHandler()
        lifecycleManager.addLifecycleEventHandler(TestService.self, handler: handler)
        
        // The handler should be added (we can't directly test the internal state,
        // but we can verify it doesn't crash)
        XCTAssertNotNil(handler)
    }
    
    func testRemoveLifecycleEventHandler() {
        lifecycleManager.registerService(TestService.self)
        
        let handler = MockLifecycleEventHandler()
        lifecycleManager.addLifecycleEventHandler(TestService.self, handler: handler)
        lifecycleManager.removeLifecycleEventHandler(TestService.self, handler: handler)
        
        // The handler should be removed (we can't directly test the internal state,
        // but we can verify it doesn't crash)
        XCTAssertNotNil(handler)
    }
    
    // MARK: - Error Handling Tests
    
    func testServiceErrorHandling() async throws {
        lifecycleManager.registerService(TestService.self)
        
        // Start the service
        let startResult = await lifecycleManager.startService(TestService.self)
        XCTAssertTrue(startResult.success)
        
        // Set service to unhealthy to simulate an error
        lifecycleManager.setServiceHealthStatus(TestService.self, isHealthy: false)
        
        // Get metrics to see error count
        let metrics = lifecycleManager.getServiceMetrics(TestService.self)
        XCTAssertNotNil(metrics)
        XCTAssertGreaterThan(metrics?.errorCount ?? 0, 0)
    }
    
    // MARK: - Performance Tests
    
    func testServiceStartupPerformance() async throws {
        lifecycleManager.registerService(TestService.self)
        
        let startTime = Date()
        let result = await lifecycleManager.startService(TestService.self)
        let endTime = Date()
        
        XCTAssertTrue(result.success)
        
        let startupTime = endTime.timeIntervalSince(startTime)
        XCTAssertGreaterThan(startupTime, 0.05) // Should take at least 0.05 seconds due to simulated startup
        XCTAssertLessThan(startupTime, 0.5) // Should not take more than 0.5 seconds
    }
    
    func testMultipleServiceOperations() async throws {
        lifecycleManager.registerService(TestService.self)
        lifecycleManager.registerService(AnotherTestService.self)
        
        // Start both services concurrently
        async let start1 = lifecycleManager.startService(TestService.self)
        async let start2 = lifecycleManager.startService(AnotherTestService.self)
        
        let results = await (start1, start2)
        
        XCTAssertTrue(results.0.success)
        XCTAssertTrue(results.1.success)
        XCTAssertEqual(lifecycleManager.activeServicesCount, 2)
    }
    
    // MARK: - Integration Tests
    
    func testServiceLifecycleIntegration() async throws {
        lifecycleManager.registerService(TestService.self)
        
        // Complete lifecycle: register -> start -> stop -> unregister
        var status = await lifecycleManager.getServiceStatus(TestService.self)
        XCTAssertEqual(status, .stopped)
        
        let startResult = await lifecycleManager.startService(TestService.self)
        XCTAssertTrue(startResult.success)
        status = await lifecycleManager.getServiceStatus(TestService.self)
        XCTAssertEqual(status, .running)
        XCTAssertEqual(lifecycleManager.activeServicesCount, 1)
        
        let stopResult = await lifecycleManager.stopService(TestService.self)
        XCTAssertTrue(stopResult.success)
        status = await lifecycleManager.getServiceStatus(TestService.self)
        XCTAssertEqual(status, .stopped)
        XCTAssertEqual(lifecycleManager.activeServicesCount, 0)
        
        let unregisterResult = await lifecycleManager.unregisterService(TestService.self)
        XCTAssertTrue(unregisterResult.success)
        XCTAssertNil(lifecycleManager.serviceStatuses["TestService"])
    }
}

// MARK: - Test Service Classes

private class TestService {
    // Test service class
}

private class AnotherTestService {
    // Another test service class
}

private class UnregisteredService {
    // Service that's not registered with the lifecycle manager
}

// MARK: - Mock Lifecycle Event Handler

private class MockLifecycleEventHandler: ServiceLifecycleEventHandler {
    let id = UUID()
    var handledEvents: [(ServiceLifecycleEvent, String)] = []
    
    func handle(event: ServiceLifecycleEvent, for serviceKey: String) async {
        handledEvents.append((event, serviceKey))
    }
}
