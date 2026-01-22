import Foundation
@testable import SiriMacApp

@MainActor
final class DeterministicNotificationCenter: NotificationCenterProtocol {
    private struct QueuedNotification {
        let name: Notification.Name
        let object: Any?
        let userInfo: [AnyHashable: Any]?
    }
    
    private var observers: [(name: Notification.Name?, block: @Sendable (Notification) -> Void)] = []
    private var queue: [QueuedNotification] = []
    private var isDispatching = false
    
    func post(name: Notification.Name, object: Any?, userInfo: [AnyHashable: Any]?) {
        queue.append(QueuedNotification(name: name, object: object, userInfo: userInfo))
        dispatchQueue()
    }
    
    func addObserver(forName name: Notification.Name?, object: Any?, queue: OperationQueue?, using block: @escaping @Sendable (Notification) -> Void) -> Any {
        observers.append((name: name, block: block))
        return observers.count - 1
    }
    
    func removeObserver(_ observer: Any) {
        if let index = observer as? Int, index >= 0, index < observers.count {
            observers[index].block = { _ in }
        }
    }
    
    func removeObserver(_ observer: Any, name: Notification.Name?, object: Any?) {
        removeObserver(observer)
    }
    
    private func dispatchQueue() {
        guard !isDispatching else { return }
        isDispatching = true
        defer { isDispatching = false }
        while !queue.isEmpty {
            let item = queue.removeFirst()
            let notification = Notification(name: item.name, object: item.object, userInfo: item.userInfo)
            for obs in observers {
                if let filter = obs.name, filter != item.name { continue }
                obs.block(notification)
            }
        }
    }
}


