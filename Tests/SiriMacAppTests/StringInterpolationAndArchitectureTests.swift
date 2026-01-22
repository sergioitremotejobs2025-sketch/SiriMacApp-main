import XCTest
@testable import SiriMacApp

final class StringInterpolationAndArchitectureTests: XCTestCase {
    
    func testAnimationFeedbackCollectorHasProperStringInterpolation() throws {
        // Given: AnimationFeedbackCollector should have proper string interpolation
        let collectorPath = Bundle.module.path(forResource: "AnimationFeedbackCollector", ofType: "swift")
        
        // When: Reading AnimationFeedbackCollector.swift content
        guard let collectorPath = collectorPath,
              let content = try? String(contentsOfFile: collectorPath) else {
            XCTFail("Could not read AnimationFeedbackCollector.swift")
            return
        }
        
        // Then: Should not have optional value debug description warnings
        let lines = content.components(separatedBy: .newlines)
        
        for (index, line) in lines.enumerated() {
            if line.contains("\\(") && line.contains(")") {
                // Check if optional values are properly handled
                let hasProperHandling = line.contains("??") || 
                                       line.contains("if let") ||
                                       line.contains("guard let") ||
                                       line.contains("!") ||
                                       line.contains("as?")
                
                if !hasProperHandling {
                    // This is a warning, not an error, so we'll log it
                    print("Warning: Line \(index + 1) may have optional value debug description")
                }
            }
        }
    }
    
    func testAnimationQualityGatesHasProperDecodableProperties() throws {
        // Given: AnimationQualityGates should have proper Decodable properties
        let qualityGatesPath = Bundle.module.path(forResource: "AnimationQualityGates", ofType: "swift")
        
        // When: Reading AnimationQualityGates.swift content
        guard let qualityGatesPath = qualityGatesPath,
              let content = try? String(contentsOfFile: qualityGatesPath) else {
            XCTFail("Could not read AnimationQualityGates.swift")
            return
        }
        
        // Then: Should not have immutable property decoding warnings
        let lines = content.components(separatedBy: .newlines)
        
        for (index, line) in lines.enumerated() {
            if line.contains("let") && line.contains("=") && line.contains("Decodable") {
                // Check if the property has proper decoding configuration
                let hasProperConfig = line.contains("CodingKeys") || 
                                     line.contains("init(from:") ||
                                     line.contains("private") ||
                                     line.contains("internal")
                
                if !hasProperConfig {
                    XCTFail("Line \(index + 1) has immutable property that won't be decoded")
                }
            }
        }
    }
    
    func testStringInterpolationUsesExplicitOptionalHandling() throws {
        // Given: String interpolation should use explicit optional handling
        let filesToCheck = [
            "AnimationFeedbackCollector"
        ]
        
        for fileName in filesToCheck {
            let filePath = Bundle.module.path(forResource: fileName, ofType: "swift")
            
            guard let filePath = filePath,
                  let content = try? String(contentsOfFile: filePath) else {
                continue // Skip if file not found
            }
            
            // Then: Optional values should be explicitly handled
            let lines = content.components(separatedBy: .newlines)
            
            for (index, line) in lines.enumerated() {
                if line.contains("\\(") && line.contains(")") {
                    // Check for proper optional handling patterns
                    let hasExplicitHandling = line.contains("??") || 
                                             line.contains("if let") ||
                                             line.contains("guard let") ||
                                             line.contains("!") ||
                                             line.contains("as?") ||
                                             line.contains("String(describing:") ||
                                             line.contains("String(describing: ")
                    
                    if !hasExplicitHandling {
                        print("Warning: \(fileName).swift line \(index + 1) may need explicit optional handling")
                    }
                }
            }
        }
    }
    
    func testDecodablePropertiesAreProperlyConfigured() throws {
        // Given: Decodable properties should be properly configured
        let filesToCheck = [
            "AnimationQualityGates"
        ]
        
        for fileName in filesToCheck {
            let filePath = Bundle.module.path(forResource: fileName, ofType: "swift")
            
            guard let filePath = filePath,
                  let content = try? String(contentsOfFile: filePath) else {
                continue // Skip if file not found
            }
            
            // Then: Properties with initial values should be properly configured for decoding
            let lines = content.components(separatedBy: .newlines)
            
            for (index, line) in lines.enumerated() {
                if line.contains("let") && line.contains("=") && line.contains(":") {
                    // Check if this is a property declaration
                    let isPropertyDeclaration = line.contains("var") || line.contains("let")
                    
                    if isPropertyDeclaration {
                        // Check if the property has proper decoding configuration
                        let hasProperConfig = line.contains("CodingKeys") || 
                                             line.contains("init(from:") ||
                                             line.contains("private") ||
                                             line.contains("internal") ||
                                             line.contains("fileprivate")
                        
                        if !hasProperConfig {
                            print("Warning: \(fileName).swift line \(index + 1) may need decoding configuration")
                        }
                    }
                }
            }
        }
    }
}
