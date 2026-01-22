# Test Suite Rehabilitation Tasks

## [ ] 1. Re-enable Disabled Tests
### [ ] 1.1 Re-enable Core Test Files
- [ ] 1.1.1 Re-enable AccessibilityPermissionStatusMonitoringTests.swift.disabled
- [ ] 1.1.2 Re-enable SubtaskDragAndDropUITests.swift.disabled
- [ ] 1.1.3 Re-enable HotkeyVisualFeedbackUITests.swift.disabled
- [ ] 1.1.4 Re-enable AccessibilityPermissionDialogTests.swift.disabled
- [ ] 1.1.5 Re-enable AIViewTests.swift.disabled
- [ ] 1.1.6 Re-enable AnimationThemeManagerTests.swift.disabled

### [ ] 1.2 Re-enable UI Test Files
- [ ] 1.2.1 Re-enable GlobalAccessibilityUITests.swift.disabled
- [ ] 1.2.2 Re-enable SettingsUITestFramework.swift.disabled
- [ ] 1.2.3 Re-enable ConfigurationTestUtilities.swift.disabled

### [ ] 1.3 Re-enable Mock Files
- [ ] 1.3.1 Re-enable MockAnimationDelegate.swift.disabled
- [ ] 1.3.2 Re-enable MockAssessmentDatabase.swift.disabled
- [ ] 1.3.3 Re-enable MockConfigurationSupport.swift.disabled
- [ ] 1.3.4 Re-enable MockHotkeyPersistence.swift.disabled
- [ ] 1.3.5 Re-enable MockHotkeySystem.swift.disabled
- [ ] 1.3.6 Re-enable MockHotkeyValidator.swift.disabled

## [ ] 2. Test Infrastructure Modernization
### [ ] 2.1 Consolidate Testing Approaches
- [ ] 2.1.1 Migrate remaining tests from Tests/SiriMacAppUITests/ to SiriMacAppUITestRunnerUITests/
- [ ] 2.1.2 Standardize test project structure
- [ ] 2.1.3 Update test schemes and configurations

### [ ] 2.2 Test Environment Setup
- [ ] 2.2.1 Fix test permissions and entitlements
- [ ] 2.2.2 Update test target dependencies
- [ ] 2.2.3 Configure test data and mock services

## [ ] 3. Test Compilation Fixes
### [ ] 3.1 Fix Main Actor Isolation Issues
- [ ] 3.1.1 Convert setUpWithError to async setUp in TaskListSpeechUITests.swift
- [ ] 3.1.2 Convert setUpWithError to async setUp in SpeechFilteringUITests.swift
- [ ] 3.1.3 Convert setUpWithError to async setUp in TaskCollapseUITests.swift
- [ ] 3.1.4 Convert setUpWithError to async setUp in TaskNameEditingUITests.swift
- [ ] 3.1.5 Convert setUpWithError to async setUp in SpeechSettingsUITests.swift
- [ ] 3.1.6 Convert setUpWithError to async setUp in HotkeyInteractionUITests.swift

### [ ] 3.2 Fix XCUIElement Property Access Issues
- [ ] 3.2.1 Remove isAccessibilityElement property usage from TaskListSpeechUITests.swift
- [ ] 3.2.2 Replace accessibility assertions with alternative checks
- [ ] 3.2.3 Update accessibility test patterns

### [ ] 3.3 Fix Task.sleep Usage
- [ ] 3.3.1 Add try-catch for Task.sleep calls in AccessibilityUITests.swift
- [ ] 3.3.2 Update error handling patterns
- [ ] 3.3.3 Standardize async test patterns

## [ ] 4. Test Quality Improvements
### [ ] 4.1 Test Coverage Enhancement
- [ ] 4.1.1 Add missing test cases for core functionality
- [ ] 4.1.2 Implement edge case testing
- [ ] 4.1.3 Add performance testing scenarios

### [ ] 4.2 Test Data Management
- [ ] 4.2.1 Create comprehensive test data scenarios
- [ ] 4.2.2 Implement test data factories
- [ ] 4.2.3 Add test data cleanup mechanisms

### [ ] 4.3 Test Reporting and Analytics
- [ ] 4.3.1 Implement test result reporting
- [ ] 4.3.2 Add test performance metrics
- [ ] 4.3.3 Create test failure analysis tools

## [ ] 5. Test Execution and CI Integration
### [ ] 5.1 Automated Test Execution
- [ ] 5.1.1 Set up automated test runs
- [ ] 5.1.2 Configure test scheduling
- [ ] 5.1.3 Implement test result notifications

### [ ] 5.2 Continuous Integration
- [ ] 5.2.1 Integrate tests with CI/CD pipeline
- [ ] 5.2.2 Add test result reporting to CI
- [ ] 5.2.3 Implement test failure blocking

### [ ] 5.3 Test Environment Management
- [ ] 5.3.1 Standardize test environments
- [ ] 5.3.2 Implement test environment provisioning
- [ ] 5.3.3 Add test environment cleanup
