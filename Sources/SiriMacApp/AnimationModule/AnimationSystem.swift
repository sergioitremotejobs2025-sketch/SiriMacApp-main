import Foundation
import SwiftUI

// MARK: - Animation System

/// Core animation system that manages all animation operations
@MainActor
public class AnimationSystem: ObservableObject {
    
    // MARK: - Menu State Types
    
    public enum MenuState: String, CaseIterable {
        case visible
        case hidden
        case loading
        case transitioning
    }
    
    // MARK: - Properties
    
    @Published public private(set) var isRunning = false
    @Published public private(set) var isInitialized = false
    @Published public private(set) var isPaused = false
    @Published public private(set) var currentAnimation: AnimationSystem.AnimationType?
    @Published public private(set) var animationQueue: [AnimationSystem.AnimationType] = []
    @Published public private(set) var currentMenuState: MenuState = .hidden
    
    // MARK: - Accessibility Properties
    
    @Published public var enableAnimations: Bool = true
    @Published public var animationSpeed: Double = 1.0
    @Published public var supportsPauseResume: Bool = true
    @Published public var supportsSkip: Bool = true
    @Published public var hasAlternativeFeedback: Bool = true
    
    private let voiceOverManager: VoiceOverManager
    private let performanceMonitor: AnimationPerformanceMonitor
    private var animationTask: Task<Void, Never>?
    
    // MARK: - Initialization
    
    public init(voiceOverManager: VoiceOverManager) {
        self.voiceOverManager = voiceOverManager
        self.performanceMonitor = AnimationPerformanceMonitor(voiceOverManager: voiceOverManager)
    }
    
    // MARK: - System Status
    
    /// Checks if the animation system is properly configured
    public func hasDelegate() -> Bool {
        return isRunning && isInitialized
    }
    
    /// Gets animation duration for a specific type
    public func getAnimationDuration(for type: AnimationType) -> TimeInterval {
        // Default durations for accessibility compliance
        switch type {
        case .fade: return 0.3
        case .slide: return 0.4
        case .scale: return 0.25
        case .rotate: return 0.5
        case .bounce: return 0.6
        case .shake: return 0.2
        
        // Menu animations - kept short for good UX
        case .menuAppearance: return 0.2
        case .menuDisappearance: return 0.15
        case .menuItemHover: return 0.1
        case .menuItemUnhover: return 0.1
        
        // System animations
        case .hotkeyFeedback: return 0.1
        case .stateTransition: return 0.3
        }
    }
    
    /// Gets accessibility compliance score
    public func getAccessibilityComplianceScore() -> Double {
        var score = 0.0
        
        // Check if animations are enabled
        if enableAnimations { score += 25.0 }
        
        // Check animation speed compliance
        if animationSpeed <= 1.0 { score += 25.0 }
        
        // Check if pause/resume is supported
        if supportsPauseResume { score += 25.0 }
        
        // Check if alternative feedback is available
        if hasAlternativeFeedback { score += 25.0 }
        
        return score
    }
    
    /// Starts menu appearance animation
    public func startMenuAppearanceAnimation() async {
        guard enableAnimations else { return }
        
        currentAnimation = .menuAppearance
        let duration = getAnimationDuration(for: .menuAppearance)
        
        // Simulate menu appearance animation
        try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
        
        currentAnimation = nil
    }
    
    /// Starts menu disappearance animation
    public func startMenuDisappearanceAnimation() async {
        guard enableAnimations else { return }
        
        currentAnimation = .menuDisappearance
        let duration = getAnimationDuration(for: .menuDisappearance)
        
        // Simulate menu disappearance animation
        try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
        
        currentAnimation = nil
    }
    
    /// Starts menu item hover animation
    public func startMenuItemHoverAnimation() async {
        guard enableAnimations else { return }
        
        currentAnimation = .menuItemHover
        let duration = getAnimationDuration(for: .menuItemHover)
        
        // Simulate menu item hover animation
        try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
        
        currentAnimation = nil
    }
    
    /// Starts menu item unhover animation
    public func startMenuItemUnhoverAnimation() async {
        guard enableAnimations else { return }
        
        currentAnimation = .menuItemUnhover
        let duration = getAnimationDuration(for: .menuItemUnhover)
        
        // Simulate menu item unhover animation
        try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
        
        currentAnimation = nil
    }
    
    // MARK: - Public Methods
    
    /// Starts the animation system
    public func start() async {
        guard !isRunning else { return }
        
        // Ensure initialized first
        if !isInitialized { isInitialized = true }
        isRunning = true
        isPaused = false
        
        // Start performance monitoring
        performanceMonitor.startMonitoring()
        
        // Announce to VoiceOver
        if voiceOverManager.isVoiceOverEnabled {
            voiceOverManager.announce("Animation system started")
        }
    }
    
    /// Stops the animation system
    public func stop() async {
        guard isRunning else { return }
        
        isRunning = false
        isPaused = false
        
        // Cancel any running animations
        animationTask?.cancel()
        animationTask = nil
        
        // Stop performance monitoring
        performanceMonitor.stopMonitoring()
        
        // Announce to VoiceOver
        if voiceOverManager.isVoiceOverEnabled {
            voiceOverManager.announce("Animation system stopped")
        }
    }
    
    /// Initializes the animation system without starting it
    public func initialize() async {
        guard !isInitialized else { return }
        isInitialized = true
        isPaused = false
    }
    
    /// Pauses the animation system (idempotent)
    public func pause() async {
        guard isRunning else { return }
        guard !isPaused else { return }
        isPaused = true
        // Do not cancel tasks here; higher-level code can decide
    }
    
    /// Resumes the animation system (idempotent)
    public func resume() async {
        guard isRunning else { return }
        guard isPaused else { return }
        isPaused = false
    }
    
    /// Shuts down the animation system and clears initialization
    public func shutdown() async {
        // Stop if running
        if isRunning { await stop() }
        await cleanup()
        isInitialized = false
        isPaused = false
    }
    
    /// Runs an animation
    public func runAnimation(_ type: AnimationType) async throws {
        guard isRunning else {
            throw AnimationError.initializationFailed("Animation system is not running")
        }
        
        currentAnimation = type
        animationQueue.append(type)
        
        // Announce to VoiceOver
        if voiceOverManager.isVoiceOverEnabled {
            voiceOverManager.announce("Starting \(type.description) animation")
        }
        
        // Run the animation (weak capture self to avoid retain cycles)
        animationTask = Task { [weak self] in
            guard let self = self else { return }
            await self.runAnimationInternal(type)
        }
        
        // Wait for the animation to complete
        if let task = animationTask {
            _ = await task.value
        }
    }
    
    /// Gets current performance metrics
    public func getCurrentMetrics() async -> AnimationPerformanceMetrics? {
        return performanceMonitor.getCurrentMetrics()
    }
    
    /// Gets performance report
    public func getPerformanceReport() async -> DetailedAnimationPerformanceReport {
        return performanceMonitor.generatePerformanceReport()
    }
    
    /// Transitions the menu to a new state
    public func transitionToState(_ state: MenuState) async {
        currentMenuState = state
        
        // Announce to VoiceOver
        if voiceOverManager.isVoiceOverEnabled {
            voiceOverManager.announce("Menu state changed to \(state.rawValue)")
        }
    }
    
    /// Starts hotkey feedback animation
    public func startHotkeyFeedbackAnimation() async {
        // Simulate hotkey feedback animation
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        
        // Announce to VoiceOver
        if voiceOverManager.isVoiceOverEnabled {
            voiceOverManager.announce("Hotkey activated")
        }
    }
    
    // MARK: - Private Methods
    
    private func runAnimationInternal(_ type: AnimationType) async {
        // Record animation start
        performanceMonitor.recordAnimationStart(type)
        
        // Simulate animation execution
        try? await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
        
        // Record animation end
        performanceMonitor.recordAnimationEnd(type)
        
        // Announce completion to VoiceOver
        if voiceOverManager.isVoiceOverEnabled {
            voiceOverManager.announce("\(type.description) animation completed")
        }
        
        // Remove from queue
        if let index = animationQueue.firstIndex(of: type) {
            animationQueue.remove(at: index)
        }
        
        currentAnimation = nil
    }

    // MARK: - Cleanup
    /// Cleans up animation resources and resets state. Safe to call multiple times.
    public func cleanup() async {
        // Cancel any running animation task
        animationTask?.cancel()
        animationTask = nil

        // Clear queue and current animation
        animationQueue.removeAll()
        currentAnimation = nil

        // Stop monitoring if active
        performanceMonitor.stopMonitoring()

        // Update flags
        isRunning = false
        isPaused = false
        // Reset menu state to hidden
        currentMenuState = .hidden
    }

    /// Disposes of all resources; safe to call multiple times.
    /// After dispose, the instance is expected to be inert.
    public func dispose() async {
        // Stop system if needed, then cleanup
        if isRunning { await stop() }
        await cleanup()
        // Additional disposal invariants can be extended here as needed
    }
}

// MARK: - Animation Types

extension AnimationSystem {
    public enum AnimationType: String, CaseIterable, Codable, Sendable {
        case fade = "fade"
        case slide = "slide"
        case scale = "scale"
        case rotate = "rotate"
        case bounce = "bounce"
        case shake = "shake"
        
        // Menu-related animations
        case menuAppearance = "menuAppearance"
        case menuDisappearance = "menuDisappearance"
        case menuItemHover = "menuItemHover"
        case menuItemUnhover = "menuItemUnhover"
        
        // System animations
        case hotkeyFeedback = "hotkeyFeedback"
        case stateTransition = "stateTransition"
        
        public var description: String {
            switch self {
            case .fade: return "Fade"
            case .slide: return "Slide"
            case .scale: return "Scale"
            case .rotate: return "Rotate"
            case .bounce: return "Bounce"
            case .shake: return "Shake"
            case .menuAppearance: return "Menu Appearance"
            case .menuDisappearance: return "Menu Disappearance"
            case .menuItemHover: return "Menu Item Hover"
            case .menuItemUnhover: return "Menu Item Unhover"
            case .hotkeyFeedback: return "Hotkey Feedback"
            case .stateTransition: return "State Transition"
            }
        }
    }
} 