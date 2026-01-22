import Foundation
import AppKit
import ApplicationServices

/// Controller for interacting with Cursor using the Accessibility API
/// Provides methods to find UI elements, interact with text fields, buttons, and other controls
@MainActor
public final class CursorAccessibilityController {
    
    private let cursorBundleIdentifier = CursorApplication.defaultBundleIdentifier
    
    public init() {}
    
    // MARK: - Permission Checking
    
    /// Checks if Accessibility permission is granted
    /// - Returns: true if permission is granted, false otherwise
    public func hasAccessibilityPermission() -> Bool {
        let options: [String: Any] = [
            "AXTrustedCheckOptionPrompt": false
        ]
        return AXIsProcessTrustedWithOptions(options as CFDictionary)
    }
    
    // MARK: - Application Element Access
    
    /// Gets the Accessibility element for the Cursor application
    /// - Returns: AXUIElement for Cursor, or nil if not running
    /// - Throws: CursorControlError if permission denied or application not running
    public func getCursorApplicationElement() async throws -> AXUIElement? {
        // Check permissions
        guard hasAccessibilityPermission() else {
            throw CursorControlError.permissionDenied(
                "Accessibility permission is required to interact with Cursor. " +
                "Please grant permission in System Settings > Privacy & Security > Accessibility"
            )
        }
        
        // Check if Cursor is running
        guard await CursorManager.shared.isCursorRunning() else {
            throw CursorControlError.applicationNotRunning
        }
        
        // Get the running application's process ID
        let workspace = NSWorkspace.shared
        let runningApps = workspace.runningApplications
        
        guard let cursorApp = runningApps.first(where: { $0.bundleIdentifier == cursorBundleIdentifier }) else {
            throw CursorControlError.applicationNotRunning
        }
        
        let pid = cursorApp.processIdentifier
        
        // Create AXUIElement for the application
        let appElement = AXUIElementCreateApplication(pid)
        
        return appElement
    }
    
    /// Gets all windows for the Cursor application
    /// - Returns: Array of AXUIElement representing windows
    /// - Throws: CursorControlError if permission denied or application not running
    public func getCursorWindows() async throws -> [AXUIElement] {
        guard let appElement = try await getCursorApplicationElement() else {
            return []
        }
        
        var windowsRef: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(
            appElement,
            kAXWindowsAttribute as CFString,
            &windowsRef
        )
        
        guard result == .success,
              let windows = windowsRef as? [AXUIElement] else {
            // If no windows, return empty array (not an error condition)
            return []
        }
        
        return windows
    }
    
    // MARK: - UI Element Finding
    
    /// Finds a UI element by its title/label
    /// - Parameters:
    ///   - title: The title or label to search for
    ///   - inWindow: Optional window to search within (nil searches all windows)
    /// - Returns: AXUIElement if found, nil otherwise
    /// - Throws: CursorControlError if permission denied or application not running
    public func findUIElement(byTitle title: String, inWindow window: AXUIElement?) async throws -> AXUIElement? {
        guard hasAccessibilityPermission() else {
            throw CursorControlError.permissionDenied(
                "Accessibility permission is required to find UI elements"
            )
        }
        
        guard await CursorManager.shared.isCursorRunning() else {
            throw CursorControlError.applicationNotRunning
        }
        
        let titleString = title
        let titleAttribute = kAXTitleAttribute as CFString
        
        // If window is specified, search within that window
        if let window = window {
            return try await findElementInHierarchy(element: window, predicate: { element in
                if let elementTitle = try? getAttribute(element: element, attribute: titleAttribute) as? String {
                    return elementTitle.localizedCaseInsensitiveContains(titleString)
                }
                return false
            })
        }
        
        // Otherwise, search all windows
        let windows = try await getCursorWindows()
        for window in windows {
            if let element = try await findElementInHierarchy(element: window, predicate: { element in
                if let elementTitle = try? getAttribute(element: element, attribute: titleAttribute) as? String {
                    return elementTitle.localizedCaseInsensitiveContains(titleString)
                }
                return false
            }) {
                return element
            }
        }
        
        return nil
    }
    
    /// Finds a UI element by its role
    /// - Parameters:
    ///   - role: The Accessibility role to search for (e.g., "AXTextArea", "AXButton")
    ///   - inWindow: Optional window to search within (nil searches all windows)
    /// - Returns: AXUIElement if found, nil otherwise
    /// - Throws: CursorControlError if permission denied or application not running
    public func findUIElement(byRole role: String, inWindow window: AXUIElement?) async throws -> AXUIElement? {
        guard hasAccessibilityPermission() else {
            throw CursorControlError.permissionDenied(
                "Accessibility permission is required to find UI elements"
            )
        }
        
        guard await CursorManager.shared.isCursorRunning() else {
            throw CursorControlError.applicationNotRunning
        }
        
        let roleString = role
        let roleAttribute = kAXRoleAttribute as CFString
        
        // If window is specified, search within that window
        if let window = window {
            return try await findElementInHierarchy(element: window, predicate: { element in
                if let elementRole = try? getAttribute(element: element, attribute: roleAttribute) as? String {
                    return elementRole == roleString
                }
                return false
            })
        }
        
        // Otherwise, search all windows
        let windows = try await getCursorWindows()
        for window in windows {
            if let element = try await findElementInHierarchy(element: window, predicate: { element in
                if let elementRole = try? getAttribute(element: element, attribute: roleAttribute) as? String {
                    return elementRole == roleString
                }
                return false
            }) {
                return element
            }
        }
        
        return nil
    }
    
    // MARK: - Text Field Interaction
    
    /// Sets the value of a text field element
    /// - Parameters:
    ///   - element: The text field AXUIElement
    ///   - value: The text value to set
    /// - Throws: CursorControlError if operation fails
    public func setTextFieldValue(element: AXUIElement, value: String) async throws {
        guard hasAccessibilityPermission() else {
            throw CursorControlError.permissionDenied(
                "Accessibility permission is required to set text field values"
            )
        }
        
        let stringValue = value as CFString
        let result = AXUIElementSetAttributeValue(
            element,
            kAXValueAttribute as CFString,
            stringValue
        )
        
        guard result == .success else {
            throw CursorControlError.accessibilityError(
                "Failed to set text field value: \(accessibilityErrorDescription(result))"
            )
        }
    }
    
    /// Gets the value of a text field element
    /// - Parameter element: The text field AXUIElement
    /// - Returns: The text value, or nil if not available
    /// - Throws: CursorControlError if operation fails
    public func getTextFieldValue(element: AXUIElement) async throws -> String? {
        guard hasAccessibilityPermission() else {
            throw CursorControlError.permissionDenied(
                "Accessibility permission is required to get text field values"
            )
        }
        
        var valueRef: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(
            element,
            kAXValueAttribute as CFString,
            &valueRef
        )
        
        guard result == .success else {
            throw CursorControlError.accessibilityError(
                "Failed to get text field value: \(accessibilityErrorDescription(result))"
            )
        }
        
        return valueRef as? String
    }
    
    // MARK: - Button Interaction
    
    /// Clicks a button element
    /// - Parameter element: The button AXUIElement
    /// - Throws: CursorControlError if operation fails
    public func clickButton(element: AXUIElement) async throws {
        guard hasAccessibilityPermission() else {
            throw CursorControlError.permissionDenied(
                "Accessibility permission is required to click buttons"
            )
        }
        
        // Get available actions
        var actionsRef: CFArray?
        let actionsResult = AXUIElementCopyActionNames(element, &actionsRef)
        
        guard actionsResult == .success, let actions = actionsRef as? [CFString] else {
            throw CursorControlError.accessibilityError(
                "Button element does not support actions"
            )
        }
        
        // Try the press action first, or default to kAXPressAction
        let pressAction: CFString
        let pressActionString = kAXPressAction as String
        if let foundAction = actions.first(where: { ($0 as String) == pressActionString }) {
            pressAction = foundAction
        } else {
            pressAction = kAXPressAction as CFString
        }
        
        let result = AXUIElementPerformAction(element, pressAction)
        
        guard result == .success else {
            throw CursorControlError.accessibilityError(
                "Failed to click button: \(accessibilityErrorDescription(result))"
            )
        }
    }
    
    // MARK: - Text Selection
    
    /// Selects text in a text area element
    /// - Parameters:
    ///   - element: The text area AXUIElement
    ///   - range: The range to select (start location and length)
    /// - Throws: CursorControlError if operation fails
    public func selectText(element: AXUIElement, range: NSRange) async throws {
        guard hasAccessibilityPermission() else {
            throw CursorControlError.permissionDenied(
                "Accessibility permission is required to select text"
            )
        }
        
        // Create an AXValue for the range
        var rangeValue: AXValue?
        withUnsafePointer(to: range) { pointer in
            rangeValue = AXValueCreate(.cfRange, pointer)
        }
        
        guard let rangeValue = rangeValue else {
            throw CursorControlError.accessibilityError("Failed to create range value")
        }
        
        let result = AXUIElementSetAttributeValue(
            element,
            kAXSelectedTextRangeAttribute as CFString,
            rangeValue
        )
        
        guard result == .success else {
            throw CursorControlError.accessibilityError(
                "Failed to select text: \(accessibilityErrorDescription(result))"
            )
        }
    }
    
    /// Gets the currently selected text from a text area element
    /// - Parameter element: The text area AXUIElement
    /// - Returns: The selected text, or nil if no text is selected
    /// - Throws: CursorControlError if operation fails
    public func getSelectedText(element: AXUIElement) async throws -> String? {
        guard hasAccessibilityPermission() else {
            throw CursorControlError.permissionDenied(
                "Accessibility permission is required to get selected text"
            )
        }
        
        var selectedTextRef: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(
            element,
            kAXSelectedTextAttribute as CFString,
            &selectedTextRef
        )
        
        guard result == .success else {
            // No selection is not an error condition
            return nil
        }
        
        return selectedTextRef as? String
    }
    
    // MARK: - Private Helpers
    
    /// Recursively searches for an element in the Accessibility hierarchy
    private func findElementInHierarchy(
        element: AXUIElement,
        predicate: (AXUIElement) -> Bool
    ) async throws -> AXUIElement? {
        // Check if current element matches
        if predicate(element) {
            return element
        }
        
        // Get children and search recursively
        var childrenRef: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(
            element,
            kAXChildrenAttribute as CFString,
            &childrenRef
        )
        
        guard result == .success,
              let children = childrenRef as? [AXUIElement] else {
            return nil
        }
        
        for child in children {
            if let found = try await findElementInHierarchy(element: child, predicate: predicate) {
                return found
            }
        }
        
        return nil
    }
    
    /// Gets an Accessibility attribute value from an element
    private func getAttribute(element: AXUIElement, attribute: CFString) throws -> CFTypeRef? {
        var valueRef: CFTypeRef?
        let result = AXUIElementCopyAttributeValue(element, attribute, &valueRef)
        
        guard result == .success else {
            return nil
        }
        
        return valueRef
    }
    
    /// Converts an AXError to a human-readable description
    private func accessibilityErrorDescription(_ error: AXError) -> String {
        switch error {
        case .success:
            return "Success"
        case .failure:
            return "Operation failed"
        case .illegalArgument:
            return "Illegal argument"
        case .invalidUIElement:
            return "Invalid UI element"
        case .cannotComplete:
            return "Cannot complete operation"
        case .attributeUnsupported:
            return "Attribute not supported"
        case .actionUnsupported:
            return "Action not supported"
        case .notificationUnsupported:
            return "Notification not supported"
        case .notImplemented:
            return "Not implemented"
        case .notificationAlreadyRegistered:
            return "Notification already registered"
        case .notificationNotRegistered:
            return "Notification not registered"
        case .apiDisabled:
            return "API disabled"
        case .noValue:
            return "No value"
        case .parameterizedAttributeUnsupported:
            return "Parameterized attribute not supported"
        case .invalidUIElementObserver:
            return "Invalid UI element observer"
        case .notEnoughPrecision:
            return "Not enough precision"
        @unknown default:
            return "Unknown error: \(error.rawValue)"
        }
    }
}

// MARK: - Helper Extensions for AXValue

private extension AXValue {
    static func create(_ type: AXValueType, _ pointer: UnsafeRawPointer) -> AXValue? {
        return AXValueCreate(type, pointer)
    }
}

