import Foundation

/// MCP Resource definition
public struct MCPResource: Codable, Identifiable, Equatable {
    public let uri: String
    public let name: String
    public let description: String?
    public let mimeType: String?
    
    public var id: String { uri }
    
    public init(uri: String, name: String, description: String? = nil, mimeType: String? = nil) {
        self.uri = uri
        self.name = name
        self.description = description
        self.mimeType = mimeType
    }
}

/// Resource type identifiers
public enum MCPResourceType: String {
    case task
    case project
    case note
    
    public var uriPrefix: String {
        return "sirimacapp://\(rawValue)"
    }
    
    public func uri(for id: String) -> String {
        return "\(uriPrefix)/\(id)"
    }
}

/// Resource contents
public struct MCPResourceContents: Codable {
    public let uri: String
    public let mimeType: String
    public let text: String?
    public let blob: String?
    
    public init(uri: String, mimeType: String, text: String? = nil, blob: String? = nil) {
        self.uri = uri
        self.mimeType = mimeType
        self.text = text
        self.blob = blob
    }
}

/// List resources request parameters
public struct MCPListResourcesParams: Codable {
    public init() {}
}

/// List resources response
public struct MCPListResourcesResponse: Codable {
    public let resources: [MCPResource]
    
    public init(resources: [MCPResource]) {
        self.resources = resources
    }
}

/// Read resource request parameters
public struct MCPReadResourceParams: Codable {
    public let uri: String
    
    public init(uri: String) {
        self.uri = uri
    }
}

/// Read resource response
public struct MCPReadResourceResponse: Codable {
    public let contents: [MCPResourceContents]
    
    public init(contents: [MCPResourceContents]) {
        self.contents = contents
    }
}

/// Resource helper utilities
public struct MCPResourceBuilder {
    /// Create a task resource URI
    public static func taskURI(id: String) -> String {
        return MCPResourceType.task.uri(for: id)
    }
    
    /// Create a project resource URI
    public static func projectURI(id: String) -> String {
        return MCPResourceType.project.uri(for: id)
    }
    
    /// Create a note resource URI
    public static func noteURI(id: String) -> String {
        return MCPResourceType.note.uri(for: id)
    }
    
    /// Parse URI to extract type and ID
    public static func parseURI(_ uri: String) -> (type: MCPResourceType, id: String)? {
        guard let url = URL(string: uri),
              url.scheme == "sirimacapp",
              let typeString = url.host,
              let type = MCPResourceType(rawValue: typeString) else {
            return nil
        }
        
        let id = url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        return (type: type, id: id)
    }
}

