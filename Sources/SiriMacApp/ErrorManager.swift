import Foundation
import SwiftUI

@MainActor
final class ErrorManager: ObservableObject {
    
    // MARK: - Properties
    
    @Published var currentError: String = ""
    @Published var hasError: Bool = false
    @Published var errorHistory: [String] = []
    
    private let voiceOverManager: any VoiceOverManagerProtocol
    
    // MARK: - Initialization
    
    init(voiceOverManager: any VoiceOverManagerProtocol) {
        self.voiceOverManager = voiceOverManager
    }
    
    // MARK: - Error Handling
    
    func showError(_ message: String) async {
        currentError = message
        hasError = true
        errorHistory.append(message)
        
        voiceOverManager.announce("Error: \(message)")
    }
    
    func clearError() async {
        currentError = ""
        hasError = false
        voiceOverManager.announce("Error cleared")
    }
    
    func showSuccess(_ message: String) async {
        currentError = ""
        hasError = false
        voiceOverManager.announce("Success: \(message)")
    }
    
    // MARK: - Error Types
    
    func showNetworkError(_ details: String = "") async {
        let message = "Network connection failed" + (details.isEmpty ? "" : ": \(details)")
        await showError(message)
    }
    
    func showPermissionError(_ permission: String) async {
        await showError("Permission denied for \(permission)")
    }
    
    func showValidationError(_ field: String, _ details: String = "") async {
        let message = "Invalid \(field)" + (details.isEmpty ? "" : ": \(details)")
        await showError(message)
    }
    
    func showTimeoutError(_ operation: String) async {
        await showError("\(operation) timed out")
    }
    
    // MARK: - Error State Management
    
    func getCurrentError() -> String {
        return currentError
    }
    
    func hasActiveError() -> Bool {
        return hasError
    }
    
    func getErrorHistory() -> [String] {
        return errorHistory
    }
    
    func clearErrorHistory() {
        errorHistory.removeAll()
    }
    
    // MARK: - VoiceOver Integration
    
    func announceErrorState() async {
        if hasError {
            voiceOverManager.announce("Error state active: \(currentError)")
        } else {
            voiceOverManager.announce("No active errors")
        }
    }
    
    func announceErrorCount() async {
        let count = errorHistory.count
        voiceOverManager.announce("\(count) errors in history")
    }
    
    // MARK: - Error Recovery
    
    func retryLastOperation() async {
        if let lastError = errorHistory.last {
            voiceOverManager.announce("Retrying operation after error: \(lastError)")
            // Implementation would depend on the specific operation being retried
        }
    }
    
    func getErrorSuggestions() -> [String] {
        guard hasError else { return [] }
        
        var suggestions: [String] = []
        
        if currentError.contains("Network") {
            suggestions.append("Check your internet connection")
            suggestions.append("Try again in a few moments")
        } else if currentError.contains("Permission") {
            suggestions.append("Check system preferences")
            suggestions.append("Grant necessary permissions")
        } else if currentError.contains("Validation") {
            suggestions.append("Check your input")
            suggestions.append("Ensure all required fields are filled")
        }
        
        return suggestions
    }
} 