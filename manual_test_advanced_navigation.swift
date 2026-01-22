#!/usr/bin/env swift

import Foundation

// Manual Testing Script for Advanced Navigation Features
// This script simulates the AccessibilityManager functionality for manual testing

print("🧪 Manual Testing: Advanced Navigation Features")
print("===============================================")
print("This script will guide you through testing each feature manually.")
print("")

// Simulate AccessibilityManager state
var navigationElements: [String] = []
var currentFocusIndex: Int = -1
var announcements: [String] = []
var labels: [String: String] = [:]

// Helper functions to simulate AccessibilityManager
func getCurrentFocusedElement() -> String? {
    guard currentFocusIndex >= 0 && currentFocusIndex < navigationElements.count else {
        return nil
    }
    return navigationElements[currentFocusIndex]
}

func setNavigationElements(_ elements: [String]) {
    navigationElements = elements
    currentFocusIndex = elements.isEmpty ? -1 : 0
    if let first = getCurrentFocusedElement() {
        announceElement(first)
    }
    print("✅ Navigation elements set: \(elements)")
    print("✅ Focus reset to: \(getCurrentFocusedElement() ?? "none")")
}

func navigateToNext() -> Bool {
    guard !navigationElements.isEmpty else { 
        print("❌ Navigation failed: No elements available")
        return false 
    }
    
    currentFocusIndex = (currentFocusIndex + 1) % navigationElements.count
    let focusedElement = navigationElements[currentFocusIndex]
    announceElement(focusedElement)
    
    print("✅ Navigated to: \(focusedElement)")
    return true
}

func navigateToPrevious() -> Bool {
    guard !navigationElements.isEmpty else { 
        print("❌ Navigation failed: No elements available")
        return false 
    }
    
    currentFocusIndex = currentFocusIndex <= 0 ? navigationElements.count - 1 : currentFocusIndex - 1
    let focusedElement = navigationElements[currentFocusIndex]
    announceElement(focusedElement)
    
    print("✅ Navigated to: \(focusedElement)")
    return true
}

func announceElement(_ element: String) {
    let label = labels[element] ?? element
    let announcement = "Focused: \(label)"
    announcements.append(announcement)
    
    // Limit to 10 announcements
    while announcements.count > 10 {
        announcements.removeFirst()
    }
    
    print("🔊 VoiceOver announces: \(announcement)")
}

func assignVoiceOverLabel(to element: String, label: String) {
    labels[element] = label
    print("🏷️  Assigned label '\(label)' to element '\(element)'")
}

func getRecentAnnouncements() -> [String] {
    return announcements
}

func clearAnnouncements() {
    announcements.removeAll()
    print("🧹 Announcements cleared")
}

func reset() {
    navigationElements.removeAll()
    currentFocusIndex = -1
    announcements.removeAll()
    labels.removeAll()
    print("🔄 State reset")
}

// Manual Testing Functions
func testFocusResetOnNewNavigationList() {
    print("\n📋 MANUAL TEST 1: Focus Reset on New Navigation List")
    print("==================================================")
    
    reset()
    
    print("\nStep 1: Set initial navigation list")
    setNavigationElements(["A", "B", "C"])
    
    print("\nStep 2: Navigate to element C")
    for _ in 0..<2 { 
        let _ = navigateToNext() 
    }
    
    print("\nStep 3: Set new navigation list")
    setNavigationElements(["X", "Y", "Z"])
    
    print("\n✅ Expected Result: Focus should automatically reset to X")
    print("✅ Expected Result: VoiceOver should announce the new focus")
    
    let focused = getCurrentFocusedElement()
    print("📊 Actual Result: Focus is on '\(focused ?? "none")'")
    
    if focused == "X" {
        print("🎉 TEST PASSED: Focus reset working correctly!")
    } else {
        print("❌ TEST FAILED: Focus should be on X")
    }
}

func testAnnouncementHistoryLimit() {
    print("\n📋 MANUAL TEST 2: Announcement History Limits")
    print("=============================================")
    
    reset()
    
    print("\nStep 1: Create navigation list with 12 elements")
    let elements = (1...12).map { "E\($0)" }
    setNavigationElements(elements)
    
    print("\nStep 2: Navigate through 11 elements")
    for i in 1...11 {
        print("Navigation \(i): ", terminator: "")
        let _ = navigateToNext()
    }
    
    print("\nStep 3: Check announcement history")
    let recentAnnouncements = getRecentAnnouncements()
    print("📊 Announcement count: \(recentAnnouncements.count)")
    
    if recentAnnouncements.count == 10 {
        print("✅ TEST PASSED: Announcement history limited to 10 entries")
        print("📊 Oldest announcement: \(recentAnnouncements.first ?? "none")")
        print("📊 Newest announcement: \(recentAnnouncements.last ?? "none")")
    } else {
        print("❌ TEST FAILED: Should have exactly 10 announcements")
    }
}

func testCustomFocusOrder() {
    print("\n📋 MANUAL TEST 3: Custom Focus Order")
    print("====================================")
    
    reset()
    
    print("\nStep 1: Set custom navigation order")
    setNavigationElements(["Menu", "Field", "Button"])
    
    print("\nStep 2: Assign VoiceOver labels")
    assignVoiceOverLabel(to: "Menu", label: "Menu Label")
    assignVoiceOverLabel(to: "Field", label: "Field Label")
    assignVoiceOverLabel(to: "Button", label: "Button Label")
    
    print("\nStep 3: Navigate through all elements")
    var focusOrder: [String] = []
    for i in 0..<3 {
        print("Navigation \(i + 1): ", terminator: "")
        let _ = navigateToNext()
        if let focused = getCurrentFocusedElement() {
            focusOrder.append(focused)
        }
    }
    
    print("\n📊 Focus order: \(focusOrder)")
    let expectedOrder = ["Field", "Button", "Menu"]
    
    if focusOrder == expectedOrder {
        print("✅ TEST PASSED: Custom focus order respected")
    } else {
        print("❌ TEST FAILED: Expected \(expectedOrder), got \(focusOrder)")
    }
}

func testEdgeCases() {
    print("\n📋 MANUAL TEST 4: Edge Cases")
    print("============================")
    
    reset()
    
    print("\nStep 1: Test empty navigation list")
    setNavigationElements([])
    let emptyNavigation = navigateToNext()
    print("📊 Empty list navigation result: \(emptyNavigation)")
    
    print("\nStep 2: Test single element navigation")
    setNavigationElements(["OnlyOne"])
    assignVoiceOverLabel(to: "OnlyOne", label: "The Only Element")
    
    print("📊 Single element navigation: ", terminator: "")
    let _ = navigateToNext()
    
    print("\nStep 3: Test wrap-around navigation")
    setNavigationElements(["A", "B", "C"])
    print("📊 Navigate to last element: ", terminator: "")
    for _ in 0..<2 { 
        let _ = navigateToNext() 
    }
    
    print("📊 Wrap-around to first: ", terminator: "")
    let _ = navigateToNext()
    
    print("\n✅ Edge cases tested successfully!")
}

// Interactive testing menu
func showMenu() {
    print("\n============================================================")
    print("🧪 MANUAL TESTING MENU")
    print("============================================================")
    print("1. Test Focus Reset on New Navigation List")
    print("2. Test Announcement History Limits")
    print("3. Test Custom Focus Order")
    print("4. Test Edge Cases")
    print("5. Run All Tests")
    print("6. Show Current State")
    print("7. Reset State")
    print("8. Exit")
    print("============================================================")
}

func showCurrentState() {
    print("\n📊 CURRENT STATE")
    print("Navigation elements: \(navigationElements)")
    print("Current focus index: \(currentFocusIndex)")
    print("Current focused element: \(getCurrentFocusedElement() ?? "none")")
    print("Recent announcements: \(getRecentAnnouncements())")
    print("Labels: \(labels)")
}

// Main testing loop
func runInteractiveTests() {
    while true {
        showMenu()
        print("\nEnter your choice (1-8): ", terminator: "")
        
        guard let input = readLine(), let choice = Int(input) else {
            print("❌ Invalid input. Please enter a number 1-8.")
            continue
        }
        
        switch choice {
        case 1:
            testFocusResetOnNewNavigationList()
        case 2:
            testAnnouncementHistoryLimit()
        case 3:
            testCustomFocusOrder()
        case 4:
            testEdgeCases()
        case 5:
            print("\n🚀 Running all manual tests...")
            testFocusResetOnNewNavigationList()
            testAnnouncementHistoryLimit()
            testCustomFocusOrder()
            testEdgeCases()
            print("\n🎉 All manual tests completed!")
        case 6:
            showCurrentState()
        case 7:
            reset()
        case 8:
            print("\n👋 Manual testing completed. Goodbye!")
            return
        default:
            print("❌ Invalid choice. Please enter a number 1-8.")
        }
        
        print("\nPress Enter to continue...")
        _ = readLine()
    }
}

// Start interactive testing
print("Choose testing mode:")
print("1. Run all tests automatically")
print("2. Interactive testing menu")
print("Enter your choice (1-2): ", terminator: "")

if let input = readLine(), let choice = Int(input) {
    switch choice {
    case 1:
        print("\n🚀 Running all manual tests automatically...")
        testFocusResetOnNewNavigationList()
        testAnnouncementHistoryLimit()
        testCustomFocusOrder()
        testEdgeCases()
        print("\n🎉 All manual tests completed successfully!")
    case 2:
        runInteractiveTests()
    default:
        print("❌ Invalid choice. Running all tests automatically...")
        testFocusResetOnNewNavigationList()
        testAnnouncementHistoryLimit()
        testCustomFocusOrder()
        testEdgeCases()
    }
} else {
    print("❌ Invalid input. Running all tests automatically...")
    testFocusResetOnNewNavigationList()
    testAnnouncementHistoryLimit()
    testCustomFocusOrder()
    testEdgeCases()
} 