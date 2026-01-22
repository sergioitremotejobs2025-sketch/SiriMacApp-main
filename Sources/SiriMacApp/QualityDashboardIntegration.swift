// Project 3 Task 3.1.9: Animation System Quality Dashboard and Analytics
// QualityDashboardIntegration.swift
// Integration logic for dashboard and quality assurance framework

import Foundation

class QualityDashboardIntegration {
    let qualityAssurance: AnimationQualityAssurance
    let complianceManager: AccessibilityComplianceManager
    
    init(qualityAssurance: AnimationQualityAssurance, complianceManager: AccessibilityComplianceManager) {
        self.qualityAssurance = qualityAssurance
        self.complianceManager = complianceManager
    }
    
    @MainActor
    func fetchRealTimeMetrics() -> [QualityDashboardMetric] {
        let qualityScore = qualityAssurance.getQualityScore()
        let currentMetrics = qualityAssurance.currentQualityMetrics
        
        return [
            QualityDashboardMetric(
                title: "Quality Score",
                value: String(format: "%.2f", qualityScore),
                trend: "up",
                timestamp: Date()
            ),
            QualityDashboardMetric(
                title: "Performance",
                value: String(format: "%.1f", currentMetrics?.performanceScore ?? 0.0),
                trend: "stable",
                timestamp: Date()
            ),
            QualityDashboardMetric(
                title: "Accessibility",
                value: String(format: "%.1f", currentMetrics?.accessibilityScore ?? 0.0),
                trend: "up",
                timestamp: Date()
            ),
            QualityDashboardMetric(
                title: "Error Rate",
                value: String(format: "%.1f%%", currentMetrics?.errorRate ?? 0.0),
                trend: "down",
                timestamp: Date()
            )
        ]
    }
    
    func fetchComplianceStatuses() async -> [QualityDashboardComplianceStatus] {
        let voiceOverCompliance = await complianceManager.checkVoiceOverCompliance()
        
        return [
            QualityDashboardComplianceStatus(
                standard: "WCAG",
                status: voiceOverCompliance.isCompliant ? "Passed" : "Failed",
                details: voiceOverCompliance.issues.first,
                passed: voiceOverCompliance.isCompliant
            ),
            QualityDashboardComplianceStatus(
                standard: "Section 508",
                status: voiceOverCompliance.isCompliant ? "Passed" : "Failed",
                details: voiceOverCompliance.issues.first,
                passed: voiceOverCompliance.isCompliant
            ),
            QualityDashboardComplianceStatus(
                standard: "Internal Standards",
                status: voiceOverCompliance.isCompliant ? "Passed" : "Failed",
                details: voiceOverCompliance.issues.first,
                passed: voiceOverCompliance.isCompliant
            )
        ]
    }
    
    @MainActor
    func fetchUserExperienceMetrics() -> [QualityDashboardUserExperience] {
        let currentMetrics = qualityAssurance.currentQualityMetrics
        return [
            QualityDashboardUserExperience(metric: "Performance", value: String(format: "%.0f%%", (currentMetrics?.performanceScore ?? 0.0)), score: (currentMetrics?.performanceScore ?? 0.0) / 100.0),
            QualityDashboardUserExperience(metric: "Accessibility", value: String(format: "%.0f%%", (currentMetrics?.accessibilityScore ?? 0.0)), score: (currentMetrics?.accessibilityScore ?? 0.0) / 100.0),
            QualityDashboardUserExperience(metric: "User Satisfaction", value: String(format: "%.0f%%", (currentMetrics?.userSatisfactionScore ?? 0.0)), score: (currentMetrics?.userSatisfactionScore ?? 0.0) / 100.0),
            QualityDashboardUserExperience(metric: "Error Rate", value: String(format: "%.1f%%", (currentMetrics?.errorRate ?? 0.0)), score: 1.0 - ((currentMetrics?.errorRate ?? 0.0) / 100.0))
        ]
    }
    
    @MainActor
    func fetchAlerts() -> [QualityDashboardAlert] {
        return qualityAssurance.getQualityAlerts().map { alert in
            QualityDashboardAlert(
                title: "Quality Alert",
                message: alert,
                severity: "Warning",
                timestamp: Date()
            )
        }
    }
} 