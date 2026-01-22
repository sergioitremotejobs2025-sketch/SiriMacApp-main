import Foundation
import SwiftUI

// MARK: - Animation System Manager

/// Manages core animation system operations
@MainActor
public class AnimationSystemManager: AnimationSystemManagerProtocol, ObservableObject {

    // MARK: - Properties

    @Published public private(set) var isInitialized: Bool = false
    @Published public private(set) var isRunning: Bool = false
    
    private var currentAnimationState: AnimationState = .idle
    private var activeAnimations: Set<AnimationSystem.AnimationType> = []

    // MARK: - Initialization

    public init() {
        // Initialize the manager
        Task {
            await initialize()
        }
    }

    // MARK: - Initialization

    public func initialize() async {
        // Set up any necessary initialization
        isInitialized = true
    }
    
    public func shutdown() async {
        // Stop all animations
        await stopAllAnimations()
        isInitialized = false
        isRunning = false
    }

    // MARK: - Animation Control

    public func startAnimation(_ type: AnimationSystem.AnimationType) async throws {
        guard isInitialized else {
            throw AnimationSystemError.notInitialized
        }

        // Check if animation is already running
        if activeAnimations.contains(type) {
            throw AnimationSystemError.animationAlreadyRunning
        }

        // Start the animation
        activeAnimations.insert(type)
        currentAnimationState = .running
        isRunning = true
        
        // Simulate animation start
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        // Animation started successfully
    }

    public func stopAnimation(_ type: AnimationSystem.AnimationType) async {
        guard isInitialized else { return }

        // Stop the animation
        activeAnimations.remove(type)
        
        // Update state if no animations are running
        if activeAnimations.isEmpty {
            currentAnimationState = .idle
            isRunning = false
        }
    }

    public func pauseAnimation(_ type: AnimationSystem.AnimationType) async {
        guard isInitialized else { return }

        // Pause the animation
        currentAnimationState = .paused
    }

    public func resumeAnimation(_ type: AnimationSystem.AnimationType) async {
        guard isInitialized else { return }

        // Resume the animation
        currentAnimationState = .running
    }

    public func getCurrentAnimationState() async -> AnimationState {
        return currentAnimationState
    }

    // MARK: - Helper Methods

    /// Checks if a specific animation type is currently active
    public func isAnimationActive(_ type: AnimationSystem.AnimationType) -> Bool {
        return activeAnimations.contains(type)
    }

    /// Gets all currently active animations
    public func getActiveAnimations() -> [AnimationSystem.AnimationType] {
        return Array(activeAnimations)
    }

    /// Stops all animations
    public func stopAllAnimations() async {
        activeAnimations.removeAll()
        currentAnimationState = .idle
    }
}

// MARK: - Animation System Error

public enum AnimationSystemError: LocalizedError, Sendable {
    case notInitialized
    case animationAlreadyRunning
    case animationNotFound
    case invalidAnimationType
    
    public var errorDescription: String? {
        switch self {
        case .notInitialized:
            return "Animation system manager is not initialized"
        case .animationAlreadyRunning:
            return "Animation is already running"
        case .animationNotFound:
            return "Animation not found"
        case .invalidAnimationType:
            return "Invalid animation type"
        }
    }
}
