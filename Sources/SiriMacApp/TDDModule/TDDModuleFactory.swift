import Foundation
import SwiftUI

@MainActor
public final class TDDModuleFactory: ObservableObject {
    public func createModule(configuration: TDDModuleConfiguration = TDDModuleConfiguration(),
                             useMock: Bool = true) async -> TDDModule {
        let manager: TDDChecklistManagerProtocol = useMock ? MockTDDChecklistManager() : RealTDDChecklistManager()
        return TDDModule(configuration: configuration, checklistManager: manager)
    }
}

@MainActor
final class MockTDDChecklistManager: TDDChecklistManagerProtocol {
    private var state: [TDDChecklistItem] = [
        TDDChecklistItem(title: "Write failing test"),
        TDDChecklistItem(title: "Make it pass", isDone: true),
        TDDChecklistItem(title: "Refactor")
    ]
    func loadItems() async -> [TDDChecklistItem] {
        return state
    }
    func saveItems(_ items: [TDDChecklistItem]) async { state = items }
    func toggle(itemId: String) async -> [TDDChecklistItem] {
        if let idx = state.firstIndex(where: { $0.id == itemId }) {
            state[idx].isDone.toggle()
        }
        return state
    }
}

@MainActor
final class RealTDDChecklistManager: TDDChecklistManagerProtocol {
    private let storageKey = "TDDChecklistItems"
    func loadItems() async -> [TDDChecklistItem] {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let items = try? JSONDecoder().decode([TDDChecklistItem].self, from: data) { return items }
        return []
    }
    func saveItems(_ items: [TDDChecklistItem]) async {
        if let data = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(data, forKey: storageKey)
        }
    }
    func toggle(itemId: String) async -> [TDDChecklistItem] {
        var items = await loadItems()
        if let idx = items.firstIndex(where: { $0.id == itemId }) {
            items[idx].isDone.toggle()
            await saveItems(items)
        }
        return items
    }
}


