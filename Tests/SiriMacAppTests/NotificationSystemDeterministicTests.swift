import XCTest
import Foundation
import os.lock
@testable import SiriMacApp

@MainActor
final class NotificationSystemDeterministicTests: XCTestCase {

    func testPostFeatureActivation_AnnouncesExpectedNotification() async {
        let center = DeterministicNotificationCenter()
        let featureManager = MockFeatureManager()
        let system = NotificationSystem(notificationCenter: center, featureManager: featureManager)

        let observedCount = OSAllocatedUnfairLock(initialState: 0)
        let expected = Notification.Name.showProjectManagement
        _ = center.addObserver(forName: expected, object: nil, queue: .main) { _ in
            observedCount.withLock { $0 += 1 }
        }

        let ok = await system.postFeatureActivationNotification(for: .projectManagement)
        XCTAssertTrue(ok)
        XCTAssertEqual(observedCount.withLock { $0 }, 1)
    }

    func testInitializeAndHandleFeatureNotification() async {
        let center = DeterministicNotificationCenter()
        let featureManager = MockFeatureManager()
        let system = NotificationSystem(notificationCenter: center, featureManager: featureManager)

        await system.initialize()

        let userInfo = ["feature": AppFeature.projectManagement.rawValue]
        center.post(name: .showProjectManagement, object: nil, userInfo: userInfo)

        XCTAssertTrue(featureManager.didActivateFeature)
        XCTAssertEqual(featureManager.activatedFeature, .projectManagement)
    }

    func testConcurrentPosts_AreHandledDeterministically() async {
        let center = DeterministicNotificationCenter()
        let featureManager = MockFeatureManager()
        let system = NotificationSystem(notificationCenter: center, featureManager: featureManager)

        await system.initialize()

        let sequence: [AppFeature] = [.projectManagement, .textSummarization, .chatGPT]
        for feature in sequence {
            let ok = await system.postFeatureActivationNotification(for: feature)
            XCTAssertTrue(ok)
        }

        // Simulate delivery in order via deterministic center
        for feature in sequence {
            center.post(name: system.notificationName(for: feature), object: nil, userInfo: ["feature": feature.rawValue])
        }

        XCTAssertTrue(featureManager.didActivateFeature)
        XCTAssertEqual(featureManager.activatedFeatures, sequence)
    }
}

// MARK: - Minimal Mock Feature Manager

@MainActor
private final class MockFeatureManager: FeatureManagerProtocol {
    var didActivateFeature = false
    var activatedFeature: AppFeature?
    var activatedFeatures: [AppFeature] = []
    var shouldFail = false

    func activateFeature(_ feature: AppFeature) async -> Bool {
        if shouldFail { return false }
        didActivateFeature = true
        activatedFeature = feature
        activatedFeatures.append(feature)
        return true
    }

    func deactivateFeature(_ feature: AppFeature) async -> Bool { true }

    func setFeatureState(_ feature: AppFeature, state: FeatureState) async { }

    func clearErrors() async { }

    func isFeatureActive(_ feature: AppFeature) async -> Bool { activatedFeature == feature }

    func getActiveFeatures() async -> [AppFeature] { activatedFeature.map { [$0] } ?? [] }

    func featureExists(_ feature: AppFeature) async -> Bool { true }

    func validateFeature(_ feature: AppFeature) async -> Bool { true }

    func getFeatureState(_ feature: AppFeature) async -> FeatureState { .available }

    func getLastError() async -> Error? { nil }

    func getErrorCount() async -> Int { 0 }

    func activateFeature(_ feature: AppFeature, completion: @escaping @Sendable (Bool) -> Void) async { completion(await activateFeature(feature)) }
}


