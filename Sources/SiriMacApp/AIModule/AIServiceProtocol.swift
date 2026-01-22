import Foundation
import SwiftUI

/// Protocol defining the contract for AI services
/// This protocol provides a unified interface for different AI service implementations
@MainActor
protocol AIConversationService: ObservableObject {
    
    // MARK: - Core AI Operations
    
    /// Starts a new AI conversation
    /// - Returns: A new conversation instance
    func startConversation() -> AIConversation
    
}

@MainActor
protocol AIFunctionExecutionService: ObservableObject {
    /// Executes an AI function with parameters
    /// - Parameters:
    ///   - name: The name of the function to execute
    ///   - parameters: The parameters to pass to the function
    /// - Returns: The result of the function execution
    func executeFunction(_ name: String, parameters: [String: Any]) -> AIFunctionResult
    
}

@MainActor
protocol AIResponseProcessingService: ObservableObject {
    /// Processes an AI response
    /// - Parameter response: The response to process
    /// - Returns: The processed response
    func processResponse(_ response: AIResponse) -> AIResponse
    
}

@MainActor
protocol AIContextService: ObservableObject {
    /// Creates a new AI context
    /// - Parameters:
    ///   - type: The type of context to create
    ///   - metadata: Additional metadata for the context
    /// - Returns: The created context
    func createContext(type: ContextType, metadata: [String: Any]) -> AIContext
    
}

@MainActor
protocol AIErrorHandlingService: ObservableObject {
    /// Handles AI-related errors
    /// - Parameter error: The error to handle
    /// - Returns: Information about the handled error
    func handleError(_ error: AIErrorInfo) -> HandledError
    
}

@MainActor
protocol AIConfigurationService: ObservableObject {
    // MARK: - Configuration and Authentication
    
    /// Gets the current service configuration
    /// - Returns: The service configuration
    func getConfiguration() -> AIServiceConfiguration
    
    /// Checks if the service is authenticated
    /// - Returns: True if authenticated, false otherwise
    func isAuthenticated() -> Bool
    
    /// Authenticates the service with an API key
    /// - Parameter apiKey: The API key to use for authentication
    /// - Returns: True if authentication was successful, false otherwise
    func authenticate(apiKey: String) -> Bool
    
}

@MainActor
protocol AIRateLimitService: ObservableObject {
    // MARK: - Rate Limiting and Quotas
    
    /// Checks if a request can be made
    /// - Returns: True if a request can be made, false otherwise
    func canMakeRequest() -> Bool
    
    /// Gets the remaining number of requests
    /// - Returns: The number of remaining requests
    func getRemainingRequests() -> Int
    
}

@MainActor
protocol AIModelManagementService: ObservableObject {
    // MARK: - Model Management
    
    /// Gets the available AI models
    /// - Returns: Array of available model names
    func getAvailableModels() -> [String]
    
    /// Gets the currently selected model
    /// - Returns: The name of the current model
    func getCurrentModel() -> String
    
}

@MainActor
protocol AILoggingMonitoringService: ObservableObject {
    // MARK: - Logging and Monitoring
    
    /// Logs an operation with details
    /// - Parameters:
    ///   - operation: The name of the operation
    ///   - details: Additional details about the operation
    /// - Returns: The created log entry
    func logOperation(_ operation: String, details: [String: Any]) -> AILogEntry
    
    /// Collects service metrics
    /// - Returns: Current service metrics
    func collectMetrics() -> AIServiceMetrics
    
    /// Checks the health of the service
    /// - Returns: The current health status
    func checkHealth() -> AIServiceHealth
    
}

@MainActor
protocol AIVersionCapabilitiesService: ObservableObject {
    // MARK: - Version and Capabilities
    
    /// Gets the service version
    /// - Returns: The current service version
    func getVersion() -> AIServiceVersion
    
    /// Gets the service capabilities
    /// - Returns: The available capabilities
    func getCapabilities() -> AIServiceCapabilities
}

@MainActor
protocol AIServiceProtocol: AIConversationService, AIFunctionExecutionService, AIResponseProcessingService, AIContextService, AIErrorHandlingService, AIConfigurationService, AIRateLimitService, AIModelManagementService, AILoggingMonitoringService, AIVersionCapabilitiesService {}

// MARK: - Supporting Types

/// Represents an AI conversation
public struct AIConversation {
    /// Unique identifier for the conversation
    let id: UUID
    /// Title or topic of the conversation
    let title: String
    /// Whether the conversation is currently active
    var isActive: Bool
    /// When the conversation was created
    let createdAt: Date
    /// When the conversation was last updated
    var lastUpdated: Date
    
    init(id: UUID = UUID(), title: String, isActive: Bool = true, createdAt: Date = Date(), lastUpdated: Date = Date()) {
        self.id = id
        self.title = title
        self.isActive = isActive
        self.createdAt = createdAt
        self.lastUpdated = lastUpdated
    }
}

/// Result of an AI function execution
public struct AIFunctionResult {
    /// Whether the function execution was successful
    let isSuccess: Bool
    /// The data returned by the function
    let data: [String: Any]
    /// Any error that occurred during execution
    let error: AIErrorInfo?
    /// The execution time in seconds
    let executionTime: Double
    
    init(isSuccess: Bool, data: [String: Any], error: AIErrorInfo? = nil, executionTime: Double = 0.0) {
        self.isSuccess = isSuccess
        self.data = data
        self.error = error
        self.executionTime = executionTime
    }
}

/// Configuration for an AI service
struct AIServiceConfiguration {
    /// The API key for authentication
    let apiKey: String
    /// The name of the AI model to use
    let modelName: String
    /// The base URL for the service
    let baseURL: String
    /// The timeout for requests in seconds
    let timeout: TimeInterval
    /// The maximum number of retries
    let maxRetries: Int
    /// Whether to enable logging
    let enableLogging: Bool
    
    init(apiKey: String, modelName: String, baseURL: String = "https://api.openai.com", timeout: TimeInterval = 30.0, maxRetries: Int = 3, enableLogging: Bool = true) {
        self.apiKey = apiKey
        self.modelName = modelName
        self.baseURL = baseURL
        self.timeout = timeout
        self.maxRetries = maxRetries
        self.enableLogging = enableLogging
    }
}

/// Log entry for AI service operations
struct AILogEntry {
    /// The name of the operation
    let operation: String
    /// Additional details about the operation
    let details: [String: Any]
    /// When the operation occurred
    let timestamp: Date
    /// The duration of the operation in seconds
    let duration: TimeInterval
    /// Whether the operation was successful
    let isSuccess: Bool
    
    init(operation: String, details: [String: Any], timestamp: Date = Date(), duration: TimeInterval = 0.0, isSuccess: Bool = true) {
        self.operation = operation
        self.details = details
        self.timestamp = timestamp
        self.duration = duration
        self.isSuccess = isSuccess
    }
}

/// Metrics for an AI service
struct AIServiceMetrics {
    /// Average response time in seconds
    let responseTime: Double
    /// Success rate as a percentage (0.0 to 1.0)
    let successRate: Double
    /// Total number of requests made
    let totalRequests: Int
    /// Number of successful requests
    let successfulRequests: Int
    /// Number of failed requests
    let failedRequests: Int
    /// Average tokens used per request
    let averageTokensUsed: Int
    
    init(responseTime: Double, successRate: Double, totalRequests: Int = 0, successfulRequests: Int = 0, failedRequests: Int = 0, averageTokensUsed: Int = 0) {
        self.responseTime = responseTime
        self.successRate = successRate
        self.totalRequests = totalRequests
        self.successfulRequests = successfulRequests
        self.failedRequests = failedRequests
        self.averageTokensUsed = averageTokensUsed
    }
}

/// Health status of an AI service
struct AIServiceHealth {
    /// Whether the service is healthy
    let isHealthy: Bool
    /// The current status message
    let status: String
    /// When the health check was performed
    let lastChecked: Date
    /// The response time of the health check
    let responseTime: TimeInterval
    /// Any error that occurred during the health check
    let error: AIErrorInfo?
    
    init(isHealthy: Bool, status: String, lastChecked: Date = Date(), responseTime: TimeInterval = 0.0, error: AIErrorInfo? = nil) {
        self.isHealthy = isHealthy
        self.status = status
        self.lastChecked = lastChecked
        self.responseTime = responseTime
        self.error = error
    }
}

/// Version information for an AI service
struct AIServiceVersion {
    /// Major version number
    let major: Int
    /// Minor version number
    let minor: Int
    /// Patch version number
    let patch: Int
    /// Build number
    let build: Int
    /// Version string
    var versionString: String
    
    init(major: Int, minor: Int, patch: Int, build: Int = 0) {
        self.major = major
        self.minor = minor
        self.patch = patch
        self.build = build
        self.versionString = "\(major).\(minor).\(patch)"
        if build > 0 {
            self.versionString += ".\(build)"
        }
    }
}

/// Capabilities of an AI service
struct AIServiceCapabilities {
    /// Whether the service supports conversations
    let supportsConversations: Bool
    /// Whether the service supports function execution
    let supportsFunctions: Bool
    /// Whether the service supports context management
    let supportsContext: Bool
    /// Whether the service supports streaming responses
    let supportsStreaming: Bool
    /// Whether the service supports fine-tuning
    let supportsFineTuning: Bool
    /// Whether the service supports embeddings
    let supportsEmbeddings: Bool
    /// Maximum context length supported
    let maxContextLength: Int
    /// Maximum tokens per request
    let maxTokensPerRequest: Int
    
    init(supportsConversations: Bool, supportsFunctions: Bool, supportsContext: Bool, supportsStreaming: Bool = false, supportsFineTuning: Bool = false, supportsEmbeddings: Bool = false, maxContextLength: Int = 4096, maxTokensPerRequest: Int = 4096) {
        self.supportsConversations = supportsConversations
        self.supportsFunctions = supportsFunctions
        self.supportsContext = supportsContext
        self.supportsStreaming = supportsStreaming
        self.supportsFineTuning = supportsFineTuning
        self.supportsEmbeddings = supportsEmbeddings
        self.maxContextLength = maxContextLength
        self.maxTokensPerRequest = maxTokensPerRequest
    }
}

// MARK: - Default Implementations

extension AIServiceProtocol {
    
    /// Default implementation for checking if a request can be made
    func canMakeRequest() -> Bool {
        return getRemainingRequests() > 0
    }
    
    /// Default implementation for getting the current model
    func getCurrentModel() -> String {
        return getConfiguration().modelName
    }
    
    /// Default implementation for checking authentication
    func isAuthenticated() -> Bool {
        return !getConfiguration().apiKey.isEmpty
    }
    
    /// Default implementation for collecting basic metrics
    func collectMetrics() -> AIServiceMetrics {
        return AIServiceMetrics(responseTime: 0.0, successRate: 1.0)
    }
    
    /// Default implementation for checking health
    func checkHealth() -> AIServiceHealth {
        return AIServiceHealth(isHealthy: true, status: "OK")
    }
    
    /// Default implementation for getting version
    func getVersion() -> AIServiceVersion {
        return AIServiceVersion(major: 1, minor: 0, patch: 0)
    }
    
    /// Default implementation for getting capabilities
    func getCapabilities() -> AIServiceCapabilities {
        return AIServiceCapabilities(
            supportsConversations: true,
            supportsFunctions: true,
            supportsContext: true
        )
    }
}
