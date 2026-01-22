import Foundation
import SwiftUI

// MARK: - Keyboard Navigation Manager

/// Manages keyboard navigation for accessible UI components.
///
/// Provides comprehensive keyboard navigation support including:
/// - Tab and Shift+Tab navigation
/// - Arrow key navigation (up, down, left, right)
/// - Activation keys (Enter, Space)
/// - Dismissal keys (Escape)
/// - Automatic focus management
/// - Navigation history tracking
///
/// This manager ensures all interactive elements are accessible via keyboard
/// and automatically skips disabled elements during navigation.
///
/// **Usage:**
/// ```swift
/// let manager = KeyboardNavigationManager()
/// manager.setNavigationElements([element1, element2, element3])
/// manager.handleTabNavigation() // Moves to next enabled element
/// manager.handleActivationKey(.enter) // Activates current element
/// ```
@MainActor
public class KeyboardNavigationManager: ObservableObject {
    
    // MARK: - Properties
    
    @Published public private(set) var navigationElements: [NavigationElement] = []
    @Published public private(set) var currentFocus: NavigationElement?
    @Published public private(set) var navigationHistory: [NavigationElement] = []
    
    private var navigationDelegate: KeyboardNavigationDelegate?
    
    // MARK: - Initialization
    
    public init() {
        self.navigationElements = []
        self.currentFocus = nil
        self.navigationHistory = []
    }
    
    // MARK: - Public Methods
    
    public func setNavigationElements(_ elements: [NavigationElement]) {
        self.navigationElements = elements
        if currentFocus == nil && !elements.isEmpty {
            // Set focus to first enabled element if available
            if let firstEnabled = elements.first(where: { $0.isEnabled }) {
                currentFocus = firstEnabled
            } else if !elements.isEmpty {
                // If no enabled elements, still set to first (for edge case handling)
                currentFocus = elements.first
            }
        }
    }
    
    public func setCurrentFocus(_ element: NavigationElement) {
        self.currentFocus = element
        if !navigationHistory.contains(element) {
            navigationHistory.append(element)
        }
    }
    
    /// Handles Tab key navigation (forward)
    public func handleTabNavigation() {
        guard let current = currentFocus,
              let currentIndex = navigationElements.firstIndex(of: current) else {
            setInitialFocus(direction: .forward)
            return
        }
        
        let nextIndex = findNextEnabledIndex(from: currentIndex, direction: .forward)
        if let nextIndex = nextIndex {
            navigateToElement(at: nextIndex)
        }
    }
    
    /// Handles Shift+Tab key navigation (reverse)
    public func handleShiftTabNavigation() {
        guard let current = currentFocus,
              let currentIndex = navigationElements.firstIndex(of: current) else {
            setInitialFocus(direction: .backward)
            return
        }
        
        let previousIndex = findNextEnabledIndex(from: currentIndex, direction: .backward)
        if let previousIndex = previousIndex {
            navigateToElement(at: previousIndex)
        }
    }
    
    /// Handles arrow key navigation
    /// - Parameter direction: The direction to navigate
    public func handleArrowNavigation(_ direction: NavigationDirection) {
        guard let current = currentFocus,
              let currentIndex = navigationElements.firstIndex(of: current) else {
            return
        }
        
        let navigationDirection = NavigationDirectionWrapper(direction)
        let nextIndex = findNextEnabledIndex(from: currentIndex, direction: navigationDirection)
        
        if let nextIndex = nextIndex {
            navigateToElement(at: nextIndex)
        }
    }
    
    /// Sets initial focus when no element is currently focused
    /// - Parameter direction: The direction (.forward = first, .backward = last)
    private func setInitialFocus(direction: NavigationDirectionWrapper) {
        let element: NavigationElement?
        switch direction {
        case .forward:
            element = navigationElements.first(where: { $0.isEnabled })
        case .backward:
            element = navigationElements.last(where: { $0.isEnabled })
        }
        
        if let element = element {
            setCurrentFocus(element)
        }
    }
    
    /// Finds the next enabled element index in the specified direction
    /// - Parameters:
    ///   - from: Starting index
    ///   - direction: Direction to search (.forward or .backward)
    /// - Returns: Index of next enabled element, or nil if none found
    private func findNextEnabledIndex(from startIndex: Int, direction: NavigationDirectionWrapper) -> Int? {
        var attempts = 0
        var currentIndex = calculateNextIndex(from: startIndex, direction: direction)
        
        while attempts < navigationElements.count {
            let element = navigationElements[currentIndex]
            if element.isEnabled {
                return currentIndex
            }
            currentIndex = calculateNextIndex(from: currentIndex, direction: direction)
            attempts += 1
        }
        
        return nil
    }
    
    /// Calculates the next index in the specified direction with wrapping
    /// - Parameters:
    ///   - from: Current index
    ///   - direction: Direction to move
    /// - Returns: Next index with wrapping
    private func calculateNextIndex(from index: Int, direction: NavigationDirectionWrapper) -> Int {
        switch direction {
        case .forward:
            return (index + 1) % navigationElements.count
        case .backward:
            return index == 0 ? navigationElements.count - 1 : index - 1
        }
    }
    
    /// Navigates to an element at the specified index and notifies delegate
    /// - Parameter index: Index of element to navigate to
    private func navigateToElement(at index: Int) {
        guard index >= 0 && index < navigationElements.count else { return }
        let element = navigationElements[index]
        setCurrentFocus(element)
        navigationDelegate?.didNavigateToElement(element)
    }
    
    /// Internal direction wrapper for navigation
    private enum NavigationDirectionWrapper {
        case forward
        case backward
        
        init(_ direction: NavigationDirection) {
            switch direction {
            case .right, .down:
                self = .forward
            case .left, .up:
                self = .backward
            }
        }
    }
    
    public func handleActivationKey(_ key: ActivationKey) {
        guard let current = currentFocus else { return }
        
        navigationDelegate?.didActivateElement(current, withKey: key)
    }
    
    public func handleDismissalKey(_ key: DismissalKey) {
        guard let current = currentFocus else { return }
        
        navigationDelegate?.didDismissElement(current, withKey: key)
    }
    
    public func clearNavigationHistory() {
        navigationHistory.removeAll()
    }
    
    public func getNavigationHistory() -> [NavigationElement] {
        return navigationHistory
    }
    
    public func setNavigationDelegate(_ delegate: KeyboardNavigationDelegate?) {
        self.navigationDelegate = delegate
    }
    
    public func resetNavigationState() {
        currentFocus = navigationElements.first
        navigationHistory.removeAll()
    }
    
    // MARK: - Accessibility Support
    
    public func announceCurrentFocus() -> String {
        guard let current = currentFocus else {
            return "No element focused"
        }
        
        return "Focused on \(current.id)"
    }
    
    public func getFocusableElements() -> [NavigationElement] {
        return navigationElements.filter { $0.isEnabled }
    }
    
    public func isElementFocusable(_ element: NavigationElement) -> Bool {
        return navigationElements.contains(element) && element.isEnabled
    }
}

// MARK: - Keyboard Navigation Delegate

@MainActor
public protocol KeyboardNavigationDelegate: AnyObject {
    func didNavigateToElement(_ element: NavigationElement)
    func didActivateElement(_ element: NavigationElement, withKey key: ActivationKey)
    func didDismissElement(_ element: NavigationElement, withKey key: DismissalKey)
}

// MARK: - Default Implementation

public extension KeyboardNavigationDelegate {
    func didNavigateToElement(_ element: NavigationElement) {
        // Default implementation does nothing
    }
    
    func didActivateElement(_ element: NavigationElement, withKey key: ActivationKey) {
        // Default implementation does nothing
    }
    
    func didDismissElement(_ element: NavigationElement, withKey key: DismissalKey) {
        // Default implementation does nothing
    }
} 