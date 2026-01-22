#!/bin/bash

# Create UI Test Project Structure
echo "Creating UI Test Project Structure..."

# Create project directory
mkdir -p SiriMacAppUITestRunner.xcodeproj

# Create project.pbxproj file
cat > SiriMacAppUITestRunner.xcodeproj/project.pbxproj << 'EOF'
// !$*UTF8*$!
{
	archiveVersion = 1;
	classes = {
	};
	objectVersion = 56;
	objects = {
		/* Project configuration */
		A1234567890123456789012A /* SiriMacAppUITestRunner.app */ = {isa = PBXFileReference; explicitFileType = wrapper.application; includeInIndex = 0; path = SiriMacAppUITestRunner.app; sourceTree = BUILT_PRODUCTS_DIR; };
		A1234567890123456789012B /* SiriMacAppUITestRunnerApp.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = SiriMacAppUITestRunnerApp.swift; sourceTree = "<group>"; };
		A1234567890123456789012D /* ContentView.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = ContentView.swift; sourceTree = "<group>"; };
		A1234567890123456789012F /* SiriMacAppUITestRunnerUITests.swift */ = {isa = PBXFileReference; lastKnownFileType = sourcecode.swift; path = SiriMacAppUITestRunnerUITests.swift; sourceTree = "<group>"; };
		A1234567890123456789013A /* SiriMacAppUITestRunnerUITests.xctest */ = {isa = PBXFileReference; explicitFileType = wrapper.cfbundle; includeInIndex = 0; path = SiriMacAppUITestRunnerUITests.xctest; sourceTree = BUILT_PRODUCTS_DIR; };
	};
	rootObject = A1234567890123456789013F /* Project object */;
}
EOF

echo "Project structure created successfully!"
echo ""
echo "Next steps:"
echo "1. Open Xcode"
echo "2. Open the SiriMacAppUITestRunner.xcodeproj file"
echo "3. Add your Swift package as a dependency"
echo "4. Configure the UI test target to use SiriMacApp as the target application"
echo "5. Run the UI tests" 