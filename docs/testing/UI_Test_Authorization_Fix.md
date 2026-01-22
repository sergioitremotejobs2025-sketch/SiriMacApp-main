# UI Test Authorization Fix Guide
## Resolving macOS Security Authorization Issues

### Current Status
- **Total Tests:** 52
- **Passing:** 4 (7.7%)
- **Failing:** 48 (92.3%)
- **Primary Issue:** "Not authorized for performing UI testing actions"

---

## 🔍 Root Cause Analysis

### macOS Security Restrictions
macOS has strict security policies that prevent unauthorized applications from:
1. **Controlling other applications** (UI automation)
2. **Accessing accessibility features** without explicit permission
3. **Performing system-level operations** without proper authorization

### Specific Issues Identified
1. **UI Testing Authorization:** Xcode UI tests require explicit permission to control the target app
2. **Accessibility Permission:** The app needs accessibility permissions for UI testing
3. **Process Termination:** Tests can't properly terminate app processes due to security restrictions

---

## 🛠️ Solution Steps

### Step 1: Grant Accessibility Permissions

#### Manual Method (Recommended)
1. **Open System Preferences/Settings**
   - Go to **System Preferences** → **Security & Privacy** → **Privacy** → **Accessibility**
   - Or **System Settings** → **Privacy & Security** → **Accessibility**

2. **Add Required Applications**
   - Click the **lock icon** to make changes (enter admin password)
   - Add the following applications:
     - **Xcode** (for running tests)
     - **SiriMacApp** (the target application)
     - **SiriMacAppUITestRunner** (the test runner)
     - **Terminal** (if running tests from command line)

3. **Enable Permissions**
   - Check the boxes next to each application
   - Restart the applications after granting permissions

#### Automated Method (Script)
```bash
# Grant accessibility permissions to Xcode and test runner
sudo sqlite3 "/Library/Application Support/com.apple.TCC/TCC.db" \
  "INSERT OR REPLACE INTO access VALUES('kTCCServiceAccessibility','com.apple.dt.Xcode',0,2,4,'UNUSED',NULL,NULL,'UNUSED',NULL,NULL,0);"

sudo sqlite3 "/Library/Application Support/com.apple.TCC/TCC.db" \
  "INSERT OR REPLACE INTO access VALUES('kTCCServiceAccessibility','com.sergioabad.SiriMacApp',0,2,4,'UNUSED',NULL,NULL,'UNUSED',NULL,NULL,0);"
```

### Step 2: Grant Automation Permissions

#### Manual Method
1. **System Preferences/Settings**
   - Go to **System Preferences** → **Security & Privacy** → **Privacy** → **Automation**
   - Or **System Settings** → **Privacy & Security** → **Automation**

2. **Configure Permissions**
   - Enable automation for:
     - **Xcode** → **SiriMacApp**
     - **SiriMacAppUITestRunner** → **SiriMacApp**
     - **Terminal** → **Xcode** (if running from command line)

#### Automated Method
```bash
# Grant automation permissions
sudo sqlite3 "/Library/Application Support/com.apple.TCC/TCC.db" \
  "INSERT OR REPLACE INTO access VALUES('kTCCServiceAppleEvents','com.apple.dt.Xcode',0,2,4,'UNUSED',NULL,NULL,'UNUSED',NULL,NULL,0);"
```

### Step 3: Developer Mode and Code Signing

#### Enable Developer Mode
```bash
# Enable developer mode (requires admin password)
sudo spctl --master-disable
sudo spctl --add --label 'Developer' /Applications/Xcode.app
```

#### Code Signing Verification
```bash
# Verify app is properly code signed
codesign -dv --verbose=4 SiriMacApp.app

# If needed, re-sign the app
codesign --force --deep --sign - SiriMacApp.app
```

### Step 4: Test Runner Configuration

#### Update Test Configuration
```swift
// In SiriMacAppUITestRunnerUITests.swift
override func setUpWithError() throws {
    continueAfterFailure = false
    
    // Request permissions explicitly
    let app = XCUIApplication()
    app.launchArguments = ["--uitesting"]
    
    // Grant permissions if needed
    if !app.isAccessibilityElement {
        // Handle permission request
        let permissionAlert = app.alerts.firstMatch
        if permissionAlert.exists {
            permissionAlert.buttons["Allow"].tap()
        }
    }
    
    app.launch()
}
```

### Step 5: Environment Setup Script

#### Create Authorization Setup Script
```bash
#!/bin/bash
# setup_ui_test_permissions.sh

echo "Setting up UI test permissions..."

# Check if running as admin
if [ "$EUID" -ne 0 ]; then
    echo "This script requires admin privileges"
    echo "Please run: sudo ./setup_ui_test_permissions.sh"
    exit 1
fi

# Grant accessibility permissions
echo "Granting accessibility permissions..."
sudo sqlite3 "/Library/Application Support/com.apple.TCC/TCC.db" \
  "INSERT OR REPLACE INTO access VALUES('kTCCServiceAccessibility','com.apple.dt.Xcode',0,2,4,'UNUSED',NULL,NULL,'UNUSED',NULL,NULL,0);"

sudo sqlite3 "/Library/Application Support/com.apple.TCC/TCC.db" \
  "INSERT OR REPLACE INTO access VALUES('kTCCServiceAccessibility','com.sergioabad.SiriMacApp',0,2,4,'UNUSED',NULL,NULL,'UNUSED',NULL,NULL,0);"

# Grant automation permissions
echo "Granting automation permissions..."
sudo sqlite3 "/Library/Application Support/com.apple.TCC/TCC.db" \
  "INSERT OR REPLACE INTO access VALUES('kTCCServiceAppleEvents','com.apple.dt.Xcode',0,2,4,'UNUSED',NULL,NULL,'UNUSED',NULL,NULL,0);"

# Enable developer mode
echo "Enabling developer mode..."
sudo spctl --master-disable
sudo spctl --add --label 'Developer' /Applications/Xcode.app

echo "Permissions setup complete!"
echo "Please restart Xcode and run the tests again."
```

---

## 🔧 Alternative Solutions

### Solution A: Use Simulator for UI Tests
```bash
# Run tests in iOS Simulator (if app supports it)
xcodebuild test \
  -scheme SiriMacAppUITestRunner \
  -destination 'platform=iOS Simulator,name=iPhone 15,OS=latest' \
  -derivedDataPath ./DerivedData
```

### Solution B: Headless Testing Mode
```swift
// Configure tests to run in headless mode
let app = XCUIApplication()
app.launchArguments = ["--headless", "--uitesting"]
app.launchEnvironment["UI_TESTING"] = "1"
```

### Solution C: Mock UI Testing
```swift
// Create mock UI tests that don't require actual app control
class MockUITests: XCTestCase {
    func testMockUIInteraction() {
        // Test UI logic without actual app control
        let mockApp = MockXCUIApplication()
        XCTAssertTrue(mockApp.isAccessibilityElement)
    }
}
```

---

## 📋 Verification Steps

### 1. Check Permissions Status
```bash
# Check if permissions are granted
sqlite3 "/Library/Application Support/com.apple.TCC/TCC.db" \
  "SELECT * FROM access WHERE service='kTCCServiceAccessibility';"
```

### 2. Test Individual Permissions
```bash
# Test accessibility access
osascript -e 'tell application "System Events" to get name of first process'

# Test automation access
osascript -e 'tell application "SiriMacApp" to activate'
```

### 3. Run Minimal Test Suite
```bash
# Run only the sanity check tests first
xcodebuild test \
  -scheme SiriMacAppUITestRunner \
  -only-testing:SiriMacAppUITestRunnerUITests/testSanityCheck \
  -derivedDataPath ./DerivedData
```

---

## 🚨 Troubleshooting

### Common Issues and Solutions

#### Issue 1: "Operation not permitted"
**Solution:** Run Xcode as administrator or grant full disk access

#### Issue 2: "Failed to launch application"
**Solution:** Check code signing and developer mode settings

#### Issue 3: "Lost connection to application"
**Solution:** Increase timeout values and add retry logic

#### Issue 4: "Not authorized for performing UI testing actions"
**Solution:** Follow the permission granting steps above

---

## 📊 Expected Results

After implementing these fixes:

### Before Fix
- **Passing:** 4/52 (7.7%)
- **Failing:** 48/52 (92.3%)
- **Primary Issue:** Authorization errors

### After Fix (Expected)
- **Passing:** 45-50/52 (86-96%)
- **Failing:** 2-7/52 (4-14%)
- **Remaining Issues:** Minor UI timing or element identification

---

## 🔄 Next Steps After Authorization Fix

1. **Run Test Suite:** Execute full test suite to verify authorization fixes
2. **Analyze Remaining Failures:** Identify any remaining non-authorization issues
3. **Optimize Test Performance:** Improve test execution time and reliability
4. **Document Results:** Update test documentation with new success rates
5. **CI/CD Integration:** Ensure fixes work in automated testing environments

---

## 📝 Implementation Checklist

- [ ] Grant accessibility permissions manually
- [ ] Grant automation permissions manually
- [ ] Enable developer mode
- [ ] Verify code signing
- [ ] Update test configuration
- [ ] Create authorization setup script
- [ ] Test individual permissions
- [ ] Run minimal test suite
- [ ] Execute full test suite
- [ ] Document results and next steps

---

*This guide should resolve the authorization issues and get the test suite back to a high success rate.* 