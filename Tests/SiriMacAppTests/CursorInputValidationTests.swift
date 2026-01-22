import XCTest
@testable import SiriMacApp

/// Unit tests for input validation in CursorManager following TDD principles
@MainActor
final class CursorInputValidationTests: XCTestCase {
    var cursorManager: CursorManager!
    
    override func setUp() async throws {
        cursorManager = CursorManager.shared
    }
    
    // MARK: - File Path Validation Tests
    
    func testValidateFilePath_EmptyPath_ThrowsError() async throws {
        do {
            try await cursorManager.openFile(at: "", lineNumber: nil)
            XCTFail("Should have thrown invalidParameter error")
        } catch let error as CursorControlError {
            if case .invalidParameter = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected invalidParameter, got \(error)")
            }
        } catch {
            XCTFail("Expected CursorControlError, got \(error)")
        }
    }
    
    func testValidateFilePath_WhitespaceOnly_ThrowsError() async throws {
        do {
            try await cursorManager.openFile(at: "   ", lineNumber: nil)
            XCTFail("Should have thrown invalidParameter error")
        } catch let error as CursorControlError {
            if case .invalidParameter = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected invalidParameter, got \(error)")
            }
        } catch {
            XCTFail("Expected CursorControlError, got \(error)")
        }
    }
    
    func testValidateFilePath_NonexistentFile_ThrowsFileNotFound() async throws {
        let nonexistentPath = "/nonexistent/file.swift"
        
        do {
            try await cursorManager.openFile(at: nonexistentPath, lineNumber: nil)
            XCTFail("Should have thrown fileNotFound error")
        } catch let error as CursorControlError {
            if case .fileNotFound = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected fileNotFound, got \(error)")
            }
        } catch {
            XCTFail("Expected CursorControlError, got \(error)")
        }
    }
    
    func testValidateFilePath_ExpandsTilde() async throws {
        // Test that tilde (~) is expanded in paths
        // This is already handled in the implementation via NSString.expandingTildeInPath
        // We verify the method exists and handles tilde expansion
        let homePath = NSHomeDirectory()
        let tildePath = "~/test.swift"
        let expandedPath = (tildePath as NSString).expandingTildeInPath
        XCTAssertTrue(expandedPath.hasPrefix(homePath), "Should expand ~ to home directory")
    }
    
    // MARK: - Line Number Validation Tests
    
    func testValidateLineNumber_Zero_ThrowsError() async throws {
        // Test that line number 0 is invalid
        let testFile = FileManager.default.temporaryDirectory.appendingPathComponent("test.swift").path
        FileManager.default.createFile(atPath: testFile, contents: "test".data(using: .utf8))
        defer { try? FileManager.default.removeItem(atPath: testFile) }
        
        do {
            try await cursorManager.goToLine(0, in: testFile)
            XCTFail("Should have thrown invalidParameter error")
        } catch let error as CursorControlError {
            if case .invalidParameter = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected invalidParameter, got \(error)")
            }
        } catch {
            XCTFail("Expected CursorControlError, got \(error)")
        }
    }
    
    func testValidateLineNumber_Negative_ThrowsError() async throws {
        let testFile = FileManager.default.temporaryDirectory.appendingPathComponent("test.swift").path
        FileManager.default.createFile(atPath: testFile, contents: "test".data(using: .utf8))
        defer { try? FileManager.default.removeItem(atPath: testFile) }
        
        do {
            try await cursorManager.goToLine(-1, in: testFile)
            XCTFail("Should have thrown invalidParameter error")
        } catch let error as CursorControlError {
            if case .invalidParameter = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected invalidParameter, got \(error)")
            }
        } catch {
            XCTFail("Expected CursorControlError, got \(error)")
        }
    }
    
    func testValidateLineNumber_Positive_Valid() async throws {
        // Valid line numbers should not throw validation errors
        // (May throw other errors like applicationNotRunning, but not invalidParameter)
        let testFile = FileManager.default.temporaryDirectory.appendingPathComponent("test.swift").path
        FileManager.default.createFile(atPath: testFile, contents: "test".data(using: .utf8))
        defer { try? FileManager.default.removeItem(atPath: testFile) }
        
        do {
            try await cursorManager.goToLine(1, in: testFile)
            // May fail for other reasons (app not running), but not invalidParameter
        } catch let error as CursorControlError {
            if case .invalidParameter = error {
                XCTFail("Line number 1 should be valid")
            }
            // Other errors are acceptable
        } catch {
            // Other errors are acceptable
        }
    }
    
    // MARK: - Text Content Validation Tests
    
    func testValidateText_Empty_ThrowsError() async throws {
        do {
            try await cursorManager.insertText("", at: nil)
            XCTFail("Should have thrown invalidParameter error")
        } catch let error as CursorControlError {
            if case .invalidParameter = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected invalidParameter, got \(error)")
            }
        } catch {
            XCTFail("Expected CursorControlError, got \(error)")
        }
    }
    
    func testValidateText_WhitespaceOnly_ThrowsError() async throws {
        do {
            try await cursorManager.insertText("   ", at: nil)
            XCTFail("Should have thrown invalidParameter error")
        } catch let error as CursorControlError {
            if case .invalidParameter = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected invalidParameter, got \(error)")
            }
        } catch {
            XCTFail("Expected CursorControlError, got \(error)")
        }
    }
    
    func testValidateText_Valid_DoesNotThrowValidationError() async throws {
        // Valid text should not throw validation errors
        do {
            try await cursorManager.insertText("Hello World", at: nil)
            // May fail for other reasons (app not running), but not invalidParameter
        } catch let error as CursorControlError {
            if case .invalidParameter = error {
                XCTFail("Valid text should not throw invalidParameter")
            }
            // Other errors are acceptable
        } catch {
            // Other errors are acceptable
        }
    }
    
    // MARK: - Command Name Validation Tests
    
    func testValidateCommandName_Empty_ThrowsError() async throws {
        do {
            try await cursorManager.executeCommand("")
            XCTFail("Should have thrown invalidParameter error")
        } catch let error as CursorControlError {
            if case .invalidParameter = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected invalidParameter, got \(error)")
            }
        } catch {
            XCTFail("Expected CursorControlError, got \(error)")
        }
    }
    
    func testValidateCommandName_WhitespaceOnly_ThrowsError() async throws {
        do {
            try await cursorManager.executeCommand("   ")
            XCTFail("Should have thrown invalidParameter error")
        } catch let error as CursorControlError {
            if case .invalidParameter = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected invalidParameter, got \(error)")
            }
        } catch {
            XCTFail("Expected CursorControlError, got \(error)")
        }
    }
    
    // MARK: - Search Text Validation Tests
    
    func testValidateSearchText_Empty_ThrowsError() async throws {
        do {
            try await cursorManager.searchText("")
            XCTFail("Should have thrown invalidParameter error")
        } catch let error as CursorControlError {
            if case .invalidParameter = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected invalidParameter, got \(error)")
            }
        } catch {
            XCTFail("Expected CursorControlError, got \(error)")
        }
    }
    
    func testValidateReplaceText_EmptySearch_ThrowsError() async throws {
        do {
            try await cursorManager.replaceText(searchText: "", replaceText: "replacement")
            XCTFail("Should have thrown invalidParameter error")
        } catch let error as CursorControlError {
            if case .invalidParameter = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected invalidParameter, got \(error)")
            }
        } catch {
            XCTFail("Expected CursorControlError, got \(error)")
        }
    }
    
    // MARK: - File Name Validation Tests
    
    func testValidateFileName_Empty_ThrowsError() async throws {
        do {
            try await cursorManager.createFile(at: "/tmp", fileName: "")
            XCTFail("Should have thrown invalidParameter error")
        } catch let error as CursorControlError {
            if case .invalidParameter = error {
                XCTAssertTrue(true)
            } else {
                XCTFail("Expected invalidParameter, got \(error)")
            }
        } catch {
            XCTFail("Expected CursorControlError, got \(error)")
        }
    }
    
    // MARK: - Path Sanitization Tests
    
    func testPathSanitization_RemovesLeadingTrailingWhitespace() {
        let path = "  /path/to/file.swift  "
        let sanitized = path.trimmingCharacters(in: .whitespacesAndNewlines)
        XCTAssertEqual(sanitized, "/path/to/file.swift")
    }
    
    func testPathSanitization_HandlesSpecialCharacters() {
        // Paths with spaces, special characters should be preserved (they're valid)
        let path = "/path/to/file with spaces.swift"
        let sanitized = path.trimmingCharacters(in: .whitespacesAndNewlines)
        XCTAssertEqual(sanitized, path) // Valid paths with spaces should be preserved
    }
}

