#!/bin/bash

echo "🧪 Testing Fixed UI Tests..."
echo "=============================="

# Set up test environment
export UI_TESTING=1
export ENABLE_GLOBAL_ACCESSIBILITY=1

# Build the app first
echo "📦 Building the app..."
swift build

if [ $? -eq 0 ]; then
    echo "✅ Build successful"
else
    echo "❌ Build failed"
    exit 1
fi

# Run a subset of the Swift Package UI tests to check if they're fixed
echo ""
echo "🧪 Running Swift Package UI Tests (subset)..."
swift test --filter TextSummarizationUITests.testAbstractiveMethod_ShouldGenerateAbstractiveSummary

echo ""
echo "🧪 Running Global Accessibility Tests (subset)..."
swift test --filter HotkeyInteractionUITests.testHotkeyRegistration_WhenAppLaunches_ShouldRegisterGlobalHotkey

echo ""
echo "🧪 Running Unit Tests (should still pass)..."
swift test --filter AccessibilityPermissionTests

echo ""
echo "📊 Test Results Summary:"
echo "========================"
echo "Check the output above to see if tests are now passing."
echo "The key improvements made:"
echo "  ✅ Fixed Swift Package UI test configuration"
echo "  ✅ Added proper accessibility identifiers"
echo "  ✅ Enhanced UI testing environment setup"
echo "  ✅ Added missing UI elements for test scenarios"
echo "  ✅ Improved main window accessibility handling"