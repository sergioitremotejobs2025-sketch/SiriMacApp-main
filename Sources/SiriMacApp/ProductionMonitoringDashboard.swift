// Subtask 3.11: Production Monitoring Dashboard
import SwiftUI

// MARK: - Production Monitoring Dashboard View

struct ProductionMonitoringDashboard: View {
    @StateObject private var deploymentManager = ProductionDeploymentManager(
        animationSystem: AnimationSystem(voiceOverManager: VoiceOverManager()),
        performanceMonitor: AnimationPerformanceMonitor(voiceOverManager: VoiceOverManager()),
        errorHandler: AnimationErrorHandler(),
        qualityAssurance: AnimationQualityAssurance(
            animationSystem: AnimationSystem(voiceOverManager: VoiceOverManager()),
            performanceMonitor: AnimationPerformanceMonitor(voiceOverManager: VoiceOverManager()),
            errorHandler: AnimationErrorHandler(),
            feedbackCollector: AnimationFeedbackCollector(voiceOverManager: VoiceOverManager(), performanceMonitor: AnimationPerformanceMonitor(voiceOverManager: VoiceOverManager())),
            voiceOverManager: VoiceOverManager()
        )
    )
    
    @StateObject private var alertManager = ProductionAlertManager(
        config: AlertingConfiguration(
            enablePerformanceAlerts: true,
            enableErrorAlerts: true,
            enableAccessibilityAlerts: true,
            enableUserFeedbackAlerts: true,
            alertThresholds: AlertThresholds(
                criticalThreshold: 90.0,
                warningThreshold: 70.0,
                infoThreshold: 50.0
            ),
            escalationProcedures: []
        ),
        performanceMonitor: AnimationPerformanceMonitor(voiceOverManager: VoiceOverManager()),
        errorHandler: AnimationErrorHandler(),
        qualityAssurance: AnimationQualityAssurance(
            animationSystem: AnimationSystem(voiceOverManager: VoiceOverManager()),
            performanceMonitor: AnimationPerformanceMonitor(voiceOverManager: VoiceOverManager()),
            errorHandler: AnimationErrorHandler(),
            feedbackCollector: AnimationFeedbackCollector(voiceOverManager: VoiceOverManager(), performanceMonitor: AnimationPerformanceMonitor(voiceOverManager: VoiceOverManager())),
            voiceOverManager: VoiceOverManager()
        )
    )
    
    @State private var selectedTab = 0
    @State private var showingDeploymentSheet = false
    @State private var showingAlertDetails = false
    @State private var selectedAlert: Alert?
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerView
            
            // Tab Content
            TabView(selection: $selectedTab) {
                overviewTab
                    .tabItem {
                        Image(systemName: "chart.bar.fill")
                        Text("Overview")
                    }
                    .tag(0)
                
                monitoringTab
                    .tabItem {
                        Image(systemName: "eye.fill")
                        Text("Monitoring")
                    }
                    .tag(1)
                
                alertsTab
                    .tabItem {
                        Image(systemName: "exclamationmark.triangle.fill")
                        Text("Alerts")
                    }
                    .tag(2)
                
                deploymentTab
                    .tabItem {
                        Image(systemName: "arrow.up.circle.fill")
                        Text("Deployment")
                    }
                    .tag(3)
                
                analyticsTab
                    .tabItem {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                        Text("Analytics")
                    }
                    .tag(4)
            }
        }
        .navigationTitle("Production Monitoring")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Deploy") {
                    showingDeploymentSheet = true
                }
                .disabled(deploymentManager.deploymentStatus == DeploymentStatus.deploying)
            }
        }
        .sheet(isPresented: $showingDeploymentSheet) {
            DeploymentSheet(deploymentManager: deploymentManager)
        }
        .sheet(isPresented: $showingAlertDetails) {
            if let alert = selectedAlert {
                AlertDetailSheet(alert: alert, alertManager: alertManager)
            }
        }
    }
    
    // MARK: - Header View
    
    private var headerView: some View {
        VStack(spacing: 12) {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Production Environment")
                        .font(.headline)
                        .foregroundColor(.primary)
                    
                    Text("Animation System v1.0.0")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                // Environment Status
                HStack(spacing: 8) {
                    Circle()
                        .fill(environmentStatusColor)
                        .frame(width: 12, height: 12)
                    
                    Text(deploymentManager.currentEnvironment.rawValue)
                        .font(.subheadline)
                        .fontWeight(.medium)
                }
                .padding(.horizontal, 12)
                .padding(.vertical, 6)
                .background(environmentStatusColor.opacity(0.1))
                .cornerRadius(8)
            }
            
            // Health Status Bar
            HStack(spacing: 16) {
                HealthStatusIndicator(
                    title: "System Health",
                    status: deploymentManager.healthStatus,
                    icon: "heart.fill"
                )
                
                HealthStatusIndicator(
                    title: "Deployment",
                    status: deploymentStatus,
                    icon: "arrow.up.circle.fill"
                )
                
                HealthStatusIndicator(
                    title: "Alerts",
                    status: alertStatus,
                    icon: "exclamationmark.triangle.fill"
                )
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .shadow(color: .black.opacity(0.1), radius: 2, y: 1)
    }
    
    private var environmentStatusColor: Color {
        switch deploymentManager.currentEnvironment {
        case .development: return .blue
        case .staging: return .orange
        case .production: return .green
        }
    }
    
    private var deploymentStatus: HealthStatus {
        switch deploymentManager.deploymentStatus {
        case .notDeployed, .failed, .rolledBack:
            return .unhealthy
        case .deploying, .rollingBack:
            return .degraded
        case .deployed:
            return .healthy
        }
    }
    
    private var alertStatus: HealthStatus {
        let criticalAlerts = alertManager.activeAlerts.filter { $0.severity == .critical }
        let highAlerts = alertManager.activeAlerts.filter { $0.severity == .high }
        
        if !criticalAlerts.isEmpty {
            return .unhealthy
        } else if !highAlerts.isEmpty {
            return .degraded
        } else {
            return .healthy
        }
    }
    
    // MARK: - Overview Tab
    
    private var overviewTab: some View {
        ScrollView {
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 16) {
                // Performance Metrics
                DashboardMetricCard(
                    title: "Performance",
                    value: "85",
                    unit: "%",
                    icon: "speedometer",
                    color: .green
                )
                
                // Error Rate
                DashboardMetricCard(
                    title: "Error Rate",
                    value: "1.2",
                    unit: "%",
                    icon: "exclamationmark.triangle",
                    color: .orange
                )
                
                // Accessibility
                DashboardMetricCard(
                    title: "Accessibility",
                    value: "92",
                    unit: "%",
                    icon: "accessibility",
                    color: .blue
                )
                
                // User Satisfaction
                DashboardMetricCard(
                    title: "User Satisfaction",
                    value: "88",
                    unit: "%",
                    icon: "star.fill",
                    color: .purple
                )
            }
            .padding()
            
            // Recent Activity
            VStack(alignment: .leading, spacing: 12) {
                Text("Recent Activity")
                    .font(.headline)
                    .padding(.horizontal)
                
                ForEach(recentActivityItems, id: \.id) { item in
                    ActivityItemView(item: item)
                }
            }
        }
    }
    
    private var recentActivityItems: [ActivityItem] {
        return [
            ActivityItem(
                id: UUID(),
                type: .deployment,
                title: "Deployment Successful",
                message: "Animation system deployed to production",
                timestamp: Date().addingTimeInterval(-3600),
                severity: .low
            ),
            ActivityItem(
                id: UUID(),
                type: .alert,
                title: "Performance Alert",
                message: "Frame rate dropped to 45 FPS",
                timestamp: Date().addingTimeInterval(-1800),
                severity: .medium
            ),
            ActivityItem(
                id: UUID(),
                type: .monitoring,
                title: "Health Check",
                message: "System health check completed",
                timestamp: Date().addingTimeInterval(-900),
                severity: .low
            )
        ]
    }
    
    // MARK: - Monitoring Tab
    
    private var monitoringTab: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Real-time Metrics
                RealTimeMetricsView()
                
                // Performance Charts
                PerformanceChartsView()
                
                // System Health
                SystemHealthView()
            }
            .padding()
        }
    }
    
    // MARK: - Alerts Tab
    
    private var alertsTab: some View {
        VStack(spacing: 0) {
            // Alert Statistics
            HStack(spacing: 16) {
                AlertStatCard(
                    title: "Active",
                    count: alertManager.activeAlerts.count,
                    color: .red
                )
                
                AlertStatCard(
                    title: "Critical",
                    count: alertManager.activeAlerts.filter { $0.severity == .critical }.count,
                    color: .red
                )
                
                AlertStatCard(
                    title: "Resolved",
                    count: alertManager.alertHistory.filter { $0.resolved }.count,
                    color: .green
                )
            }
            .padding()
            
            // Active Alerts List
            List {
                ForEach(alertManager.activeAlerts, id: \.id) { alert in
                    AlertRowView(alert: alert) {
                        selectedAlert = alert
                        showingAlertDetails = true
                    }
                }
            }
            .listStyle(PlainListStyle())
        }
    }
    
    // MARK: - Deployment Tab
    
    private var deploymentTab: some View {
        VStack(spacing: 20) {
            // Deployment Status
            DeploymentStatusView(deploymentManager: deploymentManager)
            
            // Deployment History
            DeploymentHistoryView(deploymentManager: deploymentManager)
            
            Spacer()
        }
        .padding()
    }
    
    // MARK: - Analytics Tab
    
    private var analyticsTab: some View {
        ScrollView {
            VStack(spacing: 20) {
                // Performance Trends
                PerformanceTrendsView()
                
                // User Analytics
                UserAnalyticsView()
                
                // Error Analytics
                ErrorAnalyticsView()
            }
            .padding()
        }
    }
}

// MARK: - Supporting Views

struct HealthStatusIndicator: View {
    let title: String
    let status: HealthStatus
    let icon: String
    
    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: icon)
                .foregroundColor(statusColor)
                .font(.title2)
            
            VStack(alignment: .leading, spacing: 2) {
                Text(title)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(status.rawValue)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(statusColor)
            }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 8)
        .background(statusColor.opacity(0.1))
        .cornerRadius(8)
    }
    
    private var statusColor: Color {
        switch status {
        case .healthy: return .green
        case .degraded: return .orange
        case .unhealthy: return .red
        case .unknown: return .gray
        }
    }
}

struct ActivityItem: Identifiable {
    let id: UUID
    let type: ActivityType
    let title: String
    let message: String
    let timestamp: Date
    let severity: AlertSeverity
}

enum ActivityType: String, CaseIterable {
    case deployment = "Deployment"
    case alert = "Alert"
    case monitoring = "Monitoring"
    case user = "User"
}

struct ActivityItemView: View {
    let item: ActivityItem
    
    var body: some View {
        HStack(spacing: 12) {
            Circle()
                .fill(activityTypeColor)
                .frame(width: 8, height: 8)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(item.title)
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                Text(item.message)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(item.timestamp, style: .relative)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
    
    private var activityTypeColor: Color {
        switch item.type {
        case .deployment: return .blue
        case .alert: return .red
        case .monitoring: return .green
        case .user: return .purple
        }
    }
}

struct AlertStatCard: View {
    let title: String
    let count: Int
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text("\(count)")
                .font(.title)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(8)
    }
}

struct AlertRowView: View {
    let alert: Alert
    let onTap: () -> Void
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                Circle()
                    .fill(Color(alert.severity.color))
                    .frame(width: 16, height: 16)
                
                VStack(alignment: .leading, spacing: 4) {
                    Text(alert.title)
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.primary)
                    
                    Text(alert.message)
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                    
                    Text(alert.timestamp, style: .relative)
                        .font(.caption2)
                        .foregroundColor(.secondary)
                }
                
                Spacer()
                
                if !alert.acknowledged {
                    Circle()
                        .fill(.red)
                        .frame(width: 8, height: 8)
                }
            }
            .padding(.vertical, 8)
        }
        .buttonStyle(PlainButtonStyle())
    }
}

// MARK: - Placeholder Views

struct RealTimeMetricsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Real-time Metrics")
                .font(.headline)
            
            Text("Real-time monitoring data will be displayed here")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
    }
}

struct PerformanceChartsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Performance Charts")
                .font(.headline)
            
            Text("Performance charts and graphs will be displayed here")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
    }
}

struct SystemHealthView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("System Health")
                .font(.headline)
            
            Text("System health indicators will be displayed here")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
    }
}

struct DeploymentStatusView: View {
    let deploymentManager: ProductionDeploymentManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Deployment Status")
                .font(.headline)
            
            Text("Current status: \(deploymentManager.deploymentStatus.rawValue)")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
    }
}

struct DeploymentHistoryView: View {
    let deploymentManager: ProductionDeploymentManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Deployment History")
                .font(.headline)
            
            Text("Deployment history will be displayed here")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
    }
}

struct PerformanceTrendsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Performance Trends")
                .font(.headline)
            
            Text("Performance trend analysis will be displayed here")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
    }
}

struct UserAnalyticsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("User Analytics")
                .font(.headline)
            
            Text("User interaction analytics will be displayed here")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
    }
}

struct ErrorAnalyticsView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Error Analytics")
                .font(.headline)
            
            Text("Error analysis and trends will be displayed here")
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
    }
}

// MARK: - Sheet Views

struct DeploymentSheet: View {
    let deploymentManager: ProductionDeploymentManager
    @Environment(\.dismiss) private var dismiss
    @State private var isDeploying = false
    @State private var deploymentResult: DeploymentResult?
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                Text("Deploy to Production")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("This will deploy the animation system to the production environment with full monitoring and alerting enabled.")
                    .multilineTextAlignment(.center)
                    .foregroundColor(.secondary)
                
                if let result = deploymentResult {
                    VStack(spacing: 12) {
                        Image(systemName: result.success ? "checkmark.circle.fill" : "xmark.circle.fill")
                            .font(.title)
                            .foregroundColor(result.success ? .green : .red)
                        
                        Text(result.message ?? "No message available")
                            .font(.headline)
                            .foregroundColor(result.success ? .green : .red)
                    }
                }
                
                Spacer()
                
                HStack(spacing: 16) {
                    Button("Cancel") {
                        dismiss()
                    }
                    .buttonStyle(.bordered)
                    
                    Button("Deploy") {
                        deployToProduction()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(isDeploying)
                }
            }
            .padding()
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func deployToProduction() {
        isDeploying = true
        
        Task {
            let result = await deploymentManager.deployToProduction()
            
            await MainActor.run {
                deploymentResult = result
                isDeploying = false
            }
        }
    }
}

struct AlertDetailSheet: View {
    let alert: Alert
    let alertManager: ProductionAlertManager
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    // Alert Header
                    VStack(alignment: .leading, spacing: 8) {
                        HStack {
                            Circle()
                                .fill(Color(alert.severity.color))
                                .frame(width: 16, height: 16)
                            
                            Text(alert.type.rawValue)
                                .font(.headline)
                                .fontWeight(.medium)
                        }
                        
                        Text(alert.title)
                            .font(.title2)
                            .fontWeight(.bold)
                        
                        Text(alert.message)
                            .font(.body)
                            .foregroundColor(.secondary)
                    }
                    
                    // Alert Details
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Details")
                            .font(.headline)
                        
                        DetailRow(title: "Severity", value: alert.severity.rawValue)
                        DetailRow(title: "Environment", value: alert.environment)
                        DetailRow(title: "Timestamp", value: alert.timestamp.formatted())
                        DetailRow(title: "Escalation Level", value: "\(alert.escalationLevel)")
                    }
                    
                    // Alert Actions
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Actions")
                            .font(.headline)
                        
                        HStack(spacing: 12) {
                            Button("Acknowledge") {
                                alertManager.acknowledgeAlert(alert.id)
                            }
                            .buttonStyle(.bordered)
                            .disabled(alert.acknowledged)
                            
                            Button("Resolve") {
                                alertManager.resolveAlert(alert.id)
                                dismiss()
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(alert.resolved)
                        }
                    }
                }
                .padding()
            }
            .navigationTitle("Alert Details")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}

struct DetailRow: View {
    let title: String
    let value: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
            
            Spacer()
            
            Text(value)
                .font(.subheadline)
                .fontWeight(.medium)
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Extensions

// AlertSeverity color extension is already defined in ProductionAlertManager.swift 