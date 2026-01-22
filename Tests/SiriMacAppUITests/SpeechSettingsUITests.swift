import XCTest

@MainActor
final class SpeechSettingsUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() async throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launch()
    }
    
    func openSpeechSettings() {
        let tasksTab = app.tabBars.buttons["Tasks"]
        XCTAssertTrue(tasksTab.exists)
        tasksTab.click()
        let settingsButton = app.buttons["SpeechSettingsButton"]
        XCTAssertTrue(settingsButton.exists)
        settingsButton.click()
    }
    
    func testSpeechSettingsModal_ShouldAppearAndDismiss() throws {
        openSpeechSettings()
        let modal = app.sheets["Speech Settings"]
        XCTAssertTrue(modal.exists)
        let doneButton = app.buttons["DoneButton"]
        XCTAssertTrue(doneButton.exists)
        doneButton.click()
        XCTAssertFalse(modal.exists)
    }
    
    func testSpeechSettingsModal_ShouldShowSlidersAndPicker() throws {
        openSpeechSettings()
        XCTAssertTrue(app.sliders["SpeechRateSlider"].exists)
        XCTAssertTrue(app.sliders["SpeechVolumeSlider"].exists)
        XCTAssertTrue(app.pickers["VoicePicker"].exists)
    }
    
    func testSpeechSettingsModal_ShouldAdjustRateSlider() throws {
        openSpeechSettings()
        let rateSlider = app.sliders["SpeechRateSlider"]
        XCTAssertTrue(rateSlider.exists)
        rateSlider.adjust(toNormalizedSliderPosition: 0.8)
        // Check summary updates
        let summary = app.staticTexts["SettingsSummary"]
        XCTAssertTrue(summary.label.contains("Rate: 80%"))
    }
    
    func testSpeechSettingsModal_ShouldAdjustVolumeSlider() throws {
        openSpeechSettings()
        let volumeSlider = app.sliders["SpeechVolumeSlider"]
        XCTAssertTrue(volumeSlider.exists)
        volumeSlider.adjust(toNormalizedSliderPosition: 0.3)
        let summary = app.staticTexts["SettingsSummary"]
        XCTAssertTrue(summary.label.contains("Volume: 30%"))
    }
    
    func testSpeechSettingsModal_ShouldChangeVoice() throws {
        openSpeechSettings()
        let voicePicker = app.pickers["VoicePicker"]
        XCTAssertTrue(voicePicker.exists)
        voicePicker.click()
        // Select the last available voice
        let menuItems = voicePicker.menuItems.allElementsBoundByIndex
        if let last = menuItems.last {
            last.click()
            let summary = app.staticTexts["SettingsSummary"]
            XCTAssertTrue(summary.label.contains("Voice:"))
        }
    }
    
    func testSpeechSettingsModal_ShouldToggleEnable() throws {
        openSpeechSettings()
        let toggle = app.switches["SpeechEnabledToggle"]
        XCTAssertTrue(toggle.exists)
        let initialValue = toggle.value as? String
        toggle.click()
        let newValue = toggle.value as? String
        XCTAssertNotEqual(initialValue, newValue)
        let summary = app.staticTexts["SettingsSummary"]
        XCTAssertTrue(summary.label.contains("Enabled") || summary.label.contains("Disabled"))
    }
    
    func testSpeechSettingsModal_ShouldRestoreDefaults() throws {
        openSpeechSettings()
        // Change settings
        app.sliders["SpeechRateSlider"].adjust(toNormalizedSliderPosition: 0.9)
        app.sliders["SpeechVolumeSlider"].adjust(toNormalizedSliderPosition: 0.2)
        // Restore
        let restoreButton = app.buttons["RestoreDefaultsButton"]
        XCTAssertTrue(restoreButton.exists)
        restoreButton.click()
        let summary = app.staticTexts["SettingsSummary"]
        XCTAssertTrue(summary.label.contains("Rate: 50%"))
        XCTAssertTrue(summary.label.contains("Volume: 100%"))
    }
    
    func testSpeechSettingsModal_ShouldHaveAccessibilityIdentifiers() throws {
        openSpeechSettings()
        XCTAssertTrue(app.buttons["DoneButton"].exists)
        XCTAssertTrue(app.buttons["RestoreDefaultsButton"].exists)
        XCTAssertTrue(app.sliders["SpeechRateSlider"].exists)
        XCTAssertTrue(app.sliders["SpeechVolumeSlider"].exists)
        XCTAssertTrue(app.pickers["VoicePicker"].exists)
        XCTAssertTrue(app.switches["SpeechEnabledToggle"].exists)
        XCTAssertTrue(app.staticTexts["SettingsSummary"].exists)
    }
} 