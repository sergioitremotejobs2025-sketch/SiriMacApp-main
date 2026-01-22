import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class NoteManagerSwiftConcurrencyTests: XCTestCase {
    
    var noteManager: NoteManager!
    
    override func setUp() async throws {
        try await super.setUp()
        // Note: NoteManager has private initializer, use shared instance
        noteManager = NoteManager.shared
    }
    
    override func tearDown() async throws {
        noteManager = nil
        try await super.tearDown()
    }
    
    // MARK: - Async Note Creation Tests
    
    func testCreateNoteAsync() async throws {
        // Test that notes can be created asynchronously
        let note = await noteManager.createNoteAsync(
            title: "Test Note",
            content: "Test Content"
        )
        
        XCTAssertNotNil(note)
        XCTAssertEqual(note.title, "Test Note")
        XCTAssertEqual(note.content, "Test Content")
        XCTAssertNotNil(note.createdAt)
        XCTAssertNotNil(note.id)
    }
    
    func testCreateNoteAsyncWithTimeout() async throws {
        // Test note creation with timeout
        let note = await noteManager.createNoteAsync(
            title: "Test Note Timeout",
            content: "Test Content Timeout",
            timeout: 5.0
        )
        
        XCTAssertNotNil(note)
        XCTAssertEqual(note.title, "Test Note Timeout")
        XCTAssertEqual(note.content, "Test Content Timeout")
    }
    
    // MARK: - Async Note Retrieval Tests
    
    func testGetNoteAsync() async throws {
        // Test async note retrieval
        let note = await noteManager.createNoteAsync(
            title: "Test Note for Retrieval",
            content: "Test Content for Retrieval"
        )
        
        let retrievedNote = await noteManager.getNoteAsync(id: note.id)
        XCTAssertNotNil(retrievedNote)
        XCTAssertEqual(retrievedNote?.id, note.id)
        XCTAssertEqual(retrievedNote?.title, note.title)
    }
    
    func testGetNoteAsyncWithTimeout() async throws {
        // Test async note retrieval with timeout
        let note = await noteManager.createNoteAsync(
            title: "Test Note for Timeout Retrieval",
            content: "Test Content for Timeout Retrieval"
        )
        
        let retrievedNote = await noteManager.getNoteAsync(id: note.id, timeout: 3.0)
        XCTAssertNotNil(retrievedNote)
        XCTAssertEqual(retrievedNote?.id, note.id)
    }
    
    func testGetAllNotesAsync() async throws {
        // Test async retrieval of all notes
        let note1 = await noteManager.createNoteAsync(title: "Note 1", content: "Content 1")
        let note2 = await noteManager.createNoteAsync(title: "Note 2", content: "Content 2")
        
        let allNotes = await noteManager.getAllNotesAsync()
        XCTAssertNotNil(allNotes)
        XCTAssertGreaterThanOrEqual(allNotes.count, 2)
        XCTAssertTrue(allNotes.contains { $0.id == note1.id })
        XCTAssertTrue(allNotes.contains { $0.id == note2.id })
    }
    
    func testGetAllNotesAsyncWithTimeout() async throws {
        // Test async retrieval of all notes with timeout
        let allNotes = await noteManager.getAllNotesAsync(timeout: 2.0)
        XCTAssertNotNil(allNotes)
    }
    
    func testGetNotesByTitleAsync() async throws {
        // Test async retrieval of notes by title
        let importantNote = await noteManager.createNoteAsync(title: "Important Meeting", content: "Team sync meeting")
        let regularNote = await noteManager.createNoteAsync(title: "Daily Notes", content: "Regular daily notes")
        
        let importantNotes = await noteManager.getNotesByTitleAsync("Important")
        XCTAssertNotNil(importantNotes)
        XCTAssertTrue(importantNotes.contains { $0.id == importantNote.id })
        
        let dailyNotes = await noteManager.getNotesByTitleAsync("Daily")
        XCTAssertNotNil(dailyNotes)
        XCTAssertTrue(dailyNotes.contains { $0.id == regularNote.id })
    }
    
    func testGetNotesByTitleAsyncWithTimeout() async throws {
        // Test async retrieval of notes by title with timeout
        let notes = await noteManager.getNotesByTitleAsync("Test", timeout: 1.5)
        XCTAssertNotNil(notes)
    }
    
    // MARK: - Async Note Update Tests
    
    func testUpdateNoteAsync() async throws {
        // Test async note update
        let note = await noteManager.createNoteAsync(
            title: "Original Title",
            content: "Original Content"
        )
        
        let updateResult = await noteManager.updateNoteAsync(
            id: note.id,
            title: "Updated Title",
            content: "Updated Content"
        )
        
        XCTAssertTrue(updateResult.success)
        XCTAssertNotNil(updateResult.updatedNote)
        XCTAssertEqual(updateResult.updatedNote?.title, "Updated Title")
        XCTAssertEqual(updateResult.updatedNote?.content, "Updated Content")
        XCTAssertNotNil(updateResult.updateTimestamp)
    }
    
    func testUpdateNoteAsyncWithTimeout() async throws {
        // Test async note update with timeout
        let note = await noteManager.createNoteAsync(
            title: "Original Title Timeout",
            content: "Original Content Timeout"
        )
        
        let updateResult = await noteManager.updateNoteAsync(
            id: note.id,
            title: "Updated Title Timeout",
            content: "Updated Content Timeout",
            timeout: 2.0
        )
        
        XCTAssertTrue(updateResult.success)
        XCTAssertNotNil(updateResult.updatedNote)
    }
    
    // MARK: - Async Note Deletion Tests
    
    func testDeleteNoteAsync() async throws {
        // Test async note deletion
        let note = await noteManager.createNoteAsync(
            title: "Note to Delete",
            content: "Content to Delete"
        )
        
        let deleteResult = await noteManager.deleteNoteAsync(id: note.id)
        XCTAssertTrue(deleteResult.success)
        XCTAssertNotNil(deleteResult.deletedNoteId)
        XCTAssertEqual(deleteResult.deletedNoteId, note.id)
        XCTAssertNotNil(deleteResult.deletionTimestamp)
    }
    
    func testDeleteNoteAsyncWithTimeout() async throws {
        // Test async note deletion with timeout
        let note = await noteManager.createNoteAsync(
            title: "Note to Delete Timeout",
            content: "Content to Delete Timeout"
        )
        
        let deleteResult = await noteManager.deleteNoteAsync(id: note.id, timeout: 1.5)
        XCTAssertTrue(deleteResult.success)
        XCTAssertNotNil(deleteResult.deletedNoteId)
    }
    
    // MARK: - Async Note Search Tests
    
    func testSearchNotesAsync() async throws {
        // Test async note search
        let note1 = await noteManager.createNoteAsync(title: "Important Meeting", content: "Team sync meeting")
        let note2 = await noteManager.createNoteAsync(title: "Code Review", content: "Review pull request")
        
        let searchResults = await noteManager.searchNotesAsync(query: "meeting")
        XCTAssertNotNil(searchResults)
        XCTAssertTrue(searchResults.contains { $0.id == note1.id })
        
        let codeSearchResults = await noteManager.searchNotesAsync(query: "code")
        XCTAssertNotNil(codeSearchResults)
        XCTAssertTrue(codeSearchResults.contains { $0.id == note2.id })
    }
    
    func testSearchNotesAsyncWithTimeout() async throws {
        // Test async note search with timeout
        let searchResults = await noteManager.searchNotesAsync(query: "test", timeout: 2.0)
        XCTAssertNotNil(searchResults)
    }
    
    func testSearchNotesByContentAsync() async throws {
        // Test async note search by content
        let note1 = await noteManager.createNoteAsync(title: "Note 1", content: "Contains important information")
        let note2 = await noteManager.createNoteAsync(title: "Note 2", content: "Regular content")
        
        let contentResults = await noteManager.searchNotesByContentAsync("important")
        XCTAssertNotNil(contentResults)
        XCTAssertTrue(contentResults.contains { $0.id == note1.id })
    }
    
    func testSearchNotesByContentAsyncWithTimeout() async throws {
        // Test async note search by content with timeout
        let contentResults = await noteManager.searchNotesByContentAsync("test", timeout: 1.5)
        XCTAssertNotNil(contentResults)
    }
    
    // MARK: - Async Note Archiving Tests
    
    func testArchiveNoteAsync() async throws {
        // Test async note archiving
        let note = await noteManager.createNoteAsync(
            title: "Note to Archive",
            content: "Content to Archive"
        )
        
        let archiveResult = await noteManager.archiveNoteAsync(id: note.id)
        XCTAssertTrue(archiveResult.success)
        XCTAssertNotNil(archiveResult.archivedNote)
        XCTAssertTrue(archiveResult.archivedNote?.isArchived ?? false)
        XCTAssertNotNil(archiveResult.archiveTimestamp)
    }
    
    func testArchiveNoteAsyncWithTimeout() async throws {
        // Test async note archiving with timeout
        let note = await noteManager.createNoteAsync(
            title: "Note to Archive Timeout",
            content: "Content to Archive Timeout"
        )
        
        let archiveResult = await noteManager.archiveNoteAsync(id: note.id, timeout: 1.0)
        XCTAssertTrue(archiveResult.success)
        XCTAssertNotNil(archiveResult.archivedNote)
    }
    
    func testUnarchiveNoteAsync() async throws {
        // Test async note unarchiving
        let note = await noteManager.createNoteAsync(
            title: "Note to Unarchive",
            content: "Content to Unarchive"
        )
        
        // First archive the note
        _ = await noteManager.archiveNoteAsync(id: note.id)
        
        // Then unarchive it
        let unarchiveResult = await noteManager.unarchiveNoteAsync(id: note.id)
        XCTAssertTrue(unarchiveResult.success)
        XCTAssertNotNil(unarchiveResult.unarchivedNote)
        XCTAssertFalse(unarchiveResult.unarchivedNote?.isArchived ?? true)
    }
    
    // MARK: - Async Bulk Operations Tests
    
    func testArchiveMultipleNotesAsync() async throws {
        // Test async archiving of multiple notes
        let note1 = await noteManager.createNoteAsync(title: "Bulk Note 1", content: "Content 1")
        let note2 = await noteManager.createNoteAsync(title: "Bulk Note 2", content: "Content 2")
        
        let bulkResult = await noteManager.archiveMultipleNotesAsync(ids: [note1.id, note2.id])
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.archivedNoteIds)
        // Note: archivedNoteIds is non-optional [String], remove optional chaining
        XCTAssertEqual(bulkResult.archivedNoteIds.count, 2)
        XCTAssertTrue(bulkResult.archivedNoteIds.contains(note1.id))
        XCTAssertTrue(bulkResult.archivedNoteIds.contains(note2.id))
    }
    
    func testArchiveMultipleNotesAsyncWithTimeout() async throws {
        // Test async archiving of multiple notes with timeout
        let note1 = await noteManager.createNoteAsync(title: "Bulk Timeout Note 1", content: "Content 1")
        let note2 = await noteManager.createNoteAsync(title: "Bulk Timeout Note 2", content: "Content 2")
        
        let bulkResult = await noteManager.archiveMultipleNotesAsync(ids: [note1.id, note2.id], timeout: 3.0)
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.archivedNoteIds)
    }
    
    func testDeleteMultipleNotesAsync() async throws {
        // Test async deletion of multiple notes
        let note1 = await noteManager.createNoteAsync(title: "Bulk Delete Note 1", content: "Content 1")
        let note2 = await noteManager.createNoteAsync(title: "Bulk Delete Note 2", content: "Content 2")
        
        let bulkResult = await noteManager.deleteMultipleNotesAsync(ids: [note1.id, note2.id])
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.deletedNoteIds)
        // Note: deletedNoteIds is non-optional [String], remove optional chaining
        XCTAssertEqual(bulkResult.deletedNoteIds.count, 2)
    }
    
    func testDeleteMultipleNotesAsyncWithTimeout() async throws {
        // Test async deletion of multiple notes with timeout
        let note1 = await noteManager.createNoteAsync(title: "Bulk Delete Timeout Note 1", content: "Content 1")
        let note2 = await noteManager.createNoteAsync(title: "Bulk Delete Timeout Note 2", content: "Content 2")
        
        let bulkResult = await noteManager.deleteMultipleNotesAsync(ids: [note1.id, note2.id], timeout: 2.5)
        XCTAssertTrue(bulkResult.success)
        XCTAssertNotNil(bulkResult.deletedNoteIds)
    }
    
    // MARK: - Async Note Statistics Tests
    
    func testGetNoteStatisticsAsync() async throws {
        // Test async retrieval of note statistics
        let statistics = await noteManager.getNoteStatisticsAsync()
        XCTAssertNotNil(statistics)
        XCTAssertNotNil(statistics.totalNotes)
        XCTAssertNotNil(statistics.archivedNotes)
        XCTAssertNotNil(statistics.activeNotes)
        XCTAssertNotNil(statistics.statisticsTimestamp)
    }
    
    func testGetNoteStatisticsAsyncWithTimeout() async throws {
        // Test async retrieval of note statistics with timeout
        let statistics = await noteManager.getNoteStatisticsAsync(timeout: 1.5)
        XCTAssertNotNil(statistics)
        XCTAssertNotNil(statistics.totalNotes)
    }
    
    // MARK: - Async Note Export/Import Tests
    
    func testExportNotesAsync() async throws {
        // Test async note export
        let exportResult = await noteManager.exportNotesAsync()
        XCTAssertTrue(exportResult.success)
        XCTAssertNotNil(exportResult.exportedData)
        XCTAssertNotNil(exportResult.exportTimestamp)
        XCTAssertNotNil(exportResult.exportFormat)
    }
    
    func testExportNotesAsyncWithTimeout() async throws {
        // Test async note export with timeout
        let exportResult = await noteManager.exportNotesAsync(timeout: 2.0)
        XCTAssertTrue(exportResult.success)
        XCTAssertNotNil(exportResult.exportedData)
    }
    
    func testImportNotesAsync() async throws {
        // Test async note import
        let sampleData = Data("sample note data".utf8)
        let importResult = await noteManager.importNotesAsync(data: sampleData)
        XCTAssertTrue(importResult.success)
        XCTAssertNotNil(importResult.importedNoteCount)
        XCTAssertNotNil(importResult.importTimestamp)
    }
    
    func testImportNotesAsyncWithTimeout() async throws {
        // Test async note import with timeout
        let sampleData = Data("sample note data timeout".utf8)
        let importResult = await noteManager.importNotesAsync(data: sampleData, timeout: 2.5)
        XCTAssertTrue(importResult.success)
        XCTAssertNotNil(importResult.importedNoteCount)
    }
    
    // MARK: - Async Note Health Check Tests
    
    func testPerformNoteHealthCheckAsync() async throws {
        // Test async note health check
        let healthCheck = await noteManager.performNoteHealthCheckAsync()
        XCTAssertNotNil(healthCheck)
        XCTAssertNotNil(healthCheck.overallHealth)
        XCTAssertNotNil(healthCheck.noteHealth)
        XCTAssertNotNil(healthCheck.systemHealth)
        XCTAssertNotNil(healthCheck.checkTimestamp)
    }
    
    func testPerformNoteHealthCheckAsyncWithTimeout() async throws {
        // Test async note health check with timeout
        let healthCheck = await noteManager.performNoteHealthCheckAsync(timeout: 3.0)
        XCTAssertNotNil(healthCheck)
        XCTAssertNotNil(healthCheck.overallHealth)
    }
}
