import Foundation
import SwiftUI

// MARK: - AI Module Implementation

/// Main AI module implementation that coordinates all AI managers
@MainActor
public class AIModule: AIModuleInterface, ObservableObject {
    
    // MARK: - Properties
    
    /// Indicates whether the module has been initialized
    @Published public private(set) var isInitialized: Bool = false
    
    /// The conversation manager for AI interactions
    public let conversationManager: AIConversationManagerProtocol
    
    /// The function manager for AI function execution
    public let functionManager: AIFunctionManagerProtocol
    
    /// The response processor for AI responses
    public let responseProcessor: AIResponseProcessorProtocol
    
    /// The context manager for AI context management
    public let contextManager: AIContextManagerProtocol
    
    /// The error handler for AI error management
    public let errorHandler: AIErrorHandlerProtocol
    

    
    /// Configuration for the module
    private let configuration: AIModuleFactoryConfiguration
    
    // MARK: - Initialization
    
    public init(
        conversationManager: AIConversationManagerProtocol,
        functionManager: AIFunctionManagerProtocol,
        responseProcessor: AIResponseProcessorProtocol,
        contextManager: AIContextManagerProtocol,
        errorHandler: AIErrorHandlerProtocol,
        configuration: AIModuleFactoryConfiguration
    ) {
        self.conversationManager = conversationManager
        self.functionManager = functionManager
        self.responseProcessor = responseProcessor
        self.contextManager = contextManager
        self.errorHandler = errorHandler
        self.configuration = configuration
    }
    
    // MARK: - Core Operations
    
    /// Initializes the AI module
    /// - Throws: AIError if initialization fails
    public func initialize() async throws {
        guard !isInitialized else { return }
        
        do {
            // Initialize all managers
            try await conversationManager.initialize()
            try await functionManager.initialize()
            try await responseProcessor.initialize()
            try await contextManager.initialize()
            try await errorHandler.initialize()
            
            // Mark as initialized
            isInitialized = true
            
            if configuration.enableLogging {
                print("AI Module initialized successfully")
            }
        } catch {
            if configuration.enableLogging {
                print("AI Module initialization failed: \(error)")
            }
            throw error
        }
    }
    
    /// Resets the module to its default state
    public func resetToDefaults() async {
        guard isInitialized else { return }
        
        // Reset all managers
        await conversationManager.resetToDefaults()
        await functionManager.resetToDefaults()
        await responseProcessor.resetToDefaults()
        await contextManager.resetToDefaults()
        await errorHandler.resetToDefaults()
        
        // Mark as not initialized
        isInitialized = false
        
        if configuration.enableLogging {
            print("AI Module reset to defaults")
        }
    }
    
    /// Performs diagnostics on the module
    /// - Returns: Diagnostic information
    public func performDiagnostics() async -> AIModuleDiagnostics {
        guard isInitialized else {
            return AIModuleDiagnostics(
                moduleStatus: "Not Initialized",
                managerStatuses: [:],
                lastError: "Module not initialized",
                performanceMetrics: [:],
                timestamp: Date()
            )
        }
        
        // Collect diagnostics from all managers
        let conversationDiagnostics = await conversationManager.performDiagnostics()
        let functionDiagnostics = await functionManager.performDiagnostics()
        let responseDiagnostics = await responseProcessor.performDiagnostics()
        let contextDiagnostics = await contextManager.performDiagnostics()
        let errorDiagnostics = await errorHandler.performDiagnostics()
        
        // Compile manager statuses
        let managerStatuses: [String: String] = [
            "ConversationManager": "Operational",
            "FunctionManager": "Operational",
            "ResponseProcessor": "Operational",
            "ContextManager": "Operational",
            "ErrorHandler": "Operational"
        ]
        
        // Compile performance metrics
        let performanceMetrics: [String: Double] = [
            "conversationCount": Double(conversationDiagnostics.totalConversations),
            "functionCount": Double(functionDiagnostics.totalFunctions),
            "responseProcessingTime": responseDiagnostics.averageProcessingTime,
            "contextUtilization": contextDiagnostics.contextUtilization,
            "errorResolutionRate": errorDiagnostics.errorResolutionRate
        ]
        
        return AIModuleDiagnostics(
            moduleStatus: "Operational",
            managerStatuses: managerStatuses,
            lastError: nil,
            performanceMetrics: performanceMetrics,
            timestamp: Date()
        )
    }
    
    // MARK: - Convenience Methods
    
    /// Creates a conversation with automatic error handling
    /// - Parameter title: The title of the conversation
    /// - Returns: The created conversation
    /// - Throws: AIError if creation fails
    public func createConversationWithErrorHandling(title: String) async throws -> AIConversation {
        do {
            return try await conversationManager.createConversation(title: title)
        } catch {
            let errorInfo = AIErrorInfo(
                type: .unknownError,
                message: "Failed to create conversation: \(title)",
                metadata: ["error": "conversationCreationFailed"],
                severity: .high
            )
            
            _ = try await errorHandler.handleError(errorInfo)
            throw error
        }
    }
    
    /// Executes a function with automatic error handling
    /// - Parameters:
    ///   - name: The name of the function
    ///   - parameters: The parameters for the function
    /// - Returns: The result of execution
    /// - Throws: AIError if execution fails
    public func executeFunctionWithErrorHandling(_ name: String, parameters: [String: Any]) async throws -> AIFunctionResult {
        do {
            return try await functionManager.executeFunction(name, parameters: parameters)
        } catch {
            let errorInfo = AIErrorInfo(
                type: .unknownError,
                message: "Failed to execute function: \(name)",
                metadata: ["error": "functionExecutionFailed"],
                severity: .high
            )
            
            _ = try await errorHandler.handleError(errorInfo)
            throw error
        }
    }
    
    /// Processes a response with automatic error handling
    /// - Parameter response: The response to process
    /// - Returns: The processed response
    /// - Throws: AIError if processing fails
    public func processResponseWithErrorHandling(_ response: AIResponse) async throws -> AIResponse {
        do {
            return try await responseProcessor.processResponse(response)
        } catch {
            let errorInfo = AIErrorInfo(
                type: .unknownError,
                message: "Failed to process response",
                metadata: ["error": "responseProcessingFailed"],
                severity: .high
            )
            
            _ = try await errorHandler.handleError(errorInfo)
            throw error
        }
    }
    
    /// Creates a context with automatic error handling
    /// - Parameters:
    ///   - type: The type of context
    ///   - metadata: Additional metadata
    /// - Returns: The created context
    /// - Throws: AIError if creation fails
    public func createContextWithErrorHandling(type: ContextType, metadata: [String: Any]) async throws -> AIContext {
        do {
            return try await contextManager.createContext(type: type, metadata: metadata)
        } catch {
            let errorInfo = AIErrorInfo(
                type: .unknownError,
                message: "Failed to create context: \(type)",
                metadata: ["error": "contextCreationFailed"],
                severity: .high
            )
            
            _ = try await errorHandler.handleError(errorInfo)
            throw error
        }
    }
}
