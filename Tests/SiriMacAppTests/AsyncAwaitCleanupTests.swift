import XCTest
@testable import SiriMacApp

final class AsyncAwaitCleanupTests: XCTestCase {
    
    func testAnimationFeedbackCollectorHasProperAsyncUsage() throws {
        // Given: AnimationFeedbackCollector should have proper async/await usage
        let collectorPath = Bundle.module.path(forResource: "AnimationFeedbackCollector", ofType: "swift")
        
        // When: Reading AnimationFeedbackCollector.swift content
        guard let collectorPath = collectorPath,
              let content = try? String(contentsOfFile: collectorPath) else {
            XCTFail("Could not read AnimationFeedbackCollector.swift")
            return
        }
        
        // Then: Should not have unnecessary async/await expressions
        let lines = content.components(separatedBy: .newlines)
        
        for (index, line) in lines.enumerated() {
            if line.contains("await") {
                // Check if the await is followed by an async operation
                let nextLines = Array(lines[index..<min(index + 3, lines.count)])
                let hasAsyncOperation = nextLines.contains { line in
                    line.contains("async") || 
                    line.contains("Task") || 
                    line.contains("DispatchQueue") ||
                    line.contains("URLSession") ||
                    line.contains("NotificationCenter")
                }
                
                if !hasAsyncOperation {
                    XCTFail("Line \(index + 1) has 'await' without async operation")
                }
            }
        }
    }
    
    func testAnimationSystemHasProperAsyncUsage() throws {
        // Given: AnimationSystem should have proper async/await usage
        let systemPath = Bundle.module.path(forResource: "AnimationSystem", ofType: "swift")
        
        // When: Reading AnimationSystem.swift content
        guard let systemPath = systemPath,
              let content = try? String(contentsOfFile: systemPath) else {
            XCTFail("Could not read AnimationSystem.swift")
            return
        }
        
        // Then: Should not have unnecessary async/await expressions
        let lines = content.components(separatedBy: .newlines)
        
        for (index, line) in lines.enumerated() {
            if line.contains("await") {
                // Check if the await is followed by an async operation
                let nextLines = Array(lines[index..<min(index + 3, lines.count)])
                let hasAsyncOperation = nextLines.contains { line in
                    line.contains("async") || 
                    line.contains("Task") || 
                    line.contains("DispatchQueue") ||
                    line.contains("URLSession") ||
                    line.contains("NotificationCenter")
                }
                
                if !hasAsyncOperation {
                    XCTFail("Line \(index + 1) has 'await' without async operation")
                }
            }
        }
    }
    
    func testAnimationSystemHasProperTryUsage() throws {
        // Given: AnimationSystem should have proper try usage
        let systemPath = Bundle.module.path(forResource: "AnimationSystem", ofType: "swift")
        
        // When: Reading AnimationSystem.swift content
        guard let systemPath = systemPath,
              let content = try? String(contentsOfFile: systemPath) else {
            XCTFail("Could not read AnimationSystem.swift")
            return
        }
        
        // Then: Should not have unnecessary try expressions
        let lines = content.components(separatedBy: .newlines)
        
        for (index, line) in lines.enumerated() {
            if line.contains("try") {
                // Check if the try is followed by a throwing function call
                let nextLines = Array(lines[index..<min(index + 3, lines.count)])
                let hasThrowingFunction = nextLines.contains { line in
                    line.contains("throws") || 
                    line.contains("init(") || 
                    line.contains("func") ||
                    line.contains("throws")
                }
                
                if !hasThrowingFunction {
                    XCTFail("Line \(index + 1) has 'try' without throwing function")
                }
            }
        }
    }
    
    func testUnreachableCatchBlocksAreRemoved() throws {
        // Given: No unreachable catch blocks should exist
        let filesToCheck = [
            "AnimationCIPipeline",
            "AnimationDeploymentManager", 
            "AnimationReleaseManager",
            "GlobalAccessibilityManager"
        ]
        
        for fileName in filesToCheck {
            let filePath = Bundle.module.path(forResource: fileName, ofType: "swift")
            
            guard let filePath = filePath,
                  let content = try? String(contentsOfFile: filePath) else {
                continue // Skip if file not found
            }
            
            // Then: Should not have unreachable catch blocks
            let lines = content.components(separatedBy: .newlines)
            
            for (index, line) in lines.enumerated() {
                if line.contains("catch") {
                    // Check if there's a corresponding do block with throwing operations
                    let beforeLines = Array(lines[max(0, index - 10)..<index])
                    let hasThrowingDoBlock = beforeLines.contains { line in
                        line.contains("do {") && (
                            line.contains("throws") || 
                            line.contains("try") ||
                            line.contains("fatalError") ||
                            line.contains("assertionFailure")
                        )
                    }
                    
                    if !hasThrowingDoBlock {
                        XCTFail("\(fileName).swift line \(index + 1) has unreachable catch block")
                    }
                }
            }
        }
    }
    
    func testUnusedFunctionResultsAreHandled() throws {
        // Given: Function results should be properly handled
        let pipelinePath = Bundle.module.path(forResource: "AnimationCIPipeline", ofType: "swift")
        
        // When: Reading AnimationCIPipeline.swift content
        guard let pipelinePath = pipelinePath,
              let content = try? String(contentsOfFile: pipelinePath) else {
            XCTFail("Could not read AnimationCIPipeline.swift")
            return
        }
        
        // Then: Should not have unused function results
        let lines = content.components(separatedBy: .newlines)
        
        for (index, line) in lines.enumerated() {
            if line.contains("runQualityCheck(for:") {
                // Check if the result is assigned or used
                let nextLines = Array(lines[index..<min(index + 3, lines.count)])
                let isResultUsed = nextLines.contains { line in
                    line.contains("=") || 
                    line.contains("let") || 
                    line.contains("var") ||
                    line.contains("_ =")
                }
                
                if !isResultUsed {
                    XCTFail("Line \(index + 1) has unused function result")
                }
            }
        }
    }
}
