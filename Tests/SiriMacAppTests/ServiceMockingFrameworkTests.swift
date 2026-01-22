import XCTest
@testable import SiriMacApp

// MARK: - Test Error Types

private enum ServiceMockingTestError: Error, Equatable {
    case testError
}

@MainActor
final class ServiceMockingFrameworkTests: XCTestCase {
    
    var mockingFramework: ServiceMockingFramework!
    
    override func setUp() async throws {
        try await super.setUp()
        mockingFramework = ServiceMockingFramework()
    }
    
    override func tearDown() async throws {
        mockingFramework = nil
        try await super.tearDown()
    }
    
    // MARK: - Initialization Tests
    
    func testServiceMockingFrameworkInitialization() {
        XCTAssertNotNil(mockingFramework)
        XCTAssertEqual(mockingFramework.activeMockServicesCount, 0)
        XCTAssertGreaterThan(mockingFramework.totalMockServicesCount, 0) // Default services should be registered
        XCTAssertFalse(mockingFramework.mockServiceStatuses.isEmpty)
    }
    
    func testDefaultMockServicesAreRegistered() {
        // Check that default mock services are registered
        XCTAssertGreaterThan(mockingFramework.totalMockServicesCount, 0)
        
        // Verify specific services are registered
        let taskManagerStatus = mockingFramework.mockServiceStatuses["TaskManager"]
        XCTAssertNotNil(taskManagerStatus)
        XCTAssertEqual(taskManagerStatus, .registered)
        
        let noteManagerStatus = mockingFramework.mockServiceStatuses["NoteManager"]
        XCTAssertNotNil(noteManagerStatus)
        XCTAssertEqual(noteManagerStatus, .registered)
        
        let projectManagerStatus = mockingFramework.mockServiceStatuses["ProjectManager"]
        XCTAssertNotNil(projectManagerStatus)
        XCTAssertEqual(projectManagerStatus, .registered)
    }
    
    // MARK: - Service Registration Tests
    
    func testRegisterMockService() {
        let initialCount = mockingFramework.totalMockServicesCount
        
        mockingFramework.registerMockService(TestMockService.self)
        
        XCTAssertEqual(mockingFramework.totalMockServicesCount, initialCount + 1)
        XCTAssertEqual(mockingFramework.mockServiceStatuses["TestMockService"], .registered)
    }
    
    func testRegisterMockServiceWithConfiguration() {
        let config = MockServiceConfiguration(
            enableCallLogging: false,
            enablePerformanceSimulation: false,
            enableStateTracking: false,
            defaultResponseDelay: 0.5,
            enableRandomFailures: true,
            failureRate: 0.3
        )
        
        mockingFramework.registerMockService(TestMockService.self, configuration: config)
        
        let retrievedConfig = mockingFramework.getMockServiceConfiguration(TestMockService.self)
        XCTAssertNotNil(retrievedConfig)
        XCTAssertFalse(retrievedConfig?.enableCallLogging ?? true)
        XCTAssertFalse(retrievedConfig?.enablePerformanceSimulation ?? true)
        XCTAssertFalse(retrievedConfig?.enableStateTracking ?? true)
        XCTAssertEqual(retrievedConfig?.defaultResponseDelay, 0.5)
        XCTAssertTrue(retrievedConfig?.enableRandomFailures ?? false)
        XCTAssertEqual(retrievedConfig?.failureRate, 0.3)
    }
    
    func testUnregisterMockService() {
        mockingFramework.registerMockService(TestMockService.self)
        let initialCount = mockingFramework.totalMockServicesCount
        
        mockingFramework.unregisterMockService(TestMockService.self)
        
        XCTAssertEqual(mockingFramework.totalMockServicesCount, initialCount - 1)
        XCTAssertNil(mockingFramework.mockServiceStatuses["TestMockService"])
    }
    
    // MARK: - Service Activation Tests
    
    func testActivateMockService() {
        mockingFramework.registerMockService(TestMockService.self)
        
        mockingFramework.activateMockService(TestMockService.self)
        
        XCTAssertEqual(mockingFramework.mockServiceStatuses["TestMockService"], .active)
        XCTAssertEqual(mockingFramework.activeMockServicesCount, 1)
    }
    
    func testDeactivateMockService() {
        mockingFramework.registerMockService(TestMockService.self)
        mockingFramework.activateMockService(TestMockService.self)
        
        mockingFramework.deactivateMockService(TestMockService.self)
        
        XCTAssertEqual(mockingFramework.mockServiceStatuses["TestMockService"], .registered)
        XCTAssertEqual(mockingFramework.activeMockServicesCount, 0)
    }
    
    func testActivateNonExistentService() {
        let initialActiveCount = mockingFramework.activeMockServicesCount
        
        mockingFramework.activateMockService(NonExistentService.self)
        
        XCTAssertEqual(mockingFramework.activeMockServicesCount, initialActiveCount)
    }
    
    func testDeactivateNonActiveService() {
        mockingFramework.registerMockService(TestMockService.self)
        let initialActiveCount = mockingFramework.activeMockServicesCount
        
        mockingFramework.deactivateMockService(TestMockService.self)
        
        XCTAssertEqual(mockingFramework.activeMockServicesCount, initialActiveCount)
    }
    
    // MARK: - Configuration Management Tests
    
    func testUpdateMockServiceConfiguration() {
        mockingFramework.registerMockService(TestMockService.self)
        
        let newConfig = MockServiceConfiguration(
            enableCallLogging: false,
            enablePerformanceSimulation: true,
            enableStateTracking: false,
            defaultResponseDelay: 1.0,
            enableRandomFailures: true,
            failureRate: 0.5
        )
        
        mockingFramework.updateMockServiceConfiguration(TestMockService.self, configuration: newConfig)
        
        let retrievedConfig = mockingFramework.getMockServiceConfiguration(TestMockService.self)
        XCTAssertNotNil(retrievedConfig)
        XCTAssertFalse(retrievedConfig?.enableCallLogging ?? true)
        XCTAssertTrue(retrievedConfig?.enablePerformanceSimulation ?? false)
        XCTAssertFalse(retrievedConfig?.enableStateTracking ?? true)
        XCTAssertEqual(retrievedConfig?.defaultResponseDelay, 1.0)
        XCTAssertTrue(retrievedConfig?.enableRandomFailures ?? false)
        XCTAssertEqual(retrievedConfig?.failureRate, 0.5)
    }
    
    func testGetConfigurationForUnregisteredService() {
        let config = mockingFramework.getMockServiceConfiguration(UnregisteredService.self)
        XCTAssertNil(config)
    }
    
    // MARK: - Behavior Management Tests
    
    func testUpdateMockServiceBehavior() {
        mockingFramework.registerMockService(TestMockService.self)
        
        let behavior = MockServiceBehavior(
            shouldFail: true,
            failureError: ServiceMockingTestError.testError,
            responseDelay: 0.5,
            shouldThrow: false,
            throwError: nil,
            customResponse: "custom response"
        )
        
        mockingFramework.updateMockServiceBehavior(TestMockService.self, behavior: behavior)
        
        let retrievedBehavior = mockingFramework.getMockServiceBehavior(TestMockService.self)
        XCTAssertNotNil(retrievedBehavior)
        XCTAssertTrue(retrievedBehavior?.shouldFail ?? false)
        XCTAssertEqual(retrievedBehavior?.responseDelay, 0.5)
        XCTAssertEqual(retrievedBehavior?.customResponse as? String, "custom response")
    }
    
    func testGetBehaviorForUnregisteredService() {
        let behavior = mockingFramework.getMockServiceBehavior(UnregisteredService.self)
        XCTAssertNil(behavior)
    }
    
    // MARK: - State Management Tests
    
    func testGetMockServiceState() {
        mockingFramework.registerMockService(TestMockService.self)
        
        let state = mockingFramework.getMockServiceState(TestMockService.self)
        XCTAssertNotNil(state)
        XCTAssertEqual(state?.callCount, 0)
        XCTAssertNil(state?.lastCallTime)
        XCTAssertNil(state?.lastCallMethod)
    }
    
    func testResetMockServiceState() {
        mockingFramework.registerMockService(TestMockService.self)
        
        // Update state
        if var state = mockingFramework.getMockServiceState(TestMockService.self) {
            state.callCount = 5
            state.lastCallMethod = "testMethod"
            state.lastCallTime = Date()
        }
        
        // Reset state
        mockingFramework.resetMockServiceState(TestMockService.self)
        
        let resetState = mockingFramework.getMockServiceState(TestMockService.self)
        XCTAssertNotNil(resetState)
        XCTAssertEqual(resetState?.callCount, 0)
        XCTAssertNil(resetState?.lastCallMethod)
        XCTAssertNil(resetState?.lastCallTime)
    }
    
    func testGetStateForUnregisteredService() {
        let state = mockingFramework.getMockServiceState(UnregisteredService.self)
        XCTAssertNil(state)
    }
    
    // MARK: - Call Logging Tests
    
    func testLogMockServiceCall() {
        mockingFramework.registerMockService(TestMockService.self)
        
        let parameters: [String: Any] = ["param1": "value1", "param2": 42]
        let result = "test result"
        let error: Error? = nil
        let duration: TimeInterval = 0.1
        
        mockingFramework.logMockServiceCall(
            TestMockService.self,
            method: "testMethod",
            parameters: parameters,
            result: result,
            error: error,
            duration: duration
        )
        
        let callLogs = mockingFramework.getMockServiceCallLogs(TestMockService.self)
        XCTAssertNotNil(callLogs)
        XCTAssertEqual(callLogs?.count, 1)
        
        let callLog = callLogs?.first
        XCTAssertNotNil(callLog)
        XCTAssertEqual(callLog?.method, "testMethod")
        // Note: Cannot compare [String: Any] dictionaries directly with XCTAssertEqual
        XCTAssertNotNil(callLog?.parameters)
        XCTAssertEqual(callLog?.result as? String, result)
        XCTAssertNil(callLog?.error)
        XCTAssertEqual(callLog?.duration, duration)
    }
    
    func testGetCallLogsForUnregisteredService() {
        let callLogs = mockingFramework.getMockServiceCallLogs(UnregisteredService.self)
        XCTAssertNil(callLogs)
    }
    
    func testClearMockServiceCallLogs() {
        mockingFramework.registerMockService(TestMockService.self)
        
        // Log some calls
        mockingFramework.logMockServiceCall(TestMockService.self, method: "method1")
        mockingFramework.logMockServiceCall(TestMockService.self, method: "method2")
        
        // Verify logs exist
        var callLogs = mockingFramework.getMockServiceCallLogs(TestMockService.self)
        XCTAssertEqual(callLogs?.count, 2)
        
        // Clear logs
        mockingFramework.clearMockServiceCallLogs(TestMockService.self)
        
        // Verify logs are cleared
        callLogs = mockingFramework.getMockServiceCallLogs(TestMockService.self)
        XCTAssertEqual(callLogs?.count, 0)
    }
    
    // MARK: - Performance Simulation Tests
    
    func testGetMockServicePerformanceSimulation() {
        mockingFramework.registerMockService(TestMockService.self)
        
        let simulation = mockingFramework.getMockServicePerformanceSimulation(TestMockService.self)
        XCTAssertNotNil(simulation)
        XCTAssertEqual(simulation?.minResponseTime, 0.0)
        XCTAssertEqual(simulation?.maxResponseTime, 1.0)
        XCTAssertEqual(simulation?.averageResponseTime, 0.5)
    }
    
    func testUpdateMockServicePerformanceSimulation() {
        mockingFramework.registerMockService(TestMockService.self)
        
        var newSimulation = MockServicePerformanceSimulation()
        newSimulation.minResponseTime = 0.1
        newSimulation.maxResponseTime = 2.0
        newSimulation.averageResponseTime = 1.0
        newSimulation.enableThrottling = true
        newSimulation.throttlingDelay = 1.0
        
        mockingFramework.updateMockServicePerformanceSimulation(TestMockService.self, simulation: newSimulation)
        
        let retrievedSimulation = mockingFramework.getMockServicePerformanceSimulation(TestMockService.self)
        XCTAssertNotNil(retrievedSimulation)
        XCTAssertEqual(retrievedSimulation?.minResponseTime, 0.1)
        XCTAssertEqual(retrievedSimulation?.maxResponseTime, 2.0)
        XCTAssertEqual(retrievedSimulation?.averageResponseTime, 1.0)
        XCTAssertTrue(retrievedSimulation?.enableThrottling ?? false)
        XCTAssertEqual(retrievedSimulation?.throttlingDelay, 1.0)
    }
    
    func testGetPerformanceSimulationForUnregisteredService() {
        let simulation = mockingFramework.getMockServicePerformanceSimulation(UnregisteredService.self)
        XCTAssertNil(simulation)
    }
    
    // MARK: - Reset Tests
    
    func testResetAllMockServices() {
        mockingFramework.registerMockService(TestMockService.self)
        mockingFramework.activateMockService(TestMockService.self)
        
        // Log some calls
        mockingFramework.logMockServiceCall(TestMockService.self, method: "testMethod")
        
        // Verify state before reset
        XCTAssertEqual(mockingFramework.activeMockServicesCount, 1)
        let callLogs = mockingFramework.getMockServiceCallLogs(TestMockService.self)
        XCTAssertEqual(callLogs?.count, 1)
        
        // Reset all services
        mockingFramework.resetAllMockServices()
        
        // Verify state after reset
        XCTAssertEqual(mockingFramework.activeMockServicesCount, 0)
        let resetCallLogs = mockingFramework.getMockServiceCallLogs(TestMockService.self)
        XCTAssertEqual(resetCallLogs?.count, 0)
        
        // Verify status is reset to registered
        let status = mockingFramework.mockServiceStatuses["TestMockService"]
        XCTAssertEqual(status, .registered)
    }
    
    // MARK: - Bulk Operations Tests
    
    func testGetAllMockServiceStatuses() {
        mockingFramework.registerMockService(TestMockService.self)
        mockingFramework.activateMockService(TestMockService.self)
        
        let allStatuses = mockingFramework.getAllMockServiceStatuses()
        XCTAssertGreaterThan(allStatuses.count, 0)
        XCTAssertEqual(allStatuses["TestMockService"], .active)
    }
    
    func testGetAllMockServiceCallLogs() {
        mockingFramework.registerMockService(TestMockService.self)
        mockingFramework.logMockServiceCall(TestMockService.self, method: "testMethod")
        
        let allCallLogs = mockingFramework.getAllMockServiceCallLogs()
        XCTAssertGreaterThan(allCallLogs.count, 0)
        
        let testServiceCallLogs = allCallLogs["TestMockService"]
        XCTAssertNotNil(testServiceCallLogs)
        XCTAssertEqual(testServiceCallLogs?.count, 1)
    }
    
    // MARK: - Integration Tests
    
    func testMockServiceIntegration() {
        // Register and configure a mock service
        let config = MockServiceConfiguration(
            enableCallLogging: true,
            enablePerformanceSimulation: true,
            enableStateTracking: true,
            defaultResponseDelay: 0.2,
            enableRandomFailures: false,
            failureRate: 0.0
        )
        
        mockingFramework.registerMockService(TestMockService.self, configuration: config)
        
        // Activate the service
        mockingFramework.activateMockService(TestMockService.self)
        
        // Log some calls
        mockingFramework.logMockServiceCall(TestMockService.self, method: "method1", parameters: ["param": "value"])
        mockingFramework.logMockServiceCall(TestMockService.self, method: "method2", result: "result")
        
        // Verify integration
        XCTAssertEqual(mockingFramework.mockServiceStatuses["TestMockService"], .active)
        XCTAssertEqual(mockingFramework.activeMockServicesCount, 1)
        
        let callLogs = mockingFramework.getMockServiceCallLogs(TestMockService.self)
        XCTAssertEqual(callLogs?.count, 2)
        
        let state = mockingFramework.getMockServiceState(TestMockService.self)
        XCTAssertNotNil(state)
        
        let configRetrieved = mockingFramework.getMockServiceConfiguration(TestMockService.self)
        XCTAssertNotNil(configRetrieved)
        XCTAssertEqual(configRetrieved?.defaultResponseDelay, 0.2)
    }
    
    func testMultipleMockServices() {
        // Register multiple services
        mockingFramework.registerMockService(TestMockService.self)
        mockingFramework.registerMockService(AnotherTestMockService.self)
        
        // Activate one service
        mockingFramework.activateMockService(TestMockService.self)
        
        // Verify counts
        XCTAssertEqual(mockingFramework.totalMockServicesCount, 8) // 7 default + 2 new
        XCTAssertEqual(mockingFramework.activeMockServicesCount, 1)
        
        // Verify statuses
        XCTAssertEqual(mockingFramework.mockServiceStatuses["TestMockService"], .active)
        XCTAssertEqual(mockingFramework.mockServiceStatuses["AnotherTestMockService"], .registered)
    }
}

// MARK: - Test Service Classes

private class TestMockService {
    // Test mock service class
}

private class AnotherTestMockService {
    // Another test mock service class
}

private class UnregisteredService {
    // Service that's not registered with the mocking framework
}
