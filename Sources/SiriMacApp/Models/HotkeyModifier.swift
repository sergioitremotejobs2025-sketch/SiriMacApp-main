import Foundation

/// Represents modifier keys for hotkey combinations
public enum HotkeyModifier: String, CaseIterable, Codable, RawRepresentable, Sendable {
    case command = "command"
    case option = "option"
    case shift = "shift"
    case control = "control"
} 