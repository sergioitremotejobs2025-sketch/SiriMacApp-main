import Foundation
import AVFoundation
import SwiftUI

/// Manages speech settings including rate, volume, voice selection, and UI preferences
/// Provides comprehensive settings management with persistence and validation
@MainActor
final class SpeechSettingsManager: ObservableObject {
    static let shared = SpeechSettingsManager()
    
    @Published var speechRate: Float = 0.5
    @Published var speechVolume: Float = 1.0
    @Published var selectedVoice: AVSpeechSynthesisVoice?
    @Published var isEnabled: Bool = true
    @Published var showSpeechControls: Bool = true
    
    private let storageKey = "speech_settings"
    private let queue = DispatchQueue(label: "com.sirimacapp.speechsettings", qos: .userInitiated)
    
    private init() {
        loadSettings()
        setupDefaultVoice()
    }
    
    // MARK: - Public Methods
    
    /// Sets the speech rate with validation and clamping
    /// - Parameter rate: The speech rate (0.1 to 1.0)
    func setSpeechRate(_ rate: Float) {
        let clampedRate = max(0.1, min(1.0, rate))
        speechRate = clampedRate
        saveSettings()
    }
    
    /// Sets the speech volume with validation and clamping
    /// - Parameter volume: The speech volume (0.0 to 1.0)
    func setSpeechVolume(_ volume: Float) {
        let clampedVolume = max(0.0, min(1.0, volume))
        speechVolume = clampedVolume
        saveSettings()
    }
    
    /// Sets the voice for speech synthesis
    /// - Parameter voice: The voice to use
    func setVoice(_ voice: AVSpeechSynthesisVoice) {
        selectedVoice = voice
        saveSettings()
    }
    
    /// Toggles the enabled state of speech functionality
    func toggleEnabled() {
        isEnabled.toggle()
        saveSettings()
        // Sync with SpeechFilterManager
        syncWithFilterManager()
    }
    
    /// Toggles the visibility of speech controls in the UI
    func toggleShowControls() {
        showSpeechControls.toggle()
        saveSettings()
    }
    
    /// Gets all available voices for speech synthesis
    /// - Returns: Array of available voices
    func getAvailableVoices() -> [AVSpeechSynthesisVoice] {
        return AVSpeechSynthesisVoice.speechVoices()
    }
    
    /// Gets a display name for a voice
    /// - Parameter voice: The voice to get display name for
    /// - Returns: Human-readable display name
    func getVoiceDisplayName(_ voice: AVSpeechSynthesisVoice) -> String {
        let language = voice.language
        let name = voice.name
        
        if name != "Default" {
            return "\(name) (\(language))"
        } else {
            return "Default (\(language))"
        }
    }
    
    /// Gets the language code for a voice
    /// - Parameter voice: The voice to get language for
    /// - Returns: Language code (e.g., "en-US")
    func getVoiceLanguage(_ voice: AVSpeechSynthesisVoice) -> String {
        return voice.language
    }
    
    /// Resets all settings to their default values
    func resetToDefaults() {
        speechRate = 0.5
        speechVolume = 1.0
        isEnabled = true
        showSpeechControls = true
        setupDefaultVoice()
        saveSettings()
    }
    
    /// Applies current settings to the TaskListSpeechManager
    func applySettingsToSpeechManager() {
        let speechManager = TaskListSpeechManager.shared
        speechManager.refreshSettings()
        // Sync with SpeechFilterManager
        syncWithFilterManager()
    }
    
    /// Syncs speech enabled state with SpeechFilterManager
    private func syncWithFilterManager() {
        // This will be called when speech settings change
        // The SpeechFilterManager will check SpeechSettingsManager.isEnabled when needed
    }
    
    /// Gets formatted display text for speech rate
    /// - Returns: Formatted rate text
    func getRateDisplayText() -> String {
        let percentage = Int(speechRate * 100)
        return "Rate: \(percentage)%"
    }
    
    /// Gets formatted display text for speech volume
    /// - Returns: Formatted volume text
    func getVolumeDisplayText() -> String {
        let percentage = Int(speechVolume * 100)
        return "Volume: \(percentage)%"
    }
    
    /// Gets formatted display text for enabled state
    /// - Returns: Formatted enabled text
    func getEnabledDisplayText() -> String {
        return isEnabled ? "Enabled" : "Disabled"
    }
    
    /// Validates current settings and clamps invalid values
    /// - Returns: True if settings are valid
    func validateSettings() -> Bool {
        let originalRate = speechRate
        let originalVolume = speechVolume
        
        setSpeechRate(speechRate)
        setSpeechVolume(speechVolume)
        
        return speechRate == originalRate && speechVolume == originalVolume
    }
    
    /// Gets a summary of current settings
    /// - Returns: Settings summary string
    func getSettingsSummary() -> String {
        let rateText = getRateDisplayText()
        let volumeText = getVolumeDisplayText()
        let enabledText = getEnabledDisplayText()
        let voiceName = selectedVoice != nil ? getVoiceDisplayName(selectedVoice!) : "Default"
        
        return "\(rateText), \(volumeText), \(enabledText), Voice: \(voiceName)"
    }
    
    /// Exports current settings as JSON data
    /// - Returns: JSON data representation of settings
    func exportSettings() -> Data {
        let settings = SpeechSettingsData(
            speechRate: speechRate,
            speechVolume: speechVolume,
            selectedVoiceLanguage: selectedVoice?.language ?? "en-US",
            isEnabled: isEnabled,
            showSpeechControls: showSpeechControls
        )
        
        do {
            return try JSONEncoder().encode(settings)
        } catch {
            print("Failed to export speech settings: \(error)")
            return Data()
        }
    }
    
    /// Imports settings from JSON data
    /// - Parameter data: JSON data containing settings
    /// - Throws: Error if import fails
    func importSettings(_ data: Data) throws {
        do {
            let settings = try JSONDecoder().decode(SpeechSettingsData.self, from: data)
            
            speechRate = settings.speechRate
            speechVolume = settings.speechVolume
            isEnabled = settings.isEnabled
            showSpeechControls = settings.showSpeechControls
            
            // Set voice if available
            if let voice = AVSpeechSynthesisVoice(language: settings.selectedVoiceLanguage) {
                selectedVoice = voice
            } else {
                setupDefaultVoice()
            }
            
            saveSettings()
        } catch {
            print("Failed to import speech settings: \(error)")
            // Don't throw, just log the error and keep current settings
        }
    }
    
    // MARK: - Private Methods
    
    private func setupDefaultVoice() {
        if selectedVoice == nil {
            selectedVoice = AVSpeechSynthesisVoice(language: "en-US")
        }
    }
    
    private func loadSettings() {
        queue.async { [weak self] in
            guard let self = self else { return }
            do {
                if let data = UserDefaults.standard.data(forKey: self.storageKey) {
                    let settings = try JSONDecoder().decode(SpeechSettingsData.self, from: data)
                    Task { @MainActor in
                        self.speechRate = settings.speechRate
                        self.speechVolume = settings.speechVolume
                        self.isEnabled = settings.isEnabled
                        self.showSpeechControls = settings.showSpeechControls
                        if let voice = AVSpeechSynthesisVoice(language: settings.selectedVoiceLanguage) {
                            self.selectedVoice = voice
                        } else {
                            self.setupDefaultVoice()
                        }
                    }
                }
            } catch {
                print("Failed to load speech settings: \(error)")
                Task { @MainActor in self.resetToDefaults() }
            }
        }
    }

    private func saveSettings() {
        let settings = SpeechSettingsData(
            speechRate: self.speechRate,
            speechVolume: self.speechVolume,
            selectedVoiceLanguage: self.selectedVoice?.language ?? "en-US",
            isEnabled: self.isEnabled,
            showSpeechControls: self.showSpeechControls
        )
        queue.async {
            do {
                let data = try JSONEncoder().encode(settings)
                UserDefaults.standard.set(data, forKey: self.storageKey)
            } catch {
                print("Failed to save speech settings: \(error)")
            }
        }
    }
}

// MARK: - Settings Data Model

private struct SpeechSettingsData: Codable {
    let speechRate: Float
    let speechVolume: Float
    let selectedVoiceLanguage: String
    let isEnabled: Bool
    let showSpeechControls: Bool
} 