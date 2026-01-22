import Foundation
import AppKit

// MARK: - Menu Customization Models (Task 4.2 - RED PHASE)
// Note: MenuTheme and MenuSize are defined in ConfigurationModels.swift

/// Menu customization errors
public enum MenuCustomizationError: Error, Equatable {
    case invalidPosition
    case emptyItemList
    case minimumVisibleItemsRequired
    case itemNotFound
    case persistenceFailure
    case corruptedData
    case invalidSettings
    case systemError(String)
    
    public static func == (lhs: MenuCustomizationError, rhs: MenuCustomizationError) -> Bool {
        switch (lhs, rhs) {
        case (.invalidPosition, .invalidPosition),
             (.emptyItemList, .emptyItemList),
             (.minimumVisibleItemsRequired, .minimumVisibleItemsRequired),
             (.itemNotFound, .itemNotFound),
             (.persistenceFailure, .persistenceFailure),
             (.corruptedData, .corruptedData),
             (.invalidSettings, .invalidSettings):
            return true
        case (.systemError(let lhsMsg), .systemError(let rhsMsg)):
            return lhsMsg == rhsMsg
        default:
            return false
        }
    }
}

/// Theme color configuration
public struct ThemeColors: Equatable, Codable {
    public let background: NSColor
    public let text: NSColor
    public let highlight: NSColor
    public let border: NSColor
    
    public init(background: NSColor, text: NSColor, highlight: NSColor, border: NSColor) {
        self.background = background
        self.text = text
        self.highlight = highlight
        self.border = border
    }
    
    // Codable conformance for NSColor
    enum CodingKeys: String, CodingKey {
        case background, text, highlight, border
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        let bgData = try container.decode(Data.self, forKey: .background)
        let textData = try container.decode(Data.self, forKey: .text)
        let highlightData = try container.decode(Data.self, forKey: .highlight)
        let borderData = try container.decode(Data.self, forKey: .border)
        
        self.background = (try NSKeyedUnarchiver.unarchivedObject(ofClass: NSColor.self, from: bgData)) ?? .white
        self.text = (try NSKeyedUnarchiver.unarchivedObject(ofClass: NSColor.self, from: textData)) ?? .black
        self.highlight = (try NSKeyedUnarchiver.unarchivedObject(ofClass: NSColor.self, from: highlightData)) ?? .blue
        self.border = (try NSKeyedUnarchiver.unarchivedObject(ofClass: NSColor.self, from: borderData)) ?? .gray
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        let bgData = try NSKeyedArchiver.archivedData(withRootObject: background, requiringSecureCoding: false)
        let textData = try NSKeyedArchiver.archivedData(withRootObject: text, requiringSecureCoding: false)
        let highlightData = try NSKeyedArchiver.archivedData(withRootObject: highlight, requiringSecureCoding: false)
        let borderData = try NSKeyedArchiver.archivedData(withRootObject: border, requiringSecureCoding: false)
        
        try container.encode(bgData, forKey: .background)
        try container.encode(textData, forKey: .text)
        try container.encode(highlightData, forKey: .highlight)
        try container.encode(borderData, forKey: .border)
    }
    
    public static var light: ThemeColors {
        ThemeColors(
            background: .white,
            text: .black,
            highlight: NSColor(red: 0.0, green: 0.5, blue: 1.0, alpha: 1.0),
            border: .gray
        )
    }
    
    public static var dark: ThemeColors {
        ThemeColors(
            background: .black,
            text: .white,
            highlight: NSColor(red: 0.0, green: 0.6, blue: 1.0, alpha: 1.0),
            border: .darkGray
        )
    }
}

/// Menu dimensions based on size
public struct MenuDimensions: Equatable, Codable {
    public let width: CGFloat
    public let itemHeight: CGFloat
    public let padding: CGFloat
    
    public init(width: CGFloat, itemHeight: CGFloat, padding: CGFloat = 8) {
        self.width = width
        self.itemHeight = itemHeight
        self.padding = padding
    }
    
    public static var small: MenuDimensions {
        MenuDimensions(width: 200, itemHeight: 30, padding: 6)
    }
    
    public static var medium: MenuDimensions {
        MenuDimensions(width: 300, itemHeight: 40, padding: 8)
    }
    
    public static var large: MenuDimensions {
        MenuDimensions(width: 400, itemHeight: 50, padding: 10)
    }
}

/// Complete menu customization settings (TDD Version for Task 4.2)
public struct MenuCustomizationSettingsV2: Equatable, Codable {
    public let theme: MenuTheme
    public let size: MenuSize
    public let itemOrder: [String]
    public let visibleItems: Set<String>
    
    @MainActor
    public var themeColors: ThemeColors {
        switch theme {
        case .light:
            return .light
        case .dark:
            return .dark
        case .auto:
            // Follow system appearance
            let systemIsDark = NSApp.effectiveAppearance.name == .darkAqua
            return systemIsDark ? .dark : .light
        }
    }
    
    public var dimensions: MenuDimensions {
        switch size {
        case .small:
            return .small
        case .medium:
            return .medium
        case .large:
            return .large
        }
    }
    
    public init(theme: MenuTheme, size: MenuSize, itemOrder: [String], visibleItems: Set<String>) {
        self.theme = theme
        self.size = size
        self.itemOrder = itemOrder
        self.visibleItems = visibleItems
    }
    
    public static var `default`: MenuCustomizationSettingsV2 {
        MenuCustomizationSettingsV2(
            theme: .auto,
            size: .medium,
            itemOrder: [
                "ai_chat",
                "task_management",
                "text_summarization",
                "weather",
                "notes",
                "file_management",
                "project_management",
                "system_integration"
            ],
            visibleItems: Set([
                "ai_chat",
                "task_management",
                "text_summarization",
                "weather",
                "notes",
                "file_management",
                "project_management",
                "system_integration"
            ])
        )
    }
}

/// Result type for menu customization operations
public struct MenuCustomizationResult {
    public let isSuccess: Bool
    public let error: MenuCustomizationError?
    
    public init(isSuccess: Bool, error: MenuCustomizationError? = nil) {
        self.isSuccess = isSuccess
        self.error = error
    }
}

/// Validation result for menu customization
public struct MenuValidationResult {
    public let isValid: Bool
    public let error: MenuCustomizationError?
    
    public init(isValid: Bool, error: MenuCustomizationError? = nil) {
        self.isValid = isValid
        self.error = error
    }
}

// MARK: - Notification Names

extension Notification.Name {
    /// Posted when menu theme changes
    public static let menuThemeChanged = Notification.Name("menuThemeChanged")
    
    /// Posted when menu size changes
    public static let menuSizeChanged = Notification.Name("menuSizeChanged")
    
    /// Posted when menu customization is updated
    public static let menuCustomizationUpdated = Notification.Name("menuCustomizationUpdated")
}

