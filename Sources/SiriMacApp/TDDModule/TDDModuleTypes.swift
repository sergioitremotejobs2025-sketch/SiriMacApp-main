import Foundation

public struct TDDModuleConfiguration {
    public let enableTracking: Bool
    public init(enableTracking: Bool = true) { self.enableTracking = enableTracking }
}

public struct TDDChecklistItem: Identifiable, Codable, Sendable {
    public let id: String
    public var title: String
    public var isDone: Bool
    public init(id: String = UUID().uuidString, title: String, isDone: Bool = false) {
        self.id = id; self.title = title; self.isDone = isDone
    }
}


