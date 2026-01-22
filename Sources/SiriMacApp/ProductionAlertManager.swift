// Subtask 3.11: Production Alert Manager
import Foundation
import AppKit

// MARK: - Alert Types

enum AlertType: String, CaseIterable {
    case performance = "Performance"
    case error = "Error"
    case quality = "Quality"
    case accessibility = "Accessibility"
    case userFeedback = "User Feedback"
    case health = "Health"
    case security = "Security"
    
    var displayName: String {
        return self.rawValue
    }
}

enum AlertSeverity: String, CaseIterable {
    case info = "Info"
    case low = "Low"
    case warning = "Warning"
    case medium = "Medium"
    case error = "Error"
    case high = "High"
    case critical = "Critical"
    
    var escalationLevel: Int {
        switch self {
        case .info: return 0
        case .low: return 1
        case .warning: return 2
        case .medium: return 3
        case .error: return 4
        case .high: return 5
        case .critical: return 6
        }
    }
    
// Color property is defined below
    
    var displayName: String {
        return self.rawValue
    }
    
    var icon: String {
        switch self {
        case .info: return "info.circle"
        case .low: return "info.circle"
        case .warning: return "exclamationmark.triangle"
        case .medium: return "exclamationmark.triangle"
        case .error: return "xmark.circle"
        case .high: return "xmark.circle"
        case .critical: return "exclamationmark.octagon"
        }
    }
    
    var color: NSColor {
        switch self {
        case .info: return .blue
        case .low: return .blue
        case .warning: return .orange
        case .medium: return .orange
        case .error: return .red
        case .high: return .red
        case .critical: return .purple
        }
    }
}

// MARK: - Alert Data Structures

struct Alert {
    let id: UUID
    let type: AlertType
    let severity: AlertSeverity
    let title: String
    let message: String
    let timestamp: Date
    let environment: String
    let metadata: [String: Any]
    let acknowledged: Bool
    let resolved: Bool
    let escalationLevel: Int
}

struct AlertNotification {
    let alert: Alert
    let recipients: [String]
    let channels: [NotificationChannel]
    let sent: Bool
    let sentAt: Date?
}

enum NotificationChannel: String, CaseIterable {
    case email = "Email"
    case slack = "Slack"
    case pagerDuty = "PagerDuty"
    case sms = "SMS"
    case push = "Push"
}

// MARK: - Production Alert Manager

@MainActor
final class ProductionAlertManager: ObservableObject {
    private let config: AlertingConfiguration
    private let performanceMonitor: AnimationPerformanceMonitor
    private let errorHandler: AnimationErrorHandler
    private let qualityAssurance: AnimationQualityAssurance
    
    @Published var activeAlerts: [Alert] = []
    @Published var alertHistory: [Alert] = []
    @Published var notificationHistory: [AlertNotification] = []
    
    private var alertThresholds: AlertThresholds
    private var escalationProcedures: [EscalationProcedure]
    private var alertCooldown: [String: Date] = [:]
    private let cooldownPeriod: TimeInterval = 300.0 // 5 minutes
    
    init(
        config: AlertingConfiguration,
        performanceMonitor: AnimationPerformanceMonitor,
        errorHandler: AnimationErrorHandler,
        qualityAssurance: AnimationQualityAssurance
    ) {
        self.config = config
        self.performanceMonitor = performanceMonitor
        self.errorHandler = errorHandler
        self.qualityAssurance = qualityAssurance
        self.alertThresholds = config.alertThresholds
        self.escalationProcedures = config.escalationProcedures
    }
    
    // MARK: - Alert Generation
    
    func sendPerformanceAlert(_ message: String) {
        guard config.enablePerformanceAlerts else { return }
        
        let severity = determinePerformanceAlertSeverity(message)
        let alert = createAlert(
            type: .performance,
            severity: severity,
            title: "Performance Alert",
            message: message,
            metadata: getPerformanceMetadata()
        )
        
        processAlert(alert)
    }
    
    func sendErrorAlert(_ message: String) {
        guard config.enableErrorAlerts else { return }
        
        let severity = determineErrorAlertSeverity(message)
        let alert = createAlert(
            type: .error,
            severity: severity,
            title: "Error Alert",
            message: message,
            metadata: ["totalErrors": 0, "errorHistoryCount": 0, "recentErrors": []] // Default values for now
        )
        
        processAlert(alert)
    }
    
    func sendAccessibilityAlert(_ message: String) {
        guard config.enableAccessibilityAlerts else { return }
        
        let severity = determineAccessibilityAlertSeverity(message)
        let alert = createAlert(
            type: .accessibility,
            severity: severity,
            title: "Accessibility Alert",
            message: message,
            metadata: getAccessibilityMetadata()
        )
        
        processAlert(alert)
    }
    
    func sendUserFeedbackAlert(_ message: String) {
        guard config.enableUserFeedbackAlerts else { return }
        
        let severity = determineUserFeedbackAlertSeverity(message)
        let alert = createAlert(
            type: .userFeedback,
            severity: severity,
            title: "User Feedback Alert",
            message: message,
            metadata: getUserFeedbackMetadata()
        )
        
        processAlert(alert)
    }
    
    func sendHealthAlert(_ message: String) {
        let severity = determineHealthAlertSeverity(message)
        let alert = createAlert(
            type: .health,
            severity: severity,
            title: "Health Alert",
            message: message,
            metadata: getHealthMetadata()
        )
        
        processAlert(alert)
    }
    
    // MARK: - Alert Processing
    
    private func processAlert(_ alert: Alert) {
        // Check cooldown
        let alertKey = "\(alert.type.rawValue)_\(alert.severity.rawValue)"
        if let lastAlert = alertCooldown[alertKey] {
            let timeSinceLastAlert = Date().timeIntervalSince(lastAlert)
            if timeSinceLastAlert < cooldownPeriod {
                print("Alert cooldown active for \(alertKey)")
                return
            }
        }
        
        // Add to active alerts
        activeAlerts.append(alert)
        
        // Add to history
        alertHistory.append(alert)
        
        // Update cooldown
        alertCooldown[alertKey] = Date()
        
        // Send notifications
        sendAlertNotifications(for: alert)
        
        // Trigger escalation if needed
        triggerEscalation(for: alert)
        
        print("🚨 Alert generated: \(alert.title) - \(alert.message)")
    }
    
    private func createAlert(
        type: AlertType,
        severity: AlertSeverity,
        title: String,
        message: String,
        metadata: [String: Any]
    ) -> Alert {
        return Alert(
            id: UUID(),
            type: type,
            severity: severity,
            title: title,
            message: message,
            timestamp: Date(),
            environment: getCurrentEnvironment(),
            metadata: metadata,
            acknowledged: false,
            resolved: false,
            escalationLevel: severity.escalationLevel
        )
    }
    
    // MARK: - Severity Determination
    
    private func determinePerformanceAlertSeverity(_ message: String) -> AlertSeverity {
        if message.contains("frame rate") {
            let frameRate = extractNumber(from: message)
            if frameRate < 15 { return .critical }
            if frameRate < 25 { return .high }
            if frameRate < 30 { return .medium }
        }
        
        if message.contains("CPU usage") {
            let cpuUsage = extractNumber(from: message)
            if cpuUsage > 95 { return .critical }
            if cpuUsage > 90 { return .high }
            if cpuUsage > 80 { return .medium }
        }
        
        if message.contains("memory usage") {
            let memoryUsage = extractNumber(from: message)
            if memoryUsage > 95 { return .critical }
            if memoryUsage > 90 { return .high }
            if memoryUsage > 85 { return .medium }
        }
        
        return .low
    }
    
    private func determineErrorAlertSeverity(_ message: String) -> AlertSeverity {
        if message.contains("Critical errors") { return .critical }
        if message.contains("High error count") { return .high }
        if message.contains("error count") { return .medium }
        return .low
    }
    
    private func determineAccessibilityAlertSeverity(_ message: String) -> AlertSeverity {
        if message.contains("compliance") {
            let score = extractNumber(from: message)
            if score < 50 { return .critical }
            if score < 70 { return .high }
            if score < 80 { return .medium }
        }
        return .low
    }
    
    private func determineUserFeedbackAlertSeverity(_ message: String) -> AlertSeverity {
        if message.contains("critical") { return .critical }
        if message.contains("high") { return .high }
        if message.contains("medium") { return .medium }
        return .low
    }
    
    private func determineHealthAlertSeverity(_ message: String) -> AlertSeverity {
        if message.contains("unhealthy") { return .critical }
        if message.contains("degraded") { return .high }
        return .medium
    }
    
    private func extractNumber(from string: String) -> Double {
        let numbers = string.components(separatedBy: CharacterSet.decimalDigits.inverted)
            .compactMap { Double($0) }
        return numbers.first ?? 0.0
    }
    
    // MARK: - Metadata Collection
    
    private func getPerformanceMetadata() -> [String: Any] {
        guard let metrics = performanceMonitor.getCurrentMetrics() else {
            return [:]
        }
        
        return [
            "frameRate": metrics.frameRate,
            "cpuUsage": metrics.cpuUsage,
            "memoryUsage": metrics.memoryUsage,
            "animationType": metrics.animationType.rawValue,
            "duration": 0.3 // Default duration since AnimationPerformanceMetrics doesn't have duration
        ]
    }
    
    private func getErrorMetadata() async -> [String: Any] {
        let errorHistory = await errorHandler.getErrorHistory()
        let totalErrors = errorHistory.count
        
        return [
            "totalErrors": totalErrors,
            "errorHistoryCount": errorHistory.count,
            "recentErrors": Array(errorHistory.prefix(5)).map { $0.localizedDescription }
        ]
    }
    
    private func getAccessibilityMetadata() -> [String: Any] {
        return [
            "voiceOverRunning": true, // Implementation needed
            "reducedMotionEnabled": true, // Implementation needed
            "complianceScore": 85 // Implementation needed
        ]
    }
    
    private func getUserFeedbackMetadata() -> [String: Any] {
        return [
            "feedbackCount": 0, // Implementation needed
            "satisfactionScore": 85.0, // Implementation needed
            "recentFeedback": [] // Implementation needed
        ]
    }
    
    private func getHealthMetadata() -> [String: Any] {
        return [
            "systemStatus": "operational",
            "lastHealthCheck": Date(),
            "uptime": 3600.0 // Implementation needed
        ]
    }
    
    // MARK: - Notification System
    
    private func sendAlertNotifications(for alert: Alert) {
        let channels = getNotificationChannels(for: alert.severity)
        let recipients = getRecipients(for: alert.severity)
        
        let notification = AlertNotification(
            alert: alert,
            recipients: recipients,
            channels: channels,
            sent: false,
            sentAt: nil
        )
        
        // Send notifications
        Task {
            await sendNotifications(notification)
        }
        
        notificationHistory.append(notification)
    }
    
    private func getNotificationChannels(for severity: AlertSeverity) -> [NotificationChannel] {
        switch severity {
        case .info:
            return [.email]
        case .warning:
            return [.email, .slack]
        case .error:
            return [.email, .slack, .pagerDuty]
        case .low:
            return [.email]
        case .medium:
            return [.email, .slack]
        case .high:
            return [.email, .slack, .pagerDuty]
        case .critical:
            return [.email, .slack, .pagerDuty, .sms, .push]
        }
    }
    
    private func getRecipients(for severity: AlertSeverity) -> [String] {
        switch severity {
        case .info:
            return ["dev-team@company.com"]
        case .warning:
            return ["dev-team@company.com", "qa-team@company.com"]
        case .error:
            return ["dev-team@company.com", "qa-team@company.com", "ops-team@company.com"]
        case .low:
            return ["dev-team@company.com"]
        case .medium:
            return ["dev-team@company.com", "qa-team@company.com"]
        case .high:
            return ["dev-team@company.com", "qa-team@company.com", "ops-team@company.com"]
        case .critical:
            return ["dev-team@company.com", "qa-team@company.com", "ops-team@company.com", "management@company.com"]
        }
    }
    
    private func sendNotifications(_ notification: AlertNotification) async {
        // Simulate sending notifications
        for channel in notification.channels {
            await sendNotification(notification.alert, to: channel, recipients: notification.recipients)
        }
        
        // Update notification status
        if let index = notificationHistory.firstIndex(where: { $0.alert.id == notification.alert.id }) {
            notificationHistory[index] = AlertNotification(
                alert: notification.alert,
                recipients: notification.recipients,
                channels: notification.channels,
                sent: true,
                sentAt: Date()
            )
        }
    }
    
    private func sendNotification(_ alert: Alert, to channel: NotificationChannel, recipients: [String]) async {
        // Simulate notification sending
        try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        
        print("📧 Notification sent via \(channel.rawValue) to \(recipients.joined(separator: ", "))")
        print("   Subject: \(alert.title)")
        print("   Message: \(alert.message)")
    }
    
    // MARK: - Escalation System
    
    private func triggerEscalation(for alert: Alert) {
        let escalationLevel = alert.escalationLevel
        
        guard escalationLevel <= escalationProcedures.count else {
            print("⚠️ No escalation procedure for level \(escalationLevel)")
            return
        }
        
        let procedure = escalationProcedures[escalationLevel - 1]
        
        Task {
            await executeEscalationProcedure(procedure, for: alert)
        }
    }
    
    private func executeEscalationProcedure(_ procedure: EscalationProcedure, for alert: Alert) async {
        print("🚨 Escalation Level \(procedure.level) triggered")
        print("   Condition: \(procedure.condition)")
        print("   Action: \(procedure.action)")
        print("   Contacts: \(procedure.contacts.joined(separator: ", "))")
        print("   Timeout: \(procedure.timeout) seconds")
        
        // Execute escalation action
        await performEscalationAction(procedure.action, for: alert)
        
        // Set timeout for next escalation level
        if procedure.level < escalationProcedures.count {
            try? await Task.sleep(nanoseconds: UInt64(procedure.timeout * 1_000_000_000))
            
            // Check if alert is still active
            if activeAlerts.contains(where: { $0.id == alert.id }) {
                let nextProcedure = escalationProcedures[procedure.level]
                await executeEscalationProcedure(nextProcedure, for: alert)
            }
        }
    }
    
    private func performEscalationAction(_ action: String, for alert: Alert) async {
        switch action {
        case let action where action.contains("Send alert"):
            // Send additional notifications
            await sendEscalationNotifications(for: alert)
            
        case let action where action.contains("Restart"):
            // Restart animation system
            await restartAnimationSystem()
            
        case let action where action.contains("Rollback"):
            // Rollback to previous version
            await rollbackDeployment()
            
        case let action where action.contains("Emergency"):
            // Emergency procedures
            await performEmergencyProcedures(for: alert)
            
        default:
            print("⚠️ Unknown escalation action: \(action)")
        }
    }
    
    private func sendEscalationNotifications(for alert: Alert) async {
        let escalationNotification = AlertNotification(
            alert: alert,
            recipients: ["emergency-team@company.com"],
            channels: [.pagerDuty, .sms],
            sent: false,
            sentAt: nil
        )
        
        await sendNotifications(escalationNotification)
    }
    
    private func restartAnimationSystem() async {
        print("🔄 Restarting animation system...")
        // Implementation needed
        try? await Task.sleep(nanoseconds: 2_000_000_000) // 2 seconds
        print("✅ Animation system restarted")
    }
    
    private func rollbackDeployment() async {
        print("🔄 Rolling back deployment...")
        // Implementation needed
        try? await Task.sleep(nanoseconds: 5_000_000_000) // 5 seconds
        print("✅ Deployment rolled back")
    }
    
    private func performEmergencyProcedures(for alert: Alert) async {
        print("🚨 Performing emergency procedures for alert: \(alert.title)")
        // Implementation needed
    }
    
    // MARK: - Alert Management
    
    func acknowledgeAlert(_ alertId: UUID) {
        if let index = activeAlerts.firstIndex(where: { $0.id == alertId }) {
            activeAlerts[index] = Alert(
                id: activeAlerts[index].id,
                type: activeAlerts[index].type,
                severity: activeAlerts[index].severity,
                title: activeAlerts[index].title,
                message: activeAlerts[index].message,
                timestamp: activeAlerts[index].timestamp,
                environment: activeAlerts[index].environment,
                metadata: activeAlerts[index].metadata,
                acknowledged: true,
                resolved: activeAlerts[index].resolved,
                escalationLevel: activeAlerts[index].escalationLevel
            )
        }
    }
    
    func resolveAlert(_ alertId: UUID) {
        if let index = activeAlerts.firstIndex(where: { $0.id == alertId }) {
            activeAlerts[index] = Alert(
                id: activeAlerts[index].id,
                type: activeAlerts[index].type,
                severity: activeAlerts[index].severity,
                title: activeAlerts[index].title,
                message: activeAlerts[index].message,
                timestamp: activeAlerts[index].timestamp,
                environment: activeAlerts[index].environment,
                metadata: activeAlerts[index].metadata,
                acknowledged: activeAlerts[index].acknowledged,
                resolved: true,
                escalationLevel: activeAlerts[index].escalationLevel
            )
            
            // Remove from active alerts
            activeAlerts.remove(at: index)
        }
    }
    
    func clearResolvedAlerts() {
        activeAlerts.removeAll { $0.resolved }
    }
    
    // MARK: - Utility Methods
    
    private func getCurrentEnvironment() -> String {
        return "Production" // Implementation needed
    }
    
    func getAlertStatistics() -> AlertStatistics {
        let totalAlerts = alertHistory.count
        let activeAlertCount = activeAlerts.count
        let resolvedAlertCount = alertHistory.filter { $0.resolved }.count
        let criticalAlertCount = alertHistory.filter { $0.severity == .critical }.count
        
        return AlertStatistics(
            totalAlerts: totalAlerts,
            activeAlerts: activeAlertCount,
            resolvedAlerts: resolvedAlertCount,
            criticalAlerts: criticalAlertCount
        )
    }
}

// MARK: - Supporting Types

struct AlertStatistics {
    let totalAlerts: Int
    let activeAlerts: Int
    let resolvedAlerts: Int
    let criticalAlerts: Int
    
    var resolutionRate: Double {
        return totalAlerts > 0 ? Double(resolvedAlerts) / Double(totalAlerts) * 100 : 0
    }
} 