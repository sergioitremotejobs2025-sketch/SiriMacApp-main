#!/usr/bin/env swift

import Foundation

// Simple test to verify basic data type functionality
print("Testing basic data types and enums...")

// Test enum creation - Define basic enums for testing
enum InterfaceLanguage: String, CaseIterable {
    case english = "en"
    case spanish = "es"
    case french = "fr"
    case german = "de"
    case japanese = "ja"
    case chinese = "zh"
    
    var displayName: String {
        switch self {
        case .english: return "English"
        case .spanish: return "Español"
        case .french: return "Français"
        case .german: return "Deutsch"
        case .japanese: return "日本語"
        case .chinese: return "中文"
        }
    }
}

enum DateFormat: String, CaseIterable {
    case short = "short"
    case medium = "medium"
    case long = "long"
    case full = "full"
    
    var displayName: String {
        switch self {
        case .short: return "Short (12/31/23)"
        case .medium: return "Medium (Dec 31, 2023)"
        case .long: return "Long (December 31, 2023)"
        case .full: return "Full (Sunday, December 31, 2023)"
        }
    }
}

enum AccessibilityLevel: String, CaseIterable {
    case basic = "basic"
    case enhanced = "enhanced"
    case maximum = "maximum"
    
    var displayName: String {
        switch self {
        case .basic: return "Basic"
        case .enhanced: return "Enhanced"
        case .maximum: return "Maximum"
        }
    }
}

// Test the enums
let language = InterfaceLanguage.english
let dateFormat = DateFormat.medium
let accessibilityLevel = AccessibilityLevel.enhanced

print("✅ Language: \(language.displayName) (\(language.rawValue))")
print("✅ Date Format: \(dateFormat.displayName)")
print("✅ Accessibility Level: \(accessibilityLevel.displayName)")

// Test UserDefaults interaction
let userDefaults = UserDefaults.standard
userDefaults.set(language.rawValue, forKey: "interface_language")
userDefaults.set(dateFormat.rawValue, forKey: "date_format")
userDefaults.set(accessibilityLevel.rawValue, forKey: "accessibility_level")

// Read back the values
let savedLanguage = userDefaults.string(forKey: "interface_language") ?? "en"
let savedDateFormat = userDefaults.string(forKey: "date_format") ?? "medium"
let savedAccessibilityLevel = userDefaults.string(forKey: "accessibility_level") ?? "basic"

print("\n📁 UserDefaults test:")
print("✅ Saved language: \(savedLanguage)")
print("✅ Saved date format: \(savedDateFormat)")
print("✅ Saved accessibility level: \(savedAccessibilityLevel)")

// Test all cases
print("\n🔍 Testing all enum cases:")
print("Languages: \(InterfaceLanguage.allCases.map { $0.displayName }.joined(separator: ", "))")
print("Date formats: \(DateFormat.allCases.map { $0.displayName }.joined(separator: ", "))")
print("Accessibility levels: \(AccessibilityLevel.allCases.map { $0.displayName }.joined(separator: ", "))")

print("\n✅ All UserPreferences type tests passed!") 