import Foundation

/// Represents a complete hotkey configuration with action, hotkey input, and enablement
public struct HotkeyConfiguration: Codable, Equatable, Hashable, Sendable {
    public let id: String
    public let hotkey: HotkeyInput
    public let action: HotkeyAction
    public let isEnabled: Bool
    public let createdAt: Date
    public let updatedAt: Date
    
    public init(id: String = UUID().uuidString, hotkey: HotkeyInput, action: HotkeyAction, isEnabled: Bool) {
        self.id = id
        self.hotkey = hotkey
        self.action = action
        self.isEnabled = isEnabled
        self.createdAt = Date()
        self.updatedAt = Date()
    }
    
    // Deprecated: For backward compatibility with old code using keyCode/modifiers
    @available(*, deprecated, message: "Use hotkey instead.")
    public var keyCode: UInt16 { hotkey.keyCode }
    @available(*, deprecated, message: "Use hotkey instead.")
    public var modifiers: Set<HotkeyModifier> { hotkey.modifiers }
    
    // Deprecated: Old initializers
    @available(*, deprecated, message: "Use init(id:hotkey:action:isEnabled:) instead.")
    public init(action: HotkeyAction, keyCode: UInt16, modifiers: Set<HotkeyModifier>) {
        self.init(id: UUID().uuidString,
                  hotkey: HotkeyInput(keyCode: keyCode, modifiers: modifiers),
                  action: action,
                  isEnabled: true)
    }
    @available(*, deprecated, message: "Use init(id:hotkey:action:isEnabled:) instead.")
    public init(action: HotkeyAction, keyCode: UInt16, modifiers: [HotkeyModifier]) {
        self.init(id: UUID().uuidString,
                  hotkey: HotkeyInput(keyCode: keyCode, modifiers: Set(modifiers)),
                  action: action,
                  isEnabled: true)
    }
} 