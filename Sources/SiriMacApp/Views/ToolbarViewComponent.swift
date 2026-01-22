import SwiftUI

/// ToolbarViewComponent - Extracted from ContentView.swift
/// This component handles the main toolbar functionality including:
/// - Title display
/// - Speech controls (Speak, Stop, Speech Settings)
/// - Font scaling support
/// - Accessibility compliance
/// - State management for speaking status
struct ToolbarViewComponent: View {
    
    // MARK: - Properties
    
    let userFontSizeScale: CGFloat
    let isSpeaking: Bool
    let onSpeakTapped: () -> Void
    let onStopSpeakingTapped: () -> Void
    let onSpeechSettingsTapped: () -> Void
    
    // MARK: - Initialization
    
    init(
        userFontSizeScale: CGFloat,
        isSpeaking: Bool,
        onSpeakTapped: @escaping () -> Void,
        onStopSpeakingTapped: @escaping () -> Void,
        onSpeechSettingsTapped: @escaping () -> Void
    ) {
        self.userFontSizeScale = userFontSizeScale
        self.isSpeaking = isSpeaking
        self.onSpeakTapped = onSpeakTapped
        self.onStopSpeakingTapped = onStopSpeakingTapped
        self.onSpeechSettingsTapped = onSpeechSettingsTapped
    }
    
    // MARK: - Body
    
    var body: some View {
        HStack(spacing: 16) {
            // Title Section
            titleSection
            
            Spacer()
            
            // Speech Controls Section
            speechControlsSection
        }
    }
    
    // MARK: - Title Section
    
    private var titleSection: some View {
        Text("Tasks")
            .font(.largeTitle)
            .fontWeight(.bold)
            .font(.system(size: 34 * userFontSizeScale, weight: .bold))
            .dynamicTypeSize(.large ... .accessibility5)
    }
    
    // MARK: - Speech Controls Section
    
    private var speechControlsSection: some View {
        HStack(spacing: 12) {
            // Main Speak Button - Always visible
            speakButton
            
            // Stop Speaking Button - Visible when speaking
            if isSpeaking {
                stopSpeakingButton
            }
            
            // Speech Settings Button
            speechSettingsButton
        }
    }
    
    // MARK: - Individual Buttons
    
    private var speakButton: some View {
        Button(action: onSpeakTapped) {
            HStack {
                Image(systemName: isSpeaking ? "speaker.wave.2" : "speaker.wave.2.fill")
                Text(isSpeaking ? "Speaking..." : "Speak")
            }
        }
        .accessibilityIdentifier("SpeakTaskListButton")
        .accessibilityLabel("Speak filtered task names")
        .accessibilityHint(isSpeaking ? "Tap to stop speaking" : "Tap to speak task list aloud")
        .accessibilityValue(isSpeaking ? "Speaking" : "Ready")
        .buttonStyle(.borderedProminent)
        .disabled(isSpeaking)
        .font(.system(size: 14 * userFontSizeScale))
        .dynamicTypeSize(.medium ... .accessibility5)
    }
    
    private var stopSpeakingButton: some View {
        Button(action: onStopSpeakingTapped) {
            HStack {
                Image(systemName: "stop.fill")
                Text("Stop")
            }
        }
        .accessibilityIdentifier("StopSpeakingButton")
        .accessibilityLabel("Stop speaking now")
        .accessibilityHint("Tap to immediately stop speaking the task list")
        .buttonStyle(.borderedProminent)
        .tint(.red)
        .font(.system(size: 14 * userFontSizeScale))
        .dynamicTypeSize(.medium ... .accessibility5)
    }
    
    private var speechSettingsButton: some View {
        Button(action: onSpeechSettingsTapped) {
            HStack {
                Image(systemName: "slider.horizontal.3")
                Text("Speech Settings")
            }
        }
        .accessibilityIdentifier("SpeechSettingsButton")
        .accessibilityLabel("Open speech settings")
        .buttonStyle(.bordered)
        .font(.system(size: 14 * userFontSizeScale))
        .dynamicTypeSize(.medium ... .accessibility5)
    }
}

// MARK: - Preview

#Preview {
    VStack(spacing: 20) {
        ToolbarViewComponent(
            userFontSizeScale: 1.0,
            isSpeaking: false,
            onSpeakTapped: { print("Speak tapped") },
            onStopSpeakingTapped: { print("Stop tapped") },
            onSpeechSettingsTapped: { print("Settings tapped") }
        )
        
        ToolbarViewComponent(
            userFontSizeScale: 1.0,
            isSpeaking: true,
            onSpeakTapped: { print("Speak tapped") },
            onStopSpeakingTapped: { print("Stop tapped") },
            onSpeechSettingsTapped: { print("Settings tapped") }
        )
    }
    .padding()
}
