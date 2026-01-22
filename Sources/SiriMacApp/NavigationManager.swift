import Foundation
import SwiftUI

@MainActor
final class NavigationManager: ObservableObject {
    
    // MARK: - Properties
    
    @Published var currentFocus: String = ""
    @Published var focusHistory: [String] = []
    
    private let voiceOverManager: any VoiceOverManagerProtocol
    private let tabOrder: [String] = [
        "Menu Button",
        "Settings Button", 
        "Help Button",
        "About Button",
        "Quit Button"
    ]
    
    // MARK: - Initialization
    
    init(voiceOverManager: any VoiceOverManagerProtocol) {
        self.voiceOverManager = voiceOverManager
        setupInitialFocus()
    }
    
    // MARK: - Setup
    
    private func setupInitialFocus() {
        if let firstElement = tabOrder.first {
            currentFocus = firstElement
            focusHistory.append(firstElement)
        }
    }
    
    // MARK: - Tab Order Management
    
    func getTabOrder() async -> [String] {
        return tabOrder
    }
    
    func getTabOrderCount() -> Int {
        return tabOrder.count
    }
    
    func getElementAtIndex(_ index: Int) -> String? {
        guard index >= 0 && index < tabOrder.count else { return nil }
        return tabOrder[index]
    }
    
    // MARK: - Focus Management
    
    func setFocus(_ element: String) async {
        guard tabOrder.contains(element) else { return }
        
        currentFocus = element
        focusHistory.append(element)
        
        await voiceOverManager.setFocus(element)
        await voiceOverManager.showFocusIndicator(for: element)
    }
    
    func getCurrentFocus() -> String {
        return currentFocus
    }
    
    func getFocusHistory() -> [String] {
        return focusHistory
    }
    
    func clearFocusHistory() {
        focusHistory.removeAll()
    }
    
    // MARK: - Navigation
    
    func moveFocusToNext() async {
        guard let currentIndex = tabOrder.firstIndex(of: currentFocus) else {
            await setFocus(tabOrder.first ?? "")
            return
        }
        
        let nextIndex = (currentIndex + 1) % tabOrder.count
        await setFocus(tabOrder[nextIndex])
    }
    
    func moveFocusToPrevious() async {
        guard let currentIndex = tabOrder.firstIndex(of: currentFocus) else {
            await setFocus(tabOrder.first ?? "")
            return
        }
        
        let previousIndex = currentIndex == 0 ? tabOrder.count - 1 : currentIndex - 1
        await setFocus(tabOrder[previousIndex])
    }
    
    func moveFocusToFirst() async {
        await setFocus(tabOrder.first ?? "")
    }
    
    func moveFocusToLast() async {
        await setFocus(tabOrder.last ?? "")
    }
    
    func moveFocusToElement(_ element: String) async {
        await setFocus(element)
    }
    
    // MARK: - Focus Indicators
    
    func showFocusIndicator(for element: String) async {
        await voiceOverManager.showFocusIndicator(for: element)
    }
    
    func hideFocusIndicator() async {
        await voiceOverManager.hideFocusIndicator()
    }
    
    func isFocusIndicatorVisible() -> Bool {
        return voiceOverManager.isFocusIndicatorVisible
    }
    
    func getFocusIndicatorElement() -> String {
        return voiceOverManager.focusIndicatorElement
    }
    
    // MARK: - Navigation State
    
    func getNavigationState() -> NavigationState {
        return NavigationState(
            currentFocus: currentFocus,
            focusHistory: focusHistory,
            totalElements: tabOrder.count,
            currentIndex: tabOrder.firstIndex(of: currentFocus) ?? 0
        )
    }
    
    func resetNavigation() async {
        clearFocusHistory()
        await moveFocusToFirst()
    }
    
    // MARK: - VoiceOver Integration
    
    func announceCurrentFocus() {
        voiceOverManager.announce("Currently focused on: \(currentFocus)")
    }
    
    func announceNavigationDirection(_ direction: String) {
        voiceOverManager.announce("Navigated \(direction)")
    }
    
    func announceElementCount() {
        let count = tabOrder.count
        voiceOverManager.announce("\(count) focusable elements available")
    }
    
    func announceElementPosition() {
        let currentIndex = tabOrder.firstIndex(of: currentFocus) ?? 0
        let position = currentIndex + 1
        let total = tabOrder.count
        voiceOverManager.announce("Element \(position) of \(total)")
    }
    
    // MARK: - Accessibility Support
    
    func getAccessibilityLabel(for element: String) async -> String {
        return await voiceOverManager.getLabel(for: element)
    }
    
    func getAccessibilityHint(for element: String) async -> String {
        return await voiceOverManager.getHint(for: element)
    }
    
    func getAccessibilityTraits(for element: String) async -> Set<String> {
        return await voiceOverManager.getTraits(for: element)
    }
}

// MARK: - Supporting Types

struct NavigationState {
    let currentFocus: String
    let focusHistory: [String]
    let totalElements: Int
    let currentIndex: Int
    
    var isFirstElement: Bool {
        return currentIndex == 0
    }
    
    var isLastElement: Bool {
        return currentIndex == totalElements - 1
    }
    
    var canMoveNext: Bool {
        return currentIndex < totalElements - 1
    }
    
    var canMovePrevious: Bool {
        return currentIndex > 0
    }
} 