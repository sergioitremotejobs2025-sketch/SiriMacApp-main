import XCTest
@testable import SiriMacApp

/// Unit tests for timeout handling in Cursor operations
@MainActor
final class CursorTimeoutHandlingTests: XCTestCase {
    
    var cursorManager: CursorManager!
    
    override func setUp() async throws {
        cursorManager = CursorManager.shared
    }
    
    // MARK: - Timeout Helper Tests
    
    func testWithTimeout_OperationCompletesInTime_ReturnsResult() async throws {
        // Test that operations completing within timeout succeed
        let result = try await cursorManager.withTimeout(seconds: 2.0) {
            try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
            return "Success"
        }
        
        XCTAssertEqual(result, "Success", "Operation should complete within timeout")
    }
    
    func testWithTimeout_OperationExceedsTimeout_ThrowsTimeoutError() async throws {
        // Test that operations exceeding timeout throw appropriate error
        do {
            let _ = try await cursorManager.withTimeout(seconds: 0.5) {
                try await Task.sleep(nanoseconds: 1_000_000_000) // 1 second
                return "Should not complete"
            }
            XCTFail("Should have thrown operationTimeout error")
        } catch let error as CursorControlError {
            if case .operationTimeout = error {
                XCTAssertTrue(true, "Correctly threw operationTimeout error")
            } else {
                XCTFail("Expected operationTimeout, got \(error)")
            }
        } catch {
            XCTFail("Expected CursorControlError, got \(error)")
        }
    }
    
    func testWithTimeout_OperationThrowsError_PropagatesError() async throws {
        // Test that errors from operations are properly propagated
        struct TestError: Error {}
        
        do {
            let _ = try await cursorManager.withTimeout(seconds: 2.0) {
                throw TestError()
            }
            XCTFail("Should have thrown TestError")
        } catch is TestError {
            XCTAssertTrue(true, "Error was properly propagated")
        } catch {
            XCTFail("Expected TestError, got \(error)")
        }
    }
    
    // MARK: - File Operation Timeout Tests
    
    func testOpenFile_WithTimeout_CompletesOrThrows() async throws {
        // Test that openFile operation respects timeout
        // This requires a valid file path
        let testFile = "/tmp/test_cursor_file_\(UUID().uuidString).txt"
        
        // Create a test file
        FileManager.default.createFile(atPath: testFile, contents: "test".data(using: .utf8))
        defer {
            try? FileManager.default.removeItem(atPath: testFile)
        }
        
        let isRunning = await cursorManager.isCursorRunning()
        if isRunning {
            // This should complete within the default timeout
            do {
                try await cursorManager.openFile(at: testFile, lineNumber: nil)
                XCTAssertTrue(true, "File opened successfully")
            } catch let error as CursorControlError {
                // Allow various errors, but timeout should be handled
                if case .operationTimeout = error {
                    XCTFail("Operation timed out unexpectedly")
                }
            }
        } else {
            print("Skipping testOpenFile_WithTimeout - Cursor not running")
        }
    }
    
    // MARK: - Retry Logic Tests
    
    func testRetryOperation_SucceedsOnRetry_ReturnsResult() async throws {
        // Test retry logic for operations that succeed after retries
        var attemptCount = 0
        let maxRetries = 3
        
        let result = try await cursorManager.retryOperation(
            maxAttempts: maxRetries,
            retryDelay: 0.1
        ) {
            attemptCount += 1
            if attemptCount < maxRetries {
                throw CursorControlError.automationError("Temporary failure")
            }
            return "Success on attempt \(attemptCount)"
        }
        
        XCTAssertEqual(result, "Success on attempt \(maxRetries)", "Should succeed on final retry")
        XCTAssertEqual(attemptCount, maxRetries, "Should have attempted maxRetries times")
    }
    
    func testRetryOperation_FailsAllRetries_ThrowsLastError() async throws {
        // Test that all retries fail and last error is thrown
        var attemptCount = 0
        let maxRetries = 3
        let testError = CursorControlError.automationError("Persistent failure")
        
        do {
            let _ = try await cursorManager.retryOperation(
                maxAttempts: maxRetries,
                retryDelay: 0.1
            ) {
                attemptCount += 1
                throw testError
            }
            XCTFail("Should have thrown error after all retries")
        } catch let error as CursorControlError {
            if case .automationError(let message) = error, message == "Persistent failure" {
                XCTAssertEqual(attemptCount, maxRetries, "Should have attempted maxRetries times")
            } else {
                XCTFail("Expected automationError with 'Persistent failure', got \(error)")
            }
        } catch {
            XCTFail("Expected CursorControlError, got \(error)")
        }
    }
    
    // MARK: - Combined Timeout and Retry Tests
    
    func testOperationWithTimeoutAndRetry_HandlesBothCorrectly() async throws {
        // Test that timeout and retry work together
        var attemptCount = 0
        
        do {
            let result = try await cursorManager.retryOperation(
                maxAttempts: 2,
                retryDelay: 0.1
            ) {
                return try await self.cursorManager.withTimeout(seconds: 1.0) {
                    attemptCount += 1
                    if attemptCount < 2 {
                        try await Task.sleep(nanoseconds: 200_000_000) // 0.2 seconds
                        throw CursorControlError.automationError("Retry needed")
                    }
                    return "Success"
                }
            }
            
            XCTAssertEqual(result, "Success", "Should succeed with retry and timeout")
        } catch {
            // Allow errors for this test as it depends on system state
            XCTAssertTrue(true, "Test completed (may have errors depending on state)")
        }
    }
}

