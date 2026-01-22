import Foundation

// MARK: - Project 2 Notification Bridge (Sendable-safe)

public struct FeatureEvent: Sendable {
    public let name: String
    public let userInfoJSON: String?

    public init(name: String, userInfoJSON: String? = nil) {
        self.name = name
        self.userInfoJSON = userInfoJSON
    }
}

public struct ObservationToken: Sendable, Hashable {
    public let id: UUID
    public init(id: UUID = UUID()) { self.id = id }
}

public protocol NotificationBridge: Sendable {
    @MainActor func post(event: FeatureEvent)
    nonisolated func observe(_ handler: @escaping @Sendable (FeatureEvent) -> Void) async -> ObservationToken
    nonisolated func removeObserver(_ token: ObservationToken) async
}

// Internal actor holding handlers to ensure thread-safety
actor NotificationBridgeCenter {
    private var handlers: [ObservationToken: @Sendable (FeatureEvent) -> Void] = [:]

    func add(handler: @escaping @Sendable (FeatureEvent) -> Void) -> ObservationToken {
        let token = ObservationToken()
        handlers[token] = handler
        return token
    }

    func remove(token: ObservationToken) {
        handlers.removeValue(forKey: token)
    }

    func dispatch(_ event: FeatureEvent) {
        // Snapshot to avoid mutation during iteration
        let current = handlers.values
        for h in current {
            Task { await MainActor.run { h(event) } }
        }
    }
}

public final class DefaultNotificationBridge: NotificationBridge {
    private let center = NotificationBridgeCenter()

    public init() {}

    // Ensure posting occurs on main actor (UI-safe delivery). Handlers themselves are @Sendable.
    @MainActor
    public func post(event: FeatureEvent) {
        Task { await center.dispatch(event) }
    }

    public nonisolated func observe(_ handler: @escaping @Sendable (FeatureEvent) -> Void) async -> ObservationToken {
        await center.add(handler: handler)
    }

    public nonisolated func removeObserver(_ token: ObservationToken) async {
        await center.remove(token: token)
    }
}


