import XCTest
@testable import SiriMacApp

/// Unit tests for CursorControlError enum following TDD principles
@MainActor
final class CursorControlErrorTests: XCTestCase {
    
    // MARK: - Error Description Tests
    
    func testApplicationNotInstalled_Description() {
        let error = CursorControlError.applicationNotInstalled
        XCTAssertEqual(
            error.errorDescription,
            "Cursor application is not installed on this system"
        )
    }
    
    func testApplicationNotRunning_Description() {
        let error = CursorControlError.applicationNotRunning
        XCTAssertEqual(
            error.errorDescription,
            "Cursor application is not currently running"
        )
    }
    
    func testFileNotFound_Description() {
        let path = "/path/to/nonexistent/file.swift"
        let error = CursorControlError.fileNotFound(path)
        XCTAssertEqual(
            error.errorDescription,
            "File not found at path: \(path)"
        )
    }
    
    func testPermissionDenied_Description() {
        let reason = "Accessibility permission required"
        let error = CursorControlError.permissionDenied(reason)
        XCTAssertEqual(
            error.errorDescription,
            "Permission denied: \(reason)"
        )
    }
    
    func testOperationTimeout_Description() {
        let operation = "Opening file"
        let error = CursorControlError.operationTimeout(operation)
        XCTAssertEqual(
            error.errorDescription,
            "Operation timed out: \(operation)"
        )
    }
    
    func testInvalidParameter_Description() {
        let parameter = "filePath"
        let error = CursorControlError.invalidParameter(parameter)
        XCTAssertEqual(
            error.errorDescription,
            "Invalid parameter: \(parameter)"
        )
    }
    
    func testAccessibilityError_Description() {
        let message = "Could not find UI element"
        let error = CursorControlError.accessibilityError(message)
        XCTAssertEqual(
            error.errorDescription,
            "Accessibility error: \(message)"
        )
    }
    
    func testAutomationError_Description() {
        let message = "Failed to execute keyboard shortcut"
        let error = CursorControlError.automationError(message)
        XCTAssertEqual(
            error.errorDescription,
            "Automation error: \(message)"
        )
    }
    
    // MARK: - Recovery Suggestion Tests
    
    func testApplicationNotInstalled_RecoverySuggestion() {
        let error = CursorControlError.applicationNotInstalled
        XCTAssertEqual(
            error.recoverySuggestion,
            "Please install Cursor from https://cursor.sh"
        )
    }
    
    func testApplicationNotRunning_RecoverySuggestion() {
        let error = CursorControlError.applicationNotRunning
        XCTAssertEqual(
            error.recoverySuggestion,
            "Please launch Cursor application first"
        )
    }
    
    func testFileNotFound_RecoverySuggestion() {
        let error = CursorControlError.fileNotFound("/path/to/file.swift")
        XCTAssertEqual(
            error.recoverySuggestion,
            "Please check the file path and ensure the file exists"
        )
    }
    
    func testPermissionDenied_RecoverySuggestion() {
        let error = CursorControlError.permissionDenied("Accessibility permission required")
        XCTAssertEqual(
            error.recoverySuggestion,
            "Grant Accessibility permission in System Settings > Privacy & Security > Accessibility"
        )
    }
    
    func testOperationTimeout_RecoverySuggestion() {
        let error = CursorControlError.operationTimeout("Opening file")
        XCTAssertEqual(
            error.recoverySuggestion,
            "Try the operation again or check if Cursor is responding"
        )
    }
    
    func testInvalidParameter_RecoverySuggestion() {
        let error = CursorControlError.invalidParameter("filePath")
        XCTAssertEqual(
            error.recoverySuggestion,
            "Check the parameter value and try again"
        )
    }
    
    func testAccessibilityError_RecoverySuggestion() {
        let error = CursorControlError.accessibilityError("Could not find UI element")
        XCTAssertEqual(
            error.recoverySuggestion,
            "Check Accessibility permissions and try again"
        )
    }
    
    func testAutomationError_RecoverySuggestion() {
        let error = CursorControlError.automationError("Failed to execute keyboard shortcut")
        XCTAssertEqual(
            error.recoverySuggestion,
            "Try the operation again or restart Cursor"
        )
    }
    
    // MARK: - Equatable Tests
    
    func testErrorEquality_SameCase() {
        let error1 = CursorControlError.applicationNotInstalled
        let error2 = CursorControlError.applicationNotInstalled
        XCTAssertEqual(error1, error2)
    }
    
    func testErrorEquality_DifferentCases() {
        let error1 = CursorControlError.applicationNotInstalled
        let error2 = CursorControlError.applicationNotRunning
        XCTAssertNotEqual(error1, error2)
    }
    
    func testErrorEquality_WithAssociatedValues_Same() {
        let error1 = CursorControlError.fileNotFound("/path/to/file.swift")
        let error2 = CursorControlError.fileNotFound("/path/to/file.swift")
        XCTAssertEqual(error1, error2)
    }
    
    func testErrorEquality_WithAssociatedValues_Different() {
        let error1 = CursorControlError.fileNotFound("/path/to/file1.swift")
        let error2 = CursorControlError.fileNotFound("/path/to/file2.swift")
        XCTAssertNotEqual(error1, error2)
    }
    
    // MARK: - Codable Tests
    
    func testErrorEncodingAndDecoding_ApplicationNotInstalled() throws {
        let originalError = CursorControlError.applicationNotInstalled
        let data = try JSONEncoder().encode(originalError)
        let decodedError = try JSONDecoder().decode(CursorControlError.self, from: data)
        XCTAssertEqual(originalError, decodedError)
    }
    
    func testErrorEncodingAndDecoding_FileNotFound() throws {
        let originalError = CursorControlError.fileNotFound("/path/to/file.swift")
        let data = try JSONEncoder().encode(originalError)
        let decodedError = try JSONDecoder().decode(CursorControlError.self, from: data)
        XCTAssertEqual(originalError, decodedError)
    }
    
    func testErrorEncodingAndDecoding_PermissionDenied() throws {
        let originalError = CursorControlError.permissionDenied("Accessibility permission required")
        let data = try JSONEncoder().encode(originalError)
        let decodedError = try JSONDecoder().decode(CursorControlError.self, from: data)
        XCTAssertEqual(originalError, decodedError)
    }
    
    func testErrorEncodingAndDecoding_OperationTimeout() throws {
        let originalError = CursorControlError.operationTimeout("Opening file")
        let data = try JSONEncoder().encode(originalError)
        let decodedError = try JSONDecoder().decode(CursorControlError.self, from: data)
        XCTAssertEqual(originalError, decodedError)
    }
    
    func testErrorEncodingAndDecoding_InvalidParameter() throws {
        let originalError = CursorControlError.invalidParameter("filePath")
        let data = try JSONEncoder().encode(originalError)
        let decodedError = try JSONDecoder().decode(CursorControlError.self, from: data)
        XCTAssertEqual(originalError, decodedError)
    }
    
    func testErrorEncodingAndDecoding_AccessibilityError() throws {
        let originalError = CursorControlError.accessibilityError("Could not find UI element")
        let data = try JSONEncoder().encode(originalError)
        let decodedError = try JSONDecoder().decode(CursorControlError.self, from: data)
        XCTAssertEqual(originalError, decodedError)
    }
    
    func testErrorEncodingAndDecoding_AutomationError() throws {
        let originalError = CursorControlError.automationError("Failed to execute keyboard shortcut")
        let data = try JSONEncoder().encode(originalError)
        let decodedError = try JSONDecoder().decode(CursorControlError.self, from: data)
        XCTAssertEqual(originalError, decodedError)
    }
}

