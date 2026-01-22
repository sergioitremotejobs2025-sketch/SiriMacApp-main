import Foundation

@MainActor
public final class ViewDisposalBag {
    private var disposals: [() -> Void] = []
    private var isDisposed: Bool = false

    public init() {}

    public func add(_ action: @escaping () -> Void) {
        guard !isDisposed else { return }
        disposals.append(action)
    }

    public func disposeAll() async {
        guard !isDisposed else { return }
        isDisposed = true
        let actions = disposals
        disposals.removeAll()
        for action in actions { action() }
    }
}


