import Foundation
import SwiftUI

// MARK: - Menu System

@MainActor
public class MenuSystem: ObservableObject {
    
    // MARK: - Properties
    
    @Published var isVisible: Bool = false
    @Published var isEnabled: Bool = true
    
    var animationSystem: AnimationSystem?
    
    // MARK: - Initialization
    
    init() {
        // Initialize with default state
    }
    
    // MARK: - Menu Control Methods
    
    /// Shows the menu with animation
    func showMenu() async {
        guard isEnabled else { return }
        
        await animationSystem?.transitionToState(.visible)
        isVisible = true
    }
    
    /// Hides the menu with animation
    func hideMenu() async {
        guard isEnabled else { return }
        
        await animationSystem?.transitionToState(.hidden)
        isVisible = false
    }
    
    /// Toggles the menu visibility
    func toggleMenu() async {
        if isVisible {
            await hideMenu()
        } else {
            await showMenu()
        }
    }
    
    /// Sets the loading state
    func setLoadingState() async {
        guard isEnabled else { return }
        
        await animationSystem?.transitionToState(.loading)
    }
    
    /// Clears the loading state
    func clearLoadingState() async {
        guard isEnabled else { return }
        
        await animationSystem?.transitionToState(.visible)
    }
    
    // MARK: - State Management
    
    /// Gets the current menu state
    func getCurrentState() -> AnimationSystem.MenuState? {
        return animationSystem?.currentMenuState
    }
    
    /// Checks if menu is in loading state
    func isLoading() -> Bool {
        return animationSystem?.currentMenuState == .loading
    }
    
    /// Checks if menu is visible
    func isMenuVisible() -> Bool {
        return animationSystem?.currentMenuState == .visible
    }
    
    /// Checks if menu is hidden
    func isMenuHidden() -> Bool {
        return animationSystem?.currentMenuState == .hidden
    }
    
    // MARK: - Integration
    
    /// Sets the animation system for this menu system
    func setAnimationSystem(_ system: AnimationSystem) {
        self.animationSystem = system
    }
    
    /// Removes the animation system
    func removeAnimationSystem() {
        self.animationSystem = nil
    }
} 