import Foundation
import SwiftUI

// MARK: - AI Module Interface

/// Protocol defining the contract for AI module operations
@MainActor
public protocol AIModuleInterface: AnyObject, Sendable {
    
    // MARK: - Core Properties
    
    /// Indicates whether the module has been initialized
    var isInitialized: Bool { get }
    
    /// The conversation manager for AI interactions
    var conversationManager: AIConversationManagerProtocol { get }
    
    /// The function manager for AI function execution
    var functionManager: AIFunctionManagerProtocol { get }
    
    /// The response processor for AI responses
    var responseProcessor: AIResponseProcessorProtocol { get }
    
    /// The context manager for AI context management
    var contextManager: AIContextManagerProtocol { get }
    
    /// The error handler for AI error management
    var errorHandler: AIErrorHandlerProtocol { get }
    

    
    // MARK: - Core Operations
    
    /// Initializes the AI module
    /// - Throws: AIError if initialization fails
    func initialize() async throws
    
    /// Resets the module to its default state
    func resetToDefaults() async
    
    /// Performs diagnostics on the module
    /// - Returns: Diagnostic information
    func performDiagnostics() async -> AIModuleDiagnostics
}

// MARK: - AI Manager Protocols

/// Protocol for AI conversation management
@MainActor
public protocol AIConversationManagerProtocol: AnyObject, Sendable {
    
    /// Creates a new conversation
    /// - Parameter title: The title of the conversation
    /// - Returns: The created conversation
    /// - Throws: AIError if creation fails
    func createConversation(title: String) async throws -> AIConversation
    
    /// Gets all conversations
    /// - Returns: Array of conversations
    func getConversations() async -> [AIConversation]
    
    /// Deletes a conversation
    /// - Parameter conversation: The conversation to delete
    /// - Returns: True if deletion was successful
    func deleteConversation(_ conversation: AIConversation) async -> Bool
    
    /// Initializes the manager
    func initialize() async throws
    
    /// Resets to default configuration
    func resetToDefaults() async
    
    /// Performs diagnostics
    /// - Returns: Diagnostic information
    func performDiagnostics() async -> AIConversationDiagnostics
}

/// Protocol for AI function management
@MainActor
public protocol AIFunctionManagerProtocol: AnyObject, Sendable {
    
    /// Executes an AI function
    /// - Parameters:
    ///   - name: The name of the function
    ///   - parameters: The parameters for the function
    /// - Returns: The result of execution
    /// - Throws: AIError if execution fails
    func executeFunction(_ name: String, parameters: [String: Any]) async throws -> AIFunctionResult
    
    /// Gets available functions
    /// - Returns: Array of available function definitions
    func getAvailableFunctions() async -> [AIFunctionDefinition]
    
    /// Registers a new function
    /// - Parameter function: The function to register
    /// - Returns: True if registration was successful
    func registerFunction(_ function: AIFunctionDefinition) async -> Bool
    
    /// Initializes the manager
    func initialize() async throws
    
    /// Resets to default configuration
    func resetToDefaults() async
    
    /// Performs diagnostics
    /// - Returns: Diagnostic information
    func performDiagnostics() async -> AIFunctionDiagnostics
}

/// Protocol for AI response processing
@MainActor
public protocol AIResponseProcessorProtocol: AnyObject, Sendable {
    
    /// Processes an AI response
    /// - Parameter response: The response to process
    /// - Returns: The processed response
    /// - Throws: AIError if processing fails
    func processResponse(_ response: AIResponse) async throws -> AIResponse
    
    /// Formats a response for display
    /// - Parameter response: The response to format
    /// - Returns: The formatted response
    func formatResponse(_ response: AIResponse) async -> String
    
    /// Validates a response
    /// - Parameter response: The response to validate
    /// - Returns: Validation result
    func validateResponse(_ response: AIResponse) async -> AIResponseValidationResult
    
    /// Initializes the manager
    func initialize() async throws
    
    /// Resets to default configuration
    func resetToDefaults() async
    
    /// Performs diagnostics
    /// - Returns: Diagnostic information
    func performDiagnostics() async -> AIResponseDiagnostics
}

/// Protocol for AI context management
@MainActor
public protocol AIContextManagerProtocol: AnyObject, Sendable {
    
    /// Creates a new context
    /// - Parameters:
    ///   - type: The type of context
    ///   - metadata: Additional metadata
    /// - Returns: The created context
    /// - Throws: AIError if creation fails
    func createContext(type: ContextType, metadata: [String: Any]) async throws -> AIContext
    
    /// Gets contexts by type
    /// - Parameter type: The type of contexts to retrieve
    /// - Returns: Array of contexts
    func getContexts(type: ContextType) async -> [AIContext]
    
    /// Updates a context
    /// - Parameter context: The context to update
    /// - Returns: True if update was successful
    func updateContext(_ context: AIContext) async -> Bool
    
    /// Initializes the manager
    func initialize() async throws
    
    /// Resets to default configuration
    func resetToDefaults() async
    
    /// Performs diagnostics
    /// - Returns: Diagnostic information
    func performDiagnostics() async -> AIContextDiagnostics
}

/// Protocol for AI error handling
@MainActor
public protocol AIErrorHandlerProtocol: AnyObject, Sendable {
    
    /// Handles an AI error
    /// - Parameter error: The error to handle
    /// - Returns: Information about the handled error
    /// - Throws: AIError if handling fails
    func handleError(_ error: AIErrorInfo) async throws -> HandledError
    
    /// Logs an error
    /// - Parameter error: The error to log
    func logError(_ error: AIErrorInfo) async
    
    /// Gets error statistics
    /// - Returns: Error statistics
    func getErrorStatistics() async -> AIErrorStatistics
    
    /// Initializes the manager
    func initialize() async throws
    
    /// Resets to default configuration
    func resetToDefaults() async
    
    /// Performs diagnostics
    /// - Returns: Diagnostic information
    func performDiagnostics() async -> AIErrorDiagnostics
}

// MARK: - Diagnostic Types

/// Diagnostic information for the AI module
public struct AIModuleDiagnostics: Codable, Sendable {
    let moduleStatus: String
    let managerStatuses: [String: String]
    let lastError: String?
    let performanceMetrics: [String: Double]
    let timestamp: Date
}

/// Diagnostic information for conversation management
public struct AIConversationDiagnostics: Codable, Sendable {
    let totalConversations: Int
    let activeConversations: Int
    let lastActivity: Date?
    let errorCount: Int
}

/// Diagnostic information for function management
public struct AIFunctionDiagnostics: Codable, Sendable {
    let totalFunctions: Int
    let registeredFunctions: Int
    let executionCount: Int
    let successRate: Double
}

/// Diagnostic information for response processing
public struct AIResponseDiagnostics: Codable, Sendable {
    let processedResponses: Int
    let averageProcessingTime: Double
    let validationSuccessRate: Double
    let formatSuccessRate: Double
}

/// Diagnostic information for context management
public struct AIContextDiagnostics: Codable, Sendable {
    let totalContexts: Int
    let contextsByType: [String: Int]
    let lastContextUpdate: Date?
    let contextUtilization: Double
}

/// Diagnostic information for error handling
public struct AIErrorDiagnostics: Codable, Sendable {
    let totalErrors: Int
    let errorsByType: [String: Int]
    let lastError: Date?
    let errorResolutionRate: Double
}

// MARK: - Response Validation Types

/// Result of AI response validation
public struct AIResponseValidationResult: Codable, Sendable {
    let isValid: Bool
    let validationErrors: [String]
    let confidence: Double
    let recommendations: [String]
}

/// Statistics for AI errors
public struct AIErrorStatistics: Codable, Sendable {
    let totalErrors: Int
    let errorsBySeverity: [String: Int]
    let errorsByType: [String: Int]
    let averageResolutionTime: Double
    let resolutionRate: Double
}
