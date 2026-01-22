// Project 3 Task 3.0.4: Animation System Theming and Customization
// This file implements the animation theme manager for registration, selection, and persistence.

import Foundation
import SwiftUI

// MARK: - Animation Theme Manager

/// Manages animation themes and styling
@MainActor
public class AnimationThemeManager: AnimationThemeManagerProtocol, ObservableObject {

    // MARK: - Properties

    @Published public private(set) var isInitialized: Bool = false
    @Published public private(set) var currentTheme: AnimationTheme
    public var selectedTheme: AnimationTheme {
        get { currentTheme }
        set { Task { await setTheme(newValue) } }
    }
    
    public var availableThemes: [AnimationTheme] = []

    // MARK: - Initialization

    public init() {
        // Set default theme
        self.currentTheme = AnimationTheme(
            id: "gentle",
            name: "Gentle",
            description: "Smooth, subtle animations with gentle transitions",
            primaryColor: "#007AFF",
            secondaryColor: "#5856D6",
            backgroundColor: "#FFFFFF",
            textColor: "#000000",
            accentColor: "#FF9500",
            isDarkMode: false,
            animationSpeed: 0.8,
            accessibilityAware: true,
            highContrast: false,
            reducedMotion: false,
            minimal: false
        )
        
        // Initialize the manager
        Task {
            try? await initialize()
        }
    }

    // MARK: - Initialization

    public func initialize() async throws {
        // Set up available themes
        await setupAvailableThemes()
        isInitialized = true
    }
    
    public func shutdown() async {
        // Clean up resources
        isInitialized = false
        availableThemes.removeAll()
    }

    // MARK: - Theme Management

    public func getCurrentTheme() async -> AnimationTheme {
        return currentTheme
    }

    public func setTheme(_ theme: AnimationTheme) async {
        guard isInitialized else { return }

        // Validate theme exists
        guard availableThemes.contains(where: { $0.id == theme.id }) else {
            // Theme not found, create it
            availableThemes.append(theme)
            return
        }

        // Set the new theme
        currentTheme = theme
        
        // In a real implementation, you might want to persist this setting
        // or notify other components about the theme change
    }
    
    public func selectTheme(_ theme: AnimationTheme) async {
        await setTheme(theme)
    }

    public func getAvailableThemes() async -> [AnimationTheme] {
        return availableThemes
    }

    // MARK: - Private Methods

    private func setupAvailableThemes() async {
        availableThemes = [
            AnimationTheme(
                id: "gentle",
                name: "Gentle",
                description: "Smooth, subtle animations with gentle transitions",
                primaryColor: "#007AFF",
                secondaryColor: "#5856D6",
                backgroundColor: "#FFFFFF",
                textColor: "#000000",
                accentColor: "#FF9500",
                isDarkMode: false,
                animationSpeed: 0.8,
                accessibilityAware: true,
                highContrast: false,
                reducedMotion: false,
                minimal: false,
                curve: .easeInOut,
                duration: 0.3
            ),
            AnimationTheme(
                id: "expressive",
                name: "Expressive",
                description: "Dynamic, engaging animations with bold transitions",
                primaryColor: "#FF3B30",
                secondaryColor: "#FF9500",
                backgroundColor: "#000000",
                textColor: "#FFFFFF",
                accentColor: "#FF2D92",
                isDarkMode: true,
                animationSpeed: 1.2,
                accessibilityAware: true,
                highContrast: true,
                reducedMotion: false,
                minimal: false,
                curve: .spring,
                duration: 0.5
            ),
            AnimationTheme(
                id: "minimal",
                name: "Minimal",
                description: "Clean, simple animations with minimal transitions",
                primaryColor: "#8E8E93",
                secondaryColor: "#C7C7CC",
                backgroundColor: "#F2F2F7",
                textColor: "#1C1C1E",
                accentColor: "#007AFF",
                isDarkMode: false,
                animationSpeed: 0.6,
                accessibilityAware: true,
                highContrast: false,
                reducedMotion: true,
                minimal: true,
                curve: .linear,
                duration: 0.2
            )
        ]
    }

    // MARK: - Helper Methods

    /// Adds a custom theme
    public func addCustomTheme(_ theme: AnimationTheme) {
        availableThemes.append(theme)
    }

    /// Removes a theme
    public func removeTheme(_ themeId: String) {
        availableThemes.removeAll { $0.id == themeId }
        
        // If we're removing the current theme, switch to default
        if currentTheme.id == themeId {
            currentTheme = availableThemes.first ?? AnimationTheme(
                id: "gentle",
                name: "Gentle",
                description: "Smooth, subtle animations with gentle transitions",
                primaryColor: "#007AFF",
                secondaryColor: "#5856D6",
                backgroundColor: "#FFFFFF",
                textColor: "#000000",
                accentColor: "#FF9500",
                isDarkMode: false,
                animationSpeed: 0.8,
                accessibilityAware: true,
                highContrast: false,
                reducedMotion: false,
                minimal: false,
                curve: .easeInOut,
                duration: 0.3
            )
        }
    }

    /// Gets theme by ID
    public func getThemeById(_ id: String) -> AnimationTheme? {
        return availableThemes.first { $0.id == id }
    }
} 