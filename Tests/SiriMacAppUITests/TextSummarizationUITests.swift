// Migrated to UI test target, July 2025
import XCTest

@MainActor
final class TextSummarizationUITests: XCTestCase {
    
    var app: XCUIApplication!
    
    override func setUp() async throws {
        continueAfterFailure = false
        
        // Initialize the app - try built app first, then fallback to test bundle
        app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        
        // Set environment variables for testing
        app.launchEnvironment["UI_TESTING"] = "1"
        app.launchEnvironment["SKIP_ONBOARDING"] = "1"
        
        app.launch()
        
        // Wait for app to be ready
        let mainWindow = app.windows.firstMatch
        if !mainWindow.waitForExistence(timeout: 10.0) {
            XCTFail("App failed to launch or main window not found")
        }
    }

    override func tearDown() async throws {
        app?.terminate()
    }

    // MARK: - Advanced Summarization Tests
    
    func testAbstractiveMethod_ShouldGenerateAbstractiveSummary() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let textInput = app.textViews["SummarizationInput"]
        if textInput.exists {
            textInput.tap()
            textInput.typeText("This is a long test document that needs summarization. It contains multiple sentences and ideas that should be condensed into a shorter form.")
            
            let abstractiveButton = app.buttons["Abstractive"]
            XCTAssertTrue(abstractiveButton.exists, "Abstractive method button should exist")
            abstractiveButton.tap()
            
            let processButton = app.buttons["Process"]
            XCTAssertTrue(processButton.exists, "Process button should exist")
            processButton.tap()
            
            let resultsView = app.textViews["SummarizationResults"]
            XCTAssertTrue(resultsView.waitForExistence(timeout: 10.0), "Results should appear after processing")
        }
    }
    
    func testAdvancedSummarization_ShouldOpenTextSummarizationView() {
        let aiView = app.buttons["AI Functions"]
        XCTAssertTrue(aiView.waitForExistence(timeout: 5.0), "AI Functions view should exist")
        aiView.tap()
        
        let advancedSummarizationButton = app.buttons["Advanced Summarization"]
        XCTAssertTrue(advancedSummarizationButton.exists, "Advanced Summarization button should exist")
        advancedSummarizationButton.tap()
        
        let textSummarizationView = app.groups["TextSummarizationView"]
        XCTAssertTrue(textSummarizationView.waitForExistence(timeout: 5.0), "Text Summarization view should open")
    }
    
    func testAIView_ShouldHaveAdvancedSummarizationFunction() {
        let aiView = app.buttons["AI Functions"]
        XCTAssertTrue(aiView.waitForExistence(timeout: 5.0), "AI Functions view should exist")
        aiView.tap()
        
        let advancedSummarizationButton = app.buttons["Advanced Summarization"]
        XCTAssertTrue(advancedSummarizationButton.exists, "Advanced Summarization function should be present")
    }
    
    func testAIView_ShouldNotHaveBasicSummarizationFunction() {
        let aiView = app.buttons["AI Functions"]
        XCTAssertTrue(aiView.waitForExistence(timeout: 5.0), "AI Functions view should exist")
        aiView.tap()
        
        let basicSummarizationButton = app.buttons["Basic Summarization"]
        XCTAssertFalse(basicSummarizationButton.exists, "Basic Summarization function should not be present")
    }
    
    func testAIView_ShouldNotHaveBasicSummarizationInput() {
        let aiView = app.buttons["AI Functions"]
        XCTAssertTrue(aiView.waitForExistence(timeout: 5.0), "AI Functions view should exist")
        aiView.tap()
        
        let basicInput = app.textFields["BasicSummarizationInput"]
        XCTAssertFalse(basicInput.exists, "Basic Summarization input should not be present")
    }
    
    func testAIView_ShouldNotHaveBasicSummarizationProcessButton() {
        let aiView = app.buttons["AI Functions"]
        XCTAssertTrue(aiView.waitForExistence(timeout: 5.0), "AI Functions view should exist")
        aiView.tap()
        
        let basicProcessButton = app.buttons["BasicProcess"]
        XCTAssertFalse(basicProcessButton.exists, "Basic Summarization process button should not be present")
    }
    
    func testAIView_ShouldOnlyShowAdvancedSummarizationTab() {
        let aiView = app.buttons["AI Functions"]
        XCTAssertTrue(aiView.waitForExistence(timeout: 5.0), "AI Functions view should exist")
        aiView.tap()
        
        let advancedTab = app.buttons["Advanced Summarization"]
        XCTAssertTrue(advancedTab.exists, "Advanced Summarization tab should exist")
        
        let basicTab = app.buttons["Basic Summarization"]
        XCTAssertFalse(basicTab.exists, "Basic Summarization tab should not exist")
    }
    
    func testExtractiveMethod_ShouldGenerateExtractiveSummary() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let textInput = app.textViews["SummarizationInput"]
        if textInput.exists {
            textInput.tap()
            textInput.typeText("This is a test document. It has multiple sentences. Some are important. Others are less relevant. The goal is to extract key sentences.")
            
            let extractiveButton = app.buttons["Extractive"]
            XCTAssertTrue(extractiveButton.exists, "Extractive method button should exist")
            extractiveButton.tap()
            
            let processButton = app.buttons["Process"]
            XCTAssertTrue(processButton.exists, "Process button should exist")
            processButton.tap()
            
            let resultsView = app.textViews["SummarizationResults"]
            XCTAssertTrue(resultsView.waitForExistence(timeout: 10.0), "Results should appear after processing")
        }
    }
    
    func testAIView_ShouldShowAdvancedSummarizationDescription() {
        let aiView = app.buttons["AI Functions"]
        XCTAssertTrue(aiView.waitForExistence(timeout: 5.0), "AI Functions view should exist")
        aiView.tap()
        
        let description = app.staticTexts["AdvancedSummarizationDescription"]
        XCTAssertTrue(description.exists, "Advanced Summarization description should be shown")
    }
    
    func testAIView_ShouldNotShowBasicSummarizationDescription() {
        let aiView = app.buttons["AI Functions"]
        XCTAssertTrue(aiView.waitForExistence(timeout: 5.0), "AI Functions view should exist")
        aiView.tap()
        
        let description = app.staticTexts["BasicSummarizationDescription"]
        XCTAssertFalse(description.exists, "Basic Summarization description should not be shown")
    }
    
    // MARK: - Additional Test Methods
    
    func testSummarizationView_ShouldDisplayAllMethods() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let extractiveButton = app.buttons["Extractive"]
        let abstractiveButton = app.buttons["Abstractive"]
        let hybridButton = app.buttons["Hybrid"]
        
        XCTAssertTrue(extractiveButton.exists, "Extractive method should be available")
        XCTAssertTrue(abstractiveButton.exists, "Abstractive method should be available")
        XCTAssertTrue(hybridButton.exists, "Hybrid method should be available")
    }
    
    func testSummarizationView_ShouldHaveTextInputField() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let textInput = app.textViews["SummarizationInput"]
        XCTAssertTrue(textInput.exists, "Text input field should exist")
    }
    
    func testSummarizationView_ShouldHaveProcessButton() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let processButton = app.buttons["Process"]
        XCTAssertTrue(processButton.exists, "Process button should exist")
    }
    
    func testSummarizationView_ShouldEnableButtonWhenTextEntered() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let textInput = app.textViews["SummarizationInput"]
        let processButton = app.buttons["Process"]
        
        XCTAssertTrue(textInput.exists, "Text input field should exist")
        XCTAssertTrue(processButton.exists, "Process button should exist")
        
        textInput.tap()
        textInput.typeText("Sample text for processing")
        
        XCTAssertTrue(processButton.isEnabled, "Process button should be enabled when text is entered")
    }
    
    func testSummarizationView_ShouldShowResultsAfterProcessing() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let textInput = app.textViews["SummarizationInput"]
        textInput.tap()
        textInput.typeText("This is a sample text that needs to be summarized for testing purposes.")
        
        let processButton = app.buttons["Process"]
        processButton.tap()
        
        let resultsView = app.textViews["SummarizationResults"]
        XCTAssertTrue(resultsView.waitForExistence(timeout: 10.0), "Results view should appear after processing")
    }
    
    // MARK: - Method Selection Tests
    
    func testMethodSelection_ShouldDisplayAllThreeMethods() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let methodPicker = app.segmentedControls["MethodSelection"]
        XCTAssertTrue(methodPicker.exists, "Method selection should be available")
        
        let extractiveButton = methodPicker.buttons["Extractive"]
        let abstractiveButton = methodPicker.buttons["Abstractive"]
        let hybridButton = methodPicker.buttons["Hybrid"]
        
        XCTAssertTrue(extractiveButton.exists, "Extractive method option should exist")
        XCTAssertTrue(abstractiveButton.exists, "Abstractive method option should exist")
        XCTAssertTrue(hybridButton.exists, "Hybrid method option should exist")
    }
    
    func testMethodSelection_ShouldHaveCorrectDefaultSelection() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let methodPicker = app.segmentedControls["MethodSelection"]
        let extractiveButton = methodPicker.buttons["Extractive"]
        
        XCTAssertTrue(extractiveButton.isSelected, "Extractive method should be selected by default")
    }
    
    func testMethodSelection_ShouldAllowSwitchingBetweenMethods() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let methodPicker = app.segmentedControls["MethodSelection"]
        let abstractiveButton = methodPicker.buttons["Abstractive"]
        let hybridButton = methodPicker.buttons["Hybrid"]
        
        abstractiveButton.tap()
        XCTAssertTrue(abstractiveButton.isSelected, "Abstractive method should be selected after tap")
        
        hybridButton.tap()
        XCTAssertTrue(hybridButton.isSelected, "Hybrid method should be selected after tap")
    }
    
    func testMethodSelection_ShouldDisplayMethodDescriptions() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let extractiveDescription = app.staticTexts["ExtractiveDescription"]
        let abstractiveDescription = app.staticTexts["AbstractiveDescription"]
        let hybridDescription = app.staticTexts["HybridDescription"]
        
        XCTAssertTrue(extractiveDescription.exists, "Extractive method description should exist")
        XCTAssertTrue(abstractiveDescription.exists, "Abstractive method description should exist")
        XCTAssertTrue(hybridDescription.exists, "Hybrid method description should exist")
    }
    
    func testMethodSelection_ShouldHaveCorrectIcons() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let extractiveIcon = app.images["ExtractiveIcon"]
        let abstractiveIcon = app.images["AbstractiveIcon"]
        let hybridIcon = app.images["HybridIcon"]
        
        XCTAssertTrue(extractiveIcon.exists, "Extractive method icon should exist")
        XCTAssertTrue(abstractiveIcon.exists, "Abstractive method icon should exist")
        XCTAssertTrue(hybridIcon.exists, "Hybrid method icon should exist")
    }
    
    func testMethodSelection_ShouldUpdateVisualState() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let methodPicker = app.segmentedControls["MethodSelection"]
        let abstractiveButton = methodPicker.buttons["Abstractive"]
        
        abstractiveButton.tap()
        
        // Visual state should update to show selected method
        XCTAssertTrue(abstractiveButton.isSelected, "Visual state should show Abstractive as selected")
    }
    
    func testMethodSelection_ShouldHaveAccessibilityLabels() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let methodPicker = app.segmentedControls["MethodSelection"]
        let extractiveButton = methodPicker.buttons["Extractive"]
        let abstractiveButton = methodPicker.buttons["Abstractive"]
        let hybridButton = methodPicker.buttons["Hybrid"]
        
        XCTAssertNotNil(extractiveButton.label, "Extractive button should have accessibility label")
        XCTAssertNotNil(abstractiveButton.label, "Abstractive button should have accessibility label")
        XCTAssertNotNil(hybridButton.label, "Hybrid button should have accessibility label")
    }
    
    func testMethodSelection_ShouldHaveAccessibilityTraits() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let methodPicker = app.segmentedControls["MethodSelection"]
        XCTAssertTrue(methodPicker.exists, "Method selection should be accessible")
    }
    
    func testMethodSelection_ShouldHandleShortText() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let textInput = app.textViews["SummarizationInput"]
        textInput.tap()
        textInput.typeText("Short text.")
        
        let processButton = app.buttons["Process"]
        processButton.tap()
        
        // Should handle short text gracefully
        let warningMessage = app.staticTexts["ShortTextWarning"]
        XCTAssertTrue(warningMessage.waitForExistence(timeout: 3.0), "Warning should appear for short text")
    }
    
    func testMethodSelection_ShouldHandleEmptyText() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let processButton = app.buttons["Process"]
        XCTAssertFalse(processButton.isEnabled, "Process button should be disabled for empty text")
    }
    
    func testMethodSelection_ShouldRespondQuickly() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let methodPicker = app.segmentedControls["MethodSelection"]
        let abstractiveButton = methodPicker.buttons["Abstractive"]
        
        let startTime = Date()
        abstractiveButton.tap()
        let responseTime = Date().timeIntervalSince(startTime)
        
        XCTAssertLessThan(responseTime, 0.5, "Method selection should respond quickly")
    }
    
    func testMethodSelection_ShouldWorkWithLengthSlider() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let lengthSlider = app.sliders["LengthSlider"]
        if lengthSlider.exists {
            lengthSlider.adjust(toNormalizedSliderPosition: 0.7)
            
            let methodPicker = app.segmentedControls["MethodSelection"]
            let abstractiveButton = methodPicker.buttons["Abstractive"]
            abstractiveButton.tap()
            
            // Should work together with length setting
            XCTAssertTrue(abstractiveButton.isSelected, "Method selection should work with length slider")
        }
    }
    
    func testMethodSelection_ShouldPersistAcrossTabSwitches() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let methodPicker = app.segmentedControls["MethodSelection"]
        let abstractiveButton = methodPicker.buttons["Abstractive"]
        abstractiveButton.tap()
        
        // Switch to another tab and back
        let aiTab = app.buttons["AI Functions"]
        if aiTab.exists {
            aiTab.tap()
            textSummarizationTab.tap()
            
            // Selection should persist
            XCTAssertTrue(abstractiveButton.isSelected, "Method selection should persist across tab switches")
        }
    }
    
    func testMethodComparison_ShouldBeAvailable() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let comparisonButton = app.buttons["Compare Methods"]
        XCTAssertTrue(comparisonButton.exists, "Method comparison should be available")
    }
    
    func testMethodComparison_ShouldShowAllThreeMethods() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let textInput = app.textViews["SummarizationInput"]
        textInput.tap()
        textInput.typeText("This is a comprehensive test document with multiple sentences that should provide enough content for comparison testing between different summarization methods.")
        
        let comparisonButton = app.buttons["Compare Methods"]
        if comparisonButton.exists {
            comparisonButton.tap()
            
            let extractiveResult = app.staticTexts["ExtractiveResult"]
            let abstractiveResult = app.staticTexts["AbstractiveResult"]
            let hybridResult = app.staticTexts["HybridResult"]
            
            XCTAssertTrue(extractiveResult.waitForExistence(timeout: 10.0), "Extractive result should appear in comparison")
            XCTAssertTrue(abstractiveResult.waitForExistence(timeout: 10.0), "Abstractive result should appear in comparison")
            XCTAssertTrue(hybridResult.waitForExistence(timeout: 10.0), "Hybrid result should appear in comparison")
        }
    }
    
    func testMethodComparison_ShouldBeDisabledForShortText() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let textInput = app.textViews["SummarizationInput"]
        textInput.tap()
        textInput.typeText("Short text.")
        
        let comparisonButton = app.buttons["Compare Methods"]
        if comparisonButton.exists {
            XCTAssertFalse(comparisonButton.isEnabled, "Comparison should be disabled for short text")
        }
    }
    
    func testSummaryComparisonView_ShouldDisplayAllThreeMethods() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let textInput = app.textViews["SummarizationInput"]
        textInput.tap()
        textInput.typeText("This is a comprehensive test document with multiple sentences and various ideas that should provide sufficient content for testing all three summarization methods.")
        
        let comparisonButton = app.buttons["Compare Methods"]
        if comparisonButton.exists {
            comparisonButton.tap()
            
            let comparisonView = app.groups["ComparisonView"]
            XCTAssertTrue(comparisonView.waitForExistence(timeout: 10.0), "Comparison view should appear")
            
            let extractiveSection = comparisonView.groups["ExtractiveSection"]
            let abstractiveSection = comparisonView.groups["AbstractiveSection"] 
            let hybridSection = comparisonView.groups["HybridSection"]
            
            XCTAssertTrue(extractiveSection.exists, "Extractive section should be displayed")
            XCTAssertTrue(abstractiveSection.exists, "Abstractive section should be displayed")
            XCTAssertTrue(hybridSection.exists, "Hybrid section should be displayed")
        }
    }
    
    func testSummaryComparisonView_ShouldShowMetrics() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let textInput = app.textViews["SummarizationInput"]
        textInput.tap()
        textInput.typeText("This is a comprehensive test document with multiple sentences and various ideas that should provide sufficient content for testing all three summarization methods and their metrics.")
        
        let comparisonButton = app.buttons["Compare Methods"]
        if comparisonButton.exists {
            comparisonButton.tap()
            
            let metricsView = app.groups["MetricsView"]
            if metricsView.waitForExistence(timeout: 10.0) {
                let rougeScore = app.staticTexts["ROUGEScore"]
                let bleuScore = app.staticTexts["BLEUScore"]
                let bertScore = app.staticTexts["BERTScore"]
                
                XCTAssertTrue(rougeScore.exists, "ROUGE score should be displayed")
                XCTAssertTrue(bleuScore.exists, "BLEU score should be displayed") 
                XCTAssertTrue(bertScore.exists, "BERT score should be displayed")
            }
        }
    }
    
    func testHybridMethod_ShouldGenerateHybridSummary() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let textInput = app.textViews["SummarizationInput"]
        textInput.tap()
        textInput.typeText("This is a comprehensive test document that combines multiple concepts and ideas that should be processed using the hybrid summarization method which combines both extractive and abstractive approaches.")
        
        let methodPicker = app.segmentedControls["MethodSelection"]
        let hybridButton = methodPicker.buttons["Hybrid"]
        hybridButton.tap()
        
        let processButton = app.buttons["Process"]
        processButton.tap()
        
        let resultsView = app.textViews["SummarizationResults"]
        XCTAssertTrue(resultsView.waitForExistence(timeout: 15.0), "Hybrid summarization results should appear")
    }
    
    func testComparison_ShouldShowAllThreeMethodResults() {
        let textSummarizationTab = app.buttons["Text Summarization"]
        XCTAssertTrue(textSummarizationTab.waitForExistence(timeout: 5.0), "Text Summarization tab should exist")
        textSummarizationTab.tap()
        
        let textInput = app.textViews["SummarizationInput"]
        textInput.tap()
        textInput.typeText("This is a comprehensive test document with multiple sentences, paragraphs, and complex ideas that will provide sufficient content for testing all three summarization methods and comparing their results effectively.")
        
        let comparisonButton = app.buttons["Compare Methods"]
        if comparisonButton.exists {
            comparisonButton.tap()
            
            // Wait for all three results to appear
            let extractiveResult = app.textViews["ExtractiveResult"]
            let abstractiveResult = app.textViews["AbstractiveResult"]
            let hybridResult = app.textViews["HybridResult"]
            
            XCTAssertTrue(extractiveResult.waitForExistence(timeout: 15.0), "Extractive result should appear in comparison")
            XCTAssertTrue(abstractiveResult.waitForExistence(timeout: 15.0), "Abstractive result should appear in comparison")
            XCTAssertTrue(hybridResult.waitForExistence(timeout: 15.0), "Hybrid result should appear in comparison")
            
            // Verify results have content
            XCTAssertTrue(extractiveResult.value as? String != "", "Extractive result should have content")
            XCTAssertTrue(abstractiveResult.value as? String != "", "Abstractive result should have content")
            XCTAssertTrue(hybridResult.value as? String != "", "Hybrid result should have content")
        }
    }
}
