// Project 3 Task 3.0.4: Animation System Theming and Customization
// This file defines the animation theme model and presets for user and developer customization.

import Foundation
import SwiftUI

// AnimationTheme is now defined in AnimationModuleTypes.swift to avoid duplication
// This file now only contains AnimationCurve and related functionality

/// Supported animation curves.
public enum AnimationCurve: String, Codable, CaseIterable, Identifiable, Sendable {
    case linear, easeIn, easeOut, easeInOut, spring
    public var id: String { rawValue }
    
    var swiftUIAnimation: Animation {
        switch self {
        case .linear: return .linear
        case .easeIn: return .easeIn
        case .easeOut: return .easeOut
        case .easeInOut: return .easeInOut
        case .spring: return .spring(response: 0.4, dampingFraction: 0.7)
        }
    }
} 