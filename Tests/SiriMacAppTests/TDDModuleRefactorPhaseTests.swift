import XCTest
@testable import SiriMacApp

@MainActor
final class TDDModuleRefactorPhaseTests: XCTestCase {

    func testLifecycleTransitions() async throws {
        let module = TDDModule(checklistManager: _InMemoryMgr(items: []))
        await Task.yield()
        XCTAssertEqual(module.status, .initialized)

        try await module.start()
        XCTAssertEqual(module.status, .running)

        await module.stop()
        XCTAssertEqual(module.status, .stopped)
    }

    func testFactoryReturnsMockWithSeedDataWhenUseMockTrue() async {
        let factory = TDDModuleFactory()
        let module = await factory.createModule(useMock: true)
        let progress = await module.getProgress()
        XCTAssertEqual(progress.total, 3)
        XCTAssertEqual(progress.completed, 1)
    }

    func testFactoryReturnsRealWithEmptyInitialDataWhenUseMockFalse() async {
        let factory = TDDModuleFactory()
        UserDefaults.standard.removeObject(forKey: "TDDChecklistItems")
        let module = await factory.createModule(useMock: false)
        let progress = await module.getProgress()
        XCTAssertEqual(progress.total, 0)
        XCTAssertEqual(progress.completed, 0)
    }
}

@MainActor
private final class _InMemoryMgr: TDDChecklistManagerProtocol {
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


