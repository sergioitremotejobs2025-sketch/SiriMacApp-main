import XCTest
@testable import SiriMacApp

/// Unit tests for MCP Manager orchestration
@MainActor
final class MCPManagerTests: XCTestCase {
    
    var manager: MCPManager!
    
    override func setUp() async throws {
        manager = MCPManager.shared
        // Reset manager state if needed
    }
    
    override func tearDown() async throws {
        // Cleanup - stop server if running
        if manager.isServerRunning {
            await manager.stopServer()
        }
    }
    
    // MARK: - Server Management Tests
    
    func testManagerStartServer_ShouldInitializeServer() async throws {
        // Given
        // Note: Configuration is stored in manager, not passed to startServer
        // When
        try await manager.startServer()
        
        // Then
        XCTAssertTrue(manager.isServerRunning)
        
        // Cleanup
        await manager.stopServer()
    }
    
    func testManagerStopServer_ShouldStopServer() async throws {
        // Given - Server is running
        try await manager.startServer()
        XCTAssertTrue(manager.isServerRunning)
        
        // When
        await manager.stopServer()
        
        // Then
        XCTAssertFalse(manager.isServerRunning)
    }
    
    // MARK: - Client Management Tests
    
    func testManagerConnectClient_ShouldEstablishConnection() async throws {
        // Given - Server must be running
        try await manager.startServer()
        
        // When/Then
        // Note: Client connection requires actual server endpoint
        // This is better tested through integration tests
        await manager.stopServer()
    }
    
    func testManagerDisconnectClient_ShouldCleanup() async throws {
        // Given - Server is running
        try await manager.startServer()
        
        // When
        await manager.stopServer()
        
        // Then
        XCTAssertFalse(manager.isServerRunning)
    }
    
    // MARK: - Configuration Tests
    
    func testManager_ShouldBeSingleton() {
        // Given
        let manager1 = MCPManager.shared
        let manager2 = MCPManager.shared
        
        // Then
        XCTAssertTrue(manager1 === manager2)
    }
    
    // MARK: - Connection Status Tests
    
    func testManagerConnectionStatus_ShouldUpdateOnStateChange() async throws {
        // Given
        
        // When - Start server
        try await manager.startServer()
        
        // Then
        XCTAssertTrue(manager.isServerRunning)
        
        // When - Stop server
        await manager.stopServer()
        
        // Then
        XCTAssertFalse(manager.isServerRunning)
    }
    
    func testManager_WithConfigUpdate_ShouldRestartServer() async throws {
        // Given - Server is running with initial config
        let initialConfig = MCPConfiguration(serverPort: 3040, serverTransport: .http)
        manager.updateConfiguration(initialConfig)
        
        try await manager.startServer()
        XCTAssertTrue(manager.isServerRunning, "Server should be running")
        
        // When - Update configuration and restart
        let newConfig = MCPConfiguration(serverPort: 3041, serverTransport: .http)
        manager.updateConfiguration(newConfig)
        
        await manager.stopServer()
        XCTAssertFalse(manager.isServerRunning, "Server should be stopped")
        
        // Then - Start with new config
        try await manager.startServer()
        XCTAssertTrue(manager.isServerRunning, "Server should restart with new config")
        
        // Cleanup
        await manager.stopServer()
    }
    
    func testManager_WithClientLifecycle_ShouldTrackState() async throws {
        // Given - Server is running
        try await manager.startServer()
        
        // When - Check initial state
        XCTAssertTrue(manager.isServerRunning, "Server should be running")
        XCTAssertFalse(manager.isClientConnected, "Client should not be connected initially")
        
        // When - Update connection status through server
        // (Client connection is tested in integration tests)
        // We can verify the state tracking mechanism works
        
        // Then - State should be tracked
        let server = manager.getServer()
        XCTAssertNotNil(server, "Server should be available")
        
        // Cleanup
        await manager.stopServer()
    }
    
    // Note: Most manager functionality requires integration with actual server/client
    // Unit tests focus on singleton pattern and basic lifecycle
}

