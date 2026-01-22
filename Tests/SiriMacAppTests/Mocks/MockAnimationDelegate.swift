import Foundation
@testable import SiriMacApp

/// Mock implementation of AnimationDelegate for testing purposes
/// Note: AnimationDelegate protocol no longer exists - AnimationSystem doesn't use delegate pattern
/// This class is kept for backward compatibility but not actually used
@MainActor
class MockAnimationDelegate {
    
    // MARK: - Test Callbacks
    
    /// Callback that gets invoked when an animation starts
    var onAnimationStarted: ((AnimationSystem.AnimationType) -> Void)?
    
    /// Callback that gets invoked when an animation completes
    var onAnimationCompleted: ((AnimationSystem.AnimationType) -> Void)?
    
    /// Callback that gets invoked when an animation fails
    var onAnimationFailed: ((AnimationSystem.AnimationType, Error) -> Void)?
    
    /// Callback that gets invoked when an animation is cancelled
    var onAnimationCancelled: ((AnimationSystem.AnimationType) -> Void)?
    
    /// Callback that gets invoked when animation state changes
    var onAnimationStateChanged: ((Bool, AnimationSystem.AnimationType?, Double) -> Void)?
    
    // MARK: - Call Tracking
    
    /// Tracks all animations that started
    private(set) var startedAnimations: [AnimationSystem.AnimationType] = []
    
    /// Tracks all animations that completed
    private(set) var completedAnimations: [AnimationSystem.AnimationType] = []
    
    /// Tracks all animations that failed
    private(set) var failedAnimations: [(AnimationSystem.AnimationType, Error)] = []
    
    /// Tracks all animations that were cancelled
    private(set) var cancelledAnimations: [AnimationSystem.AnimationType] = []
    
    /// Tracks all animation state changes
    private(set) var stateChanges: [(Bool, AnimationSystem.AnimationType?, Double)] = []
    
    // MARK: - Initialization
    
    init() {}
    
    // MARK: - AnimationDelegate Protocol Implementation
    
    func animationDidStart(_ type: AnimationSystem.AnimationType) {
        startedAnimations.append(type)
        onAnimationStarted?(type)
    }
    
    func animationDidComplete(_ type: AnimationSystem.AnimationType) {
        completedAnimations.append(type)
        onAnimationCompleted?(type)
    }
    
    func animationDidFail(_ type: AnimationSystem.AnimationType, error: Error) {
        failedAnimations.append((type, error))
        onAnimationFailed?(type, error)
    }
    
    func animationDidCancel(_ type: AnimationSystem.AnimationType) {
        cancelledAnimations.append(type)
        onAnimationCancelled?(type)
    }
    
    func animationStateDidChange(isAnimating: Bool, currentAnimation: AnimationSystem.AnimationType?, progress: Double) {
        stateChanges.append((isAnimating, currentAnimation, progress))
        onAnimationStateChanged?(isAnimating, currentAnimation, progress)
    }
    
    // MARK: - Test Utilities
    
    /// Resets all tracked data and callbacks
    func reset() {
        startedAnimations.removeAll()
        completedAnimations.removeAll()
        failedAnimations.removeAll()
        cancelledAnimations.removeAll()
        stateChanges.removeAll()
        onAnimationStarted = nil
        onAnimationCompleted = nil
        onAnimationFailed = nil
        onAnimationCancelled = nil
        onAnimationStateChanged = nil
    }
    
    /// Returns true if the specified animation type was started
    func didStart(_ type: AnimationSystem.AnimationType) -> Bool {
        return startedAnimations.contains(type)
    }
    
    /// Returns true if the specified animation type was completed
    func didComplete(_ type: AnimationSystem.AnimationType) -> Bool {
        return completedAnimations.contains(type)
    }
    
    /// Returns true if the specified animation type failed
    func didFail(_ type: AnimationSystem.AnimationType) -> Bool {
        return failedAnimations.contains { $0.0 == type }
    }
    
    /// Returns true if the specified animation type was cancelled
    func didCancel(_ type: AnimationSystem.AnimationType) -> Bool {
        return cancelledAnimations.contains(type)
    }
    
    /// Returns the number of times an animation type was started
    func startCount(for type: AnimationSystem.AnimationType) -> Int {
        return startedAnimations.filter { $0 == type }.count
    }
    
    /// Returns the number of times an animation type was completed
    func completionCount(for type: AnimationSystem.AnimationType) -> Int {
        return completedAnimations.filter { $0 == type }.count
    }
    
    /// Returns the number of times an animation type was cancelled
    func cancellationCount(for type: AnimationSystem.AnimationType) -> Int {
        return cancelledAnimations.filter { $0 == type }.count
    }
    
    /// Returns the error for the first failure of the specified animation type
    func firstError(for type: AnimationSystem.AnimationType) -> Error? {
        return failedAnimations.first { $0.0 == type }?.1
    }
    
    /// Returns the last animation state change
    func lastStateChange() -> (isAnimating: Bool, currentAnimation: AnimationSystem.AnimationType?, progress: Double)? {
        return stateChanges.last
    }
    
    /// Returns the number of state changes
    func stateChangeCount() -> Int {
        return stateChanges.count
    }
    
    /// Returns true if the animation state is currently animating
    func isCurrentlyAnimating() -> Bool {
        return stateChanges.last?.0 == true
    }
    
    /// Returns the current animation progress
    func currentProgress() -> Double {
        return stateChanges.last?.2 ?? 0.0
    }
    
    /// Returns the current animation type
    func currentAnimationType() -> AnimationSystem.AnimationType? {
        return stateChanges.last?.1
    }
}