import Foundation
import SwiftUI

// MARK: - AI Response Types

/// Represents an AI response with content, type, confidence, and metadata
public final class AIResponse: NSObject {
    let content: Any
    let type: ResponseType
    let confidence: Double
    let metadata: [String: Any]?
    
    init(content: Any, type: ResponseType, confidence: Double, metadata: [String: Any]? = nil) {
        self.content = content
        self.type = type
        self.confidence = confidence
        self.metadata = metadata
        super.init()
    }
}

/// Types of AI responses
enum ResponseType: String, CaseIterable {
    case text = "text"
    case structured = "structured"
    case error = "error"
    case formatted = "formatted"
}

/// Response transformation types
enum ResponseTransformation: String, CaseIterable {
    case toLowerCase = "toLowerCase"
    case toUpperCase = "toUpperCase"
    case trimWhitespace = "trimWhitespace"
    case capitalize = "capitalize"
}

/// Response aggregation strategies
enum AggregationStrategy: String, CaseIterable {
    case confidenceWeighted = "confidenceWeighted"
    case simpleAverage = "simpleAverage"
    case bestResponse = "bestResponse"
    case concatenate = "concatenate"
}

/// Response ranking criteria
enum RankingCriteria: String, CaseIterable {
    case confidence = "confidence"
    case contentLength = "contentLength"
    case timestamp = "timestamp"
    case quality = "quality"
}

/// Response format types
enum ResponseFormat: String, CaseIterable {
    case markdown = "markdown"
    case plainText = "plainText"
    case html = "html"
    case json = "json"
}

// MARK: - AI Response Processor

/// Processes AI responses including validation, transformation, and analysis
@MainActor
final class AIResponseProcessor: AIResponseProcessorProtocol, ObservableObject {
    
    // MARK: - Published Properties
    
    @Published private(set) var processedResponses: [String: AIResponse] = [:]
    @Published private(set) var responseCache: [String: AIResponse] = [:]
    @Published private(set) var processingMetrics: [String: Double] = [:]
    @Published private(set) var processedResponseCount: UInt64 = 0
    @Published private(set) var averageProcessingTime: TimeInterval = 0.0
    @Published private(set) var validationSuccessRate: Double = 1.0
    @Published private(set) var formatSuccessRate: Double = 1.0
    
    // MARK: - Private Properties
    
    private let cache = NSCache<NSString, AIResponse>()
    private let processingQueue = DispatchQueue(label: "ai.response.processing", qos: .userInitiated)
    
    // MARK: - Initialization
    
    init() {
        setupCache()
    }
    
    // MARK: - Public Methods
    
    /// Processes an AI response
    /// - Parameter response: The response to process
    /// - Returns: The processed response
    func processResponse(_ response: AIResponse) -> AIResponse {
        let processedResponse = processResponseInternal(response)
        let key = UUID().uuidString
        processedResponses[key] = processedResponse
        return processedResponse
    }
    
    /// Validates an AI response
    /// - Parameter response: The response to validate
    /// - Returns: True if the response is valid
    func validateResponse(_ response: AIResponse) -> Bool {
        // Basic validation
        guard response.confidence >= 0.0 && response.confidence <= 1.0 else {
            return false
        }
        
        // Content validation
        if let content = response.content as? String {
            return !content.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
        
        // Structured data validation
        if let content = response.content as? [String: Any] {
            return !content.isEmpty
        }
        
        return true
    }
    
    /// Filters responses by minimum confidence
    /// - Parameters:
    ///   - responses: Array of responses to filter
    ///   - minConfidence: Minimum confidence threshold
    /// - Returns: Filtered array of responses
    func filterResponses(_ responses: [AIResponse], minConfidence: Double) -> [AIResponse] {
        return responses.filter { $0.confidence >= minConfidence }
    }
    
    /// Transforms a response using the specified transformation
    /// - Parameters:
    ///   - response: The response to transform
    ///   - transformation: The transformation to apply
    /// - Returns: The transformed response
    func transformResponse(_ response: AIResponse, transformation: ResponseTransformation) -> AIResponse {
        guard let content = response.content as? String else {
            return response
        }
        
        let transformedContent: String
        
        switch transformation {
        case .toLowerCase:
            transformedContent = content.lowercased()
        case .toUpperCase:
            transformedContent = content.uppercased()
        case .trimWhitespace:
            transformedContent = content.trimmingCharacters(in: .whitespacesAndNewlines)
        case .capitalize:
            transformedContent = content.capitalized
        }
        
        return AIResponse(
            content: transformedContent,
            type: response.type,
            confidence: response.confidence,
            metadata: response.metadata
        )
    }
    
    /// Aggregates multiple responses using the specified strategy
    /// - Parameters:
    ///   - responses: Array of responses to aggregate
    ///   - strategy: The aggregation strategy to use
    /// - Returns: The aggregated response
    func aggregateResponses(_ responses: [AIResponse], strategy: AggregationStrategy) -> AIResponse {
        guard !responses.isEmpty else {
            return AIResponse(content: "No responses to aggregate", type: .error, confidence: 0.0)
        }
        
        switch strategy {
        case .confidenceWeighted:
            return aggregateByConfidenceWeighted(responses)
        case .simpleAverage:
            return aggregateBySimpleAverage(responses)
        case .bestResponse:
            return aggregateByBestResponse(responses)
        case .concatenate:
            return aggregateByConcatenation(responses)
        }
    }
    
    /// Checks if a response is an error response
    /// - Parameter response: The response to check
    /// - Returns: True if the response is an error
    func isErrorResponse(_ response: AIResponse) -> Bool {
        return response.type == .error || response.confidence == 0.0
    }
    
    /// Formats a response using the specified format
    /// - Parameters:
    ///   - response: The response to format
    ///   - format: The format to apply
    /// - Returns: The formatted response
    func formatResponse(_ response: AIResponse, format: ResponseFormat) -> AIResponse {
        guard let content = response.content as? String else {
            return response
        }
        
        let formattedContent: String
        
        switch format {
        case .markdown:
            formattedContent = formatAsMarkdown(content)
        case .plainText:
            formattedContent = content
        case .html:
            formattedContent = formatAsHTML(content)
        case .json:
            formattedContent = formatAsJSON(content)
        }
        
        return AIResponse(
            content: formattedContent,
            type: .formatted,
            confidence: response.confidence,
            metadata: response.metadata
        )
    }
    
    /// Caches a response with the specified key
    /// - Parameters:
    ///   - response: The response to cache
    ///   - key: The cache key
    func cacheResponse(_ response: AIResponse, for key: String) {
        responseCache[key] = response
        cache.setObject(response, forKey: key as NSString)
    }
    
    /// Retrieves a cached response by key
    /// - Parameter key: The cache key
    /// - Returns: The cached response, or nil if not found
    func getCachedResponse(for key: String) -> AIResponse? {
        return responseCache[key] ?? cache.object(forKey: key as NSString)
    }
    
    /// Analyzes the quality of a response
    /// - Parameter response: The response to analyze
    /// - Returns: Quality score between 0.0 and 1.0
    func analyzeResponseQuality(_ response: AIResponse) -> Double {
        var qualityScore = response.confidence
        
        // Content length factor
        if let content = response.content as? String {
            let length = content.count
            if length > 100 {
                qualityScore += 0.1
            } else if length < 10 {
                qualityScore -= 0.2
            }
        }
        
        // Type factor
        switch response.type {
        case .structured:
            qualityScore += 0.1
        case .formatted:
            qualityScore += 0.05
        case .error:
            qualityScore -= 0.5
        case .text:
            break
        }
        
        // Metadata factor
        if let metadata = response.metadata, !metadata.isEmpty {
            qualityScore += 0.05
        }
        
        return max(0.0, min(1.0, qualityScore))
    }
    
    /// Extracts metadata from a response
    /// - Parameter response: The response to extract metadata from
    /// - Returns: Dictionary of metadata
    func extractMetadata(from response: AIResponse) -> [String: Any] {
        return response.metadata ?? [:]
    }
    
    /// Normalizes a response (trims whitespace, etc.)
    /// - Parameter response: The response to normalize
    /// - Returns: The normalized response
    func normalizeResponse(_ response: AIResponse) -> AIResponse {
        guard let content = response.content as? String else {
            return response
        }
        
        let normalizedContent = content.trimmingCharacters(in: .whitespacesAndNewlines)
        
        return AIResponse(
            content: normalizedContent,
            type: response.type,
            confidence: response.confidence,
            metadata: response.metadata
        )
    }
    
    /// Ranks responses by the specified criteria
    /// - Parameters:
    ///   - responses: Array of responses to rank
    ///   - criteria: The ranking criteria
    /// - Returns: Sorted array of responses
    func rankResponses(_ responses: [AIResponse], by criteria: RankingCriteria) -> [AIResponse] {
        return responses.sorted { first, second in
            switch criteria {
            case .confidence:
                return first.confidence > second.confidence
            case .contentLength:
                let firstLength = (first.content as? String)?.count ?? 0
                let secondLength = (second.content as? String)?.count ?? 0
                return firstLength > secondLength
            case .timestamp:
                // For now, use confidence as timestamp proxy
                return first.confidence > second.confidence
            case .quality:
                let firstQuality = analyzeResponseQuality(first)
                let secondQuality = analyzeResponseQuality(second)
                return firstQuality > secondQuality
            }
        }
    }
    
    /// Merges multiple responses using the specified strategy
    /// - Parameters:
    ///   - responses: Array of responses to merge
    ///   - strategy: The merge strategy
    /// - Returns: The merged response
    func mergeResponses(_ responses: [AIResponse], strategy: AggregationStrategy) -> AIResponse {
        return aggregateResponses(responses, strategy: strategy)
    }
    
    /// Processes a response with a timeout
    /// - Parameters:
    ///   - response: The response to process
    ///   - timeout: The timeout in seconds
    /// - Returns: The processed response or original if timeout occurs
    func processResponseWithTimeout(_ response: AIResponse, timeout: TimeInterval) -> AIResponse {
        let semaphore = DispatchSemaphore(value: 0)
        var processedResponse: AIResponse?
        
        Task { @MainActor in
            processedResponse = self.processResponseInternal(response)
            semaphore.signal()
        }
        
        let result = semaphore.wait(timeout: .now() + timeout)
        
        if result == .timedOut {
            return response // Return original if timeout occurs
        }
        
        return processedResponse ?? response
    }
    
    // MARK: - Private Methods
    
    private func setupCache() {
        cache.countLimit = 100
        cache.totalCostLimit = 50 * 1024 * 1024 // 50 MB
    }
    
    private func processResponseInternal(_ response: AIResponse) -> AIResponse {
        // Basic processing - normalize and validate
        var processedResponse = normalizeResponse(response)
        
        // Apply quality improvements if needed
        if processedResponse.confidence < 0.5 {
            processedResponse = AIResponse(
                content: "Low confidence response: \(processedResponse.content)",
                type: processedResponse.type,
                confidence: processedResponse.confidence,
                metadata: processedResponse.metadata
            )
        }
        
        return processedResponse
    }
    
    private func aggregateByConfidenceWeighted(_ responses: [AIResponse]) -> AIResponse {
        let totalConfidence = responses.reduce(0.0) { $0 + $1.confidence }
        let weightedContent = responses.reduce("") { result, response in
            let _ = response.confidence / totalConfidence // Weight calculation for future use
            let content = response.content as? String ?? ""
            return result + (result.isEmpty ? "" : " ") + content
        }
        
        let averageConfidence = totalConfidence / Double(responses.count)
        
        return AIResponse(
            content: weightedContent,
            type: .text,
            confidence: averageConfidence
        )
    }
    
    private func aggregateBySimpleAverage(_ responses: [AIResponse]) -> AIResponse {
        let averageConfidence = responses.reduce(0.0) { $0 + $1.confidence } / Double(responses.count)
        let content = responses.compactMap { $0.content as? String }.joined(separator: " ")
        
        return AIResponse(
            content: content,
            type: .text,
            confidence: averageConfidence
        )
    }
    
    private func aggregateByBestResponse(_ responses: [AIResponse]) -> AIResponse {
        return responses.max { $0.confidence < $1.confidence } ?? responses.first ?? AIResponse(content: "No valid responses", type: .error, confidence: 0.0)
    }
    
    private func aggregateByConcatenation(_ responses: [AIResponse]) -> AIResponse {
        let content = responses.compactMap { $0.content as? String }.joined(separator: "\n")
        let averageConfidence = responses.reduce(0.0) { $0 + $1.confidence } / Double(responses.count)
        
        return AIResponse(
            content: content,
            type: .text,
            confidence: averageConfidence
        )
    }
    
    private func formatAsMarkdown(_ content: String) -> String {
        // Simple markdown formatting
        let lines = content.components(separatedBy: .newlines)
        let formattedLines = lines.map { line in
            let trimmed = line.trimmingCharacters(in: .whitespaces)
            if trimmed.isEmpty { return "" }
            if trimmed.hasPrefix("#") { return line }
            if trimmed.hasPrefix("-") { return line }
            return "- \(trimmed)"
        }
        return formattedLines.joined(separator: "\n")
    }
    
    private func formatAsHTML(_ content: String) -> String {
        // Simple HTML formatting
        let escaped = content.replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "<", with: "&lt;")
            .replacingOccurrences(of: ">", with: "&gt;")
        
        return "<div class=\"ai-response\">\(escaped)</div>"
    }
    
    private func formatAsJSON(_ content: String) -> String {
        let json: [String: Any] = ["content": content, "type": "text", "formatted": true]
        
        if let data = try? JSONSerialization.data(withJSONObject: json),
           let jsonString = String(data: data, encoding: .utf8) {
            return jsonString
        }
        
        return "{\"error\": \"Failed to format as JSON\"}"
    }
    
    // MARK: - Protocol Required Methods
    
    func processResponse(_ response: AIResponse) async throws -> AIResponse {
        return processResponseInternal(response)
    }
    
    func formatResponse(_ response: AIResponse) async -> String {
        let formattedResponse = formatResponse(response, format: .plainText)
        if let content = formattedResponse.content as? String {
            return content
        }
        return "Formatted response"
    }
    
    func validateResponse(_ response: AIResponse) async -> AIResponseValidationResult {
        let isValid = response.confidence > 0.3 && !(response.content as? String ?? "").isEmpty
        let validationErrors = isValid ? [] : ["Low confidence", "Empty content"]
        let confidence = response.confidence
        let recommendations = isValid ? [] : ["Increase confidence", "Provide more content"]
        
        return AIResponseValidationResult(
            isValid: isValid,
            validationErrors: validationErrors,
            confidence: confidence,
            recommendations: recommendations
        )
    }
    
    func initialize() async throws {
        setupCache()
        print("AIResponseProcessor initialized")
    }
    
    func resetToDefaults() async {
        cache.removeAllObjects()
        setupCache()
    }
    
    func performDiagnostics() async -> AIResponseDiagnostics {
        return AIResponseDiagnostics(
            processedResponses: Int(processedResponseCount),
            averageProcessingTime: averageProcessingTime,
            validationSuccessRate: validationSuccessRate,
            formatSuccessRate: formatSuccessRate
        )
    }
}
