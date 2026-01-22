import Foundation
import SwiftUI

/**
 * SavedSearch
 * 
 * Represents a saved search view with filters that can be applied to the task list.
 * 
 * Properties:
 * - id: Unique identifier
 * - name: User-friendly name for the saved search
 * - searchQuery: Text search query
 * - projectFilter: Optional project name to filter by
 * - createdAt: Timestamp when the search was created
 */
struct SavedSearch: Identifiable, Codable, Equatable {
    var id: String
    var name: String
    var searchQuery: String
    var projectFilter: String?
    var createdAt: Date
}

/**
 * SavedSearchManager
 * 
 * Manages saved search views that allow users to quickly apply
 * previously used filter combinations.
 * 
 * Features:
 * - Create and save search views
 * - Load saved searches
 * - Apply saved search filters
 * - Delete saved searches
 * - Persist to UserDefaults
 * 
 * Following TDD principles with comprehensive test coverage.
 */
@MainActor
class SavedSearchManager: ObservableObject {
    
    // MARK: - Properties
    
    @Published var savedSearches: [SavedSearch] = []
    
    private let userDefaults: UserDefaults
    private let storageKey = "SavedSearchViews"
    
    // MARK: - Initialization
    
    init(userDefaults: UserDefaults = .standard) {
        self.userDefaults = userDefaults
        loadSavedSearches()
    }
    
    // MARK: - Public Methods
    
    /// Create a new saved search
    /// - Parameters:
    ///   - name: Name for the saved search
    ///   - searchQuery: Search query text
    ///   - projectFilter: Optional project name to filter by
    /// - Returns: The created SavedSearch
    func createSavedSearch(name: String, searchQuery: String, projectFilter: String?) -> SavedSearch {
        let search = SavedSearch(
            id: UUID().uuidString,
            name: name,
            searchQuery: searchQuery,
            projectFilter: projectFilter,
            createdAt: Date()
        )
        savedSearches.append(search)
        persistSavedSearches()
        return search
    }
    
    /// Save a search to the collection
    /// - Parameter search: The search to save
    /// - Returns: Success status
    func save(_ search: SavedSearch) -> Bool {
        if !savedSearches.contains(where: { $0.id == search.id }) {
            savedSearches.append(search)
            persistSavedSearches()
        }
        return true
    }
    
    /// Delete a saved search
    /// - Parameter search: The search to delete
    func delete(_ search: SavedSearch) {
        savedSearches.removeAll { $0.id == search.id }
        persistSavedSearches()
    }
    
    /// Update an existing saved search
    /// - Parameter search: The updated search
    /// - Returns: Success status
    func update(_ search: SavedSearch) -> Bool {
        if let index = savedSearches.firstIndex(where: { $0.id == search.id }) {
            savedSearches[index] = search
            persistSavedSearches()
            return true
        }
        return false
    }
    
    /// Apply a saved search and return the filter settings
    /// - Parameter search: The search to apply
    /// - Returns: Filter settings to apply
    func applySavedSearch(_ search: SavedSearch) -> (searchQuery: String, projectFilter: String?) {
        return (searchQuery: search.searchQuery, projectFilter: search.projectFilter)
    }
    
    // MARK: - Private Methods
    
    /// Load saved searches from UserDefaults
    private func loadSavedSearches() {
        guard let data = userDefaults.data(forKey: storageKey) else { return }
        
        do {
            let decoder = JSONDecoder()
            savedSearches = try decoder.decode([SavedSearch].self, from: data)
        } catch {
            print("Failed to load saved searches: \(error)")
            savedSearches = []
        }
    }
    
    /// Persist saved searches to UserDefaults
    private func persistSavedSearches() {
        do {
            let encoder = JSONEncoder()
            let data = try encoder.encode(savedSearches)
            userDefaults.set(data, forKey: storageKey)
        } catch {
            print("Failed to persist saved searches: \(error)")
        }
    }
}

