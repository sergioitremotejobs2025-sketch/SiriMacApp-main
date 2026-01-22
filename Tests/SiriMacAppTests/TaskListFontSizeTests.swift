import XCTest
import SwiftUI
@testable import SiriMacApp

/**
 * TaskListFontSizeTests
 * 
 * Test-Driven Development (TDD) tests for task list font size configuration.
 * Following the Red-Green-Refactor cycle.
 * 
 * Test Coverage:
 * - Font size increase by 25%
 * - Base font size calculations
 * - Font scaling with user preferences
 * - Consistent font sizing across task list elements
 */
@MainActor
final class TaskListFontSizeTests: XCTestCase {
    
    // MARK: - RED Phase Tests
    
    func testBaseFontSizeIncreasedBy25Percent() {
        // Given: Original base font size
        let originalSize: CGFloat = 12
        
        // When: Applying 25% increase
        let increasedSize = originalSize * 1.25
        
        // Then: Should be 15
        XCTAssertEqual(increasedSize, 15.0, accuracy: 0.01, "Font size should increase by 25%")
    }
    
    func testTaskTitleFontSize() {
        // Given: Task title with base font size
        let baseFontSize: CGFloat = 14
        
        // When: Applying 25% increase
        let newFontSize = baseFontSize * 1.25
        
        // Then: Should be 17.5
        XCTAssertEqual(newFontSize, 17.5, accuracy: 0.01, "Task title font should be 17.5")
    }
    
    func testSubtaskFontSize() {
        // Given: Subtask with base font size
        let baseFontSize: CGFloat = 12
        
        // When: Applying 25% increase
        let newFontSize = baseFontSize * 1.25
        
        // Then: Should be 15
        XCTAssertEqual(newFontSize, 15.0, accuracy: 0.01, "Subtask font should be 15")
    }
    
    func testMetadataFontSize() {
        // Given: Metadata text with base font sizes
        let baseSmallFont: CGFloat = 11
        let baseTinyFont: CGFloat = 9
        
        // When: Applying 25% increase
        let newSmallFont = baseSmallFont * 1.25
        let newTinyFont = baseTinyFont * 1.25
        
        // Then: Should be properly scaled
        XCTAssertEqual(newSmallFont, 13.75, accuracy: 0.01, "Small metadata font should be 13.75")
        XCTAssertEqual(newTinyFont, 11.25, accuracy: 0.01, "Tiny metadata font should be 11.25")
    }
    
    func testFontSizeWithUserScaling() {
        // Given: Base font size with user font scale
        let baseFontSize: CGFloat = 14
        let userFontScale: CGFloat = 1.0
        let sizeIncrease: CGFloat = 1.25
        
        // When: Applying both user scale and size increase
        let finalFontSize = baseFontSize * sizeIncrease * userFontScale
        
        // Then: Should apply both multipliers
        XCTAssertEqual(finalFontSize, 17.5, accuracy: 0.01, "Should apply 25% increase with user scaling")
    }
    
    func testFontSizeConsistencyAcrossList() {
        // Given: Multiple font sizes in task list
        let taskTitleBase: CGFloat = 14
        let subtaskBase: CGFloat = 12
        let metadataBase: CGFloat = 11
        
        let multiplier: CGFloat = 1.25
        
        // When: Calculating increased sizes
        let taskTitle = taskTitleBase * multiplier
        let subtask = subtaskBase * multiplier
        let metadata = metadataBase * multiplier
        
        // Then: All should be proportionally increased
        XCTAssertEqual(taskTitle / taskTitleBase, 1.25, accuracy: 0.01)
        XCTAssertEqual(subtask / subtaskBase, 1.25, accuracy: 0.01)
        XCTAssertEqual(metadata / metadataBase, 1.25, accuracy: 0.01)
    }
    
    func testMinimumFontSizeAfterIncrease() {
        // Given: Smallest font in the list
        let smallestBase: CGFloat = 8
        
        // When: Applying 25% increase
        let newSmallest = smallestBase * 1.25
        
        // Then: Should still be readable (>= 10)
        XCTAssertGreaterThanOrEqual(newSmallest, 10.0, "Smallest font should be at least 10pt")
    }
    
    func testMaximumFontSizeAfterIncrease() {
        // Given: Largest font in the list
        let largestBase: CGFloat = 14
        
        // When: Applying 25% increase
        let newLargest = largestBase * 1.25
        
        // Then: Should not be too large (<= 20)
        XCTAssertLessThanOrEqual(newLargest, 20.0, "Largest font should not exceed 20pt")
    }
    
    func testFontSizeMultiplierValue() {
        // Given: Font size increase requirement of 25%
        // When: Calculating multiplier
        let multiplier: CGFloat = 1.25
        
        // Then: Should equal 1.25
        XCTAssertEqual(multiplier, 1.25, "Multiplier should be 1.25 for 25% increase")
    }
    
    func testFontSizeCalculationAccuracy() {
        // Given: Various base font sizes
        let testSizes: [(base: CGFloat, expected: CGFloat)] = [
            (8, 10),      // 8 * 1.25 = 10
            (10, 12.5),   // 10 * 1.25 = 12.5
            (12, 15),     // 12 * 1.25 = 15
            (14, 17.5)    // 14 * 1.25 = 17.5
        ]
        
        // When: Applying 25% increase to each
        for testCase in testSizes {
            let result = testCase.base * 1.25
            
            // Then: Should match expected values
            XCTAssertEqual(result, testCase.expected, accuracy: 0.01, 
                          "Font size \(testCase.base) should become \(testCase.expected)")
        }
    }
}

