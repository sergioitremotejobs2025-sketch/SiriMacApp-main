import Foundation
import SwiftUI

/// ViewModel for managing note list operations using ServiceFactory
@MainActor
final class NoteListViewModel: NSObject, ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var notes: [Note] = []
    @Published var isLoading: Bool = false
    @Published var showingError: Bool = false
    @Published var errorMessage: String = ""
    @Published private(set) var isInitialized: Bool = false
    @Published private(set) var isVisible: Bool = false
    
    // MARK: - Dependencies
    
    let serviceFactory: ServiceFactory
    
    // MARK: - Initialization
    
    init(serviceFactory: ServiceFactory) {
        self.serviceFactory = serviceFactory
    }
    
    // MARK: - Public Methods
    
    /// Initialize lifecycle state (idempotent)
    @objc dynamic func initialize() {
        guard !isInitialized else { return }
        isInitialized = true
    }
    
    /// Mark as visible (idempotent)
    @objc dynamic func onAppear() {
        isVisible = true
    }
    
    /// Mark as not visible (idempotent)
    @objc dynamic func onDisappear() {
        isVisible = false
    }
    
    /// Dispose lifecycle state and transient data (idempotent)
    @objc dynamic func dispose() {
        isVisible = false
        isInitialized = false
    }

    // Note: Avoid mutating @MainActor state from deinit
    
    /// Load all notes from the service
    func loadNotes() async {
        isLoading = true
        showingError = false
        
        if let noteService = await serviceFactory.createService(NoteManagerService.self) {
            let loadedNotes = await noteService.getNotesAsync()
            self.notes = loadedNotes
            self.isLoading = false
        } else {
            self.errorMessage = "Failed to create note service"
            self.showingError = true
            self.isLoading = false
        }
    }
    
    /// Create a new note
    func createNote(title: String, content: String) async -> Bool {
        if let noteService = await serviceFactory.createService(NoteManagerService.self) {
            let newNote = await noteService.createNoteAsync(title: title, content: content)
            self.notes.append(newNote)
            return true
        } else {
            self.errorMessage = "Failed to create note service"
            self.showingError = true
            return false
        }
    }
    
    /// Clear error state
    func clearError() {
        showingError = false
        errorMessage = ""
    }
    
    /// Refresh notes
    func refresh() async {
        await loadNotes()
    }
    
    /// Get note count
    var noteCount: Int {
        return notes.count
    }
    
    /// Search notes by title
    func searchNotes(by title: String) -> [Note] {
        if title.isEmpty {
            return notes
        }
        return notes.filter { $0.title.localizedCaseInsensitiveContains(title) }
    }
    
    /// Search notes by content
    func searchNotesByContent(_ content: String) -> [Note] {
        if content.isEmpty {
            return notes
        }
        return notes.filter { $0.content.localizedCaseInsensitiveContains(content) }
    }
    
    /// Get notes sorted by creation date
    var notesSortedByDate: [Note] {
        return notes.sorted { $0.createdAt > $1.createdAt }
    }
    
    /// Get notes sorted by title
    var notesSortedByTitle: [Note] {
        return notes.sorted { $0.title.localizedCaseInsensitiveCompare($1.title) == .orderedAscending }
    }
    
    /// Get recent notes (last 10)
    var recentNotes: [Note] {
        return Array(notesSortedByDate.prefix(10))
    }
}
