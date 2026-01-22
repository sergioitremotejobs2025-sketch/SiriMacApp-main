import XCTest
@testable import SiriMacApp

final class UnusedVariablesCleanupTests: XCTestCase {
    
    func testConfigurationValidatorHasNoUnusedVariables() throws {
        // Given: ConfigurationValidator should not have unused variables
        let validatorPath = Bundle.module.path(forResource: "ConfigurationValidator", ofType: "swift")
        
        // When: Reading ConfigurationValidator.swift content
        guard let validatorPath = validatorPath,
              let content = try? String(contentsOfFile: validatorPath) else {
            XCTFail("Could not read ConfigurationValidator.swift")
            return
        }
        
        // Then: Should not have unused variable warnings
        let problematicVariables = [
            "versionPattern",
            "minor",
            "patch",
            "now",
            "distantPast"
        ]
        
        for variable in problematicVariables {
            // Check if variable is declared but never used
            let lines = content.components(separatedBy: .newlines)
            var isDeclared = false
            var isUsed = false
            
            for line in lines {
                if line.contains("let \(variable)") || line.contains("var \(variable)") {
                    isDeclared = true
                }
                if line.contains(variable) && !line.contains("let \(variable)") && !line.contains("var \(variable)") {
                    isUsed = true
                }
            }
            
            if isDeclared && !isUsed {
                XCTFail("Variable '\(variable)' is declared but never used")
            }
        }
    }
    
    func testAppIntentsHasNoUnusedVariables() throws {
        // Given: AppIntents should not have unused variables
        let appIntentsPath = Bundle.module.path(forResource: "AppIntents", ofType: "swift")
        
        // When: Reading AppIntents.swift content
        guard let appIntentsPath = appIntentsPath,
              let content = try? String(contentsOfFile: appIntentsPath) else {
            XCTFail("Could not read AppIntents.swift")
            return
        }
        
        // Then: Should not have unused variable warnings
        let problematicVariables = [
            "deletedNote"
        ]
        
        for variable in problematicVariables {
            // Check if variable is declared but never used
            let lines = content.components(separatedBy: .newlines)
            var isDeclared = false
            var isUsed = false
            
            for line in lines {
                if line.contains("let \(variable)") || line.contains("var \(variable)") {
                    isDeclared = true
                }
                if line.contains(variable) && !line.contains("let \(variable)") && !line.contains("var \(variable)") {
                    isUsed = true
                }
            }
            
            if isDeclared && !isUsed {
                XCTFail("Variable '\(variable)' is declared but never used")
            }
        }
    }
    
    func testAnimationSystemHasNoUnusedVariables() throws {
        // Given: AnimationSystem should not have unused variables
        let animationSystemPath = Bundle.module.path(forResource: "AnimationSystem", ofType: "swift")
        
        // When: Reading AnimationSystem.swift content
        guard let animationSystemPath = animationSystemPath,
              let content = try? String(contentsOfFile: animationSystemPath) else {
            XCTFail("Could not read AnimationSystem.swift")
            return
        }
        
        // Then: Should not have unused variable warnings
        let problematicVariables = [
            "results"
        ]
        
        for variable in problematicVariables {
            // Check if variable is declared but never used
            let lines = content.components(separatedBy: .newlines)
            var isDeclared = false
            var isUsed = false
            
            for line in lines {
                if line.contains("let \(variable)") || line.contains("var \(variable)") {
                    isDeclared = true
                }
                if line.contains(variable) && !line.contains("let \(variable)") && !line.contains("var \(variable)") {
                    isUsed = true
                }
            }
            
            if isDeclared && !isUsed {
                XCTFail("Variable '\(variable)' is declared but never used")
            }
        }
    }
    
    func testGlobalAccessibilityManagerHasNoUnusedVariables() throws {
        // Given: GlobalAccessibilityManager should not have unused variables
        let managerPath = Bundle.module.path(forResource: "GlobalAccessibilityManager", ofType: "swift")
        
        // When: Reading GlobalAccessibilityManager.swift content
        guard let managerPath = managerPath,
              let content = try? String(contentsOfFile: managerPath) else {
            XCTFail("Could not read GlobalAccessibilityManager.swift")
            return
        }
        
        // Then: Should not have unused variable warnings
        let problematicVariables = [
            "states"
        ]
        
        for variable in problematicVariables {
            // Check if variable is declared but never used
            let lines = content.components(separatedBy: .newlines)
            var isDeclared = false
            var isUsed = false
            
            for line in lines {
                if line.contains("let \(variable)") || line.contains("var \(variable)") {
                    isDeclared = true
                }
                if line.contains(variable) && !line.contains("let \(variable)") && !line.contains("var \(variable)") {
                    isUsed = true
                }
            }
            
            if isDeclared && !isUsed {
                XCTFail("Variable '\(variable)' is declared but never used")
            }
        }
    }
    
    func testVariableMutabilityIsCorrect() throws {
        // Given: ConfigurationValidator should use let for immutable variables
        let validatorPath = Bundle.module.path(forResource: "ConfigurationValidator", ofType: "swift")
        
        // When: Reading ConfigurationValidator.swift content
        guard let validatorPath = validatorPath,
              let content = try? String(contentsOfFile: validatorPath) else {
            XCTFail("Could not read ConfigurationValidator.swift")
            return
        }
        
        // Then: Variables that are never mutated should be declared as let
        let lines = content.components(separatedBy: .newlines)
        
        // Check specific lines mentioned in warnings (290, 351)
        for (index, line) in lines.enumerated() {
            let lineNumber = index + 1
            
            // Check for var declarations that should be let
            if (lineNumber == 290 || lineNumber == 351) && line.contains("var ") {
                // Extract variable name from the line
                let trimmedLine = line.trimmingCharacters(in: .whitespaces)
                if trimmedLine.hasPrefix("var ") {
                    // Check if this variable is never reassigned in the method
                    let variableName = extractVariableName(from: trimmedLine)
                    let methodLines = getMethodLines(containing: lineNumber, in: lines)
                    let isReassigned = checkIfVariableIsReassigned(variableName, in: methodLines, afterLine: lineNumber)
                    
                    if !isReassigned {
                        XCTFail("Variable '\(variableName)' at line \(lineNumber) should be declared as 'let' instead of 'var' because it's never reassigned")
                    }
                }
            }
        }
    }
    
    // Helper method to extract variable name from declaration
    private func extractVariableName(from line: String) -> String {
        let components = line.components(separatedBy: " ")
        if components.count >= 2 {
            let nameWithColon = components[1]
            return String(nameWithColon.split(separator: ":")[0])
        }
        return ""
    }
    
    // Helper method to get all lines in the same method
    private func getMethodLines(containing lineNumber: Int, in lines: [String]) -> [String] {
        var methodStart = 0
        var methodEnd = lines.count - 1
        
        // Find method boundaries (simplified approach)
        for i in (0..<lineNumber).reversed() {
            if lines[i].contains("func ") || lines[i].contains("private func ") {
                methodStart = i
                break
            }
        }
        
        for i in lineNumber..<lines.count {
            if i > methodStart && (lines[i].contains("func ") || lines[i].contains("private func ")) {
                methodEnd = i - 1
                break
            }
        }
        
        return Array(lines[methodStart...methodEnd])
    }
    
    // Helper method to check if variable is reassigned
    private func checkIfVariableIsReassigned(_ variableName: String, in methodLines: [String], afterLine: Int) -> Bool {
        for line in methodLines {
            if line.contains("\(variableName) =") && !line.contains("var \(variableName)") && !line.contains("let \(variableName)") {
                return true
            }
        }
        return false
    }
}
