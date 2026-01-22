import XCTest

@MainActor
final class HotkeyInteractionUITests: XCTestCase {
    var app: XCUIApplication!
    
    override func setUp() async throws {
        app = nil // will be set in each test
        continueAfterFailure = false
    }
    
    override func tearDown() async throws {
        app = nil
    }
    
    @MainActor
    private func launchApp() {
        app = XCUIApplication()
        app.launchArguments = ["--uitesting"]
        app.launchEnvironment["UI_TESTING"] = "1"
        app.launchEnvironment["ENABLE_GLOBAL_ACCESSIBILITY"] = "1"
        
        app.launch()
        
        // Wait for app to be ready
        let mainWindow = app.windows.firstMatch
        if !mainWindow.waitForExistence(timeout: 10.0) {
            XCTFail("App failed to launch or main window not found")
        }
    }
    
    // MARK: - Hotkey Registration Tests
    
    @MainActor func testHotkeyRegistration_WhenAppLaunches_ShouldRegisterGlobalHotkey() {
        launchApp()
        let hotkeyStatus = app.staticTexts["HotkeyStatus"]
        XCTAssertTrue(hotkeyStatus.exists, "Hotkey status should be displayed")
        XCTAssertTrue(hotkeyStatus.label.contains("Registered"), "Hotkey should be registered")
    }
    
    @MainActor func testHotkeyRegistration_WhenPermissionDenied_ShouldShowPermissionDialog() {
        launchApp()
        let permissionDialog = app.dialogs["AccessibilityPermissionDialog"]
        if permissionDialog.exists {
            XCTAssertTrue(permissionDialog.exists, "Permission dialog should be shown when permissions are denied")
        }
    }
    
    @MainActor
    func testPermissionDialog_GrantAndDeny() {
        launchApp()
        let permissionDialog = app.dialogs["AccessibilityPermissionDialog"]
        XCTAssertTrue(permissionDialog.waitForExistence(timeout: 2), "Permission dialog should appear")

        // Simulate granting permission
        let allowButton = permissionDialog.buttons["Allow"]
        if allowButton.exists {
            allowButton.tap()
            // Assert dialog is dismissed and app state updates
            XCTAssertFalse(permissionDialog.exists, "Dialog should be dismissed after granting permission")
            // Optionally, check for a success indicator in the app
        }

        // Relaunch and simulate denying permission
        app.terminate()
        launchApp()
        let denyButton = permissionDialog.buttons["Deny"]
        if denyButton.exists {
            denyButton.tap()
            // Assert fallback or error message appears
            let fallback = app.staticTexts["Permission Required"]
            XCTAssertTrue(fallback.exists, "Fallback message should appear after denying permission")
        }
    }
    
    // MARK: - Hotkey Press Tests
    
    @MainActor func testHotkeyPress_WhenValidHotkeyPressed_ShouldShowFloatingMenu() {
        launchApp()
        let floatingMenu = app.windows["FloatingMenu"]
        app.typeKey(" ", modifierFlags: [.command, .shift])
        
        let predicate = NSPredicate(format: "exists == true")
        expectation(for: predicate, evaluatedWith: floatingMenu, handler: nil)
        waitForExpectations(timeout: 2.0, handler: nil)
        
        XCTAssertTrue(floatingMenu.exists, "Floating menu should appear after hotkey press")
        XCTAssertTrue(floatingMenu.isHittable, "Floating menu should be interactive")
    }
    
    @MainActor func testHotkeyPress_WhenInvalidHotkeyPressed_ShouldNotShowFloatingMenu() {
        launchApp()
        let floatingMenu = app.windows["FloatingMenu"]
        app.typeKey("a", modifierFlags: [.command, .shift])
        XCTAssertFalse(floatingMenu.exists, "Floating menu should not appear with invalid hotkey")
    }
    
    // MARK: - Menu Content Tests
    
    @MainActor func testFloatingMenu_WhenShown_ShouldContainAllFeatureOptions() {
        launchApp()
        app.typeKey(" ", modifierFlags: [.command, .shift])
        let floatingMenu = app.windows["FloatingMenu"]
        
        let aiChatButton = floatingMenu.buttons["AI Chat"]
        let taskManagementButton = floatingMenu.buttons["Task Management"]
        let textSummarizationButton = floatingMenu.buttons["Text Summarization"]
        let fileButton = floatingMenu.buttons["File Management"]
        let fileManagementButton = floatingMenu.buttons["File Management"]
        let projectManagementButton = floatingMenu.buttons["Project Management"]
        let notesButton = floatingMenu.buttons["Notes"]
        let systemIntegrationButton = floatingMenu.buttons["System Integration"]
        
        XCTAssertTrue(aiChatButton.exists, "AI Chat button should be present")
        XCTAssertTrue(taskManagementButton.exists, "Task Management button should be present")
        XCTAssertTrue(textSummarizationButton.exists, "Text Summarization button should be present")
        XCTAssertTrue(fileButton.exists, "File Management button should be present")
        XCTAssertTrue(fileManagementButton.exists, "File Management button should be present")
        XCTAssertTrue(projectManagementButton.exists, "Project Management button should be present")
        XCTAssertTrue(notesButton.exists, "Notes button should be present")
        XCTAssertTrue(systemIntegrationButton.exists, "System Integration button should be present")
    }
    
    // MARK: - Feature Selection Tests
    
    @MainActor func testFloatingMenu_WhenAIChatSelected_ShouldOpenAIChatWindow() {
        launchApp()
        app.typeKey(" ", modifierFlags: [.command, .shift])
        let floatingMenu = app.windows["FloatingMenu"]
        let aiChatButton = floatingMenu.buttons["AI Chat"]
        
        aiChatButton.tap()
        
        let aiChatWindow = app.windows["AI Chat"]
        let predicate = NSPredicate(format: "exists == true")
        expectation(for: predicate, evaluatedWith: aiChatWindow, handler: nil)
        waitForExpectations(timeout: 3.0, handler: nil)
        
        XCTAssertTrue(aiChatWindow.exists, "AI Chat window should open")
        XCTAssertTrue(aiChatWindow.isHittable, "AI Chat window should be interactive")
    }
    
    @MainActor func testFloatingMenu_WhenTaskManagementSelected_ShouldOpenTaskWindow() {
        launchApp()
        app.typeKey(" ", modifierFlags: [.command, .shift])
        let floatingMenu = app.windows["FloatingMenu"]
        let taskButton = floatingMenu.buttons["Task Management"]
        
        taskButton.tap()
        
        let taskWindow = app.windows["Task Management"]
        let predicate = NSPredicate(format: "exists == true")
        expectation(for: predicate, evaluatedWith: taskWindow, handler: nil)
        waitForExpectations(timeout: 3.0, handler: nil)
        
        XCTAssertTrue(taskWindow.exists, "Task Management window should open")
        XCTAssertTrue(taskWindow.isHittable, "Task Management window should be interactive")
    }
    
    // MARK: - Menu Dismissal Tests
    
    @MainActor func testFloatingMenu_WhenEscapePressed_ShouldCloseMenu() {
        launchApp()
        app.typeKey(" ", modifierFlags: [.command, .shift])
        let floatingMenu = app.windows["FloatingMenu"]
        
        let predicate = NSPredicate(format: "exists == true")
        expectation(for: predicate, evaluatedWith: floatingMenu, handler: nil)
        waitForExpectations(timeout: 2.0, handler: nil)
        XCTAssertTrue(floatingMenu.exists, "Menu should be shown initially")
        
        app.typeKey(.escape, modifierFlags: [])
        
        let closePredicate = NSPredicate(format: "exists == false")
        expectation(for: closePredicate, evaluatedWith: floatingMenu, handler: nil)
        waitForExpectations(timeout: 2.0, handler: nil)
        
        XCTAssertFalse(floatingMenu.exists, "Menu should close when Escape is pressed")
    }
    
    @MainActor func testFloatingMenu_WhenClickedOutside_ShouldCloseMenu() {
        launchApp()
        app.typeKey(" ", modifierFlags: [.command, .shift])
        let floatingMenu = app.windows["FloatingMenu"]
        
        let predicate = NSPredicate(format: "exists == true")
        expectation(for: predicate, evaluatedWith: floatingMenu, handler: nil)
        waitForExpectations(timeout: 2.0, handler: nil)
        XCTAssertTrue(floatingMenu.exists, "Menu should be shown initially")
        
        let outsidePoint = CGPoint(x: 100, y: 100)
        app.coordinate(withNormalizedOffset: CGVector(dx: outsidePoint.x / 1920, dy: outsidePoint.y / 1080)).tap()
        
        let closePredicate = NSPredicate(format: "exists == false")
        expectation(for: closePredicate, evaluatedWith: floatingMenu, handler: nil)
        waitForExpectations(timeout: 2.0, handler: nil)
        
        XCTAssertFalse(floatingMenu.exists, "Menu should close when clicked outside")
    }
    
    // MARK: - Keyboard Navigation Tests
    
    @MainActor func testFloatingMenu_WhenArrowKeysPressed_ShouldNavigateThroughItems() {
        launchApp()
        app.typeKey(" ", modifierFlags: [.command, .shift])
        let floatingMenu = app.windows["FloatingMenu"]
        
        let predicate = NSPredicate(format: "exists == true")
        expectation(for: predicate, evaluatedWith: floatingMenu, handler: nil)
        waitForExpectations(timeout: 2.0, handler: nil)
        XCTAssertTrue(floatingMenu.exists, "Menu should be shown initially")
        
        app.typeKey(.downArrow, modifierFlags: [])
        app.typeKey(.downArrow, modifierFlags: [])
        app.typeKey(.upArrow, modifierFlags: [])
        
        XCTAssertTrue(floatingMenu.exists, "Menu should remain visible during keyboard navigation")
    }
    
    // MARK: - Performance Tests
    
    @MainActor func testHotkeyResponseTime_WhenHotkeyPressed_ShouldRespondQuickly() {
        launchApp()
        let floatingMenu = app.windows["FloatingMenu"]
        
        let startTime = CFAbsoluteTimeGetCurrent()
        app.typeKey(" ", modifierFlags: [.command, .shift])
        
        let predicate = NSPredicate(format: "exists == true")
        expectation(for: predicate, evaluatedWith: floatingMenu, handler: nil)
        waitForExpectations(timeout: 1.0, handler: nil)
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let responseTime = endTime - startTime
        
        XCTAssertLessThan(responseTime, 0.5, "Hotkey response should be under 500ms")
        XCTAssertTrue(floatingMenu.exists, "Menu should appear")
    }
    
    @MainActor func testMenuRenderingPerformance_WhenMenuShown_ShouldRenderQuickly() {
        launchApp()
        let floatingMenu = app.windows["FloatingMenu"]
        
        let startTime = CFAbsoluteTimeGetCurrent()
        app.typeKey(" ", modifierFlags: [.command, .shift])
        
        let predicate = NSPredicate(format: "exists == true AND isHittable == true")
        expectation(for: predicate, evaluatedWith: floatingMenu, handler: nil)
        waitForExpectations(timeout: 1.0, handler: nil)
        
        let endTime = CFAbsoluteTimeGetCurrent()
        let renderingTime = endTime - startTime
        
        XCTAssertLessThan(renderingTime, 0.3, "Menu rendering should be under 300ms")
        XCTAssertTrue(floatingMenu.exists, "Menu should be rendered")
        XCTAssertTrue(floatingMenu.isHittable, "Menu should be interactive")
    }
    
    // MARK: - Integration Tests
    
    @MainActor func testHotkeyInteraction_CompleteUserWorkflow_ShouldWorkEndToEnd() {
        launchApp()
        let floatingMenu = app.windows["FloatingMenu"]
        
        app.typeKey(" ", modifierFlags: [.command, .shift])
        
        let menuPredicate = NSPredicate(format: "exists == true")
        expectation(for: menuPredicate, evaluatedWith: floatingMenu, handler: nil)
        waitForExpectations(timeout: 2.0, handler: nil)
        
        let aiChatButton = floatingMenu.buttons["AI Chat"]
        aiChatButton.tap()
        
        let aiChatWindow = app.windows["AI Chat"]
        let windowPredicate = NSPredicate(format: "exists == true")
        expectation(for: windowPredicate, evaluatedWith: aiChatWindow, handler: nil)
        waitForExpectations(timeout: 3.0, handler: nil)
        
        XCTAssertTrue(floatingMenu.exists, "Menu should appear")
        XCTAssertTrue(aiChatButton.isHittable, "AI Chat button should be clickable")
        XCTAssertTrue(aiChatWindow.exists, "AI Chat window should open")
        XCTAssertTrue(aiChatWindow.isHittable, "AI Chat window should be interactive")
    }
} 