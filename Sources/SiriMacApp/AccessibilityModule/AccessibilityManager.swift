import Foundation

/// Manages VoiceOver accessibility features for the application.
/// Provides a centralized interface for enabling VoiceOver and managing accessibility labels.
public final class AccessibilityManager {
    
    // MARK: - Private State
    
    @MainActor private static var _voiceOverEnabled: Bool = false
    
    @MainActor private static var _labels: [String: String] = [:]
    
    // MARK: - Public Interface
    
    @MainActor public static var voiceOverEnabled: Bool {
        get { _voiceOverEnabled }
        set { _voiceOverEnabled = newValue }
    }
    
    @MainActor @discardableResult
    public static func enableVoiceOver() -> Bool {
        _voiceOverEnabled = true
        return true
    }
    
    @MainActor @discardableResult
    public static func disableVoiceOver() -> Bool {
        _voiceOverEnabled = false
        return true
    }
    
    @MainActor @discardableResult
    public static func assignVoiceOverLabel(to element: String, label: String) -> Bool {
        guard !element.isEmpty && !label.isEmpty else {
            return false
        }
        
        _labels[element] = label
        return true
    }
    
    @MainActor
    public static func getVoiceOverLabel(for element: String) -> String? {
        return _labels[element]
    }
    
    @MainActor
    public static func isLabelAssigned(to element: String, label: String) -> Bool {
        return _labels[element] == label
    }
    
    @MainActor @discardableResult
    public static func removeVoiceOverLabel(from element: String) -> Bool {
        return _labels.removeValue(forKey: element) != nil
    }
    
    @MainActor @discardableResult
    public static func clearAllLabels() -> Bool {
        _labels.removeAll()
        return true
    }
    
    /// Gets the total number of assigned labels
    @MainActor public static var labelCount: Int {
        return _labels.count
    }
    
    // MARK: - Navigation Support
    
    /// Internal storage for navigation elements and current focus
    @MainActor private static var _navigationElements: [String] = []
    @MainActor private static var _currentFocusIndex: Int = -1
    @MainActor private static var _announcements: [String] = []
    
    /// Sets up navigation elements in the order they should be traversed
    /// - Parameter elements: Array of element identifiers in navigation order
    @MainActor
    public static func setNavigationElements(_ elements: [String]) {
        _navigationElements = elements
        _currentFocusIndex = elements.isEmpty ? -1 : 0
        if let first = currentFocusedElement {
            announceElement(first)
        }
    }
    
    /// Gets the currently focused element
    @MainActor
    public static var currentFocusedElement: String? {
        guard _currentFocusIndex >= 0 && _currentFocusIndex < _navigationElements.count else {
            return nil
        }
        return _navigationElements[_currentFocusIndex]
    }
    
    /// Moves focus to the next element in navigation order
    /// - Returns: `true` if navigation was successful
    @MainActor @discardableResult
    public static func navigateToNext() -> Bool {
        guard !_navigationElements.isEmpty else { return false }
        
        _currentFocusIndex = (_currentFocusIndex + 1) % _navigationElements.count
        let focusedElement = _navigationElements[_currentFocusIndex]
        
        // Announce the focused element
        announceElement(focusedElement)
        
        return true
    }
    
    /// Moves focus to the previous element in navigation order
    /// - Returns: `true` if navigation was successful
    @MainActor @discardableResult
    public static func navigateToPrevious() -> Bool {
        guard !_navigationElements.isEmpty else { return false }
        
        _currentFocusIndex = _currentFocusIndex <= 0 ? _navigationElements.count - 1 : _currentFocusIndex - 1
        let focusedElement = _navigationElements[_currentFocusIndex]
        
        // Announce the focused element
        announceElement(focusedElement)
        
        return true
    }
    
    /// Announces an element to VoiceOver
    /// - Parameter element: The element identifier to announce
    @MainActor
    private static func announceElement(_ element: String) {
        let label = _labels[element] ?? element
        _announcements.append("Focused: \(label)")
        // Always keep only the last 10 announcements
        while _announcements.count > 10 {
            _announcements.removeFirst()
        }
    }
    
    /// Gets the list of recent announcements
    @MainActor
    public static var recentAnnouncements: [String] {
        return _announcements
    }
    
    /// Clears the announcement history
    @MainActor
    public static func clearAnnouncements() {
        _announcements.removeAll()
    }
    
    // MARK: - Internal Methods (for testing)
    
    /// Resets the manager to its initial state (for testing purposes)
    @MainActor
    internal static func reset() async {
        _voiceOverEnabled = false
        _labels.removeAll()
        _navigationElements.removeAll()
        _currentFocusIndex = -1
        _announcements.removeAll()
    }
} 