#!/bin/bash

# Run the full UI test suite for SiriMacApp and save output to run_ui_tests.log
xcodebuild test \
  -project SiriMacAppUITestRunner.xcodeproj \
  -scheme SiriMacAppUITestRunner \
  -destination 'platform=macOS' \
  -only-testing:SiriMacAppUITestRunnerUITests | tee run_ui_tests.log 
