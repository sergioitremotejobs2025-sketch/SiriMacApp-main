import XCTest
@testable import SiriMacApp

@MainActor
final class TDDModuleTests: XCTestCase {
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

    func testAddIncreasesTotalAndToggleTogglesCompletion() async {
        let knownId = "test-id-1"
        let manager = InMemoryChecklistManager(items: [
            TDDChecklistItem(id: knownId, title: "Known item", isDone: false)
        ])
        let module = TDDModule(checklistManager: manager)

        let initial = await module.getProgress()
        await module.addItem(title: "New work")
        let afterAdd = await module.getProgress()
        XCTAssertEqual(afterAdd.total, initial.total + 1)

        let beforeToggle = await module.getProgress()
        await module.toggleItem(id: knownId)
        let afterToggle = await module.getProgress()
        XCTAssertEqual(afterToggle.completed, beforeToggle.completed + 1)
    }
}


