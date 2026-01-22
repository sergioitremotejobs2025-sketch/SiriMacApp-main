import XCTest
import AVFoundation
@testable import SiriMacApp

@MainActor
final class SpeechSettingsTests: XCTestCase {
    var taskListSpeechManager: TaskListSpeechManager!
    var speechSettingsManager: SpeechSettingsManager!
    
    override func setUp() async throws {
        taskListSpeechManager = TaskListSpeechManager.shared
        speechSettingsManager = SpeechSettingsManager.shared
        
        // Clean state for each test
        taskListSpeechManager.enableTestMode()
        speechSettingsManager.resetToDefaults()
    }
    
    override func tearDown() async throws {
        taskListSpeechManager.disableTestMode()
        speechSettingsManager.resetToDefaults()
    }
    
    // MARK: - SpeechSettingsManager Tests
    
    func testSpeechSettingsManager_InitialState_ShouldHaveDefaultValues() throws {
        XCTAssertEqual(speechSettingsManager.speechRate, 0.5)
        XCTAssertEqual(speechSettingsManager.speechVolume, 1.0)
        XCTAssertNotNil(speechSettingsManager.selectedVoice)
        XCTAssertTrue(speechSettingsManager.isEnabled)
        XCTAssertTrue(speechSettingsManager.showSpeechControls)
    }
    
    func testSpeechSettingsManager_SetSpeechRate_ShouldUpdateRate() throws {
        speechSettingsManager.setSpeechRate(0.8)
        XCTAssertEqual(speechSettingsManager.speechRate, 0.8)
        
        // Test clamping
        speechSettingsManager.setSpeechRate(2.0) // Should be clamped to 1.0
        XCTAssertEqual(speechSettingsManager.speechRate, 1.0)
        
        speechSettingsManager.setSpeechRate(-0.5) // Should be clamped to 0.1
        XCTAssertEqual(speechSettingsManager.speechRate, 0.1)
    }
    
    func testSpeechSettingsManager_SetSpeechVolume_ShouldUpdateVolume() throws {
        speechSettingsManager.setSpeechVolume(0.7)
        XCTAssertEqual(speechSettingsManager.speechVolume, 0.7)
        
        // Test clamping
        speechSettingsManager.setSpeechVolume(1.5) // Should be clamped to 1.0
        XCTAssertEqual(speechSettingsManager.speechVolume, 1.0)
        
        speechSettingsManager.setSpeechVolume(-0.2) // Should be clamped to 0.0
        XCTAssertEqual(speechSettingsManager.speechVolume, 0.0)
    }
    
    func testSpeechSettingsManager_SetVoice_ShouldUpdateVoice() throws {
        let newVoice = AVSpeechSynthesisVoice(language: "en-GB")
        speechSettingsManager.setVoice(newVoice!)
        XCTAssertEqual(speechSettingsManager.selectedVoice, newVoice)
    }
    
    func testSpeechSettingsManager_ToggleEnabled_ShouldUpdateState() throws {
        XCTAssertTrue(speechSettingsManager.isEnabled)
        
        speechSettingsManager.toggleEnabled()
        XCTAssertFalse(speechSettingsManager.isEnabled)
        
        speechSettingsManager.toggleEnabled()
        XCTAssertTrue(speechSettingsManager.isEnabled)
    }
    
    func testSpeechSettingsManager_ToggleShowControls_ShouldUpdateState() throws {
        XCTAssertTrue(speechSettingsManager.showSpeechControls)
        
        speechSettingsManager.toggleShowControls()
        XCTAssertFalse(speechSettingsManager.showSpeechControls)
        
        speechSettingsManager.toggleShowControls()
        XCTAssertTrue(speechSettingsManager.showSpeechControls)
    }
    
    func testSpeechSettingsManager_GetAvailableVoices_ShouldReturnVoices() throws {
        let voices = speechSettingsManager.getAvailableVoices()
        XCTAssertFalse(voices.isEmpty)
        XCTAssertTrue(voices.contains { $0.language == "en-US" })
    }
    
    func testSpeechSettingsManager_GetVoiceDisplayName_ShouldReturnReadableName() throws {
        let voice = AVSpeechSynthesisVoice(language: "en-US")
        let displayName = speechSettingsManager.getVoiceDisplayName(voice!)
        XCTAssertFalse(displayName.isEmpty)
        XCTAssertTrue(displayName.contains("English") || displayName.contains("US"))
    }
    
    func testSpeechSettingsManager_GetVoiceLanguage_ShouldReturnLanguageCode() throws {
        let voice = AVSpeechSynthesisVoice(language: "en-GB")
        let language = speechSettingsManager.getVoiceLanguage(voice!)
        XCTAssertEqual(language, "en-GB")
    }
    
    func testSpeechSettingsManager_ResetToDefaults_ShouldRestoreDefaults() throws {
        // Change settings
        speechSettingsManager.setSpeechRate(0.8)
        speechSettingsManager.setSpeechVolume(0.6)
        speechSettingsManager.toggleEnabled()
        speechSettingsManager.toggleShowControls()
        
        // Reset to defaults
        speechSettingsManager.resetToDefaults()
        
        // Verify defaults restored
        XCTAssertEqual(speechSettingsManager.speechRate, 0.5)
        XCTAssertEqual(speechSettingsManager.speechVolume, 1.0)
        XCTAssertTrue(speechSettingsManager.isEnabled)
        XCTAssertTrue(speechSettingsManager.showSpeechControls)
    }
    
    func testSpeechSettingsManager_SettingsPersistence_ShouldSaveAndLoad() throws {
        // Set custom settings
        speechSettingsManager.setSpeechRate(0.7)
        speechSettingsManager.setSpeechVolume(0.8)
        speechSettingsManager.toggleEnabled()
        
        // Create new instance to simulate app restart
        let newSettingsManager = SpeechSettingsManager.shared
        
        // Verify settings persisted
        XCTAssertEqual(newSettingsManager.speechRate, 0.7)
        XCTAssertEqual(newSettingsManager.speechVolume, 0.8)
        XCTAssertFalse(newSettingsManager.isEnabled)
    }
    
    func testSpeechSettingsManager_ApplySettingsToSpeechManager_ShouldUpdateSpeechManager() throws {
        // Set custom settings
        speechSettingsManager.setSpeechRate(0.8)
        speechSettingsManager.setSpeechVolume(0.7)
        let newVoice = AVSpeechSynthesisVoice(language: "en-GB")
        speechSettingsManager.setVoice(newVoice!)
        
        // Apply settings to speech manager
        speechSettingsManager.applySettingsToSpeechManager()
        
        // Verify speech manager updated
        XCTAssertEqual(taskListSpeechManager.speechRate, 0.8)
        XCTAssertEqual(taskListSpeechManager.speechVolume, 0.7)
        XCTAssertEqual(taskListSpeechManager.currentVoice, newVoice)
    }
    
    func testSpeechSettingsManager_GetRateDisplayText_ShouldReturnFormattedText() throws {
        let rateText = speechSettingsManager.getRateDisplayText()
        XCTAssertTrue(rateText.contains("50%"))
        XCTAssertTrue(rateText.contains("Rate"))
    }
    
    func testSpeechSettingsManager_GetVolumeDisplayText_ShouldReturnFormattedText() throws {
        let volumeText = speechSettingsManager.getVolumeDisplayText()
        XCTAssertTrue(volumeText.contains("100%"))
        XCTAssertTrue(volumeText.contains("Volume"))
    }
    
    func testSpeechSettingsManager_GetEnabledDisplayText_ShouldReturnFormattedText() throws {
        let enabledText = speechSettingsManager.getEnabledDisplayText()
        XCTAssertTrue(enabledText.contains("Enabled"))
        
        speechSettingsManager.toggleEnabled()
        let disabledText = speechSettingsManager.getEnabledDisplayText()
        XCTAssertTrue(disabledText.contains("Disabled"))
    }
    
    func testSpeechSettingsManager_ValidateSettings_ShouldReturnValidSettings() throws {
        // Test valid settings
        speechSettingsManager.setSpeechRate(0.6)
        speechSettingsManager.setSpeechVolume(0.8)
        XCTAssertTrue(speechSettingsManager.validateSettings())
        
        // Test invalid settings (should be clamped)
        speechSettingsManager.setSpeechRate(2.0)
        speechSettingsManager.setSpeechVolume(-0.5)
        XCTAssertTrue(speechSettingsManager.validateSettings())
        XCTAssertEqual(speechSettingsManager.speechRate, 1.0)
        XCTAssertEqual(speechSettingsManager.speechVolume, 0.0)
    }
    
    func testSpeechSettingsManager_GetSettingsSummary_ShouldReturnSummary() throws {
        let summary = speechSettingsManager.getSettingsSummary()
        XCTAssertTrue(summary.contains("Rate: 50%"))
        XCTAssertTrue(summary.contains("Volume: 100%"))
        XCTAssertTrue(summary.contains("Enabled"))
    }
    
    func testSpeechSettingsManager_ExportSettings_ShouldReturnValidData() throws {
        let settingsData = speechSettingsManager.exportSettings()
        XCTAssertFalse(settingsData.isEmpty)
        
        // Should be valid JSON
        let json = try JSONSerialization.jsonObject(with: settingsData)
        XCTAssertNotNil(json)
    }
    
    func testSpeechSettingsManager_ImportSettings_ShouldLoadValidData() throws {
        // Export current settings
        let originalData = speechSettingsManager.exportSettings()
        
        // Change settings
        speechSettingsManager.setSpeechRate(0.8)
        speechSettingsManager.setSpeechVolume(0.6)
        
        // Import original settings
        try speechSettingsManager.importSettings(originalData)
        
        // Verify original settings restored
        XCTAssertEqual(speechSettingsManager.speechRate, 0.5)
        XCTAssertEqual(speechSettingsManager.speechVolume, 1.0)
    }
    
    func testSpeechSettingsManager_ImportSettings_ShouldHandleInvalidData() throws {
        let invalidData = "invalid json".data(using: .utf8)!
        
        // Should not throw, but should handle gracefully
        XCTAssertNoThrow(try speechSettingsManager.importSettings(invalidData))
    }
} 