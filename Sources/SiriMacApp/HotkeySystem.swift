import Foundation
import SwiftUI

// MARK: - Hotkey System

@MainActor
public class HotkeySystem: ObservableObject {
    
    // MARK: - Properties
    
    @Published var isEnabled: Bool = true
    @Published var isListening: Bool = false
    
    var animationSystem: AnimationSystem?
    
    // MARK: - Initialization
    
    init() {
        // Initialize with default state
    }
    
    // MARK: - Hotkey Control Methods
    
    /// Triggers menu toggle via hotkey
    func triggerMenuToggle() async {
        guard isEnabled else { return }
        
        // Toggle between visible and hidden states
        if animationSystem?.currentMenuState == .visible {
            await animationSystem?.transitionToState(.hidden)
        } else {
            await animationSystem?.transitionToState(.visible)
        }
    }
    
    /// Triggers menu show via hotkey
    func triggerMenuShow() async {
        guard isEnabled else { return }
        
        await animationSystem?.transitionToState(.visible)
    }
    
    /// Triggers menu hide via hotkey
    func triggerMenuHide() async {
        guard isEnabled else { return }
        
        await animationSystem?.transitionToState(.hidden)
    }
    
    /// Triggers loading state via hotkey
    func triggerLoadingState() async {
        guard isEnabled else { return }
        
        await animationSystem?.transitionToState(.loading)
    }
    
    /// Triggers hotkey feedback animation
    func triggerHotkeyFeedback() async {
        guard isEnabled else { return }
        
        await animationSystem?.startHotkeyFeedbackAnimation()
    }
    
    // MARK: - State Management
    
    /// Gets the current menu state
    func getCurrentMenuState() -> AnimationSystem.MenuState? {
        return animationSystem?.currentMenuState
    }
    
    /// Checks if menu is visible
    func isMenuVisible() -> Bool {
        return animationSystem?.currentMenuState == .visible
    }
    
    /// Checks if menu is hidden
    func isMenuHidden() -> Bool {
        return animationSystem?.currentMenuState == .hidden
    }
    
    /// Checks if menu is loading
    func isMenuLoading() -> Bool {
        return animationSystem?.currentMenuState == .loading
    }
    
    // MARK: - Integration
    
    /// Sets the animation system for this hotkey system
    func setAnimationSystem(_ system: AnimationSystem) {
        self.animationSystem = system
    }
    
    /// Removes the animation system
    func removeAnimationSystem() {
        self.animationSystem = nil
    }
    
    // MARK: - Hotkey Listening
    
    /// Starts listening for hotkeys
    func startListening() {
        isListening = true
    }
    
    /// Stops listening for hotkeys
    func stopListening() {
        isListening = false
    }
} 