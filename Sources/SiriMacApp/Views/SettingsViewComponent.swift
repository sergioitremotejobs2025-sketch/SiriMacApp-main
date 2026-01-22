import SwiftUI

/// SettingsViewComponent - Extracted from ContentView.swift
/// This component handles the settings-related UI elements including:
/// - Hotkey status bar
/// - Settings button
/// - Font scaling support
/// - Accessibility compliance
struct SettingsViewComponent: View {
    
    // MARK: - Properties
    
    @ObservedObject var globalAccessibilityManager: GlobalAccessibilityManager
    let userFontSizeScale: CGFloat
    let onSettingsTapped: (() -> Void)?
    
    // MARK: - Initialization
    
    init(
        globalAccessibilityManager: GlobalAccessibilityManager,
        userFontSizeScale: CGFloat,
        onSettingsTapped: (() -> Void)? = nil
    ) {
        self.globalAccessibilityManager = globalAccessibilityManager
        self.userFontSizeScale = userFontSizeScale
        self.onSettingsTapped = onSettingsTapped
    }
    
    // MARK: - Body
    
    var body: some View {
        HStack {
            // Hotkey status display
            hotkeyStatusView
            
            Spacer()
            
            // Settings button
            settingsButton
        }
        .padding(.horizontal)
        .padding(.vertical, 4)
        .background(Color(NSColor.controlBackgroundColor))
    }
    
    // MARK: - Subviews
    
    private var hotkeyStatusView: some View {
        Text("Hotkey Status: \(globalAccessibilityManager.hotkeyStatus)")
            .font(.system(size: 12 * userFontSizeScale))
            .foregroundColor(.secondary)
            .accessibilityIdentifier("HotkeyStatus")
            .dynamicTypeSize(.xSmall ... .accessibility5)
    }
    
    private var settingsButton: some View {
        Button("Settings") {
            onSettingsTapped?()
        }
        .buttonStyle(.bordered)
        .font(.system(size: 12 * userFontSizeScale))
        .accessibilityIdentifier("SettingsButton")
        .accessibilityLabel("Settings")
        .accessibilityHint("Tap to open application settings")
        .accessibilityValue("Available")
    }
}

// MARK: - Preview

#Preview {
    SettingsViewComponent(
        globalAccessibilityManager: GlobalAccessibilityManager(),
        userFontSizeScale: 1.0,
        onSettingsTapped: { print("Settings tapped") }
    )
    .padding()
}
