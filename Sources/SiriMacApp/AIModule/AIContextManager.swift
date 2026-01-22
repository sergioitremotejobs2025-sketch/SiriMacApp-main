import Foundation
import SwiftUI

// MARK: - AI Context Types

/// Represents an AI context with metadata and configuration
public final class AIContext: Identifiable {
    public let id: UUID
    let name: String
    let description: String
    let type: ContextType
    let metadata: [String: Any]
    let createdAt: Date
    let updatedAt: Date
    let isArchived: Bool
    
    init(
        id: UUID = UUID(),
        name: String,
        description: String,
        type: ContextType,
        metadata: [String: Any] = [:],
        createdAt: Date = Date(),
        updatedAt: Date = Date(),
        isArchived: Bool = false
    ) {
        self.id = id
        self.name = name
        self.description = description
        self.type = type
        self.metadata = metadata
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.isArchived = isArchived
    }
}

/// Types of AI contexts
public enum ContextType: String, CaseIterable, Codable {
    case general = "general"
    case conversation = "conversation"
    case task = "task"
    case project = "project"
    case testing = "testing"
    case analysis = "analysis"
    case training = "training"
    case deployment = "deployment"
    case monitoring = "monitoring"
}

/// Context export/import formats
enum ContextFormat: String, CaseIterable {
    case json = "json"
    case xml = "xml"
    case yaml = "yaml"
    case csv = "csv"
}

/// Context statistics
struct ContextStatistics {
    let totalContexts: Int
    let contextsByType: [ContextType: Int]
    let archivedContexts: Int
    let activeContexts: Int
    let averageContextAge: TimeInterval
}

// MARK: - AI Context Manager

/// Manages AI contexts including creation, retrieval, and lifecycle management
@MainActor
final class AIContextManager: AIContextManagerProtocol, ObservableObject {
    
    // MARK: - Published Properties
    
    @Published private(set) var contexts: [UUID: AIContext] = [:]
    @Published private(set) var archivedContexts: [UUID: AIContext] = [:]
    @Published private(set) var contextDependencies: [UUID: Set<UUID>] = [:]
    
    // MARK: - Private Properties
    
    private let storage = NSCache<NSString, AIContext>()
    private let fileManager = FileManager.default
    private let documentsPath: String
    
    // MARK: - Initialization
    
    init() {
        self.documentsPath = NSSearchPathForDirectoriesInDomains(.documentDirectory, .userDomainMask, true).first ?? ""
        setupStorage()
        loadContextsFromDisk()
    }
    
    // MARK: - Public Methods
    
    /// Creates a new AI context
    /// - Parameter context: The context to create
    /// - Returns: True if creation was successful
    func createContext(_ context: AIContext) -> Bool {
        guard validateContext(context) else {
            return false
        }
        
        contexts[context.id] = context
        saveContextsToDisk()
        return true
    }
    
    /// Retrieves a context by ID
    /// - Parameter id: The context ID
    /// - Returns: The context, or nil if not found
    func getContext(_ id: UUID) -> AIContext? {
        return contexts[id] ?? archivedContexts[id]
    }
    
    /// Updates an existing context
    /// - Parameter context: The updated context
    /// - Returns: True if update was successful
    func updateContext(_ context: AIContext) -> Bool {
        guard contexts[context.id] != nil else {
            return false
        }
        
        let updatedContext = AIContext(
            id: context.id,
            name: context.name,
            description: context.description,
            type: context.type,
            metadata: context.metadata,
            createdAt: context.createdAt,
            updatedAt: Date(),
            isArchived: context.isArchived
        )
        
        contexts[context.id] = updatedContext
        saveContextsToDisk()
        return true
    }
    
    /// Deletes a context
    /// - Parameter id: The context ID to delete
    /// - Returns: True if deletion was successful
    func deleteContext(_ id: UUID) -> Bool {
        guard contexts[id] != nil else {
            return false
        }
        
        contexts.removeValue(forKey: id)
        contextDependencies.removeValue(forKey: id)
        saveContextsToDisk()
        return true
    }
    
    /// Lists all active contexts
    /// - Returns: Array of active contexts
    func listContexts() -> [AIContext] {
        return Array(contexts.values).sorted { $0.updatedAt > $1.updatedAt }
    }
    
    /// Gets contexts filtered by type
    /// - Parameter type: The context type to filter by
    /// - Returns: Array of contexts of the specified type
    func getContextsByType(_ type: ContextType) -> [AIContext] {
        return contexts.values.filter { $0.type == type }
    }
    
    /// Searches contexts by query
    /// - Parameter query: The search query
    /// - Returns: Array of matching contexts
    func searchContexts(query: String) -> [AIContext] {
        let lowercasedQuery = query.lowercased()
        return contexts.values.filter { context in
            context.name.lowercased().contains(lowercasedQuery) ||
            context.description.lowercased().contains(lowercasedQuery) ||
            context.type.rawValue.lowercased().contains(lowercasedQuery)
        }
    }
    
    /// Merges multiple contexts into one
    /// - Parameters:
    ///   - contextIds: Array of context IDs to merge
    ///   - newName: Name for the merged context
    /// - Returns: The merged context, or nil if merge failed
    func mergeContexts(_ contextIds: [UUID], newName: String) -> AIContext? {
        guard !contextIds.isEmpty else { return nil }
        
        let contextsToMerge = contextIds.compactMap { getContext($0) }
        guard !contextsToMerge.isEmpty else { return nil }
        
        let mergedMetadata = contextsToMerge.reduce(into: [String: Any]()) { result, context in
            for (key, value) in context.metadata {
                result[key] = value
            }
        }
        
        let mergedDescription = contextsToMerge.map { $0.description }.joined(separator: "; ")
        let mergedType = contextsToMerge.first?.type ?? .conversation
        
        let mergedContext = AIContext(
            name: newName,
            description: mergedDescription,
            type: mergedType,
            metadata: mergedMetadata
        )
        
        // Delete original contexts and create merged one
        for contextId in contextIds {
            _ = deleteContext(contextId)
        }
        
        _ = createContext(mergedContext)
        return mergedContext
    }
    
    /// Clones an existing context
    /// - Parameters:
    ///   - contextId: The context ID to clone
    ///   - newName: Name for the cloned context
    /// - Returns: The cloned context, or nil if cloning failed
    func cloneContext(_ contextId: UUID, newName: String) -> AIContext? {
        guard let originalContext = getContext(contextId) else {
            return nil
        }
        
        let clonedContext = AIContext(
            name: newName,
            description: originalContext.description,
            type: originalContext.type,
            metadata: originalContext.metadata
        )
        
        _ = createContext(clonedContext)
        return clonedContext
    }
    
    /// Validates a context
    /// - Parameter context: The context to validate
    /// - Returns: True if the context is valid
    func validateContext(_ context: AIContext) -> Bool {
        guard !context.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return false
        }
        
        guard !context.description.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
            return false
        }
        
        return true
    }
    
    /// Exports a context to the specified format
    /// - Parameters:
    ///   - contextId: The context ID to export
    ///   - format: The export format
    /// - Returns: The exported data as a string
    func exportContext(_ contextId: UUID, format: ContextFormat) -> String? {
        guard let context = getContext(contextId) else {
            return nil
        }
        
        switch format {
        case .json:
            return exportToJSON(context)
        case .xml:
            return exportToXML(context)
        case .yaml:
            return exportToYAML(context)
        case .csv:
            return exportToCSV(context)
        }
    }
    
    /// Imports a context from the specified format
    /// - Parameters:
    ///   - data: The data to import
    ///   - format: The import format
    /// - Returns: The imported context, or nil if import failed
    func importContext(_ data: String, format: ContextFormat) -> AIContext? {
        switch format {
        case .json:
            return importFromJSON(data)
        case .xml:
            return importFromXML(data)
        case .yaml:
            return importFromYAML(data)
        case .csv:
            return importFromCSV(data)
        }
    }
    
    /// Archives a context
    /// - Parameter contextId: The context ID to archive
    /// - Returns: True if archiving was successful
    func archiveContext(_ contextId: UUID) -> Bool {
        guard let context = contexts[contextId] else {
            return false
        }
        
        let archivedContext = AIContext(
            id: context.id,
            name: context.name,
            description: context.description,
            type: context.type,
            metadata: context.metadata,
            createdAt: context.createdAt,
            updatedAt: Date(),
            isArchived: true
        )
        
        contexts.removeValue(forKey: contextId)
        archivedContexts[contextId] = archivedContext
        saveContextsToDisk()
        return true
    }
    
    /// Restores an archived context
    /// - Parameter contextId: The context ID to restore
    /// - Returns: True if restoration was successful
    func restoreContext(_ contextId: UUID) -> Bool {
        guard let context = archivedContexts[contextId] else {
            return false
        }
        
        let restoredContext = AIContext(
            id: context.id,
            name: context.name,
            description: context.description,
            type: context.type,
            metadata: context.metadata,
            createdAt: context.createdAt,
            updatedAt: Date(),
            isArchived: false
        )
        
        archivedContexts.removeValue(forKey: contextId)
        contexts[contextId] = restoredContext
        saveContextsToDisk()
        return true
    }
    
    /// Checks if a context is archived
    /// - Parameter contextId: The context ID to check
    /// - Returns: True if the context is archived
    func isContextArchived(_ contextId: UUID) -> Bool {
        return archivedContexts[contextId] != nil
    }
    
    /// Gets context statistics
    /// - Returns: Context statistics
    func getContextStatistics() -> ContextStatistics {
        let totalContexts = contexts.count + archivedContexts.count
        let contextsByType = Dictionary(grouping: contexts.values, by: { $0.type })
            .mapValues { $0.count }
        let archivedContexts = self.archivedContexts.count
        let activeContexts = contexts.count
        
        let allContexts = Array(contexts.values) + Array(self.archivedContexts.values)
        let averageAge = allContexts.isEmpty ? 0 : allContexts.reduce(0) { $0 + Date().timeIntervalSince($1.createdAt) } / Double(allContexts.count)
        
        return ContextStatistics(
            totalContexts: totalContexts,
            contextsByType: contextsByType,
            archivedContexts: archivedContexts,
            activeContexts: activeContexts,
            averageContextAge: averageAge
        )
    }
    
    /// Adds a dependency between contexts
    /// - Parameters:
    ///   - childContextId: The child context ID
    ///   - dependsOn: The parent context ID
    /// - Returns: True if dependency was added successfully
    func addContextDependency(_ childContextId: UUID, dependsOn parentContextId: UUID) -> Bool {
        guard contexts[childContextId] != nil && contexts[parentContextId] != nil else {
            return false
        }
        
        if contextDependencies[childContextId] == nil {
            contextDependencies[childContextId] = []
        }
        
        contextDependencies[childContextId]?.insert(parentContextId)
        return true
    }
    
    /// Gets dependencies for a context
    /// - Parameter contextId: The context ID
    /// - Returns: Set of dependency context IDs
    func getContextDependencies(_ contextId: UUID) -> Set<UUID> {
        return contextDependencies[contextId] ?? []
    }
    
    // MARK: - Private Methods
    
    private func setupStorage() {
        storage.countLimit = 100
        storage.totalCostLimit = 50 * 1024 * 1024 // 50 MB
    }
    
    private func saveContextsToDisk() {
        // Implementation for persistent storage
        // This would typically save to UserDefaults, Core Data, or files
    }
    
    private func loadContextsFromDisk() {
        // Implementation for loading from persistent storage
        // This would typically load from UserDefaults, Core Data, or files
    }
    
    private func exportToJSON(_ context: AIContext) -> String? {
        let exportData: [String: Any] = [
            "name": context.name,
            "description": context.description,
            "type": context.type.rawValue,
            "metadata": context.metadata,
            "createdAt": ISO8601DateFormatter().string(from: context.createdAt),
            "updatedAt": ISO8601DateFormatter().string(from: context.updatedAt)
        ]
        
        if let data = try? JSONSerialization.data(withJSONObject: exportData),
           let jsonString = String(data: data, encoding: .utf8) {
            return jsonString
        }
        
        return nil
    }
    
    private func exportToXML(_ context: AIContext) -> String? {
        let xmlString = """
        <?xml version="1.0" encoding="UTF-8"?>
        <context>
            <name>\(context.name)</name>
            <description>\(context.description)</description>
            <type>\(context.type.rawValue)</type>
            <createdAt>\(ISO8601DateFormatter().string(from: context.createdAt))</createdAt>
            <updatedAt>\(ISO8601DateFormatter().string(from: context.updatedAt))</updatedAt>
        </context>
        """
        return xmlString
    }
    
    private func exportToYAML(_ context: AIContext) -> String? {
        let yamlString = """
        name: \(context.name)
        description: \(context.description)
        type: \(context.type.rawValue)
        createdAt: \(ISO8601DateFormatter().string(from: context.createdAt))
        updatedAt: \(ISO8601DateFormatter().string(from: context.updatedAt))
        """
        return yamlString
    }
    
    private func exportToCSV(_ context: AIContext) -> String? {
        let csvString = "name,description,type,createdAt,updatedAt\n"
        let dataRow = "\(context.name),\(context.description),\(context.type.rawValue),\(ISO8601DateFormatter().string(from: context.createdAt)),\(ISO8601DateFormatter().string(from: context.updatedAt))\n"
        return csvString + dataRow
    }
    
    private func importFromJSON(_ data: String) -> AIContext? {
        guard let jsonData = data.data(using: .utf8),
              let jsonObject = try? JSONSerialization.jsonObject(with: jsonData) as? [String: Any],
              let name = jsonObject["name"] as? String,
              let description = jsonObject["description"] as? String,
              let typeString = jsonObject["type"] as? String,
              let type = ContextType(rawValue: typeString) else {
            return nil
        }
        
        let metadata = jsonObject["metadata"] as? [String: Any] ?? [:]
        
        return AIContext(
            name: name,
            description: description,
            type: type,
            metadata: metadata
        )
    }
    
    private func importFromXML(_ data: String) -> AIContext? {
        // Simple XML parsing - in production, use proper XML parser
        let nameMatch = data.range(of: "<name>(.*?)</name>", options: .regularExpression)
        let descriptionMatch = data.range(of: "<description>(.*?)</description>", options: .regularExpression)
        let typeMatch = data.range(of: "<type>(.*?)</type>", options: .regularExpression)
        
        guard let nameRange = nameMatch,
              let descriptionRange = descriptionMatch,
              let typeRange = typeMatch else {
            return nil
        }
        
        let name = String(data[nameRange])
        let description = String(data[descriptionRange])
        let typeString = String(data[typeRange])
        
        guard let type = ContextType(rawValue: typeString) else {
            return nil
        }
        
        return AIContext(
            name: name,
            description: description,
            type: type,
            metadata: [:]
        )
    }
    
    private func importFromYAML(_ data: String) -> AIContext? {
        // Simple YAML parsing - in production, use proper YAML parser
        let lines = data.components(separatedBy: .newlines)
        var name = ""
        var description = ""
        var typeString = ""
        
        for line in lines {
            let components = line.components(separatedBy: ": ")
            guard components.count == 2 else { continue }
            
            let key = components[0].trimmingCharacters(in: .whitespaces)
            let value = components[1].trimmingCharacters(in: .whitespaces)
            
            switch key {
            case "name":
                name = value
            case "description":
                description = value
            case "type":
                typeString = value
            default:
                break
            }
        }
        
        guard !name.isEmpty, !description.isEmpty, !typeString.isEmpty,
              let type = ContextType(rawValue: typeString) else {
            return nil
        }
        
        return AIContext(
            name: name,
            description: description,
            type: type,
            metadata: [:]
        )
    }
    
    private func importFromCSV(_ data: String) -> AIContext? {
        let lines = data.components(separatedBy: .newlines)
        guard lines.count >= 2 else { return nil }
        
        let header = lines[0].components(separatedBy: ",")
        let dataRow = lines[1].components(separatedBy: ",")
        
        guard header.count == dataRow.count else { return nil }
        
        var name = ""
        var description = ""
        var typeString = ""
        
        for (index, headerField) in header.enumerated() {
            let value = dataRow[index].trimmingCharacters(in: .whitespaces)
            
            switch headerField.trimmingCharacters(in: .whitespaces) {
            case "name":
                name = value
            case "description":
                description = value
            case "type":
                typeString = value
            default:
                break
            }
        }
        
        guard !name.isEmpty, !description.isEmpty, !typeString.isEmpty,
              let type = ContextType(rawValue: typeString) else {
            return nil
        }
        
        return AIContext(
            name: name,
            description: description,
            type: type,
            metadata: [:]
        )
    }
    
    private func setupDefaultContexts() {
        // Create some default contexts
        let defaultContexts = [
            AIContext(
                name: "General",
                description: "General purpose context for various AI operations",
                type: .general,
                metadata: [:]
            ),
            AIContext(
                name: "Conversation",
                description: "Context for AI conversations",
                type: .conversation,
                metadata: [:]
            ),
            AIContext(
                name: "Task",
                description: "Context for task-related AI operations",
                type: .task,
                metadata: [:]
            )
        ]
        
        for context in defaultContexts {
            contexts[context.id] = context
        }
    }
    
    // MARK: - Protocol Required Methods
    
    func createContext(type: ContextType, metadata: [String: Any]) async throws -> AIContext {
        let context = AIContext(
            name: "Context_\(UUID().uuidString.prefix(8))",
            description: "Auto-generated context",
            type: type,
            metadata: metadata
        )
        
        contexts[context.id] = context
        return context
    }
    
    func getContexts(type: ContextType) async -> [AIContext] {
        return contexts.values.filter { $0.type == type }
    }
    
    func updateContext(_ context: AIContext) async -> Bool {
        contexts[context.id] = context
        return true
    }
    
    func initialize() async throws {
        setupDefaultContexts()
        print("AIContextManager initialized")
    }
    
    func resetToDefaults() async {
        contexts.removeAll()
        setupDefaultContexts()
    }
    
    func performDiagnostics() async -> AIContextDiagnostics {
        let contextsByType = Dictionary(grouping: contexts.values, by: { $0.type.rawValue })
            .mapValues { $0.count }
        
        return AIContextDiagnostics(
            totalContexts: contexts.count,
            contextsByType: contextsByType,
            lastContextUpdate: contexts.values.map { $0.updatedAt }.max(),
            contextUtilization: Double(contexts.count) / 100.0 // Assuming max 100 contexts
        )
    }
}
