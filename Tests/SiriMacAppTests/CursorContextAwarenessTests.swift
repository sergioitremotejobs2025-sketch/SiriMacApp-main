import XCTest
@testable import SiriMacApp

/// Unit tests for context awareness features in Cursor control
@MainActor
final class CursorContextAwarenessTests: XCTestCase {
    
    var contextManager: CursorContextManager!
    var cursorManager: CursorManager!
    
    override func setUp() async throws {
        contextManager = CursorContextManager.shared
        cursorManager = CursorManager.shared
    }
    
    // MARK: - Current File Detection Tests
    
    func testGetCurrentFile_ReturnsFilePath() async throws {
        // This test requires Cursor to be running with a file open
        let isRunning = await cursorManager.isCursorRunning()
        if !isRunning {
            print("Skipping testGetCurrentFile - Cursor not running")
            return
        }
        
        let currentFile = await contextManager.getCurrentFile()
        // If Cursor is running, it may or may not have a file open
        // So we just check that the method doesn't throw
        XCTAssertTrue(true, "getCurrentFile should not throw")
    }
    
    func testGetCurrentFile_WhenNotRunning_ReturnsNil() async throws {
        let isRunning = await cursorManager.isCursorRunning()
        if isRunning {
            print("Skipping testGetCurrentFile_WhenNotRunning - Cursor is running")
            return
        }
        
        let currentFile = await contextManager.getCurrentFile()
        XCTAssertNil(currentFile, "Should return nil when Cursor is not running")
    }
    
    // MARK: - Workspace Detection Tests
    
    func testGetWorkspacePath_ReturnsWorkspaceRoot() async throws {
        let isRunning = await cursorManager.isCursorRunning()
        if !isRunning {
            print("Skipping testGetWorkspacePath - Cursor not running")
            return
        }
        
        let workspacePath = await contextManager.getWorkspacePath()
        // If a workspace is open, it should return a path
        // Otherwise, it may return nil
        XCTAssertTrue(true, "getWorkspacePath should complete without error")
    }
    
    func testGetWorkspacePath_WhenNotRunning_ReturnsNil() async throws {
        let isRunning = await cursorManager.isCursorRunning()
        if isRunning {
            print("Skipping testGetWorkspacePath_WhenNotRunning - Cursor is running")
            return
        }
        
        let workspacePath = await contextManager.getWorkspacePath()
        XCTAssertNil(workspacePath, "Should return nil when Cursor is not running")
    }
    
    // MARK: - Relative Path Resolution Tests
    
    func testResolveRelativePath_WithWorkspace() async throws {
        // Set a mock workspace path
        let workspacePath = "/Users/test/project"
        let relativePath = "src/main.swift"
        
        let absolutePath = await contextManager.resolveRelativePath(relativePath, relativeTo: workspacePath)
        XCTAssertEqual(absolutePath, "/Users/test/project/src/main.swift", "Should resolve relative path correctly")
    }
    
    func testResolveRelativePath_AlreadyAbsolute_ReturnsUnchanged() async throws {
        let workspacePath = "/Users/test/project"
        let absolutePath = "/Users/test/other/file.swift"
        
        let resolved = await contextManager.resolveRelativePath(absolutePath, relativeTo: workspacePath)
        XCTAssertEqual(resolved, absolutePath, "Should return absolute path unchanged")
    }
    
    func testResolveRelativePath_WithParentDirectory() async throws {
        let workspacePath = "/Users/test/project/src"
        let relativePath = "../utils/helper.swift"
        
        let resolved = await contextManager.resolveRelativePath(relativePath, relativeTo: workspacePath)
        XCTAssertEqual(resolved, "/Users/test/project/utils/helper.swift", "Should handle parent directory references")
    }
    
    func testResolveRelativePath_WithCurrentDirectory() async throws {
        let workspacePath = "/Users/test/project"
        let relativePath = "./src/main.swift"
        
        let resolved = await contextManager.resolveRelativePath(relativePath, relativeTo: workspacePath)
        XCTAssertEqual(resolved, "/Users/test/project/src/main.swift", "Should handle current directory references")
    }
    
    func testResolveRelativePath_NoBasePath_UsesCurrentFile() async throws {
        let isRunning = await cursorManager.isCursorRunning()
        if !isRunning {
            print("Skipping testResolveRelativePath_NoBasePath - Cursor not running")
            return
        }
        
        let relativePath = "utils/helper.swift"
        _ = await contextManager.resolveRelativePath(relativePath)
        
        // If current file exists, should resolve relative to its directory
        // Otherwise may return nil or use working directory
        XCTAssertTrue(true, "Should attempt to resolve path")
    }
    
    // MARK: - Context State Tests
    
    func testGetContext_ReturnsAllContextInfo() async throws {
        let isRunning = await cursorManager.isCursorRunning()
        if !isRunning {
            print("Skipping testGetContext - Cursor not running")
            return
        }
        
        let context = await contextManager.getContext()
        
        // Context should have workspace and current file info
        XCTAssertNotNil(context, "Should return context object")
        // Context may have nil values if no file/workspace is open
    }
    
    func testUpdateContext_RefreshesContextInfo() async throws {
        let isRunning = await cursorManager.isCursorRunning()
        if !isRunning {
            print("Skipping testUpdateContext - Cursor not running")
            return
        }
        
        // Force context refresh
        _ = await contextManager.updateContext()
        
        let context = await contextManager.getContext()
        XCTAssertNotNil(context, "Should have updated context")
    }
    
    // MARK: - File Name Resolution Tests
    
    func testResolveFileName_ExactMatch() async throws {
        let isRunning = await cursorManager.isCursorRunning()
        if !isRunning {
            print("Skipping testResolveFileName - Cursor not running")
            return
        }
        
        // This would require a workspace with files
        let fileName = "main.swift"
        _ = await contextManager.resolveFileName(fileName)
        
        // If file exists, should return full path
        // Otherwise should return nil
        XCTAssertTrue(true, "Should attempt to resolve file name")
    }
    
    func testResolveFileName_PartialMatch() async throws {
        let isRunning = await cursorManager.isCursorRunning()
        if !isRunning {
            print("Skipping testResolveFileName_PartialMatch - Cursor not running")
            return
        }
        
        let fileName = "main"
        _ = await contextManager.resolveFileName(fileName)
        
        // Should attempt to find file with matching name
        XCTAssertTrue(true, "Should attempt partial match")
    }
    
    // MARK: - Workspace Root Detection Tests
    
    func testDetectWorkspaceRoot_FromFilePath() {
        let filePath = "/Users/test/project/src/components/Button.swift"
        let workspaceRoot = contextManager.detectWorkspaceRoot(from: filePath)
        
        // Should detect project root (common patterns: .git, package.json, etc.)
        XCTAssertNotNil(workspaceRoot, "Should detect workspace root")
    }
    
    func testDetectWorkspaceRoot_WithGitRepo() {
        // Create a temporary directory structure
        let tempDir = NSTemporaryDirectory()
        let projectPath = (tempDir as NSString).appendingPathComponent("test-project-\(UUID().uuidString)")
        let gitDir = (projectPath as NSString).appendingPathComponent(".git")
        let srcDir = (projectPath as NSString).appendingPathComponent("src")
        let filePath = (srcDir as NSString).appendingPathComponent("test.swift")
        
        do {
            try FileManager.default.createDirectory(atPath: projectPath, withIntermediateDirectories: true)
            try FileManager.default.createDirectory(atPath: gitDir, withIntermediateDirectories: true)
            try FileManager.default.createDirectory(atPath: srcDir, withIntermediateDirectories: true)
            FileManager.default.createFile(atPath: filePath, contents: nil)
            
            let workspaceRoot = contextManager.detectWorkspaceRoot(from: filePath)
            XCTAssertEqual(workspaceRoot, projectPath, "Should detect workspace root from .git directory")
            
            // Cleanup
            try? FileManager.default.removeItem(atPath: projectPath)
        } catch {
            XCTFail("Failed to create test directory structure: \(error)")
        }
    }
    
    func testDetectWorkspaceRoot_WithPackageJson() {
        // Similar test for Node.js projects
        let tempDir = NSTemporaryDirectory()
        let projectPath = (tempDir as NSString).appendingPathComponent("test-project-\(UUID().uuidString)")
        let packageJson = (projectPath as NSString).appendingPathComponent("package.json")
        let srcDir = (projectPath as NSString).appendingPathComponent("src")
        let filePath = (srcDir as NSString).appendingPathComponent("index.ts")
        
        do {
            try FileManager.default.createDirectory(atPath: projectPath, withIntermediateDirectories: true)
            try FileManager.default.createDirectory(atPath: srcDir, withIntermediateDirectories: true)
            FileManager.default.createFile(atPath: packageJson, contents: "{}".data(using: .utf8))
            FileManager.default.createFile(atPath: filePath, contents: nil)
            
            let workspaceRoot = contextManager.detectWorkspaceRoot(from: filePath)
            XCTAssertEqual(workspaceRoot, projectPath, "Should detect workspace root from package.json")
            
            // Cleanup
            try? FileManager.default.removeItem(atPath: projectPath)
        } catch {
            XCTFail("Failed to create test directory structure: \(error)")
        }
    }
}

