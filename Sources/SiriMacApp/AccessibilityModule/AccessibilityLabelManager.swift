import Foundation
import SwiftUI

@MainActor
final class AccessibilityLabelManager: ObservableObject {
    
    // MARK: - Properties
    
    private let voiceOverManager: any VoiceOverManagerProtocol
    
    // MARK: - Initialization
    
    init(voiceOverManager: any VoiceOverManagerProtocol) {
        self.voiceOverManager = voiceOverManager
    }
    
    // MARK: - Label Management
    
    func getLabel(for element: String) async -> String {
        switch element {
        case "Menu Button": return "Open main menu"
        case "Settings Button": return "Open settings panel"
        case "Help Button": return "Open help documentation"
        case "About Button": return "About this application"
        case "Quit Button": return "Quit application"
        case "Create Task Button": return "Create new task"
        case "Create Note Button": return "Create new note"
        case "AI Chat Button": return "Open AI chat interface"
        case "Save Button": return "Save changes"
        case "Cancel Button": return "Cancel operation"
        case "Delete Button": return "Delete item"
        case "Edit Button": return "Edit item"
        case "Search Field": return "Search input field"
        case "Filter Dropdown": return "Filter options dropdown"
        case "Sort Button": return "Sort items"
        default: return "Unknown element"
        }
    }
    
    func getHint(for element: String) async -> String {
        switch element {
        case "Menu Button": return "Double-click to open menu with available options"
        case "Settings Button": return "Double-click to configure app preferences"
        case "Help Button": return "Double-click to open help documentation"
        case "About Button": return "Double-click to view application information"
        case "Quit Button": return "Double-click to quit the application"
        case "Create Task Button": return "Double-click to create a new task"
        case "Create Note Button": return "Double-click to create a new note"
        case "AI Chat Button": return "Double-click to start AI conversation"
        case "Save Button": return "Double-click to save your changes"
        case "Cancel Button": return "Double-click to cancel without saving"
        case "Delete Button": return "Double-click to permanently delete this item"
        case "Edit Button": return "Double-click to edit this item"
        case "Search Field": return "Type to search for items"
        case "Filter Dropdown": return "Select to filter items by category"
        case "Sort Button": return "Double-click to change sort order"
        default: return "Double-click to activate"
        }
    }
    
    func getTraits(for element: String) async -> Set<String> {
        switch element {
        case "Menu Button", "Settings Button", "Help Button", "About Button", "Quit Button",
             "Create Task Button", "Create Note Button", "AI Chat Button", "Save Button",
             "Cancel Button", "Delete Button", "Edit Button", "Sort Button":
            return ["button"]
        case "Main Menu", "Context Menu", "Dropdown Menu":
            return ["menu"]
        case "Search Field", "Text Input":
            return ["searchField"]
        case "Filter Dropdown":
            return ["button", "searchField"]
        case "List View", "Table View":
            return ["list"]
        case "Checkbox":
            return ["button", "checkbox"]
        case "Radio Button":
            return ["button", "radioButton"]
        case "Slider":
            return ["adjustable"]
        case "Link":
            return ["link"]
        default:
            return []
        }
    }
    
    // MARK: - Label Validation
    
    func validateLabel(_ label: String) -> Bool {
        return !label.isEmpty && label != "Unknown element"
    }
    
    func validateHint(_ hint: String) -> Bool {
        return !hint.isEmpty && hint != "Double-click to activate"
    }
    
    func validateTraits(_ traits: Set<String>) -> Bool {
        return !traits.isEmpty
    }
    
    // MARK: - Label Generation
    
    func generateLabel(for elementType: String, action: String) -> String {
        return "\(action) \(elementType.lowercased())"
    }
    
    func generateHint(for elementType: String, action: String) -> String {
        return "Double-click to \(action.lowercased()) \(elementType.lowercased())"
    }
    
    // MARK: - Dynamic Labels
    
    func getDynamicLabel(for element: String, context: String) async -> String {
        let baseLabel = await getLabel(for: element)
        
        switch context {
        case "loading":
            return "\(baseLabel) (loading...)"
        case "disabled":
            return "\(baseLabel) (disabled)"
        case "selected":
            return "\(baseLabel) (selected)"
        case "error":
            return "\(baseLabel) (error)"
        default:
            return baseLabel
        }
    }
    
    func getDynamicHint(for element: String, context: String) async -> String {
        let baseHint = await getHint(for: element)
        
        switch context {
        case "loading":
            return "\(baseHint). Please wait..."
        case "disabled":
            return "\(baseHint). Currently unavailable."
        case "selected":
            return "\(baseHint). Currently selected."
        case "error":
            return "\(baseHint). Error occurred."
        default:
            return baseHint
        }
    }
    
    // MARK: - Accessibility Announcements
    
    func announceLabel(for element: String) async {
        let label = await getLabel(for: element)
        voiceOverManager.announce("Label: \(label)")
    }
    
    func announceHint(for element: String) async {
        let hint = await getHint(for: element)
        voiceOverManager.announce("Hint: \(hint)")
    }
    
    func announceTraits(for element: String) async {
        let traits = await getTraits(for: element)
        let traitNames = traits.map { traitName(for: $0) }.joined(separator: ", ")
        voiceOverManager.announce("Traits: \(traitNames)")
    }
    
    // MARK: - Helper Methods
    
    private func traitName(for trait: String) -> String {
        switch trait {
        case "button": return "button"
        case "menu": return "menu"
        case "searchField": return "search field"
        case "list": return "list"
        case "checkbox": return "checkbox"
        case "radioButton": return "radio button"
        case "adjustable": return "adjustable"
        case "link": return "link"
        default: return "unknown"
        }
    }
    
    // MARK: - Label Statistics
    
    func getLabelStatistics() async -> LabelStatistics {
        let elements = [
            "Menu Button", "Settings Button", "Help Button", "About Button", "Quit Button",
            "Create Task Button", "Create Note Button", "AI Chat Button", "Save Button",
            "Cancel Button", "Delete Button", "Edit Button", "Search Field", "Filter Dropdown", "Sort Button"
        ]
        
        var validLabels = 0
        var validHints = 0
        var validTraits = 0
        
        for element in elements {
            let label = await getLabel(for: element)
            let hint = await getHint(for: element)
            let traits = await getTraits(for: element)
            
            if validateLabel(label) { validLabels += 1 }
            if validateHint(hint) { validHints += 1 }
            if validateTraits(traits) { validTraits += 1 }
        }
        
        return LabelStatistics(
            totalElements: elements.count,
            validLabels: validLabels,
            validHints: validHints,
            validTraits: validTraits
        )
    }
}

// MARK: - Supporting Types

struct LabelStatistics {
    let totalElements: Int
    let validLabels: Int
    let validHints: Int
    let validTraits: Int
    
    var labelCoverage: Double {
        return Double(validLabels) / Double(totalElements)
    }
    
    var hintCoverage: Double {
        return Double(validHints) / Double(totalElements)
    }
    
    var traitCoverage: Double {
        return Double(validTraits) / Double(totalElements)
    }
    
    var overallCoverage: Double {
        return (labelCoverage + hintCoverage + traitCoverage) / 3.0
    }
} 