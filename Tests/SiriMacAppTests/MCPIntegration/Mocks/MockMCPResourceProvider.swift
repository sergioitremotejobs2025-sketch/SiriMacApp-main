import Foundation
@testable import SiriMacApp

/// Mock MCP Resource Provider for testing
@MainActor
public final class MockMCPResourceProvider: MCPResourceProvider {
    
    public var resourcesToReturn: [MCPResource] = []
    public var resourceContents: [String: MCPResourceContents] = [:]
    public var listResourcesCallCount = 0
    public var readResourceCallCount = 0
    public var readResourceURIs: [String] = []
    
    public init(resources: [MCPResource] = [], contents: [String: MCPResourceContents] = [:]) {
        self.resourcesToReturn = resources
        self.resourceContents = contents
    }
    
    public func listResources() async -> [MCPResource] {
        listResourcesCallCount += 1
        return resourcesToReturn
    }
    
    public func readResource(uri: String) async -> MCPResourceContents? {
        readResourceCallCount += 1
        readResourceURIs.append(uri)
        return resourceContents[uri]
    }
}

