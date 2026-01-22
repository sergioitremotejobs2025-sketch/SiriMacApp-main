import SwiftUI
import AppKit

@MainActor
final class VisualFeedbackManager: ObservableObject {
    // MARK: - State Properties
    @Published var isProvidingFeedback = false
    @Published var currentFeedbackType: FeedbackType?
    @Published var pressedButtonIndex: Int? = nil
    @Published var focusedButtonIndex: Int? = nil
    @Published var selectedButtonIndex: Int? = nil
    @Published var errorState: Bool = false
    @Published var successState: Bool = false
    @Published var loadingState: Bool = false
    
    // Accessibility/Feedback Settings
    @Published var highContrast: Bool = false
    @Published var reducedMotion: Bool = false
    private var feedbackDuration: TimeInterval = 0.2
    private var feedbackTask: Task<Void, Never>? = nil
    
    enum FeedbackType {
        case hotkeyPressed
        case menuItemSelected
        case errorOccurred
        case success
        case loading
    }
    
    // MARK: - Visual Feedback Methods
    
    func provideHotkeyFeedback() async {
        await provideFeedback(.hotkeyPressed, duration: feedbackDuration)
    }
    
    func provideMenuItemSelectionFeedback() async {
        await provideFeedback(.menuItemSelected, duration: feedbackDuration)
    }
    
    func provideErrorFeedback() async {
        await provideFeedback(.errorOccurred, duration: feedbackDuration)
    }
    
    func provideSuccessFeedback() async {
        await provideFeedback(.success, duration: feedbackDuration)
    }
    
    func provideLoadingFeedback() async {
        await provideFeedback(.loading, duration: feedbackDuration)
    }
    
    private func provideFeedback(_ type: FeedbackType, duration: TimeInterval) async {
        currentFeedbackType = type
        isProvidingFeedback = true
        try? await Task.sleep(nanoseconds: UInt64(duration * 1_000_000_000))
        isProvidingFeedback = false
        currentFeedbackType = nil
    }
    
    // MARK: - Haptic Feedback (if available)
    func triggerHapticFeedback() {
        Task { await provideFeedback(.hotkeyPressed, duration: feedbackDuration) }
    }
    
    // MARK: - Button Event Handlers
    func handleButtonPress(at index: Int) {
        pressedButtonIndex = index
        feedbackTask?.cancel()
        Task { await provideHotkeyFeedback() }
        feedbackTask = Task { [weak self] in
            try? await Task.sleep(nanoseconds: UInt64(self?.feedbackDuration ?? 0.2 * 1_000_000_000))
            await MainActor.run { self?.pressedButtonIndex = nil }
        }
    }
    
    func handleButtonHover(at index: Int, isHovered: Bool) {
        focusedButtonIndex = isHovered ? index : nil
    }
    
    func handleButtonSelection(at index: Int) {
        selectedButtonIndex = index
        Task { await provideMenuItemSelectionFeedback() }
    }
    
    // MARK: - Error/Success/Loading State
    func showErrorState() {
        errorState = true
        successState = false
        Task { await provideErrorFeedback() }
    }
    
    func showSuccessState() {
        successState = true
        errorState = false
        Task { await provideSuccessFeedback() }
    }
    
    func showLoadingState() {
        loadingState = true
        Task { await provideLoadingFeedback() }
    }
    
    func hideLoadingState() {
        loadingState = false
    }
    
    // MARK: - State Reset
    func resetState() {
        pressedButtonIndex = nil
        focusedButtonIndex = nil
        selectedButtonIndex = nil
        errorState = false
        successState = false
        loadingState = false
    }
    
    // MARK: - Feedback Duration
    func setFeedbackDuration(_ duration: TimeInterval) {
        feedbackDuration = duration
    }
    
    // MARK: - Accessibility Adaptation
    func updateAccessibilitySettings(highContrast: Bool, reducedMotion: Bool) {
        self.highContrast = highContrast
        self.reducedMotion = reducedMotion
    }
    
    // MARK: - Button Styling Methods
    func buttonBackgroundColor(for index: Int) -> Color {
        if selectedButtonIndex == index {
            return highContrast ? .yellow : .blue.opacity(0.2)
        }
        if pressedButtonIndex == index {
            return highContrast ? .gray : .blue.opacity(0.1)
        }
        return Color(NSColor.controlBackgroundColor)
    }
    
    func buttonBorderColor(for index: Int) -> Color {
        if errorState {
            return errorColor()
        }
        if successState {
            return successColor()
        }
        if focusedButtonIndex == index {
            return highContrast ? .black : .blue
        }
        if selectedButtonIndex == index {
            return highContrast ? .black : .blue
        }
        return Color(NSColor.separatorColor)
    }
    
    func buttonBorderWidth(for index: Int) -> CGFloat {
        if errorState {
            return errorBorderWidth()
        }
        if successState {
            return successBorderWidth()
        }
        if focusedButtonIndex == index || selectedButtonIndex == index {
            return 2.0
        }
        return 1.0
    }
    
    func buttonShadowColor(for index: Int) -> Color {
        if reducedMotion { return .clear }
        if pressedButtonIndex == index {
            return .black.opacity(highContrast ? 0.5 : 0.2)
        }
        return .black.opacity(0.1)
    }
    
    func buttonShadowRadius(for index: Int) -> CGFloat {
        if reducedMotion { return 0 }
        if pressedButtonIndex == index {
            return highContrast ? 8.0 : 4.0
        }
        return 2.0
    }
    
    func buttonShadowOffset(for index: Int) -> CGFloat {
        if reducedMotion { return 0 }
        if pressedButtonIndex == index {
            return highContrast ? 4.0 : 2.0
        }
        return 1.0
    }
    
    func buttonScale(for index: Int) -> CGFloat {
        if reducedMotion { return 1.0 }
        if pressedButtonIndex == index {
            return highContrast ? 1.1 : 1.05
        }
        return 1.0
    }
    
    // MARK: - Error/Success Colors and Borders
    func errorColor() -> Color {
        return highContrast ? .red : .red.opacity(0.7)
    }
    
    func errorBorderWidth() -> CGFloat {
        return highContrast ? 3.0 : 2.0
    }
    
    func successColor() -> Color {
        return highContrast ? .green : .green.opacity(0.7)
    }
    
    func successBorderWidth() -> CGFloat {
        return highContrast ? 3.0 : 2.0
    }
} 