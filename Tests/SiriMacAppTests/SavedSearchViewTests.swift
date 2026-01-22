import XCTest
@testable import SiriMacApp

/**
 * SavedSearchViewTests
 * 
 * Test-Driven Development (TDD) tests for saved search views functionality.
 * Following the Red-Green-Refactor cycle.
 * 
 * Test Coverage:
 * - Save search queries as named views
 * - Load and apply saved searches
 * - Delete saved searches
 * - Update saved searches
 * - Restore default filters when applying saved search
 */
@MainActor
final class SavedSearchViewTests: XCTestCase {
    
    var savedSearchManager: SavedSearchManager!
    
    override func setUp() async throws {
        try await super.setUp()
        savedSearchManager = SavedSearchManager()
    }
    
    override func tearDown() async throws {
        savedSearchManager = nil
        try await super.tearDown()
    }
    
    // MARK: - RED Phase Tests
    
    func testCreateSavedSearch() {
        // Given: A search query and project filter
        let searchQuery = "urgent"
        let projectName = "Work"
        let viewName = "Urgent Work Items"
        
        // When: Creating a saved search
        let savedSearch = savedSearchManager.createSavedSearch(
            name: viewName,
            searchQuery: searchQuery,
            projectFilter: projectName
        )
        
        // Then: Should create a saved search with correct properties
        XCTAssertNotNil(savedSearch)
        XCTAssertEqual(savedSearch.name, viewName)
        XCTAssertEqual(savedSearch.searchQuery, searchQuery)
        XCTAssertEqual(savedSearch.projectFilter, projectName)
    }
    
    func testSaveSavedSearch() {
        // Given: A saved search
        let savedSearch = savedSearchManager.createSavedSearch(
            name: "My View",
            searchQuery: "test",
            projectFilter: nil
        )
        
        // When: Saving the search
        let success = savedSearchManager.save(savedSearch)
        
        // Then: Should save successfully
        XCTAssertTrue(success)
        XCTAssertEqual(savedSearchManager.savedSearches.count, 1)
    }
    
    func testLoadSavedSearches() {
        // Given: Multiple saved searches
        _ = savedSearchManager.createSavedSearch(name: "View 1", searchQuery: "query1", projectFilter: nil)
        _ = savedSearchManager.createSavedSearch(name: "View 2", searchQuery: "query2", projectFilter: "Project A")
        
        // When: Loading saved searches
        let searches = savedSearchManager.savedSearches
        
        // Then: Should return all saved searches
        XCTAssertEqual(searches.count, 2)
    }
    
    func testDeleteSavedSearch() {
        // Given: A saved search
        let savedSearch = savedSearchManager.createSavedSearch(
            name: "To Delete",
            searchQuery: "test",
            projectFilter: nil
        )
        
        // When: Deleting the search
        savedSearchManager.delete(savedSearch)
        
        // Then: Should remove the search
        XCTAssertEqual(savedSearchManager.savedSearches.count, 0)
    }
    
    func testApplySavedSearch() {
        // Given: A saved search with specific filters
        let savedSearch = SavedSearch(
            id: "test-id",
            name: "Work Tasks",
            searchQuery: "report",
            projectFilter: "Work",
            createdAt: Date()
        )
        
        // When: Applying the saved search
        let filters = savedSearchManager.applySavedSearch(savedSearch)
        
        // Then: Should return the correct filters
        XCTAssertEqual(filters.searchQuery, "report")
        XCTAssertEqual(filters.projectFilter, "Work")
    }
    
    func testPersistSavedSearches() {
        // Given: Saved searches in memory
        _ = savedSearchManager.createSavedSearch(name: "View 1", searchQuery: "test", projectFilter: nil)
        
        // When: Creating a new manager instance
        let newManager = SavedSearchManager()
        
        // Then: Should load the persisted searches
        XCTAssertEqual(newManager.savedSearches.count, 1)
        XCTAssertEqual(newManager.savedSearches.first?.name, "View 1")
    }
    
    func testSavedSearchUniqueness() {
        // Given: Two saved searches with the same name
        _ = savedSearchManager.createSavedSearch(name: "Duplicate", searchQuery: "query1", projectFilter: nil)
        
        // When: Creating another search with the same name
        let result = savedSearchManager.createSavedSearch(name: "Duplicate", searchQuery: "query2", projectFilter: nil)
        
        // Then: Should either rename or prevent duplicate (implementation choice)
        // For this test, we'll expect it to create with unique ID
        XCTAssertNotNil(result)
        XCTAssertEqual(savedSearchManager.savedSearches.count, 2)
    }
    
    func testUpdateSavedSearch() {
        // Given: An existing saved search
        var savedSearch = savedSearchManager.createSavedSearch(
            name: "Original",
            searchQuery: "old query",
            projectFilter: nil
        )
        
        // When: Updating the search
        savedSearch.name = "Updated"
        savedSearch.searchQuery = "new query"
        let success = savedSearchManager.update(savedSearch)
        
        // Then: Should update successfully
        XCTAssertTrue(success)
        let updated = savedSearchManager.savedSearches.first { $0.id == savedSearch.id }
        XCTAssertEqual(updated?.name, "Updated")
        XCTAssertEqual(updated?.searchQuery, "new query")
    }
    
    func testClearAllFilters() {
        // Given: A saved search applied
        let savedSearch = savedSearchManager.createSavedSearch(
            name: "Test View",
            searchQuery: "test",
            projectFilter: "Work"
        )
        
        // When: Clearing filters after applying
        let _ = savedSearchManager.applySavedSearch(savedSearch)
        
        // Then: Manager should still have the saved search
        XCTAssertEqual(savedSearchManager.savedSearches.count, 1)
    }
}

