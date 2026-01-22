import Foundation

// MARK: - App Feature Enum

enum AppFeature: String, CaseIterable {
    case aiChat = "ai_chat"
    case taskManagement = "task_management"
    case textSummarization = "text_summarization"

    case fileManagement = "file_management"
    case projectManagement = "project_management"
    case notes = "notes"
    case systemIntegration = "system_integration"
    case chatGPT = "chat_gpt"
    case floatingMenu = "floating_menu"
    case settings = "settings"
    case globalAccessibility = "global_accessibility"
    case invalid = "invalid"
    
    // MARK: - Display Properties
    
    var displayName: String {
        switch self {
        case .aiChat:
            return "AI Chat"
        case .taskManagement:
            return "Task Management"
        case .textSummarization:
            return "Text Summarization"

        case .fileManagement:
            return "File Management"
        case .projectManagement:
            return "Project Management"
        case .notes:
            return "Notes"
        case .systemIntegration:
            return "System Integration"
        case .chatGPT:
            return "ChatGPT"
        case .floatingMenu:
            return "Floating Menu"
        case .settings:
            return "Settings"
        case .globalAccessibility:
            return "Global Accessibility"
        case .invalid:
            return "Invalid"
        }
    }
    
    var description: String {
        switch self {
        case .aiChat:
            return "Access AI chat functionality"
        case .taskManagement:
            return "Manage tasks and projects"
        case .textSummarization:
            return "Summarize text content"

        case .fileManagement:
            return "Manage files and documents"
        case .projectManagement:
            return "Manage projects and workflows"
        case .notes:
            return "Create and manage notes"
        case .systemIntegration:
            return "System integration features"
        case .chatGPT:
            return "Access ChatGPT functionality"
        case .floatingMenu:
            return "Floating menu interface"
        case .settings:
            return "Application settings"
        case .globalAccessibility:
            return "Global accessibility features"
        case .invalid:
            return "Invalid feature"
        }
    }
    
    var iconName: String {
        switch self {
        case .aiChat:
            return "brain.head.profile"
        case .taskManagement:
            return "checklist"
        case .textSummarization:
            return "text.quote"

        case .fileManagement:
            return "folder"
        case .projectManagement:
            return "chart.bar.doc.horizontal"
        case .notes:
            return "note.text"
        case .systemIntegration:
            return "gearshape"
        case .chatGPT:
            return "message.and.waveform"
        case .floatingMenu:
            return "list.bullet.circle"
        case .settings:
            return "gearshape.2"
        case .globalAccessibility:
            return "accessibility"
        case .invalid:
            return "exclamationmark.triangle"
        }
    }
    
    // MARK: - Validation
    
    var isValid: Bool {
        return self != .invalid
    }
    
    // MARK: - Feature Categories
    
    var category: FeatureCategory {
        switch self {
        case .aiChat, .textSummarization, .chatGPT:
            return .ai
        case .taskManagement, .projectManagement:
            return .productivity
        case .fileManagement, .notes:
            return .organization

        case .floatingMenu, .settings, .globalAccessibility:
            return .system
        case .systemIntegration:
            return .system
        case .invalid:
            return .invalid
        }
    }
}

// MARK: - Feature Category

enum FeatureCategory: String, CaseIterable {
    case ai = "ai"
    case productivity = "productivity"
    case organization = "organization"
    case information = "information"
    case system = "system"
    case invalid = "invalid"
    
    var displayName: String {
        switch self {
        case .ai:
            return "AI Features"
        case .productivity:
            return "Productivity"
        case .organization:
            return "Organization"
        case .information:
            return "Information"
        case .system:
            return "System"
        case .invalid:
            return "Invalid"
        }
    }
    
    var features: [AppFeature] {
        return AppFeature.allCases.filter { $0.category == self }
    }
} 