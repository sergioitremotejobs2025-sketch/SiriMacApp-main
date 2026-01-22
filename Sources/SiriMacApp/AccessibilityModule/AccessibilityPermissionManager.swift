import Foundation
import ApplicationServices
import AppKit

// MARK: - Supporting Protocols and Enums

protocol PermissionSystemProtocol {
    func checkAccessibilityPermission() -> PermissionStatus
    func requestAccessibilityPermission() -> Bool
    func getPermissionError() -> String?
}

// PermissionStatus enum is now defined in AppSettings.swift

// MARK: - Real Permission System Implementation

class RealPermissionSystem: PermissionSystemProtocol {
    private var lastError: String?
    
    func checkAccessibilityPermission() -> PermissionStatus {
        // Use AXIsProcessTrustedWithOptions for more advanced permission checking
        let options: [String: Any] = [
            "AXTrustedCheckOptionPrompt": false
        ]
        
        let isTrusted = AXIsProcessTrustedWithOptions(options as CFDictionary)
        
        if isTrusted {
            lastError = nil
            return .granted
        } else {
            // Check if there's a specific error or just denied
            lastError = "Accessibility permission not granted"
            return .denied
        }
    }
    
    func requestAccessibilityPermission() -> Bool {
        // Use AXIsProcessTrustedWithOptions with prompt enabled to request permission
        let options: [String: Any] = [
            "AXTrustedCheckOptionPrompt": true
        ]
        
        let isTrusted = AXIsProcessTrustedWithOptions(options as CFDictionary)
        
        if isTrusted {
            lastError = nil
        } else {
            lastError = "User denied accessibility permission request"
        }
        
        return isTrusted
    }
    
    func getPermissionError() -> String? {
        return lastError
    }
}

// MARK: - Unified Permission Manager

@MainActor
class AccessibilityPermissionManager: ObservableObject, AccessibilityPermissionManagerProtocol {
    private let permissionSystem: PermissionSystemProtocol
    private var cachedStatus: PermissionStatus?
    private var cacheTimestamp: Date?
    private let cacheValidityDuration: TimeInterval = 5.0 // 5 seconds
    
    @Published var permissionStatus: PermissionStatus = .notDetermined
    @Published var showPermissionDialog = false
    @Published var errorMessage: String?
    @Published var isCheckingPermission = false
    
    // Dialog management
    @Published var dialogType: DialogType = .permissionRequest
    @Published var dialogMessage: String = ""
    @Published var userResponse: UserResponse = .denied
    
    // Fallback behavior
    @Published var showFallbackInstructions = false
    @Published var fallbackInstructionsMessage = ""
    @Published var alternativeAccessMethods: [String] = []
    
    var enableCaching: Bool = true
    
    private let appSettings: AppSettingsProtocol
    
    init(permissionSystem: PermissionSystemProtocol = RealPermissionSystem(), appSettings: AppSettingsProtocol? = nil) {
        self.permissionSystem = permissionSystem
        self.appSettings = appSettings ?? AppSettings.shared
        self.permissionStatus = permissionSystem.checkAccessibilityPermission()
    }
    
    // MARK: - Core Permission Methods
    
    func hasAccessibilityPermission() -> Bool {
        return getCurrentPermissionStatus() == .granted
    }
    
    func getCurrentPermissionStatus() -> PermissionStatus {
        if enableCaching && isCacheValid() {
            return cachedStatus ?? .notDetermined
        }
        
        let status = permissionSystem.checkAccessibilityPermission()
        updateCache(status: status)
        self.permissionStatus = status
        
        // Update AppSettings
        appSettings.updatePermissionStatus(status)
        
        return status
    }
    
    func requestPermission() async -> Bool {
        isCheckingPermission = true
        
        defer { isCheckingPermission = false }
        
        let granted = permissionSystem.requestAccessibilityPermission()
        
        // Update status after request
        let newStatus = permissionSystem.checkAccessibilityPermission()
        updateCache(status: newStatus)
        self.permissionStatus = newStatus
        
        // Update AppSettings
        appSettings.updatePermissionStatus(newStatus)
        appSettings.incrementPermissionRequestCount()
        
        // Handle error if any
        if let error = permissionSystem.getPermissionError() {
            errorMessage = error
        }
        
        return granted
    }
    
    // MARK: - Dialog Management
    
    func showPermissionRequestDialog(message: String? = nil) -> Bool {
        let status = getCurrentPermissionStatus()
        
        switch status {
        case .granted:
            return false // No need to show dialog
        case .error:
            let errorMessage = message ?? "An error occurred while checking permissions. Please try again."
            showErrorDialog(message: errorMessage)
            return false
        default:
            let defaultMessage = message ?? "This app needs accessibility permissions to provide global hotkey functionality."
            dialogType = .permissionRequest
            dialogMessage = defaultMessage
            showPermissionDialog = true
            return true
        }
    }
    
    func showErrorDialog(message: String) {
        dialogType = .error
        dialogMessage = message
        errorMessage = message
        showPermissionDialog = true
    }
    
    func showInformationDialog(message: String) {
        dialogType = .information
        dialogMessage = message
        showPermissionDialog = true
    }
    
    func handleUserResponse(_ response: UserResponse) {
        userResponse = response
        
        switch response {
        case .granted:
            Task {
                _ = await requestPermission()
            }
        case .denied:
            dismissPermissionDialog()
            showFallbackBehavior()
        case .retry:
            dismissPermissionDialog()
            _ = showPermissionRequestDialog()
        case .cancelled:
            dismissPermissionDialog()
        }
    }
    
    func dismissPermissionDialog() {
        showPermissionDialog = false
        errorMessage = nil
    }
    
    // MARK: - Fallback Behavior
    
    func showFallbackBehavior() {
        fallbackInstructionsMessage = "Global hotkey functionality is disabled due to accessibility permissions. Here are alternative ways to access features:"
        alternativeAccessMethods = [
            "Use the app's menu bar to access features",
            "Click on the app icon in the dock to open the main interface",
            "Use Spotlight (Cmd+Space) to search for and open the app",
            "Access features through the app's main window",
            "Use system shortcuts like Cmd+Tab to switch to the app"
        ]
        showFallbackInstructions = true
    }
    
    func hideFallbackInstructions() {
        showFallbackInstructions = false
        fallbackInstructionsMessage = ""
        alternativeAccessMethods = []
    }
    
    func getAlternativeAccessMethods() -> [String] {
        return alternativeAccessMethods
    }
    
    func isFallbackModeActive() -> Bool {
        return showFallbackInstructions
    }
    
    // MARK: - Cache Management
    
    func invalidateCache() {
        self.cachedStatus = nil
        self.cacheTimestamp = nil
    }
    
    private func isCacheValid() -> Bool {
        guard let timestamp = cacheTimestamp else { return false }
        return Date().timeIntervalSince(timestamp) < cacheValidityDuration
    }
    
    private func updateCache(status: PermissionStatus) {
        self.cachedStatus = status
        self.cacheTimestamp = Date()
    }
    
    // MARK: - Utility Methods
    
    func openSystemSettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        NSWorkspace.shared.open(url)
    }
    
    func getPermissionStatistics() -> PermissionStatistics {
        return appSettings.getPermissionStatistics()
    }
    
    func resetPermissionStatistics() {
        appSettings.resetPermissionStatistics()
    }
    
    // MARK: - Additional Permission Management Methods
    
    func exportPermissionData() -> Data {
        let exportData = PermissionExportData(
            status: permissionStatus,
            statistics: getPermissionStatistics(),
            timestamp: Date(),
            version: "1.0"
        )
        
        do {
            let encoder = JSONEncoder()
            encoder.dateEncodingStrategy = .iso8601
            return try encoder.encode(exportData)
        } catch {
            return Data()
        }
    }
    
    func importPermissionData(_ data: Data) -> Bool {
        do {
            let decoder = JSONDecoder()
            decoder.dateDecodingStrategy = .iso8601
            let importData = try decoder.decode(PermissionExportData.self, from: data)
            
            // Update the app settings with imported data
            appSettings.updatePermissionStatistics(importData.statistics)
            return true
        } catch {
            return false
        }
    }
    
    func checkPermissionHealth() -> PermissionHealthStatus {
        let statistics = getPermissionStatistics()
        let successRate = statistics.successRate
        
        if successRate >= 80.0 {
            return .healthy
        } else if successRate >= 50.0 {
            return .degraded
        } else {
            return .unhealthy
        }
    }
    
    func createPermissionBackup() -> Data {
        return exportPermissionData()
    }
    
    func restorePermissionBackup(_ backupData: Data) -> Bool {
        return importPermissionData(backupData)
    }
    
    // MARK: - AccessibilityPermissionManagerProtocol Implementation
    
    func initialize() async throws {
        // Initialize the permission manager
        await MainActor.run {
            self.permissionStatus = self.permissionSystem.checkAccessibilityPermission()
        }
    }
    
    func hasRequiredPermissions() async -> Bool {
        return await MainActor.run {
            self.getCurrentPermissionStatus() == .granted
        }
    }
    
    func performDiagnostics() async -> AccessibilityDiagnostics {
        let hasPermissions = await hasRequiredPermissions()
        let healthStatus = checkPermissionHealth()
        
        let healthScore = healthStatus == .healthy ? 100 : 
                         healthStatus == .degraded ? 60 : 20
        
        let issues = hasPermissions ? [] : ["Accessibility permissions not granted"]
        let recommendations = hasPermissions ? [] : ["Grant accessibility permissions in System Preferences"]
        
        return AccessibilityDiagnostics(
            healthScore: healthScore,
            issues: issues,
            recommendations: recommendations
        )
    }
}

// MARK: - Dialog Type and User Response Enums

enum DialogType {
    case permissionRequest
    case error
    case information
}

enum UserResponse {
    case granted
    case denied
    case retry
    case cancelled
} 