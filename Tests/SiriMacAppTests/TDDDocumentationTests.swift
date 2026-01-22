import XCTest

final class TDDDocumentationTests: XCTestCase {
    func testTDDDocumentationExistsAndHasRequiredSections() {
        let filePath = "docs/development/TDD_Best_Practices.md"
        guard let content = try? String(contentsOfFile: filePath) else {
            XCTFail("TDD Best Practices documentation file is missing at \(filePath)")
            return
        }
        let requiredSections = [
            "# TDD Best Practices",
            "## Introduction & Purpose",
            "## Core TDD Principles",
            "## Red-Green-Refactor Cycle in Practice",
            "## Defensive Programming in TDD",
            "## Common Pitfalls & Anti-Patterns",
            "## Project-Specific Guidelines",
            "## References & Further Reading"
        ]
        for section in requiredSections {
            XCTAssertTrue(content.contains(section), "Section ' [section]' is missing from TDD Best Practices documentation.")
        }
    }
} 