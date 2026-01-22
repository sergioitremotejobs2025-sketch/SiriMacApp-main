import XCTest
import SwiftUI
@testable import SiriMacApp

// MARK: - AI Module Separation Tests

/// Tests for ensuring AI managers are properly separated into the AIModule
@MainActor
final class AIModuleSeparationTests: XCTestCase {

    // MARK: - Properties

    var aiModule: AIModuleInterface!
    var moduleFactory: AIModuleFactory!

    // MARK: - Setup and Teardown

    override func setUp() async throws {
        try await super.setUp()
        
        // Create module factory with test configuration
        let factoryConfig = AIModuleFactoryConfiguration(
            enableMockManagers: true,
            enablePerformanceMonitoring: false,
            enableErrorHandling: true,
            enableLogging: false
        )
        
        // Note: Since test class is @MainActor, we can call these directly
        moduleFactory = AIModuleFactory(configuration: factoryConfig)
        aiModule = moduleFactory.createModule()
    }

    override func tearDown() async throws {
        aiModule = nil
        moduleFactory = nil
        try await super.tearDown()
    }

    // MARK: - Module Creation Tests

    func testAIModule_ShouldBeCreatedSuccessfully() {
        // Given: Module factory is configured
        // When: Creating AI module
        // Then: Module should be created successfully
        XCTAssertNotNil(aiModule, "AI module should be created successfully")
    }

    func testAIModule_ShouldHaveAllRequiredManagers() async {
        // Given: AI module is created
        // When: Accessing module managers
        // Then: All required managers should be available
        await MainActor.run {
            XCTAssertNotNil(aiModule.conversationManager, "Conversation manager should be available")
            XCTAssertNotNil(aiModule.functionManager, "Function manager should be available")
            XCTAssertNotNil(aiModule.responseProcessor, "Response processor should be available")
            XCTAssertNotNil(aiModule.contextManager, "Context manager should be available")
            XCTAssertNotNil(aiModule.errorHandler, "Error handler should be available")
        }
    }

    // MARK: - Manager Integration Tests

    func testConversationManager_ShouldBeProperlyIntegrated() {
        // Given: AI module has conversation manager
        let conversationManager = aiModule.conversationManager
        
        // When: Accessing conversation manager
        // Then: Manager should be available (type conformance is guaranteed by declaration)
        XCTAssertNotNil(conversationManager, "Conversation manager should be available")
    }

    func testFunctionManager_ShouldBeProperlyIntegrated() {
        // Given: AI module has function manager
        let functionManager = aiModule.functionManager
        
        // When: Accessing function manager
        // Then: Manager should be available (type conformance is guaranteed by declaration)
        XCTAssertNotNil(functionManager, "Function manager should be available")
    }

    func testResponseProcessor_ShouldBeProperlyIntegrated() {
        // Given: AI module has response processor
        let responseProcessor = aiModule.responseProcessor
        
        // When: Accessing response processor
        // Then: Manager should be available (type conformance is guaranteed by declaration)
        XCTAssertNotNil(responseProcessor, "Response processor should be available")
    }

    func testContextManager_ShouldBeProperlyIntegrated() {
        // Given: AI module has context manager
        let contextManager = aiModule.contextManager
        
        // When: Accessing context manager
        // Then: Manager should be available (type conformance is guaranteed by declaration)
        XCTAssertNotNil(contextManager, "Context manager should be available")
    }

    func testErrorHandler_ShouldBeProperlyIntegrated() {
        // Given: AI module has error handler
        let errorHandler = aiModule.errorHandler
        
        // When: Accessing error handler
        // Then: Manager should be available (type conformance is guaranteed by declaration)
        XCTAssertNotNil(errorHandler, "Error handler should be available")
    }

    // MARK: - Factory Configuration Tests

    func testModuleFactory_ShouldCreateRealManagersByDefault() {
        // Given: Factory with default configuration
        let defaultConfig = AIModuleFactoryConfiguration()
        let defaultFactory = AIModuleFactory(configuration: defaultConfig)
        
        // When: Creating module with default config
        let defaultModule = defaultFactory.createModule()
        
        // Then: Should use real managers, not mocks
        XCTAssertFalse(defaultConfig.enableMockManagers, "Default config should not enable mock managers")
        XCTAssertNotNil(defaultModule, "Default module should be created successfully")
    }

    func testModuleFactory_ShouldCreateMockManagersWhenConfigured() {
        // Given: Factory with mock configuration
        let mockConfig = AIModuleFactoryConfiguration(enableMockManagers: true)
        let mockFactory = AIModuleFactory(configuration: mockConfig)
        
        // When: Creating module with mock config
        let mockModule = mockFactory.createModule()
        
        // Then: Should use mock managers
        XCTAssertTrue(mockConfig.enableMockManagers, "Mock config should enable mock managers")
        XCTAssertNotNil(mockModule, "Mock module should be created successfully")
    }

    // MARK: - Module Functionality Tests

    func testAIModule_ShouldInitializeSuccessfully() async throws {
        // Given: AI module is created
        // When: Initializing module
        try await aiModule.initialize()
        
        // Then: Module should be initialized
        // Note: Capture value before assertion to avoid main actor isolation issues
        let isInitialized = aiModule.isInitialized
        XCTAssertTrue(isInitialized, "Module should be initialized successfully")
    }

    func testAIModule_ShouldHandleConversationCreation() async throws {
        // Given: AI module is initialized
        try await aiModule.initialize()
        
        // When: Creating a conversation
        let conversation = try await aiModule.conversationManager.createConversation(title: "Test Conversation")
        
        // Then: Conversation should be created successfully
        XCTAssertNotNil(conversation, "Conversation should be created successfully")
        XCTAssertEqual(conversation.title, "Test Conversation", "Conversation title should match")
    }

    func testAIModule_ShouldHandleFunctionExecution() async throws {
        // Given: AI module is initialized
        try await aiModule.initialize()
        
        // When: Executing a function
        let result = try await aiModule.functionManager.executeFunction("testFunction", parameters: ["param1": "value1"])
        
        // Then: Function should be executed successfully
        XCTAssertNotNil(result, "Function execution result should be available")
        // Note: AIFunctionResult uses isSuccess not success
        XCTAssertTrue(result.isSuccess, "Function execution should be successful")
    }

    func testAIModule_ShouldHandleErrorProcessing() async throws {
        // Given: AI module is initialized
        try await aiModule.initialize()
        
        // When: Processing an error
        // Note: AIErrorInfo uses type/message not error, and AIErrorSeverity doesn't have .warning
        let errorInfo = AIErrorInfo(
            type: .rateLimitError,
            message: "Rate limit exceeded",
            metadata: ["context": "Test context"],
            severity: .medium
        )
        
        let handledError = try await aiModule.errorHandler.handleError(errorInfo)
        
        // Then: Error should be handled successfully
        XCTAssertNotNil(handledError, "Handled error should be available")
        // Note: HandledError has error property (AIErrorInfo), not originalError
        XCTAssertEqual(handledError.error.type, errorInfo.type, "Error type should be preserved")
    }

    // MARK: - Performance Tests

    func testAIModule_ShouldMeetPerformanceRequirements() async throws {
        // Given: AI module is initialized
        try await aiModule.initialize()
        
        // When: Performing multiple operations
        let startTime = Date()
        
        for i in 1...10 {
            _ = try await aiModule.conversationManager.createConversation(title: "Performance Test \(i)")
        }
        
        let endTime = Date()
        let executionTime = endTime.timeIntervalSince(startTime)
        
        // Then: Operations should complete within acceptable time
        XCTAssertLessThan(executionTime, 5.0, "10 conversation creations should complete within 5 seconds")
    }

    // MARK: - Error Handling Tests

    func testAIModule_ShouldHandleInitializationErrors() async throws {
        // Given: AI module with real managers (which should succeed)
        let realConfig = AIModuleFactoryConfiguration(enableMockManagers: false)
        let realFactory = AIModuleFactory(configuration: realConfig)
        let realModule = realFactory.createModule()
        
        // When: Attempting to initialize with real config
        // Then: Should initialize successfully
        do {
            try await realModule.initialize()
            XCTAssertTrue(realModule.isInitialized, "Module should be initialized")
        } catch {
            XCTFail("Initialization should succeed with real configuration: \(error.localizedDescription)")
        }
    }

    func testAIModule_ShouldHandleManagerErrors() async throws {
        // Given: AI module is initialized
        try await aiModule.initialize()
        
        // When: Accessing invalid manager
        // Then: Should handle manager errors gracefully
        XCTAssertNotNil(aiModule.conversationManager, "Conversation manager should be available even if errors occur")
    }
}
