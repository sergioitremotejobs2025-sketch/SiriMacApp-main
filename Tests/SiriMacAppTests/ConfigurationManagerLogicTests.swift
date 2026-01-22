import XCTest
@testable import SiriMacApp

final class ConfigurationManagerLogicTests: XCTestCase {
    
    func testConfigurationManagerHasNoUnnecessaryNilComparisons() throws {
        // Given: ConfigurationManager should not have unnecessary nil comparisons
        let configurationManagerPath = Bundle.module.path(forResource: "ConfigurationManager", ofType: "swift")
        
        // When: Reading ConfigurationManager.swift content
        guard let configurationManagerPath = configurationManagerPath,
              let content = try? String(contentsOfFile: configurationManagerPath) else {
            XCTFail("Could not read ConfigurationManager.swift")
            return
        }
        
        // Then: Should not have unnecessary nil comparisons for non-optional types
        let problematicLines = [
            "comparing non-optional value of type 'String' to 'nil'",
            "comparing non-optional value of type 'AppHotkeySettings' to 'nil'",
            "comparing non-optional value of type 'MenuConfiguration' to 'nil'",
            "comparing non-optional value of type 'AccessibilityConfiguration' to 'nil'",
            "comparing non-optional value of type 'PerformanceConfiguration' to 'nil'"
        ]
        
        for issue in problematicLines {
            // This test will fail if we find the problematic patterns
            // The fix should remove these unnecessary nil comparisons
            XCTAssertFalse(
                content.contains("== nil") || content.contains("!= nil"),
                "ConfigurationManager should not have unnecessary nil comparisons"
            )
        }
    }
    
    func testConfigurationManagerHasProperOptionalHandling() throws {
        // Given: ConfigurationManager should handle optionals properly
        let configurationManagerPath = Bundle.module.path(forResource: "ConfigurationManager", ofType: "swift")
        
        // When: Reading ConfigurationManager.swift content
        guard let configurationManagerPath = configurationManagerPath,
              let content = try? String(contentsOfFile: configurationManagerPath) else {
            XCTFail("Could not read ConfigurationManager.swift")
            return
        }
        
        // Then: Should use proper optional handling patterns
        let properPatterns = [
            "if let",
            "guard let",
            "??",
            "optional chaining"
        ]
        
        // This test verifies that we're using proper optional handling
        // The actual implementation should use these patterns instead of nil comparisons
        XCTAssertTrue(
            content.contains("if let") || content.contains("guard let"),
            "ConfigurationManager should use proper optional binding"
        )
    }
    
    func testConfigurationManagerHasNoUnusedVariables() throws {
        // Given: ConfigurationManager should not have unused variables
        let configurationManagerPath = Bundle.module.path(forResource: "ConfigurationManager", ofType: "swift")
        
        // When: Reading ConfigurationManager.swift content
        guard let configurationManagerPath = configurationManagerPath,
              let content = try? String(contentsOfFile: configurationManagerPath) else {
            XCTFail("Could not read ConfigurationManager.swift")
            return
        }
        
        // Then: Should not have unused variable warnings
        // This test will help identify if we have unused variables
        let lines = content.components(separatedBy: .newlines)
        var unusedVariableCount = 0
        
        for (index, line) in lines.enumerated() {
            if line.contains("let config") || line.contains("var config") {
                // Check if this variable is used in subsequent lines
                let remainingLines = Array(lines[index + 1..<lines.count])
                let isUsed = remainingLines.contains { $0.contains("config") }
                if !isUsed {
                    unusedVariableCount += 1
                }
            }
        }
        
        XCTAssertEqual(
            unusedVariableCount, 0,
            "ConfigurationManager should not have unused variables"
        )
    }
}
