import Foundation

public actor FeatureActivationActor {
    public init() {}

    public func activate(event: FeatureEvent) async {
        await MainActor.run {
            AppActivator.shared.bringToFront()
            WindowRouter.shared.show(for: event.name)
        }
    }
}


