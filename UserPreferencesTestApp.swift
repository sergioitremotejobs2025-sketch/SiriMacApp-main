import SwiftUI
import AppKit

// Mock GlobalAccessibilityManager for testing
class GlobalAccessibilityManager: ObservableObject {
    @Published var hotkeyStatus: String = "Test Mode"
    @Published var isEnabled: Bool = false
    
    func checkAccessibilityPermission() -> Bool {
        return true
    }
}

// Mock UserPreferencesSettingsView for testing
struct UserPreferencesSettingsView: View {
    @EnvironmentObject var globalAccessibilityManager: GlobalAccessibilityManager
    @State private var selectedLanguage: String = "English"
    @State private var selectedDateFormat: String = "Medium"
    @State private var darkModeEnabled: Bool = false
    @State private var accessibilityEnabled: Bool = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("⚙️ User Preferences")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Form {
                Section("Language & Region") {
                    Picker("Language", selection: $selectedLanguage) {
                        Text("English").tag("English")
                        Text("Spanish").tag("Spanish")
                        Text("French").tag("French")
                        Text("German").tag("German")
                    }
                    .pickerStyle(MenuPickerStyle())
                    
                    Picker("Date Format", selection: $selectedDateFormat) {
                        Text("Short").tag("Short")
                        Text("Medium").tag("Medium")
                        Text("Long").tag("Long")
                        Text("Full").tag("Full")
                    }
                    .pickerStyle(MenuPickerStyle())
                }
                
                Section("Appearance") {
                    Toggle("Dark Mode", isOn: $darkModeEnabled)
                }
                
                Section("Accessibility") {
                    Toggle("Enhanced Accessibility", isOn: $accessibilityEnabled)
                    
                    Text("Hotkey Status: \(globalAccessibilityManager.hotkeyStatus)")
                        .foregroundColor(.secondary)
                }
            }
            
            HStack {
                Button("Reset to Defaults") {
                    selectedLanguage = "English"
                    selectedDateFormat = "Medium"
                    darkModeEnabled = false
                    accessibilityEnabled = false
                }
                .buttonStyle(.bordered)
                
                Spacer()
                
                Button("Save Changes") {
                    // Mock save action
                    print("Preferences saved")
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .padding()
        .frame(minWidth: 500, minHeight: 400)
    }
}

// Standalone test app for User Preferences UI
@main
struct UserPreferencesTestApp: App {
    var body: some Scene {
        WindowGroup {
            UserPreferencesSettingsView()
                .environmentObject(GlobalAccessibilityManager())
        }
        .windowStyle(.titleBar)
        .windowResizability(.contentSize)
    }
}

// Minimal GlobalAccessibilityManager for testing
class GlobalAccessibilityManager: ObservableObject {
    @Published var hotkeyStatus = "Test Mode"
    
    func checkAccessibilityPermission() -> Bool {
        return true
    }
}

// Minimal AppSettings for testing
class AppSettings: ObservableObject {
    static let shared = AppSettings()
    
    func loadSettings() {}
    func resetToDefaults() {}
    func updatePermissionStatus(_ status: PermissionStatus) {}
    func getPermissionStatistics() -> PermissionStatistics {
        return PermissionStatistics(requestCount: 0, grantedCount: 0, deniedCount: 0)
    }
    func resetPermissionStatistics() {}
}

// Minimal types for testing
enum PermissionStatus {
    case granted, denied
}

struct PermissionStatistics {
    let requestCount: Int
    let grantedCount: Int
    let deniedCount: Int
    var successRate: Double { return grantedCount > 0 ? Double(grantedCount) / Double(requestCount) * 100 : 0 }
    var denialRate: Double { return deniedCount > 0 ? Double(deniedCount) / Double(requestCount) * 100 : 0 }
}

extension PermissionStatus {
    var icon: String { return self == .granted ? "checkmark.shield" : "xmark.shield" }
    var color: Color { return self == .granted ? .green : .red }
    var displayName: String { return self == .granted ? "Granted" : "Denied" }
} 