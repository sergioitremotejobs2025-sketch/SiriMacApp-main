import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class AIContextManagerTests: XCTestCase {
    
    func testAIContextManagerExists() throws {
        // This test will fail until we create the component
        let manager = AIContextManager()
        XCTAssertNotNil(manager)
    }
    
    func testAIContextManagerCanCreateContext() throws {
        let manager = AIContextManager()
        let context = AIContext(
            id: UUID(),
            name: "Test Context",
            description: "A test context for AI operations",
            type: .conversation,
            metadata: ["key": "value"]
        )
        
        let success = manager.createContext(context)
        XCTAssertTrue(success)
    }
    
    func testAIContextManagerCanRetrieveContext() throws {
        let manager = AIContextManager()
        let contextId = UUID()
        let context = AIContext(
            id: contextId,
            name: "Test Context",
            description: "A test context for AI operations",
            type: .conversation,
            metadata: [:]
        )
        
        let createSuccess = manager.createContext(context)
        XCTAssertTrue(createSuccess)
        let retrievedContext = manager.getContext(contextId)
        XCTAssertNotNil(retrievedContext)
        XCTAssertEqual(retrievedContext?.name, "Test Context")
    }
    
    func testAIContextManagerCanUpdateContext() throws {
        let manager = AIContextManager()
        let contextId = UUID()
        let context = AIContext(
            id: contextId,
            name: "Original Name",
            description: "Original description",
            type: .conversation,
            metadata: [:]
        )
        
        let createSuccess = manager.createContext(context)
        XCTAssertTrue(createSuccess)
        
        let updatedContext = AIContext(
            id: contextId,
            name: "Updated Name",
            description: "Updated description",
            type: .conversation,
            metadata: ["updated": "true"]
        )
        
        let success = manager.updateContext(updatedContext)
        XCTAssertTrue(success)
        
        let retrievedContext = manager.getContext(contextId)
        XCTAssertEqual(retrievedContext?.name, "Updated Name")
        XCTAssertEqual(retrievedContext?.description, "Updated description")
    }
    
    func testAIContextManagerCanDeleteContext() throws {
        let manager = AIContextManager()
        let contextId = UUID()
        let context = AIContext(
            id: contextId,
            name: "Test Context",
            description: "A test context",
            type: .conversation,
            metadata: [:]
        )
        
        let createSuccess = manager.createContext(context)
        XCTAssertTrue(createSuccess)
        XCTAssertNotNil(manager.getContext(contextId))
        
        let success = manager.deleteContext(contextId)
        XCTAssertTrue(success)
        
        let retrievedContext = manager.getContext(contextId)
        XCTAssertNil(retrievedContext)
    }
    
    func testAIContextManagerCanListContexts() throws {
        let manager = AIContextManager()
        let context1 = AIContext(
            id: UUID(),
            name: "Context 1",
            description: "First context",
            type: .conversation,
            metadata: [:]
        )
        let context2 = AIContext(
            id: UUID(),
            name: "Context 2",
            description: "Second context",
            type: .task,
            metadata: [:]
        )
        
        _ = manager.createContext(context1)
        _ = manager.createContext(context2)
        
        let contexts = manager.listContexts()
        XCTAssertEqual(contexts.count, 2)
        XCTAssertTrue(contexts.contains { $0.name == "Context 1" })
        XCTAssertTrue(contexts.contains { $0.name == "Context 2" })
    }
    
    func testAIContextManagerCanFilterContextsByType() throws {
        let manager = AIContextManager()
        let conversationContext = AIContext(
            id: UUID(),
            name: "Conversation Context",
            description: "A conversation context",
            type: .conversation,
            metadata: [:]
        )
        let taskContext = AIContext(
            id: UUID(),
            name: "Task Context",
            description: "A task context",
            type: .task,
            metadata: [:]
        )
        
        _ = manager.createContext(conversationContext)
        _ = manager.createContext(taskContext)
        
        let conversationContexts = manager.getContextsByType(.conversation)
        XCTAssertEqual(conversationContexts.count, 1)
        XCTAssertEqual(conversationContexts.first?.type, .conversation)
        
        let taskContexts = manager.getContextsByType(.task)
        XCTAssertEqual(taskContexts.count, 1)
        XCTAssertEqual(taskContexts.first?.type, .task)
    }
    
    func testAIContextManagerCanSearchContexts() throws {
        let manager = AIContextManager()
        let context1 = AIContext(
            id: UUID(),
            name: "Project Alpha",
            description: "AI project management context",
            type: .project,
            metadata: [:]
        )
        let context2 = AIContext(
            id: UUID(),
            name: "Beta Testing",
            description: "Testing and validation context",
            type: .testing,
            metadata: [:]
        )
        
        _ = manager.createContext(context1)
        _ = manager.createContext(context2)
        
        let searchResults = manager.searchContexts(query: "project")
        XCTAssertEqual(searchResults.count, 1)
        XCTAssertEqual(searchResults.first?.name, "Project Alpha")
        
        let searchResults2 = manager.searchContexts(query: "testing")
        XCTAssertEqual(searchResults2.count, 1)
        XCTAssertEqual(searchResults2.first?.name, "Beta Testing")
    }
    
    func testAIContextManagerCanMergeContexts() throws {
        let manager = AIContextManager()
        let context1 = AIContext(
            id: UUID(),
            name: "Context A",
            description: "First context",
            type: .conversation,
            metadata: ["priority": "high"]
        )
        let context2 = AIContext(
            id: UUID(),
            name: "Context B",
            description: "Second context",
            type: .conversation,
            metadata: ["priority": "medium"]
        )
        
        _ = manager.createContext(context1)
        _ = manager.createContext(context2)
        
        let mergedContext = manager.mergeContexts([context1.id, context2.id], newName: "Merged Context")
        XCTAssertNotNil(mergedContext)
        XCTAssertEqual(mergedContext?.name, "Merged Context")
        XCTAssertEqual(mergedContext?.type, .conversation)
    }
    
    func testAIContextManagerCanCloneContext() throws {
        let manager = AIContextManager()
        let originalContext = AIContext(
            id: UUID(),
            name: "Original Context",
            description: "Original description",
            type: .conversation,
            metadata: ["key": "value"]
        )
        
        _ = manager.createContext(originalContext)
        
        let clonedContext = manager.cloneContext(originalContext.id, newName: "Cloned Context")
        XCTAssertNotNil(clonedContext)
        XCTAssertEqual(clonedContext?.name, "Cloned Context")
        XCTAssertEqual(clonedContext?.description, "Original description")
        XCTAssertEqual(clonedContext?.type, .conversation)
        XCTAssertEqual(clonedContext?.metadata["key"] as? String, "value")
    }
    
    func testAIContextManagerCanValidateContext() throws {
        let manager = AIContextManager()
        let validContext = AIContext(
            id: UUID(),
            name: "Valid Context",
            description: "A valid context",
            type: .conversation,
            metadata: [:]
        )
        
        let invalidContext = AIContext(
            id: UUID(),
            name: "",
            description: "",
            type: .conversation,
            metadata: [:]
        )
        
        XCTAssertTrue(manager.validateContext(validContext))
        XCTAssertFalse(manager.validateContext(invalidContext))
    }
    
    func testAIContextManagerCanExportContext() throws {
        let manager = AIContextManager()
        let context = AIContext(
            id: UUID(),
            name: "Export Test Context",
            description: "A context for export testing",
            type: .conversation,
            metadata: ["exportable": "true"]
        )
        
        _ = manager.createContext(context)
        
        let exportedData = manager.exportContext(context.id, format: .json)
        XCTAssertNotNil(exportedData)
        if let data = exportedData {
            XCTAssertTrue(data.contains("Export Test Context"))
        }
    }
    
    func testAIContextManagerCanImportContext() throws {
        let manager = AIContextManager()
        let importData = """
        {
            "name": "Imported Context",
            "description": "An imported context",
            "type": "conversation",
            "metadata": {"imported": "true"}
        }
        """
        
        let importedContext = manager.importContext(importData, format: .json)
        XCTAssertNotNil(importedContext)
        XCTAssertEqual(importedContext?.name, "Imported Context")
        XCTAssertEqual(importedContext?.description, "An imported context")
        XCTAssertEqual(importedContext?.type, .conversation)
    }
    
    func testAIContextManagerCanArchiveContext() throws {
        let manager = AIContextManager()
        let context = AIContext(
            id: UUID(),
            name: "Archive Test Context",
            description: "A context for archive testing",
            type: .conversation,
            metadata: [:]
        )
        
        _ = manager.createContext(context)
        XCTAssertFalse(manager.isContextArchived(context.id))
        
        let success = manager.archiveContext(context.id)
        XCTAssertTrue(success)
        XCTAssertTrue(manager.isContextArchived(context.id))
    }
    
    func testAIContextManagerCanRestoreContext() throws {
        let manager = AIContextManager()
        let context = AIContext(
            id: UUID(),
            name: "Restore Test Context",
            description: "A context for restore testing",
            type: .conversation,
            metadata: [:]
        )
        
        let createSuccess = manager.createContext(context)
        XCTAssertTrue(createSuccess)
        let archiveSuccess = manager.archiveContext(context.id)
        XCTAssertTrue(archiveSuccess)
        XCTAssertTrue(manager.isContextArchived(context.id))
        
        let success = manager.restoreContext(context.id)
        XCTAssertTrue(success)
        XCTAssertFalse(manager.isContextArchived(context.id))
    }
    
    func testAIContextManagerCanGetContextStatistics() throws {
        let manager = AIContextManager()
        let context1 = AIContext(
            id: UUID(),
            name: "Context 1",
            description: "First context",
            type: .conversation,
            metadata: [:]
        )
        let context2 = AIContext(
            id: UUID(),
            name: "Context 2",
            description: "Second context",
            type: .task,
            metadata: [:]
        )
        
        _ = manager.createContext(context1)
        _ = manager.createContext(context2)
        
        let stats = manager.getContextStatistics()
        XCTAssertEqual(stats.totalContexts, 2)
        XCTAssertEqual(stats.contextsByType[.conversation], 1)
        XCTAssertEqual(stats.contextsByType[.task], 1)
    }
    
    func testAIContextManagerCanHandleContextDependencies() throws {
        let manager = AIContextManager()
        let parentContext = AIContext(
            id: UUID(),
            name: "Parent Context",
            description: "Parent context",
            type: .project,
            metadata: [:]
        )
        let childContext = AIContext(
            id: UUID(),
            name: "Child Context",
            description: "Child context",
            type: .task,
            metadata: [:]
        )
        
        _ = manager.createContext(parentContext)
        _ = manager.createContext(childContext)
        
        let success = manager.addContextDependency(childContext.id, dependsOn: parentContext.id)
        XCTAssertTrue(success)
        
        let dependencies = manager.getContextDependencies(childContext.id)
        XCTAssertTrue(dependencies.contains(parentContext.id))
    }
}
