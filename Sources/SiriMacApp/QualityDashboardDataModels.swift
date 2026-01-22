// Project 3 Task 3.1.9: Animation System Quality Dashboard and Analytics
// QualityDashboardDataModels.swift
// Data models for dashboard UI and analytics

import Foundation

struct QualityDashboardMetric: Identifiable {
    let id = UUID()
    let title: String
    let value: String
    let trend: String?
    let timestamp: Date
}

struct QualityDashboardAlert: Identifiable {
    let id = UUID()
    let title: String
    let message: String
    let severity: String
    let timestamp: Date
}

struct QualityDashboardComplianceStatus: Identifiable {
    let id = UUID()
    let standard: String
    let status: String
    let details: String?
    let passed: Bool
}

struct QualityDashboardUserExperience: Identifiable {
    let id = UUID()
    let metric: String
    let value: String
    let score: Double
} 