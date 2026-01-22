// Project 3 Task 3.0.8: Animation System Continuous Integration and Deployment
// CI dashboard view for monitoring and managing the CI/CD pipeline

import SwiftUI

// MARK: - CI Dashboard View

struct AnimationCIDashboardView: View {
    @StateObject private var ciPipeline = AnimationCIPipeline(
        configuration: CIPipelineConfiguration(
            environment: .development,
            qualityThresholds: QualityThresholds(
                minimumQualityScore: 85.0,
                maximumFailedGates: 2,
                minimumTestCoverage: 80.0,
                maximumResponseTime: 0.2
            ),
            performanceThresholds: PerformanceThresholds(
                minimumFrameRate: 50.0,
                maximumCPUUsage: 15.0,
                maximumMemoryUsage: 150.0,
                maximumResponseTime: 0.2
            ),
            accessibilityThresholds: AccessibilityThresholds(
                minimumVoiceOverCompliance: 95.0,
                minimumReducedMotionCompliance: 95.0,
                minimumHighContrastCompliance: 90.0,
                minimumKeyboardNavigationCompliance: 95.0
            ),
            testConfiguration: TestConfiguration(
                runUnitTests: true,
                runIntegrationTests: true,
                runPerformanceTests: true,
                runAccessibilityTests: true,
                runQualityTests: true,
                generateReports: true
            )
        ),
        qualityManager: AnimationQualityGateManager(),
        analyticsManager: AnimationAnalyticsManager(),
        themeManager: AnimationThemeManager(),
        uiPolishManager: UIPolishAndRefinementsManager()
    )
    
    @StateObject private var deploymentManager = AnimationDeploymentManager(
        configuration: AnimationDeploymentConfiguration(
            environment: .staging,
            buildConfiguration: BuildConfiguration(
                scheme: "SiriMacApp",
                configuration: "Release",
                destination: "macOS",
                enableCodeCoverage: true,
                enableParallelTesting: true,
                buildSettings: [:]
            ),
            signingConfiguration: nil,
            distributionConfiguration: DistributionConfiguration(
                method: .development,
                exportOptions: ExportOptions(
                    method: "development",
                    teamId: "",
                    compileBitcode: false,
                    uploadBitcode: false,
                    uploadSymbols: true,
                    manageVersionAndBuildNumber: true
                ),
                uploadConfiguration: nil
            ),
            monitoringConfiguration: MonitoringConfiguration(
                enableCrashReporting: true,
                enableAnalytics: true,
                enablePerformanceMonitoring: true,
                enableErrorTracking: true,
                alertConfiguration: AlertConfiguration(
                    enableAlerts: true,
                    alertChannels: [
                        .email("dev@example.com"),
                        .slack("alerts")
                    ],
                    thresholds: AlertThresholds(
                        criticalThreshold: 90.0,
                        warningThreshold: 70.0,
                        infoThreshold: 50.0
                    ),
                    escalationPolicy: EscalationPolicy(
                        autoEscalate: true,
                        levels: [
                            EscalationLevel(
                                level: 1,
                                name: "Initial Alert",
                                channels: [.email("dev@example.com")]
                            ),
                            EscalationLevel(
                                level: 2,
                                name: "Escalation",
                                channels: [.slack("alerts"), .email("team@example.com")]
                            )
                        ]
                    )
                ),
                dashboardConfiguration: DashboardConfiguration(
                    enableRealTimeMonitoring: true,
                    refreshInterval: 30.0
                )
            )
        ),
        ciPipeline: AnimationCIPipeline(
            configuration: CIPipelineConfiguration(
                environment: .staging,
                qualityThresholds: QualityThresholds(
                    minimumQualityScore: 85.0,
                    maximumFailedGates: 2,
                    minimumTestCoverage: 80.0,
                    maximumResponseTime: 0.2
                ),
                performanceThresholds: PerformanceThresholds(
                    minimumFrameRate: 50.0,
                    maximumCPUUsage: 15.0,
                    maximumMemoryUsage: 150.0,
                    maximumResponseTime: 0.2
                ),
                accessibilityThresholds: AccessibilityThresholds(
                    minimumVoiceOverCompliance: 95.0,
                    minimumReducedMotionCompliance: 95.0,
                    minimumHighContrastCompliance: 90.0,
                    minimumKeyboardNavigationCompliance: 95.0
                ),
                testConfiguration: TestConfiguration(
                    runUnitTests: true,
                    runIntegrationTests: true,
                    runPerformanceTests: true,
                    runAccessibilityTests: true,
                    runQualityTests: true,
                    generateReports: true
                )
            ),
            qualityManager: AnimationQualityGateManager(),
            analyticsManager: AnimationAnalyticsManager(),
            themeManager: AnimationThemeManager(),
            uiPolishManager: UIPolishAndRefinementsManager()
        )
    )
    
    @StateObject private var releaseManager = AnimationReleaseManager(
        configuration: ReleaseConfiguration(
            version: "1.3.0",
            buildNumber: "150",
            releaseType: .minor,
            releaseNotes: "Enhanced animation system with improved performance and accessibility features.",
            changelog: [
                ChangelogEntry(
                    type: .feature,
                    title: "Enhanced Animation Performance",
                    description: "Improved frame rates and reduced CPU usage across all animations.",
                    author: "Animation Team",
                    date: Date(),
                    issueNumber: "ANIM-123",
                    breaking: false
                ),
                ChangelogEntry(
                    type: .bugfix,
                    title: "Fixed Accessibility Issues",
                    description: "Resolved VoiceOver navigation issues in animation menus.",
                    author: "Accessibility Team",
                    date: Date(),
                    issueNumber: "ACC-456",
                    breaking: false
                ),
                ChangelogEntry(
                    type: .performance,
                    title: "Optimized Memory Usage",
                    description: "Reduced memory footprint by 20% through better resource management.",
                    author: "Performance Team",
                    date: Date(),
                    issueNumber: "PERF-789",
                    breaking: false
                )
            ],
            artifacts: [],
            deploymentTargets: [
                DeploymentTarget(
                    environment: .staging,
                    configuration: DeploymentConfiguration(
                        enableAutoDeployment: true,
                        enableRollback: true,
                        deploymentStrategy: .blueGreen,
                        healthCheckTimeout: 60.0,
                        maxDeploymentAttempts: 3
                    ),
                    autoDeploy: true
                )
            ]
        ),
        deploymentManager: AnimationDeploymentManager(
            configuration: AnimationDeploymentConfiguration(
                environment: .staging,
                buildConfiguration: BuildConfiguration(
                    scheme: "SiriMacApp",
                    configuration: "Release",
                    destination: "macOS",
                    enableCodeCoverage: true,
                    enableParallelTesting: true,
                    buildSettings: [:]
                ),
                signingConfiguration: nil,
                distributionConfiguration: DistributionConfiguration(
                    method: .development,
                    exportOptions: ExportOptions(
                        method: "development",
                        teamId: "",
                        compileBitcode: false,
                        uploadBitcode: false,
                        uploadSymbols: true,
                        manageVersionAndBuildNumber: true
                    ),
                    uploadConfiguration: nil
                ),
                monitoringConfiguration: MonitoringConfiguration(
                    enableCrashReporting: true,
                    enableAnalytics: true,
                    enablePerformanceMonitoring: true,
                    enableErrorTracking: true,
                    alertConfiguration: AlertConfiguration(
                        enableAlerts: true,
                        alertChannels: [
                            .email("dev@example.com"),
                            .slack("alerts")
                        ],
                        thresholds: AlertThresholds(
                            criticalThreshold: 90.0,
                            warningThreshold: 70.0,
                            infoThreshold: 50.0
                        ),
                        escalationPolicy: EscalationPolicy(
                            autoEscalate: true,
                            levels: [
                                EscalationLevel(
                                    level: 1,
                                    name: "Initial Alert",
                                    channels: [.email("dev@example.com")]
                                ),
                                EscalationLevel(
                                    level: 2,
                                    name: "Escalation",
                                    channels: [.slack("alerts"), .email("team@example.com")]
                                )
                            ]
                        )
                    ),
                    dashboardConfiguration: DashboardConfiguration(
                        enableRealTimeMonitoring: true,
                        refreshInterval: 30.0
                    )
                )
            ),
            ciPipeline: AnimationCIPipeline(
                configuration: CIPipelineConfiguration(
                    environment: .staging,
                    qualityThresholds: QualityThresholds(
                        minimumQualityScore: 85.0,
                        maximumFailedGates: 2,
                        minimumTestCoverage: 80.0,
                        maximumResponseTime: 0.2
                    ),
                    performanceThresholds: PerformanceThresholds(
                        minimumFrameRate: 50.0,
                        maximumCPUUsage: 15.0,
                        maximumMemoryUsage: 150.0,
                        maximumResponseTime: 0.2
                    ),
                    accessibilityThresholds: AccessibilityThresholds(
                        minimumVoiceOverCompliance: 95.0,
                        minimumReducedMotionCompliance: 95.0,
                        minimumHighContrastCompliance: 90.0,
                        minimumKeyboardNavigationCompliance: 95.0
                    ),
                    testConfiguration: TestConfiguration(
                        runUnitTests: true,
                        runIntegrationTests: true,
                        runPerformanceTests: true,
                        runAccessibilityTests: true,
                        runQualityTests: true,
                        generateReports: true
                    )
                ),
                qualityManager: AnimationQualityGateManager(),
                analyticsManager: AnimationAnalyticsManager(),
                themeManager: AnimationThemeManager(),
                uiPolishManager: UIPolishAndRefinementsManager()
            )
        )
    )
    
    @StateObject private var monitoringManager = AnimationMonitoringManager(
        configuration: MonitoringConfiguration(
            enableCrashReporting: true,
            enableAnalytics: true,
            enablePerformanceMonitoring: true,
            enableErrorTracking: true,
            alertConfiguration: AlertConfiguration(
                enableAlerts: true,
                alertChannels: [
                    .email("dev@example.com"),
                    .slack("alerts")
                ],
                thresholds: AlertThresholds(
                    criticalThreshold: 90.0,
                    warningThreshold: 70.0,
                    infoThreshold: 50.0
                ),
                escalationPolicy: EscalationPolicy(
                    autoEscalate: true,
                    levels: [
                        EscalationLevel(
                            level: 1,
                            name: "Initial Alert",
                            channels: [.email("dev@example.com")]
                        ),
                        EscalationLevel(
                            level: 2,
                            name: "Escalation",
                            channels: [.slack("alerts"), .email("team@example.com")]
                        )
                    ]
                )
            ),
            dashboardConfiguration: DashboardConfiguration(
                enableRealTimeMonitoring: true,
                refreshInterval: 30.0
            )
        ),
        analyticsManager: AnimationAnalyticsManager(),
        qualityManager: AnimationQualityGateManager()
    )
    
    @State private var selectedTab = 0
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            headerView
            
            // Tab View
            TabView(selection: $selectedTab) {
                // CI Pipeline Tab
                CIPipelineTabView(ciPipeline: ciPipeline)
                    .tabItem {
                        Image(systemName: "gear")
                        Text("CI Pipeline")
                    }
                    .tag(0)
                
                // Deployment Tab
                DeploymentTabView(deploymentManager: deploymentManager)
                    .tabItem {
                        Image(systemName: "arrow.up.circle")
                        Text("Deployment")
                    }
                    .tag(1)
                
                // Release Management Tab
                ReleaseManagementTabView(releaseManager: releaseManager)
                    .tabItem {
                        Image(systemName: "tag")
                        Text("Releases")
                    }
                    .tag(2)
                
                // Monitoring Tab
                MonitoringTabView(monitoringManager: monitoringManager)
                    .tabItem {
                        Image(systemName: "chart.line.uptrend.xyaxis")
                        Text("Monitoring")
                    }
                    .tag(3)
            }
            .padding()
        }
        .frame(minWidth: 800, minHeight: 600)
        .onAppear {
            monitoringManager.startMonitoring()
        }
        .onDisappear {
            monitoringManager.stopMonitoring()
        }
    }
    
    private var headerView: some View {
        HStack {
            VStack(alignment: .leading) {
                Text("Animation System CI/CD Dashboard")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text("Continuous Integration and Deployment Management")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Status indicators
            HStack(spacing: 16) {
                StatusIndicator(
                    title: "CI Pipeline",
                    status: ciPipeline.isRunning ? .running : (ciPipeline.pipelineResults?.success == true ? .success : .idle)
                )
                
                StatusIndicator(
                    title: "Deployment",
                    status: deploymentManager.isDeploying ? .running : (deploymentManager.deploymentResults?.success == true ? .success : .idle)
                )
                
                StatusIndicator(
                    title: "Monitoring",
                    status: monitoringManager.isMonitoring ? .success : .idle
                )
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .border(Color(NSColor.separatorColor), width: 1)
    }
}

// MARK: - CI Pipeline Tab View

struct CIPipelineTabView: View {
    @ObservedObject var ciPipeline: AnimationCIPipeline
    
    var body: some View {
        VStack(spacing: 16) {
            // Pipeline Controls
            pipelineControlsView
            
            // Pipeline Status
            if let results = ciPipeline.pipelineResults {
                pipelineResultsView(results: results)
            }
            
            // Pipeline Logs
            pipelineLogsView
            
            Spacer()
        }
    }
    
    private var pipelineControlsView: some View {
        VStack(spacing: 12) {
            HStack {
                Text("CI Pipeline")
                    .font(.headline)
                
                Spacer()
                
                Button(action: {
                    Task {
                        await ciPipeline.runPipeline()
                    }
                }) {
                    HStack {
                        Image(systemName: ciPipeline.isRunning ? "stop.circle" : "play.circle")
                        Text(ciPipeline.isRunning ? "Stop Pipeline" : "Run Pipeline")
                    }
                }
                .disabled(ciPipeline.isRunning)
                .buttonStyle(.borderedProminent)
            }
            
            if ciPipeline.isRunning {
                HStack {
                    Text("Current Step:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if let currentStep = ciPipeline.currentStep {
                        Text(currentStep.displayName)
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    
                    Spacer()
                    
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
    
    private func pipelineResultsView(results: CIPipelineResults) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("Pipeline Results")
                    .font(.headline)
                
                Spacer()
                
                HStack {
                    Image(systemName: results.success ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(results.success ? .green : .red)
                    
                    Text(results.success ? "Success" : "Failed")
                        .fontWeight(.medium)
                        .foregroundColor(results.success ? .green : .red)
                }
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ResultCard(
                    title: "Unit Tests",
                    result: results.unitTests,
                    icon: "testtube.2"
                )
                
                ResultCard(
                    title: "Integration Tests",
                    result: results.integrationTests,
                    icon: "link"
                )
                
                ResultCard(
                    title: "Performance Tests",
                    result: results.performanceTests,
                    icon: "speedometer"
                )
                
                ResultCard(
                    title: "Accessibility Tests",
                    result: results.accessibilityTests,
                    icon: "accessibility"
                )
                
                ResultCard(
                    title: "Quality Tests",
                    result: results.qualityTests,
                    icon: "checkmark.shield"
                )
                
                ResultCard(
                    title: "Reports",
                    result: results.reports,
                    icon: "doc.text"
                )
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
    
    private var pipelineLogsView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Pipeline Logs")
                .font(.headline)
            
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 4) {
                    ForEach(ciPipeline.logs, id: \.timestamp) { log in
                        HStack {
                            Text(log.timestamp, style: .time)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .frame(width: 60, alignment: .leading)
                            
                            Text(log.message)
                                .font(.caption)
                                .foregroundColor(log.level.color)
                        }
                    }
                }
            }
            .frame(maxHeight: 200)
            .padding(8)
            .background(Color(NSColor.windowBackgroundColor))
            .cornerRadius(6)
            .border(Color(NSColor.separatorColor), width: 1)
        }
    }
}

// MARK: - Deployment Tab View

struct DeploymentTabView: View {
    @ObservedObject var deploymentManager: AnimationDeploymentManager
    
    var body: some View {
        VStack(spacing: 16) {
            // Deployment Controls
            deploymentControlsView
            
            // Deployment Status
            if let results = deploymentManager.deploymentResults {
                deploymentResultsView(results: results)
            }
            
            // Deployment Logs
            deploymentLogsView
            
            Spacer()
        }
    }
    
    private var deploymentControlsView: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Deployment")
                    .font(.headline)
                
                Spacer()
                
                Button(action: {
                    Task {
                        await deploymentManager.deploy()
                    }
                }) {
                    HStack {
                        Image(systemName: deploymentManager.isDeploying ? "stop.circle" : "arrow.up.circle")
                        Text(deploymentManager.isDeploying ? "Stop Deployment" : "Deploy")
                    }
                }
                .disabled(deploymentManager.isDeploying)
                .buttonStyle(.borderedProminent)
            }
            
            if deploymentManager.isDeploying {
                HStack {
                    Text("Current Step:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if let currentStep = deploymentManager.currentStep {
                        Text(currentStep.displayName)
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    
                    Spacer()
                    
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
    
    private func deploymentResultsView(results: DeploymentResults) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("Deployment Results")
                    .font(.headline)
                
                Spacer()
                
                HStack {
                    Image(systemName: results.success ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(results.success ? .green : .red)
                    
                    Text(results.success ? "Success" : "Failed")
                        .fontWeight(.medium)
                        .foregroundColor(results.success ? .green : .red)
                }
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                DeploymentResultCard(
                    title: "Build",
                    result: results.buildApplication,
                    icon: "hammer"
                )
                
                DeploymentResultCard(
                    title: "Signing",
                    result: results.codeSigning,
                    icon: "key"
                )
                
                DeploymentResultCard(
                    title: "Archive",
                    result: results.createArchive,
                    icon: "archivebox"
                )
                
                DeploymentResultCard(
                    title: "Export",
                    result: results.exportApplication,
                    icon: "square.and.arrow.up"
                )
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
    
    private var deploymentLogsView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Deployment Logs")
                .font(.headline)
            
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 4) {
                    ForEach(deploymentManager.deploymentLogs, id: \.timestamp) { log in
                        HStack {
                            Text(log.timestamp, style: .time)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .frame(width: 60, alignment: .leading)
                            
                            Text(log.message)
                                .font(.caption)
                                .foregroundColor(log.level.color)
                        }
                    }
                }
            }
            .frame(maxHeight: 200)
            .padding(8)
            .background(Color(NSColor.windowBackgroundColor))
            .cornerRadius(6)
            .border(Color(NSColor.separatorColor), width: 1)
        }
    }
}

// MARK: - Release Management Tab View

struct ReleaseManagementTabView: View {
    @ObservedObject var releaseManager: AnimationReleaseManager
    
    var body: some View {
        VStack(spacing: 16) {
            // Release Controls
            releaseControlsView
            
            // Release Status
            if let results = releaseManager.releaseResults {
                releaseResultsView(results: results)
            }
            
            // Release Logs
            releaseLogsView
            
            Spacer()
        }
    }
    
    private var releaseControlsView: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Release Management")
                    .font(.headline)
                
                Spacer()
                
                Button(action: {
                    Task {
                        await releaseManager.createRelease()
                    }
                }) {
                    HStack {
                        Image(systemName: releaseManager.isReleasing ? "stop.circle" : "tag.circle")
                        Text(releaseManager.isReleasing ? "Stop Release" : "Create Release")
                    }
                }
                .disabled(releaseManager.isReleasing)
                .buttonStyle(.borderedProminent)
            }
            
            if releaseManager.isReleasing {
                HStack {
                    Text("Current Step:")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    if let currentStep = releaseManager.currentStep {
                        Text(currentStep)
                            .font(.caption)
                            .fontWeight(.medium)
                    }
                    
                    Spacer()
                    
                    ProgressView()
                        .scaleEffect(0.8)
                }
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
    
    private func releaseResultsView(results: ReleaseResults) -> some View {
        VStack(spacing: 12) {
            HStack {
                Text("Release Results")
                    .font(.headline)
                
                Spacer()
                
                HStack {
                    Image(systemName: results.success ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(results.success ? .green : .red)
                    
                    Text(results.success ? "Success" : "Failed")
                        .fontWeight(.medium)
                        .foregroundColor(results.success ? .green : .red)
                }
            }
            
            LazyVGrid(columns: [
                GridItem(.flexible()),
                GridItem(.flexible())
            ], spacing: 12) {
                ReleaseResultCard(
                    title: "Validation",
                    result: results.preReleaseValidation,
                    icon: "checkmark.shield"
                )
                
                ReleaseResultCard(
                    title: "Version",
                    result: results.versionManagement,
                    icon: "number"
                )
                
                ReleaseResultCard(
                    title: "Release Notes",
                    result: results.generateReleaseNotes,
                    icon: "doc.text"
                )
                
                ReleaseResultCard(
                    title: "Changelog",
                    result: results.generateChangelog,
                    icon: "list.bullet"
                )
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
    
    private var releaseLogsView: some View {
        VStack(alignment: .leading, spacing: 8) {
            releaseLogsHeader
            releaseLogsContent
        }
    }
    
    private var releaseLogsHeader: some View {
        Text("Release Logs")
            .font(.headline)
    }
    
    private var releaseLogsContent: some View {
        ScrollView {
            LazyVStack(alignment: .leading, spacing: 4) {
                ForEach(Array(releaseManager.releaseLogs.enumerated()), id: \.element.id) { _, log in
                    releaseLogRow(log)
                }
            }
        }
        .frame(maxHeight: 200)
        .padding(8)
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(6)
        .border(Color(NSColor.separatorColor), width: 1)
    }
    
    private func releaseLogRow(_ log: ReleaseLog) -> some View {
        HStack {
            Text(log.timestamp, style: .time)
                .font(.caption2)
                .foregroundColor(.secondary)
                .frame(width: 60, alignment: .leading)
            
            Text(log.message)
                .font(.caption)
                .foregroundColor(log.level.color)
        }
    }
}

// MARK: - Monitoring Tab View

struct MonitoringTabView: View {
    @ObservedObject var monitoringManager: AnimationMonitoringManager
    
    var body: some View {
        VStack(spacing: 16) {
            // Monitoring Controls
            monitoringControlsView
            
            // Current Metrics
            currentMetricsView
            
            // Active Alerts
            activeAlertsView
            
            // Monitoring Logs
            monitoringLogsView
            
            Spacer()
        }
    }
    
    private var monitoringControlsView: some View {
        VStack(spacing: 12) {
            HStack {
                Text("Monitoring")
                    .font(.headline)
                
                Spacer()
                
                Button(action: {
                    if monitoringManager.isMonitoring {
                        monitoringManager.stopMonitoring()
                    } else {
                        monitoringManager.startMonitoring()
                    }
                }) {
                    HStack {
                        Image(systemName: monitoringManager.isMonitoring ? "stop.circle" : "play.circle")
                        Text(monitoringManager.isMonitoring ? "Stop Monitoring" : "Start Monitoring")
                    }
                }
                .buttonStyle(.borderedProminent)
            }
            
            HStack {
                Text("Status:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Text(monitoringManager.isMonitoring ? "Active" : "Inactive")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(monitoringManager.isMonitoring ? .green : .orange)
                
                Spacer()
                
                Text("Active Alerts: \(monitoringManager.activeAlerts.count)")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
    
    private var currentMetricsView: some View {
        VStack(spacing: 12) {
            Text("Current Metrics")
                .font(.headline)
            
            metricsGrid
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
    
    private var metricsGrid: some View {
        LazyVGrid(columns: [
            GridItem(.flexible()),
            GridItem(.flexible()),
            GridItem(.flexible())
        ], spacing: 12) {
            frameRateCard
            responseTimeCard
            cpuUsageCard
            throughputCard
            errorRateCard
            qualityScoreCard
        }
    }
    
    private var frameRateCard: some View {
        DashboardMetricCard(
            title: "Frame Rate",
            value: String(format: "%.1f", monitoringManager.currentMetrics.performance.frameRate),
            unit: "FPS",
            icon: "speedometer",
            color: monitoringManager.currentMetrics.performance.frameRate >= 50 ? .green : .orange
        )
    }
    
    private var responseTimeCard: some View {
        DashboardMetricCard(
            title: "Response Time",
            value: String(format: "%.3f", monitoringManager.currentMetrics.performance.responseTime),
            unit: "s",
            icon: "clock",
            color: monitoringManager.currentMetrics.performance.responseTime <= 0.2 ? .green : .orange
        )
    }
    
    private var cpuUsageCard: some View {
        DashboardMetricCard(
            title: "CPU Usage",
            value: String(format: "%.1f", monitoringManager.currentMetrics.performance.cpuUsage),
            unit: "%",
            icon: "cpu",
            color: monitoringManager.currentMetrics.performance.cpuUsage <= 15 ? .green : .orange
        )
    }
    
    private var throughputCard: some View {
        DashboardMetricCard(
            title: "Throughput",
            value: String(format: "%.1f", monitoringManager.currentMetrics.performance.throughput),
            unit: "ops/s",
            icon: "arrow.up.arrow.down",
            color: monitoringManager.currentMetrics.performance.throughput >= 100 ? .green : .orange
        )
    }
    
    private var errorRateCard: some View {
        DashboardMetricCard(
            title: "Error Rate",
            value: String(format: "%.2f", monitoringManager.currentMetrics.errors.errorRate),
            unit: "%",
            icon: "exclamationmark.triangle",
            color: monitoringManager.currentMetrics.errors.errorRate <= 5 ? .green : .red
        )
    }
    
    private var qualityScoreCard: some View {
        DashboardMetricCard(
            title: "Quality Score",
            value: String(format: "%.1f", monitoringManager.currentMetrics.quality?.accessibilityScore ?? 0),
            unit: "%",
            icon: "checkmark.shield",
            color: monitoringManager.currentMetrics.quality?.accessibilityScore ?? 0 >= 85 ? .green : .orange
        )
    }
    
    private var activeAlertsView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Active Alerts (\(monitoringManager.activeAlerts.count))")
                .font(.headline)
            
            if monitoringManager.activeAlerts.isEmpty {
                Text("No active alerts")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding()
            } else {
                ScrollView {
                    LazyVStack(spacing: 8) {
                        ForEach(monitoringManager.activeAlerts, id: \.id) { alert in
                            AlertCard(alert: alert)
                        }
                    }
                }
                .frame(maxHeight: 200)
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
    
    private var monitoringLogsView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Monitoring Logs")
                .font(.headline)
            
            ScrollView {
                LazyVStack(alignment: .leading, spacing: 4) {
                    ForEach(monitoringManager.monitoringLogs) { log in
                        HStack {
                            Text(log.timestamp, style: .time)
                                .font(.caption2)
                                .foregroundColor(.secondary)
                                .frame(width: 60, alignment: .leading)
                            
                            Text(log.message)
                                .font(.caption)
                                .foregroundColor(log.level.color)
                        }
                    }
                }
            }
            .frame(maxHeight: 200)
            .padding(8)
            .background(Color(NSColor.windowBackgroundColor))
            .cornerRadius(6)
            .border(Color(NSColor.separatorColor), width: 1)
        }
    }
}

// MARK: - Supporting Views

struct StatusIndicator: View {
    let title: String
    let status: StatusType
    
    enum StatusType {
        case idle
        case running
        case success
        case error
    }
    
    var body: some View {
        HStack(spacing: 4) {
            Circle()
                .fill(status.color)
                .frame(width: 8, height: 8)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

extension StatusIndicator.StatusType {
    var color: Color {
        switch self {
        case .idle: return .gray
        case .running: return .blue
        case .success: return .green
        case .error: return .red
        }
    }
}

struct ResultCard: View {
    let title: String
    let result: Any?
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                
                Spacer()
                
                if let result = result {
                    Image(systemName: getSuccess(result) ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(getSuccess(result) ? .green : .red)
                }
            }
            
            if let result = result {
                Text(getDetails(result))
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(6)
        .border(Color(NSColor.separatorColor), width: 1)
    }
    
    private func getSuccess(_ result: Any) -> Bool {
        if let testResult = result as? CITestResult {
            return testResult.success
        } else if let performanceResult = result as? CIPerformanceTestResult {
            return performanceResult.success
        } else if let accessibilityResult = result as? CIAccessibilityTestResult {
            return accessibilityResult.success
        } else if let qualityResult = result as? CIQualityTestResult {
            return qualityResult.success
        } else if let reportResult = result as? CIReportResult {
            return reportResult.success
        }
        return false
    }
    
    private func getDetails(_ result: Any) -> String {
        if let testResult = result as? CITestResult {
            return "\(testResult.passedTests) passed, \(testResult.failedTests) failed"
        } else if let performanceResult = result as? CIPerformanceTestResult {
            return String(format: "%.1f FPS, %.3fs", performanceResult.averageFrameRate, performanceResult.averageResponseTime)
        } else if let accessibilityResult = result as? CIAccessibilityTestResult {
            return String(format: "%.1f%% compliance", accessibilityResult.voiceOverCompliance)
        } else if let qualityResult = result as? CIQualityTestResult {
            return String(format: "%.1f%% score", qualityResult.qualityScore)
        } else if result is CIReportResult {
            return "Reports generated"
        }
        return "Unknown result"
    }
}

struct DeploymentResultCard: View {
    let title: String
    let result: Any?
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                
                Spacer()
                
                if let result = result {
                    Image(systemName: getSuccess(result) ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(getSuccess(result) ? .green : .red)
                }
            }
            
            if let result = result {
                Text(getDetails(result))
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(6)
        .border(Color(NSColor.separatorColor), width: 1)
    }
    
    private func getSuccess(_ result: Any) -> Bool {
        if let buildResult = result as? BuildApplicationResult {
            return buildResult.success
        } else if let signingResult = result as? CodeSigningResult {
            return signingResult.success
        } else if let archiveResult = result as? CreateArchiveResult {
            return archiveResult.success
        } else if let exportResult = result as? ExportApplicationResult {
            return exportResult.success
        }
        return false
    }
    
    private func getDetails(_ result: Any) -> String {
        if let buildResult = result as? BuildApplicationResult {
            return String(format: "%.1f MB", buildResult.buildSize)
        } else if let signingResult = result as? CodeSigningResult {
            return signingResult.certificateName
        } else if let archiveResult = result as? CreateArchiveResult {
            return String(format: "%.1f MB", archiveResult.archiveSize)
        } else if let exportResult = result as? ExportApplicationResult {
            return String(format: "%.1f MB", exportResult.exportSize)
        }
        return "Unknown result"
    }
}

struct ReleaseResultCard: View {
    let title: String
    let result: Any?
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.blue)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                
                Spacer()
                
                if let result = result {
                    Image(systemName: getSuccess(result) ? "checkmark.circle.fill" : "xmark.circle.fill")
                        .foregroundColor(getSuccess(result) ? .green : .red)
                }
            }
            
            if let result = result {
                Text(getDetails(result))
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(6)
        .border(Color(NSColor.separatorColor), width: 1)
    }
    
    private func getSuccess(_ result: Any) -> Bool {
        if let validationResult = result as? PreReleaseValidationResult {
            return validationResult.success
        } else if let versionResult = result as? VersionManagementResult {
            return versionResult.success
        } else if let releaseNotesResult = result as? GenerateReleaseNotesResult {
            return releaseNotesResult.success
        } else if let changelogResult = result as? GenerateChangelogResult {
            return changelogResult.success
        }
        return false
    }
    
    private func getDetails(_ result: Any) -> String {
        if result is PreReleaseValidationResult {
            return "Configuration validated"
        } else if let versionResult = result as? VersionManagementResult {
            return "v\(versionResult.version) (\(versionResult.buildNumber))"
        } else if result is GenerateReleaseNotesResult {
            return "Release notes generated"
        } else if result is GenerateChangelogResult {
            return "Changelog generated"
        }
        return "Unknown result"
    }
}

struct DashboardMetricCard: View {
    let title: String
    let value: String
    let unit: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                
                Text(title)
                    .font(.caption)
                    .fontWeight(.medium)
                
                Spacer()
            }
            
            HStack(alignment: .bottom, spacing: 4) {
                Text(value)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(color)
                
                Text(unit)
                    .font(.caption)
                    .foregroundColor(.secondary)
                
                Spacer()
            }
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(6)
        .border(Color(NSColor.separatorColor), width: 1)
    }
}

struct AlertCard: View {
    let alert: Alert
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                if #available(macOS 14.0, *) {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color(alert.type.color).opacity(0.2))
                        .frame(width: 8, height: 32)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color(alert.type.color), lineWidth: 1)
                        )
                } else {
                    RoundedRectangle(cornerRadius: 4)
                        .fill(Color.gray.opacity(0.2))
                        .frame(width: 8, height: 32)
                        .overlay(
                            RoundedRectangle(cornerRadius: 4)
                                .stroke(Color.gray, lineWidth: 1)
                        )
                }
                Image(systemName: alert.severity.icon)
                    .foregroundColor(Color(alert.severity.color))
                
                Text(alert.title)
                    .font(.caption)
                    .fontWeight(.medium)
                
                Spacer()
                
                Text(alert.timestamp, style: .time)
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
            
            Text(alert.message)
                .font(.caption2)
                .foregroundColor(.secondary)
            
            HStack {
                Text(alert.type.displayName)
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.gray.opacity(0.2))
                    .foregroundColor(Color.gray)
                
                Text(alert.severity.displayName)
                    .font(.caption2)
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.gray.opacity(0.2))
                    .foregroundColor(Color.gray)
                
                Spacer()
            }
        }
        .padding()
        .background(Color(NSColor.windowBackgroundColor))
        .cornerRadius(6)
        .border(Color(alert.severity.color), width: 1)
    }
}

// MARK: - Extensions

extension CIPipelineStep {
    var displayName: String {
        switch self {
        case .environmentSetup: return "Environment Setup"
        case .unitTests: return "Unit Tests"
        case .integrationTests: return "Integration Tests"
        case .performanceTests: return "Performance Tests"
        case .accessibilityTests: return "Accessibility Tests"
        case .qualityTests: return "Quality Tests"
        case .generateReports: return "Generate Reports"
        }
    }
}

extension DeploymentStep {
    var displayName: String {
        switch self {
        case .preDeploymentValidation: return "Pre-deployment Validation"
        case .buildApplication: return "Build Application"
        case .codeSigning: return "Code Signing"
        case .createArchive: return "Create Archive"
        case .exportApplication: return "Export Application"
        case .uploadApplication: return "Upload Application"
        case .postDeploymentSetup: return "Post-deployment Setup"
        }
    }
}

extension CILogLevel {
    var color: Color {
        switch self {
        case .info: return .primary
        case .success: return .green
        case .warning: return .orange
        case .error: return .red
        }
    }
}

extension DeploymentLogLevel {
    var color: Color {
        switch self {
        case .info: return .primary
        case .success: return .green
        case .warning: return .orange
        case .error: return .red
        }
    }
}

extension MonitoringLogLevel {
    var color: Color {
        switch self {
        case .debug: return .secondary
        case .info: return .primary
        case .success: return .green
        case .warning: return .orange
        case .error: return .red
        }
    }
}

// AlertSeverity extensions are defined in ProductionAlertManager.swift
// Using shared AlertSeverity extensions

extension AlertType {
    var color: Color {
        switch self {
        case .performance: return .blue
        case .error: return .red
        case .quality: return .green
        case .accessibility: return .purple
        case .userFeedback: return .orange
        case .health: return .green
        case .security: return .red
        }
    }
} 