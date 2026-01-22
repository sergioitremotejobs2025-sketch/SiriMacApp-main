import Foundation
import AppKit
import CoreGraphics

/// Modifier keys for keyboard shortcuts
public enum CursorKeyboardModifier: String, CaseIterable, Sendable {
    case command = "command"
    case shift = "shift"
    case option = "option"
    case control = "control"
}

/// Represents a keyboard shortcut for Cursor
public struct CursorKeyboardShortcut: Sendable, Equatable {
    public let keyCode: UInt16
    public let modifiers: Set<CursorKeyboardModifier>
    public let name: String
    
    public init(keyCode: UInt16, modifiers: Set<CursorKeyboardModifier>, name: String) {
        self.keyCode = keyCode
        self.modifiers = modifiers
        self.name = name
    }
    
    // MARK: - Common Cursor Shortcuts
    
    public static let commandPalette = CursorKeyboardShortcut(
        keyCode: 35, // P
        modifiers: [.command, .shift],
        name: "Command Palette"
    )
    
    public static let newFile = CursorKeyboardShortcut(
        keyCode: 45, // N
        modifiers: [.command],
        name: "New File"
    )
    
    public static let save = CursorKeyboardShortcut(
        keyCode: 1, // S
        modifiers: [.command],
        name: "Save"
    )
    
    public static let find = CursorKeyboardShortcut(
        keyCode: 3, // F
        modifiers: [.command],
        name: "Find"
    )
    
    public static let terminal = CursorKeyboardShortcut(
        keyCode: 50, // `
        modifiers: [.control],
        name: "Terminal"
    )
    
    public static let formatDocument = CursorKeyboardShortcut(
        keyCode: 3, // F
        modifiers: [.shift, .option],
        name: "Format Document"
    )
    
    public static let goToLine = CursorKeyboardShortcut(
        keyCode: 37, // G
        modifiers: [.command],
        name: "Go to Line"
    )
    
    public static let goToLineInFile = CursorKeyboardShortcut(
        keyCode: 37, // G
        modifiers: [.command, .shift],
        name: "Go to Line in File"
    )
    
    public static let goToDefinition = CursorKeyboardShortcut(
        keyCode: 111, // F12
        modifiers: [],
        name: "Go to Definition"
    )
    
    public static let findInFiles = CursorKeyboardShortcut(
        keyCode: 3, // F
        modifiers: [.command, .shift],
        name: "Find in Files"
    )
}

/// Controller for sending keyboard shortcuts to Cursor
@MainActor
public final class CursorKeyboardController {
    
    private let defaultDelay: TimeInterval = 0.1
    private let defaultRetryDelay: TimeInterval = 0.2
    private let defaultMaxRetries = 3
    private let exponentialBackoffBase: TimeInterval = 1.5 // Multiplier for exponential backoff
    
    public init() {}
    
    /// Sends a key combination to the active application
    /// - Parameters:
    ///   - shortcut: The keyboard shortcut to send
    ///   - delay: Delay before sending the key combination (default: 0.1 seconds)
    ///   - maxRetries: Maximum number of retry attempts (default: 3)
    /// - Throws: CursorControlError if the operation fails
    public func sendKeyCombination(
        _ shortcut: CursorKeyboardShortcut,
        delay: TimeInterval? = nil,
        maxRetries: Int? = nil
    ) async throws {
        let actualDelay = delay ?? defaultDelay
        let actualMaxRetries = maxRetries ?? defaultMaxRetries
        
        // Validate shortcut
        guard validateShortcut(shortcut) else {
            throw CursorControlError.invalidParameter("Invalid keyboard shortcut: \(shortcut.name)")
        }
        
        // Check if Cursor is running
        let isRunning = await CursorManager.shared.isCursorRunning()
        guard isRunning else {
            throw CursorControlError.applicationNotRunning
        }
        
        // Wait for delay
        try await Task.sleep(nanoseconds: UInt64(actualDelay * 1_000_000_000))
        
        // Convert modifiers to CGEventFlags
        let flags = modifiersToCGFlags(shortcut.modifiers)
        
        // Get event source
        let source = CGEventSource(stateID: .hidSystemState)
        
        // Retry logic with exponential backoff
        var lastError: Error?
        var attemptCount = 0
        
        while attemptCount < actualMaxRetries {
            do {
                // Verify Cursor is still running before each attempt
                let isStillRunning = await CursorManager.shared.isCursorRunning()
                guard isStillRunning else {
                    throw CursorControlError.applicationNotRunning
                }
                
                // Create key down event
                guard let keyDownEvent = CGEvent(keyboardEventSource: source, virtualKey: shortcut.keyCode, keyDown: true) else {
                    throw CursorControlError.automationError("Failed to create key down event for \(shortcut.name)")
                }
                keyDownEvent.flags = flags
                
                // Create key up event
                guard let keyUpEvent = CGEvent(keyboardEventSource: source, virtualKey: shortcut.keyCode, keyDown: false) else {
                    throw CursorControlError.automationError("Failed to create key up event for \(shortcut.name)")
                }
                keyUpEvent.flags = flags
                
                // Post key down event
                keyDownEvent.post(tap: .cghidEventTap)
                
                // Small delay between key down and key up to ensure proper key press recognition
                try await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
                
                // Post key up event
                keyUpEvent.post(tap: .cghidEventTap)
                
                // Additional small delay after key release to ensure event processing
                try await Task.sleep(nanoseconds: 20_000_000) // 0.02 seconds
                
                // Success - return
                return
                
            } catch {
                lastError = error
                attemptCount += 1
                
                // If not the last attempt, wait before retrying with exponential backoff
                if attemptCount < actualMaxRetries {
                    // Calculate exponential backoff: delay * (base ^ attempt)
                    let backoffMultiplier = pow(exponentialBackoffBase, Double(attemptCount))
                    let retryDelay = defaultRetryDelay * backoffMultiplier
                    
                    // Cap the maximum delay at 2 seconds
                    let cappedDelay = min(retryDelay, 2.0)
                    
                    try await Task.sleep(nanoseconds: UInt64(cappedDelay * 1_000_000_000))
                }
            }
        }
        
        // All retries failed
        if let cursorError = lastError as? CursorControlError {
            throw cursorError
        } else if let lastError = lastError {
            throw CursorControlError.automationError("Failed to send key combination '\(shortcut.name)' after \(actualMaxRetries) attempts: \(lastError.localizedDescription)")
        } else {
            throw CursorControlError.automationError("Failed to send key combination '\(shortcut.name)' after \(actualMaxRetries) attempts")
        }
    }
    
    /// Validates a keyboard shortcut
    /// - Parameter shortcut: The shortcut to validate
    /// - Returns: true if valid, false otherwise
    public func validateShortcut(_ shortcut: CursorKeyboardShortcut) -> Bool {
        // Key code should be valid (0-127 for standard keys, higher for special keys)
        guard shortcut.keyCode <= 127 || (shortcut.keyCode >= 96 && shortcut.keyCode <= 111) else {
            return false
        }
        
        // Should have at least one modifier for most shortcuts (F-keys are exception)
        if shortcut.keyCode < 96 && shortcut.modifiers.isEmpty {
            // Allow single key presses for some cases, but warn for common operations
            return true // Allow it, but might not work as expected
        }
        
        return true
    }
    
    /// Converts modifier set to CGEventFlags
    /// - Parameter modifiers: Set of modifiers
    /// - Returns: CGEventFlags for the modifiers
    public func modifiersToCGFlags(_ modifiers: Set<CursorKeyboardModifier>) -> CGEventFlags {
        var flags: CGEventFlags = []
        
        if modifiers.contains(.command) {
            flags.insert(.maskCommand)
        }
        if modifiers.contains(.shift) {
            flags.insert(.maskShift)
        }
        if modifiers.contains(.option) {
            flags.insert(.maskAlternate)
        }
        if modifiers.contains(.control) {
            flags.insert(.maskControl)
        }
        
        return flags
    }
    
    /// Converts a key code to its string representation
    /// - Parameter keyCode: The key code
    /// - Returns: String representation of the key
    public func keyCodeToString(_ keyCode: UInt16) -> String {
        // Common key code mappings
        let keyMap: [UInt16: String] = [
            0: "A", 1: "S", 2: "D", 3: "F", 4: "H", 5: "G",
            6: "Z", 7: "X", 8: "C", 9: "V", 11: "B", 12: "Q",
            13: "W", 14: "E", 15: "R", 16: "Y", 17: "T",
            31: "O", 32: "U", 34: "I", 35: "P", 37: "L", 38: "J",
            40: "K", 45: "N", 46: "M", 50: "`"
        ]
        
        return keyMap[keyCode] ?? "Key(\(keyCode))"
    }
    
    /// Sends text input to the active application using Unicode events
    /// - Parameters:
    ///   - text: Text to send
    ///   - maxRetries: Maximum number of retry attempts per character (default: 2)
    /// - Throws: CursorControlError if the operation fails
    public func sendText(_ text: String, maxRetries: Int = 2) async throws {
        // Validate input
        guard !text.isEmpty else {
            throw CursorControlError.invalidParameter("Text cannot be empty")
        }
        
        // Check if Cursor is running
        let isRunning = await CursorManager.shared.isCursorRunning()
        guard isRunning else {
            throw CursorControlError.applicationNotRunning
        }
        
        // Create Unicode key event source
        let source = CGEventSource(stateID: .hidSystemState)
        
        // Track skipped characters for reporting
        var skippedCharacters: [Character] = []
        var sentCount = 0
        
        // Send each character individually for better compatibility
        for char in text {
            // Get Unicode scalar value and convert to UniChar (UInt16)
            guard let scalar = char.unicodeScalars.first else {
                skippedCharacters.append(char)
                continue
            }
            let unicodeValue = scalar.value
            
            // Convert to UniChar (UInt16) - handle characters that fit in 16 bits
            guard unicodeValue <= 0xFFFF else {
                // Skip characters that don't fit in 16 bits (surrogates, emoji, etc.)
                // For complex characters, we'd need a different approach
                skippedCharacters.append(char)
                continue
            }
            
            var unicode = UInt16(unicodeValue) // Convert to UniChar
            
            // Retry logic for individual character sending
            var characterSent = false
            var attemptCount = 0
            
            while attemptCount < maxRetries && !characterSent {
                do {
                    // Verify Cursor is still running before each character
                    let isStillRunning = await CursorManager.shared.isCursorRunning()
                    guard isStillRunning else {
                        throw CursorControlError.applicationNotRunning
                    }
                    
                    // Create Unicode keyboard event (key down)
                    guard let keyDownEvent = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: true) else {
                        throw CursorControlError.automationError("Failed to create keyboard event for character: '\(char)'")
                    }
                    
                    // Set Unicode string (single character)
                    keyDownEvent.keyboardSetUnicodeString(stringLength: 1, unicodeString: &unicode)
                    keyDownEvent.post(tap: .cghidEventTap)
                    
                    // Small delay between key down and key up
                    try await Task.sleep(nanoseconds: 10_000_000) // 0.01 seconds
                    
                    // Create key up event
                    guard let keyUpEvent = CGEvent(keyboardEventSource: source, virtualKey: 0, keyDown: false) else {
                        throw CursorControlError.automationError("Failed to create key up event for character: '\(char)'")
                    }
                    
                    keyUpEvent.keyboardSetUnicodeString(stringLength: 1, unicodeString: &unicode)
                    keyUpEvent.post(tap: .cghidEventTap)
                    
                    // Success - character sent
                    characterSent = true
                    sentCount += 1
                    
                    // Small delay between characters for better reliability
                    try await Task.sleep(nanoseconds: 15_000_000) // 0.015 seconds
                    
                } catch {
                    attemptCount += 1
                    
                    // If not the last attempt, wait before retrying
                    if attemptCount < maxRetries {
                        let retryDelay = defaultRetryDelay * Double(attemptCount)
                        try await Task.sleep(nanoseconds: UInt64(retryDelay * 1_000_000_000))
                    } else {
                        // Last attempt failed - throw error
                        if let cursorError = error as? CursorControlError {
                            throw cursorError
                        } else {
                            throw CursorControlError.automationError("Failed to send character '\(char)' after \(maxRetries) attempts: \(error.localizedDescription)")
                        }
                    }
                }
            }
        }
        
        // Log warning if some characters were skipped
        if !skippedCharacters.isEmpty {
            // Don't throw an error, but log that some characters were skipped
            // This allows the operation to continue even if some special characters can't be sent
            print("⚠️ Warning: Skipped \(skippedCharacters.count) character(s) that could not be sent via Unicode events")
        }
        
        // If no characters were sent successfully, throw an error
        if sentCount == 0 {
            throw CursorControlError.automationError("Failed to send any characters from the text input")
        }
    }
}

