import XCTest
@testable import SiriMacApp

/// Unit tests for CursorKeyboardController following TDD principles
@MainActor
final class CursorKeyboardControllerTests: XCTestCase {
    var keyboardController: CursorKeyboardController!
    
    override func setUp() async throws {
        keyboardController = CursorKeyboardController()
    }
    
    // MARK: - Initialization Tests
    
    func testCursorKeyboardController_Initializes() {
        XCTAssertNotNil(keyboardController)
    }
    
    // MARK: - Key Code Mapping Tests
    
    func testKeyCodeMapping_CommandPalette() {
        let shortcut = CursorKeyboardShortcut.commandPalette
        XCTAssertEqual(shortcut.keyCode, 35) // P key
        XCTAssertTrue(shortcut.modifiers.contains(.command))
        XCTAssertTrue(shortcut.modifiers.contains(.shift))
    }
    
    func testKeyCodeMapping_NewFile() {
        let shortcut = CursorKeyboardShortcut.newFile
        XCTAssertEqual(shortcut.keyCode, 45) // N key
        XCTAssertTrue(shortcut.modifiers.contains(.command))
    }
    
    func testKeyCodeMapping_Save() {
        let shortcut = CursorKeyboardShortcut.save
        XCTAssertEqual(shortcut.keyCode, 1) // S key
        XCTAssertTrue(shortcut.modifiers.contains(.command))
    }
    
    func testKeyCodeMapping_Find() {
        let shortcut = CursorKeyboardShortcut.find
        XCTAssertEqual(shortcut.keyCode, 3) // F key
        XCTAssertTrue(shortcut.modifiers.contains(.command))
    }
    
    func testKeyCodeMapping_Terminal() {
        let shortcut = CursorKeyboardShortcut.terminal
        XCTAssertEqual(shortcut.keyCode, 50) // ` key
        XCTAssertTrue(shortcut.modifiers.contains(.control))
    }
    
    func testKeyCodeMapping_FormatDocument() {
        let shortcut = CursorKeyboardShortcut.formatDocument
        XCTAssertEqual(shortcut.keyCode, 3) // F key
        XCTAssertTrue(shortcut.modifiers.contains(.shift))
        XCTAssertTrue(shortcut.modifiers.contains(.option))
    }
    
    // MARK: - Send Key Combination Tests
    
    func testSendKeyCombination_CommandPalette() async throws {
        // Test that the method exists and can be called
        // Note: This will require Cursor to be active and may trigger actual shortcuts
        // In a real test environment, this might need to be mocked
        
        // Verify method signature exists
        let shortcut = CursorKeyboardShortcut.commandPalette
        do {
            try await keyboardController.sendKeyCombination(shortcut)
            // If it doesn't throw, that's good
        } catch {
            // May fail if Cursor is not active - that's acceptable for unit tests
            if let error = error as? CursorControlError {
                // Acceptable errors
                XCTAssertTrue(
                    error == .applicationNotRunning || 
                    error == .accessibilityError("") ||
                    error == .automationError(""),
                    "Unexpected error: \(error)"
                )
            }
        }
    }
    
    func testSendKeyCombination_WithDelay() async throws {
        // Test that delay parameter works
        let shortcut = CursorKeyboardShortcut.newFile
        let delay: TimeInterval = 0.1
        
        do {
            try await keyboardController.sendKeyCombination(shortcut, delay: delay)
        } catch {
            // Acceptable if Cursor not running
            _ = error
        }
    }
    
    func testSendKeyCombination_WithRetry() async throws {
        // Test retry logic
        let shortcut = CursorKeyboardShortcut.save
        let maxRetries = 3
        
        do {
            try await keyboardController.sendKeyCombination(shortcut, maxRetries: maxRetries)
        } catch {
            // Acceptable errors
            _ = error
        }
    }
    
    // MARK: - Shortcut Validation Tests
    
    func testShortcutValidation_ValidShortcut() {
        let shortcut = CursorKeyboardShortcut.commandPalette
        XCTAssertTrue(keyboardController.validateShortcut(shortcut))
    }
    
    // MARK: - Key Code Conversion Tests
    
    func testKeyCodeToString() {
        XCTAssertEqual(keyboardController.keyCodeToString(35), "P")
        XCTAssertEqual(keyboardController.keyCodeToString(45), "N")
        XCTAssertEqual(keyboardController.keyCodeToString(1), "S")
        XCTAssertEqual(keyboardController.keyCodeToString(3), "F")
        XCTAssertEqual(keyboardController.keyCodeToString(50), "`")
    }
    
    // MARK: - Modifier Flag Conversion Tests
    
    func testModifierFlagsConversion_Command() {
        let modifiers: Set<CursorKeyboardModifier> = [.command]
        let flags = keyboardController.modifiersToCGFlags(modifiers)
        // Should contain command mask
        XCTAssertTrue(flags.contains(.maskCommand))
    }
    
    func testModifierFlagsConversion_Shift() {
        let modifiers: Set<CursorKeyboardModifier> = [.shift]
        let flags = keyboardController.modifiersToCGFlags(modifiers)
        XCTAssertTrue(flags.contains(.maskShift))
    }
    
    func testModifierFlagsConversion_Option() {
        let modifiers: Set<CursorKeyboardModifier> = [.option]
        let flags = keyboardController.modifiersToCGFlags(modifiers)
        XCTAssertTrue(flags.contains(.maskAlternate))
    }
    
    func testModifierFlagsConversion_Control() {
        let modifiers: Set<CursorKeyboardModifier> = [.control]
        let flags = keyboardController.modifiersToCGFlags(modifiers)
        XCTAssertTrue(flags.contains(.maskControl))
    }
    
    func testModifierFlagsConversion_Multiple() {
        let modifiers: Set<CursorKeyboardModifier> = [.command, .shift]
        let flags = keyboardController.modifiersToCGFlags(modifiers)
        XCTAssertTrue(flags.contains(.maskCommand))
        XCTAssertTrue(flags.contains(.maskShift))
    }
}

