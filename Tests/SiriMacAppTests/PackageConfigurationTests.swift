import XCTest
@testable import SiriMacApp

final class PackageConfigurationTests: XCTestCase {
    
    func testPackageSwiftHasNoUnhandledFiles() throws {
        // Given: Package.swift should properly exclude root directory files
        let packageSwiftPath = Bundle.module.path(forResource: "Package", ofType: "swift")
        
        // When: Reading Package.swift content
        guard let packageSwiftPath = packageSwiftPath,
              let packageContent = try? String(contentsOfFile: packageSwiftPath) else {
            XCTFail("Could not read Package.swift")
            return
        }
        
        // Then: Package.swift should exclude all root directory Swift files
        let rootSwiftFiles = [
            "conversational_ai_demo.swift",
            "debug_api_key.swift",
            "debug_gesture_recognition.swift",
            "launch_app.swift",
            "manual_test_advanced_navigation.swift",
            "test_advanced_navigation.swift",
            "test_app.swift",
            "test_gesture_recognition.swift",
            "test_siri_commands.swift",
            "test_user_preferences.swift",
            "UserPreferencesTestApp.swift"
        ]
        
        for file in rootSwiftFiles {
            XCTAssertTrue(
                packageContent.contains("exclude: [") || packageContent.contains("exclude: ["),
                "Package.swift should have exclude array"
            )
            XCTAssertTrue(
                packageContent.contains("\"\(file)\""),
                "Package.swift should exclude \(file)"
            )
        }
    }
    
    func testPackageSwiftHasProperTargetConfiguration() throws {
        // Given: Package.swift should have proper target configuration
        let packageSwiftPath = Bundle.module.path(forResource: "Package", ofType: "swift")
        
        // When: Reading Package.swift content
        guard let packageSwiftPath = packageSwiftPath,
              let packageContent = try? String(contentsOfFile: packageSwiftPath) else {
            XCTFail("Could not read Package.swift")
            return
        }
        
        // Then: Package.swift should have proper target configuration
        XCTAssertTrue(
            packageContent.contains(".executableTarget("),
            "Package.swift should have executable target"
        )
        XCTAssertTrue(
            packageContent.contains("name: \"SiriMacApp\""),
            "Package.swift should have SiriMacApp target"
        )
        XCTAssertTrue(
            packageContent.contains(".testTarget("),
            "Package.swift should have test targets"
        )
    }
    
    func testPackageSwiftHasProperDependencies() throws {
        // Given: Package.swift should have proper dependencies
        let packageSwiftPath = Bundle.module.path(forResource: "Package", ofType: "swift")
        
        // When: Reading Package.swift content
        guard let packageSwiftPath = packageSwiftPath,
              let packageContent = try? String(contentsOfFile: packageSwiftPath) else {
            XCTFail("Could not read Package.swift")
            return
        }
        
        // Then: Package.swift should have proper dependencies
        XCTAssertTrue(
            packageContent.contains("ViewInspector"),
            "Package.swift should include ViewInspector dependency"
        )
        XCTAssertTrue(
            packageContent.contains("SwiftKeychainWrapper"),
            "Package.swift should include SwiftKeychainWrapper dependency"
        )
    }
}
