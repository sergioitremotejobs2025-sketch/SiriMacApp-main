import Foundation
import SwiftUI

@MainActor
public final class TDDModule: ObservableObject, TDDModuleInterface {
    @Published public private(set) var status: TDDModuleStatus = .initializing
    private var configuration: TDDModuleConfiguration
    private let checklistManager: TDDChecklistManagerProtocol

    public init(configuration: TDDModuleConfiguration = TDDModuleConfiguration(),
                checklistManager: TDDChecklistManagerProtocol) {
        self.configuration = configuration
        self.checklistManager = checklistManager
        Task { await initialize() }
    }

    public func initialize() async { status = .initialized }
    public func start() async throws { status = .running }
    public func stop() async { status = .stopped }

    public func getProgress() async -> TDDProgress {
        let items = await checklistManager.loadItems()
        let completed = items.filter { $0.isDone }.count
        return TDDProgress(total: items.count, completed: completed)
    }

    public func addItem(title: String) async {
        let trimmed = title.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.isEmpty == false else { return }
        var items = await checklistManager.loadItems()
        items.append(TDDChecklistItem(title: trimmed))
        await checklistManager.saveItems(items)
        _ = await getProgress()
    }

    public func toggleItem(id: String) async {
        _ = await checklistManager.toggle(itemId: id)
        _ = await getProgress()
    }
}

@MainActor
public protocol TDDChecklistManagerProtocol {
    func loadItems() async -> [TDDChecklistItem]
    func saveItems(_ items: [TDDChecklistItem]) async
    func toggle(itemId: String) async -> [TDDChecklistItem]
}


