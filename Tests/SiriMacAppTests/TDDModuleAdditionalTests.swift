import XCTest
@testable import SiriMacApp

@MainActor
final class TDDModuleAdditionalTests: XCTestCase {
    final class InMemoryChecklistManager: TDDChecklistManagerProtocol {
        private var items: [TDDChecklistItem]
        init(items: [TDDChecklistItem]) { self.items = items }
        func loadItems() async -> [TDDChecklistItem] { items }
        func saveItems(_ items: [TDDChecklistItem]) async { self.items = items }
        func toggle(itemId: String) async -> [TDDChecklistItem] {
            if let idx = items.firstIndex(where: { $0.id == itemId }) {
                items[idx].isDone.toggle()
            }
            return items
        }
    }

    func testAddIgnoresEmptyOrWhitespaceOnlyTitle() async {
        let manager = InMemoryChecklistManager(items: [])
        let module = TDDModule(checklistManager: manager)

        let initial = await module.getProgress()
        await module.addItem(title: "")
        await module.addItem(title: "   \t  ")
        let after = await module.getProgress()

        XCTAssertEqual(after.total, initial.total, "Empty or whitespace-only titles should be ignored")
    }

    func testAddTrimsWhitespaceThenAdds() async {
        let manager = InMemoryChecklistManager(items: [])
        let module = TDDModule(checklistManager: manager)

        let initial = await module.getProgress()
        await module.addItem(title: "   New Task  ")
        let after = await module.getProgress()

        XCTAssertEqual(after.total, initial.total + 1)
    }

    func testToggleUnknownIdDoesNotChangeCompletedCount() async {
        let knownId = "known"
        let manager = InMemoryChecklistManager(items: [
            TDDChecklistItem(id: knownId, title: "Known", isDone: false)
        ])
        let module = TDDModule(checklistManager: manager)

        let before = await module.getProgress()
        await module.toggleItem(id: "unknown-id")
        let after = await module.getProgress()

        XCTAssertEqual(after.completed, before.completed)
        XCTAssertEqual(after.total, before.total)
    }
}


