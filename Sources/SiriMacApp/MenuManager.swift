import Foundation
import SwiftUI

@MainActor
final class MenuManager: ObservableObject {
    
    // MARK: - Properties
    
    @Published var isMenuOpen: Bool = false
    @Published var selectedItem: String = ""
    
    private let voiceOverManager: any VoiceOverManagerProtocol
    
    // MARK: - Initialization
    
    init(voiceOverManager: any VoiceOverManagerProtocol) {
        self.voiceOverManager = voiceOverManager
    }
    
    // MARK: - Menu Operations
    
    func openMenu() async {
        isMenuOpen = true
        voiceOverManager.announce("Menu opened")
    }
    
    func closeMenu() async {
        isMenuOpen = false
        voiceOverManager.announce("Menu closed")
    }
    
    func selectItem(_ item: String) async {
        selectedItem = item
        voiceOverManager.announce("\(item) selected")
    }
    
    func toggleMenu() async {
        if isMenuOpen {
            await closeMenu()
        } else {
            await openMenu()
        }
    }
    
    // MARK: - Menu State
    
    func getMenuState() -> String {
        return isMenuOpen ? "open" : "closed"
    }
    
    func getSelectedItem() -> String {
        return selectedItem
    }
    
    func clearSelection() {
        selectedItem = ""
    }
    
    // MARK: - Menu Items
    
    func getAvailableItems() -> [String] {
        return [
            "Create Task",
            "Create Note",
            "Open AI Chat",
            "Settings",
            "Help",
            "About",
            "Quit"
        ]
    }
    
    func isItemAvailable(_ item: String) -> Bool {
        return getAvailableItems().contains(item)
    }
    
    // MARK: - VoiceOver Integration
    
    func announceMenuState() async {
        let state = getMenuState()
        voiceOverManager.announce("Menu is \(state)")
    }
    
    func announceAvailableItems() async {
        let items = getAvailableItems()
        let itemList = items.joined(separator: ", ")
        voiceOverManager.announce("Available items: \(itemList)")
    }
    
    func announceItemCount() async {
        let count = getAvailableItems().count
        voiceOverManager.announce("\(count) items available in menu")
    }
} 