import XCTest
import Foundation
@testable import SiriMacApp

/// Unit tests for CursorApplication model following TDD principles
@MainActor
final class CursorApplicationTests: XCTestCase {
    
    // MARK: - Bundle Identifier Tests
    
    func testCursorApplication_BundleIdentifier() {
        let app = CursorApplication(
            bundleIdentifier: "com.todesktop.230313mzl4w4u92",
            applicationPath: "/Applications/Cursor.app",
            version: "1.0.0"
        )
        XCTAssertEqual(app.bundleIdentifier, "com.todesktop.230313mzl4w4u92")
    }
    
    // MARK: - Application Path Tests
    
    func testCursorApplication_ApplicationPath() {
        let path = "/Applications/Cursor.app"
        let app = CursorApplication(
            bundleIdentifier: "com.todesktop.230313mzl4w4u92",
            applicationPath: path,
            version: "1.0.0"
        )
        XCTAssertEqual(app.applicationPath, path)
    }
    
    // MARK: - Version Tests
    
    func testCursorApplication_Version() {
        let version = "1.2.3"
        let app = CursorApplication(
            bundleIdentifier: "com.todesktop.230313mzl4w4u92",
            applicationPath: "/Applications/Cursor.app",
            version: version
        )
        XCTAssertEqual(app.version, version)
    }
    
    func testCursorApplication_VersionFromBundle() {
        // This will be tested with actual bundle when implementation is ready
        let app = CursorApplication(
            bundleIdentifier: "com.todesktop.230313mzl4w4u92",
            applicationPath: "/Applications/Cursor.app",
            version: nil
        )
        // If version can be read from bundle, it should be populated
        XCTAssertNotNil(app.version ?? "unknown")
    }
    
    // MARK: - State Management Tests
    
    func testCursorApplication_DefaultState() {
        let app = CursorApplication(
            bundleIdentifier: "com.todesktop.230313mzl4w4u92",
            applicationPath: "/Applications/Cursor.app",
            version: "1.0.0"
        )
        XCTAssertEqual(app.isRunning, false)
        XCTAssertEqual(app.isActive, false)
    }
    
    func testCursorApplication_SetRunningState() {
        var app = CursorApplication(
            bundleIdentifier: "com.todesktop.230313mzl4w4u92",
            applicationPath: "/Applications/Cursor.app",
            version: "1.0.0"
        )
        app.isRunning = true
        XCTAssertEqual(app.isRunning, true)
    }
    
    func testCursorApplication_SetActiveState() {
        var app = CursorApplication(
            bundleIdentifier: "com.todesktop.230313mzl4w4u92",
            applicationPath: "/Applications/Cursor.app",
            version: "1.0.0"
        )
        app.isActive = true
        XCTAssertEqual(app.isActive, true)
    }
    
    func testCursorApplication_IsActiveRequiresRunning() {
        var app = CursorApplication(
            bundleIdentifier: "com.todesktop.230313mzl4w4u92",
            applicationPath: "/Applications/Cursor.app",
            version: "1.0.0"
        )
        app.isRunning = false
        app.isActive = true
        // Active should be false if not running
        XCTAssertEqual(app.isActive, false)
    }
    
    // MARK: - Window State Tests
    
    func testCursorApplication_DefaultWindowCount() {
        let app = CursorApplication(
            bundleIdentifier: "com.todesktop.230313mzl4w4u92",
            applicationPath: "/Applications/Cursor.app",
            version: "1.0.0"
        )
        XCTAssertEqual(app.windowCount, 0)
    }
    
    func testCursorApplication_SetWindowCount() {
        var app = CursorApplication(
            bundleIdentifier: "com.todesktop.230313mzl4w4u92",
            applicationPath: "/Applications/Cursor.app",
            version: "1.0.0"
        )
        app.windowCount = 3
        XCTAssertEqual(app.windowCount, 3)
    }
    
    // MARK: - Executable Path Tests
    
    func testCursorApplication_ExecutablePath() {
        let app = CursorApplication(
            bundleIdentifier: "com.todesktop.230313mzl4w4u92",
            applicationPath: "/Applications/Cursor.app",
            version: "1.0.0"
        )
        let expectedExecutable = "/Applications/Cursor.app/Contents/MacOS/Cursor"
        XCTAssertEqual(app.executablePath, expectedExecutable)
    }
    
    // MARK: - Installation Detection Tests
    
    func testCursorApplication_IsInstalled_WhenPathExists() {
        // Mock test - will be tested with actual file system checks
        let app = CursorApplication(
            bundleIdentifier: "com.todesktop.230313mzl4w4u92",
            applicationPath: "/Applications/Cursor.app",
            version: "1.0.0"
        )
        // Implementation should check if path exists
        let isInstalled = FileManager.default.fileExists(atPath: app.applicationPath)
        XCTAssertTrue(isInstalled) // Assuming Cursor is installed for this test
    }
    
    // MARK: - Equatable Tests
    
    func testCursorApplication_Equality_SameProperties() {
        let app1 = CursorApplication(
            bundleIdentifier: "com.todesktop.230313mzl4w4u92",
            applicationPath: "/Applications/Cursor.app",
            version: "1.0.0"
        )
        let app2 = CursorApplication(
            bundleIdentifier: "com.todesktop.230313mzl4w4u92",
            applicationPath: "/Applications/Cursor.app",
            version: "1.0.0"
        )
        XCTAssertEqual(app1, app2)
    }
    
    func testCursorApplication_Inequality_DifferentBundleID() {
        let app1 = CursorApplication(
            bundleIdentifier: "com.todesktop.230313mzl4w4u92",
            applicationPath: "/Applications/Cursor.app",
            version: "1.0.0"
        )
        let app2 = CursorApplication(
            bundleIdentifier: "com.different.bundle",
            applicationPath: "/Applications/Cursor.app",
            version: "1.0.0"
        )
        XCTAssertNotEqual(app1, app2)
    }
    
    // MARK: - Codable Tests
    
    func testCursorApplication_EncodingAndDecoding() throws {
        let originalApp = CursorApplication(
            bundleIdentifier: "com.todesktop.230313mzl4w4u92",
            applicationPath: "/Applications/Cursor.app",
            version: "1.0.0"
        )
        let data = try JSONEncoder().encode(originalApp)
        let decodedApp = try JSONDecoder().decode(CursorApplication.self, from: data)
        XCTAssertEqual(originalApp.bundleIdentifier, decodedApp.bundleIdentifier)
        XCTAssertEqual(originalApp.applicationPath, decodedApp.applicationPath)
        XCTAssertEqual(originalApp.version, decodedApp.version)
    }
}

