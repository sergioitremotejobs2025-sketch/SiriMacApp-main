import Foundation
import SwiftUI

@MainActor
public protocol TDDModuleInterface: ObservableObject {
    var status: TDDModuleStatus { get }
    func initialize() async
    func start() async throws
    func stop() async
    func getProgress() async -> TDDProgress
    func addItem(title: String) async
    func toggleItem(id: String) async
}

public enum TDDModuleStatus: Equatable {
    case initializing
    case initialized
    case running
    case stopped
    case failed(Error)

    public static func == (lhs: TDDModuleStatus, rhs: TDDModuleStatus) -> Bool {
        switch (lhs, rhs) {
        case (.initializing, .initializing),
             (.initialized, .initialized),
             (.running, .running),
             (.stopped, .stopped):
            return true
        case (.failed, .failed):
            return true
        default:
            return false
        }
    }
}

public struct TDDProgress: Sendable {
    public let total: Int
    public let completed: Int
}


