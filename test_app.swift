#!/usr/bin/env swift

import SwiftUI
import AppKit

// Simple test app to verify basic SwiftUI functionality
@main
struct TestApp: App {
    var body: some Scene {
        WindowGroup {
            TestContentView()
        }
    }
}

// Mock GlobalAccessibilityManager for testing
class GlobalAccessibilityManager: ObservableObject {
    @Published var hotkeyStatus: String = "Ready"
    @Published var isEnabled: Bool = false
    
    func enableHotkey() {
        isEnabled = true
        hotkeyStatus = "Enabled"
    }
    
    func disableHotkey() {
        isEnabled = false
        hotkeyStatus = "Disabled"
    }
}

struct TestContentView: View {
    @StateObject private var globalAccessibilityManager = GlobalAccessibilityManager()
    @State private var showingSettings = false
    
    var body: some View {
        VStack(spacing: 20) {
            Text("🧪 SiriMacApp Test Interface")
                .font(.largeTitle)
                .fontWeight(.bold)
            
            Text("Status: \(globalAccessibilityManager.hotkeyStatus)")
                .font(.title2)
                .foregroundColor(globalAccessibilityManager.isEnabled ? .green : .red)
            
            HStack(spacing: 15) {
                Button("Enable Hotkey") {
                    globalAccessibilityManager.enableHotkey()
                }
                .buttonStyle(.borderedProminent)
                
                Button("Disable Hotkey") {
                    globalAccessibilityManager.disableHotkey()
                }
                .buttonStyle(.bordered)
                
                Button("Settings") {
                    showingSettings = true
                }
                .buttonStyle(.bordered)
            }
            
            VStack(alignment: .leading, spacing: 10) {
                Text("🔧 Test Features:")
                    .font(.headline)
                
                Text("• Basic SwiftUI interface")
                Text("• State management")
                Text("• Button interactions")
                Text("• ObservableObject pattern")
            }
            .padding()
            .background(Color.gray.opacity(0.1))
            .cornerRadius(8)
        }
        .padding()
        .frame(minWidth: 400, minHeight: 300)
        .sheet(isPresented: $showingSettings) {
            SettingsView()
        }
    }
}

struct SettingsView: View {
    @Environment(\.presentationMode) var presentationMode
    
    var body: some View {
        VStack(spacing: 20) {
            Text("⚙️ Test Settings")
                .font(.title)
                .fontWeight(.bold)
            
            Text("This is a test settings view to verify modal presentation.")
                .multilineTextAlignment(.center)
            
            Button("Close") {
                presentationMode.wrappedValue.dismiss()
            }
            .buttonStyle(.borderedProminent)
        }
        .padding()
        .frame(minWidth: 300, minHeight: 200)
    }
} 