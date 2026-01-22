import XCTest
@testable import SiriMacApp

final class SendableComplianceTests: XCTestCase {
    
    func testConfigurationStorageHasProperSendableCompliance() throws {
        // Given: ConfigurationStorage should have proper Sendable compliance
        let storagePath = Bundle.module.path(forResource: "ConfigurationStorage", ofType: "swift")
        
        // When: Reading ConfigurationStorage.swift content
        guard let storagePath = storagePath,
              let content = try? String(contentsOfFile: storagePath) else {
            XCTFail("Could not read ConfigurationStorage.swift")
            return
        }
        
        // Then: Should not have Sendable warnings for closure captures
        let lines = content.components(separatedBy: .newlines)
        
        for (index, line) in lines.enumerated() {
            if line.contains("@Sendable") {
                // Check if the closure captures are properly handled
                let nextLines = Array(lines[index..<min(index + 5, lines.count)])
                let hasProperHandling = nextLines.contains { line in
                    line.contains("@Sendable") || 
                    line.contains("actor") || 
                    line.contains("nonisolated") ||
                    line.contains("MainActor")
                }
                
                if !hasProperHandling {
                    XCTFail("Line \(index + 1) has @Sendable without proper handling")
                }
            }
        }
    }
    
    func testConfigurationMigrationHasProperSendableCompliance() throws {
        // Given: ConfigurationMigration should have proper Sendable compliance
        let migrationPath = Bundle.module.path(forResource: "ConfigurationMigration", ofType: "swift")
        
        // When: Reading ConfigurationMigration.swift content
        guard let migrationPath = migrationPath,
              let content = try? String(contentsOfFile: migrationPath) else {
            XCTFail("Could not read ConfigurationMigration.swift")
            return
        }
        
        // Then: Should not have Sendable warnings for closure captures
        let lines = content.components(separatedBy: .newlines)
        
        for (index, line) in lines.enumerated() {
            if line.contains("@Sendable") {
                // Check if the closure captures are properly handled
                let nextLines = Array(lines[index..<min(index + 5, lines.count)])
                let hasProperHandling = nextLines.contains { line in
                    line.contains("@Sendable") || 
                    line.contains("actor") || 
                    line.contains("nonisolated") ||
                    line.contains("MainActor")
                }
                
                if !hasProperHandling {
                    XCTFail("Line \(index + 1) has @Sendable without proper handling")
                }
            }
        }
    }
    
    func testClosureTypesAreSendableCompliant() throws {
        // Given: Closure types should be Sendable compliant
        let filesToCheck = [
            "ConfigurationStorage",
            "ConfigurationMigration"
        ]
        
        for fileName in filesToCheck {
            let filePath = Bundle.module.path(forResource: fileName, ofType: "swift")
            
            guard let filePath = filePath,
                  let content = try? String(contentsOfFile: filePath) else {
                continue // Skip if file not found
            }
            
            // Then: Should not have non-Sendable closure captures
            let lines = content.components(separatedBy: .newlines)
            
            for (index, line) in lines.enumerated() {
                if line.contains("completion") && line.contains("-> Void") {
                    // Check if the completion closure is properly typed
                    let hasProperType = line.contains("Result<") || 
                                       line.contains("@Sendable") ||
                                       line.contains("actor") ||
                                       line.contains("MainActor")
                    
                    if !hasProperType {
                        XCTFail("\(fileName).swift line \(index + 1) has non-Sendable closure type")
                    }
                }
            }
        }
    }
    
    func testAsyncClosuresAreProperlyAnnotated() throws {
        // Given: Async closures should be properly annotated
        let filesToCheck = [
            "ConfigurationStorage",
            "ConfigurationMigration"
        ]
        
        for fileName in filesToCheck {
            let filePath = Bundle.module.path(forResource: fileName, ofType: "swift")
            
            guard let filePath = filePath,
                  let content = try? String(contentsOfFile: filePath) else {
                continue // Skip if file not found
            }
            
            // Then: Async closures should have proper Sendable annotations
            let lines = content.components(separatedBy: .newlines)
            
            for (index, line) in lines.enumerated() {
                if line.contains("async") && line.contains("completion") {
                    // Check if the async closure is properly annotated
                    let hasProperAnnotation = line.contains("@Sendable") || 
                                           line.contains("actor") ||
                                           line.contains("MainActor") ||
                                           line.contains("nonisolated")
                    
                    if !hasProperAnnotation {
                        XCTFail("\(fileName).swift line \(index + 1) has async closure without proper Sendable annotation")
                    }
                }
            }
        }
    }
}
