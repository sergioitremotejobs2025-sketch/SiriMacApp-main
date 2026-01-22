import SwiftUI

struct SettingsView: View {
    @StateObject private var appSettings = AppSettings.shared
    @EnvironmentObject var globalAccessibilityManager: GlobalAccessibilityManager
    @Environment(\.dismiss) private var dismiss
    
    @State private var selectedTab: String? = "permissions"
    @State private var showingResetAlert = false
    @State private var qualityAssurance: AnimationQualityAssurance?
    
    var body: some View {
        NavigationView {
            sidebarView
            defaultContentView
        }
        .frame(minWidth: 800, minHeight: 600)
        .navigationTitle("Settings")
        .accessibilityLabel("Settings Window")
        .accessibilityIdentifier("SettingsWindow")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Done") {
                    dismiss()
                }
                .accessibilityLabel("Close Settings")
                .accessibilityIdentifier("DoneButton")
            }
            
            ToolbarItem(placement: .automatic) {
                Button("Reset to Defaults") {
                    showingResetAlert = true
                }
                .foregroundColor(.red)
                .accessibilityLabel("Reset All Settings to Defaults")
                .accessibilityHint("This will reset all settings to their default values.")
                .accessibilityIdentifier("ResetAllButton")
            }
        }
        .alert("Reset Settings", isPresented: $showingResetAlert) {
            Button("Cancel", role: .cancel) { }
                .accessibilityLabel("Cancel Reset")
                .accessibilityIdentifier("CancelResetButton")
            Button("Reset", role: .destructive) {
                appSettings.resetToDefaults()
            }
            .accessibilityLabel("Confirm Reset All Settings")
            .accessibilityIdentifier("ConfirmResetButton")
        } message: {
            Text("This will reset all settings to their default values. This action cannot be undone.")
                .accessibilityLabel("Reset Warning Message")
                .accessibilityIdentifier("ResetWarningMessage")
        }
        .onAppear {
            setupQualityAssurance()
        }
    }
    
    private var sidebarView: some View {
        NavigationStack {
            List {
                settingsButtonsSection
            }
            .navigationDestination(for: String.self) { tab in
                destinationView(for: tab)
            }
        }
        .listStyle(SidebarListStyle())
        .frame(minWidth: 200)
        .accessibilityLabel("Settings Sidebar")
        .accessibilityIdentifier("SettingsSidebar")
    }
    
    private var settingsButtonsSection: some View {
        Section("Settings") {
            sidebarButton(title: "Accessibility", tab: "accessibility", label: "Accessibility Settings")
            sidebarButton(title: "Appearance", tab: "ui", label: "Appearance Settings")
            sidebarButton(title: "User Preferences", tab: "userprefs", label: "User Preferences Settings")
            sidebarButton(title: "UI Polish", tab: "uipolish", label: "UI Polish Settings")
            sidebarButton(title: "Menu Customization", tab: "menucustom", label: "Menu Customization Settings")
            sidebarButton(title: "Privacy", tab: "privacy", label: "Privacy Settings")
            sidebarButton(title: "Animation Theme", tab: "animtheme", label: "Animation Theme Settings")
            sidebarButton(title: "Analytics Dashboard", tab: "analytics", label: "Animation Analytics Dashboard")
        }
    }
    
    private func sidebarButton(title: String, tab: String, label: String) -> some View {
        Button(title) {
            selectedTab = tab
        }
        .accessibilityLabel(label)
    }
    
    @ViewBuilder
    private func destinationView(for tab: String) -> some View {
        switch tab {
        case "accessibility":
            AccessibilitySettingsView()
        case "ui":
            UISettingsView()
        case "userprefs":
            PrivacySettingsView()
        case "uipolish":
            UIPolishSettingsView()
        case "menucustom":
            MenuCustomizationSettingsView(appSettings: appSettings)
        case "privacy":
            PrivacySettingsView()
        case "animtheme":
            AnimationThemeSettingsView()
        case "analytics":
            AnimationAnalyticsDashboardView()
        default:
            EmptyView()
        }
    }
    
    private var defaultContentView: some View {
        PermissionSettingsView()
    }
    
    private var settingsSection: some View {
        Section("Settings") {
            Button("Permissions") {
                selectedTab = "permissions"
            }
            .accessibilityLabel("Permissions Settings")
            .accessibilityIdentifier("SidebarPermissions")
            
            Button("Accessibility") {
                selectedTab = "accessibility"
            }
            .accessibilityLabel("Accessibility Settings")
            .accessibilityIdentifier("SidebarAccessibility")
            
            Button("Appearance") {
                selectedTab = "ui"
            }
            .accessibilityLabel("Appearance Settings")
            .accessibilityIdentifier("SidebarAppearance")
            
            Button("User Preferences") {
                selectedTab = "userprefs"
            }
            .accessibilityLabel("User Preferences Settings")
            .accessibilityIdentifier("SidebarUserPreferences")
            
            Button("UI Polish") {
                selectedTab = "uipolish"
            }
            .accessibilityLabel("UI Polish Settings")
            .accessibilityIdentifier("SidebarUIPolish")
            
            Button("Menu Customization") {
                selectedTab = "menucustom"
            }
            .accessibilityLabel("Menu Customization Settings")
            .accessibilityIdentifier("SidebarMenuCustomization")
            
            Button("Privacy") {
                selectedTab = "privacy"
            }
            .accessibilityLabel("Privacy Settings")
            .accessibilityIdentifier("SidebarPrivacy")
            
            Button("Animation Theme") {
                selectedTab = "animtheme"
            }
            .accessibilityLabel("Animation Theme Settings")
            .accessibilityIdentifier("SidebarAnimationTheme")
            
            Button("Analytics Dashboard") {
                selectedTab = "analytics"
            }
            .accessibilityLabel("Animation Analytics Dashboard")
            .accessibilityIdentifier("SidebarAnalytics")
        }
    }
    
    private var diagnosticsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Diagnostics")
                .font(.headline)
                .padding(.horizontal)
            
            NavigationLink(destination: AnimationPerformanceDashboardView(performanceMonitor: AnimationPerformanceMonitor(voiceOverManager: VoiceOverManager()))) {
                Label("Animation Performance", systemImage: "waveform.path.ecg")
                    .accessibilityLabel("Animation Performance Dashboard")
            }
            
            NavigationLink(destination: AnimationFeedbackView(feedbackCollector: AnimationFeedbackCollector(voiceOverManager: VoiceOverManager(), performanceMonitor: AnimationPerformanceMonitor(voiceOverManager: VoiceOverManager())))) {
                Label("Animation Feedback", systemImage: "message.circle")
                    .accessibilityLabel("Animation Feedback")
            }
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
    }
    
    private var feedbackSection: some View {
        Section("Feedback & Support") {
            NavigationLink(destination: AnimationFeedbackView(feedbackCollector: AnimationFeedbackCollector(voiceOverManager: VoiceOverManager(), performanceMonitor: AnimationPerformanceMonitor(voiceOverManager: VoiceOverManager())))) {
                Label("Animation Feedback", systemImage: "message.circle")
                    .accessibilityLabel("Animation Feedback")
            }
        }
    }
    
    // MARK: - Quality Assurance Setup
    
    private func setupQualityAssurance() {
        // Initialize quality assurance if not already done
        // Note: This will be implemented when the quality assurance system is properly integrated
        if qualityAssurance == nil {
            // TODO: Implement proper quality assurance initialization
            // qualityAssurance = AnimationQualityAssurance(...)
        }
    }
}

// MARK: - Permission Settings View

struct PermissionSettingsView: View {
    @StateObject private var appSettings = AppSettings.shared
    @EnvironmentObject var globalAccessibilityManager: GlobalAccessibilityManager
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                // Header
                VStack(alignment: .leading, spacing: 8) {
                    Text("Accessibility Permissions")
                        .font(.title)
                        .fontWeight(.bold)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("PermissionsHeader")
                    
                    Text("Manage accessibility permissions and monitoring settings")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .accessibilityLabel("Permissions description")
                        .accessibilityIdentifier("PermissionsDescription")
                }
                
                // Current Permission Status
                PermissionStatusCard(appSettings: appSettings)
                
                // Permission Statistics
                PermissionStatisticsCard(appSettings: appSettings)
                
                // Permission Settings
                PermissionSettingsCard(appSettings: appSettings)
                
                Spacer()
            }
            .padding()
        }
        .accessibilityIdentifier("PermissionSettingsView")
    }
}

struct PermissionStatusCard: View {
    @ObservedObject var appSettings: AppSettings
    @EnvironmentObject var globalAccessibilityManager: GlobalAccessibilityManager
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            headerSection
            statusDetailsSection
            deniedPermissionWarning
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Permission Status Card")
        .accessibilityIdentifier("PermissionStatusCard")
    }
    
    private var headerSection: some View {
        HStack {
            Image(systemName: "checkmark.shield")
                .font(.title2)
                .foregroundColor(.green)
                .accessibilityHidden(true)
            
            Text("Current Permission Status")
                .font(.headline)
                .fontWeight(.semibold)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("PermissionStatusHeader")
            
            Spacer()
            
            Button("Check Status") {
                checkPermissionStatus()
            }
            .buttonStyle(.bordered)
            .accessibilityLabel("Check Permission Status")
            .accessibilityHint("Check current accessibility permission status")
            .accessibilityIdentifier("CheckPermissionButton")
        }
    }
    
    private var statusDetailsSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            statusRow
            lastCheckRow
        }
    }
    
    private var statusRow: some View {
        HStack {
            Text("Status:")
                .font(.subheadline)
                .fontWeight(.medium)
                .accessibilityLabel("Permission status")
                .accessibilityIdentifier("StatusLabel")
            
            Spacer()
            
            Text(appSettings.accessibilityPermissionStatus.displayName)
                .font(.subheadline)
                .foregroundColor(appSettings.accessibilityPermissionStatus == .granted ? .green : .red)
                .accessibilityLabel("Permission status is \(appSettings.accessibilityPermissionStatus.displayName)")
                .accessibilityIdentifier("StatusValue")
        }
    }
    
    @ViewBuilder
    private var lastCheckRow: some View {
        if let lastCheck = appSettings.lastPermissionCheckDate {
            HStack {
                Text("Last Check:")
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .accessibilityLabel("Last permission check")
                    .accessibilityIdentifier("LastCheckLabel")
                
                Spacer()
                
                Text(lastCheck, style: .relative)
                    .font(.subheadline)
                    .foregroundColor(.secondary)
                    .accessibilityLabel("Last checked \(lastCheck, style: .relative)")
                    .accessibilityIdentifier("LastCheckValue")
            }
        }
    }
    
    @ViewBuilder
    private var deniedPermissionWarning: some View {
        if appSettings.accessibilityPermissionStatus == .denied {
            VStack(alignment: .leading, spacing: 8) {
                Text("Permission Denied")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.red)
                    .accessibilityLabel("Permission denied warning")
                    .accessibilityIdentifier("PermissionDeniedWarning")
                
                Text("To enable global hotkey functionality, please grant accessibility permissions in System Settings.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .accessibilityLabel("Permission denied explanation")
                    .accessibilityIdentifier("PermissionDeniedExplanation")
                
                Button("Open System Settings") {
                    openSystemSettings()
                }
                .buttonStyle(.borderedProminent)
                .accessibilityLabel("Open System Settings")
                .accessibilityHint("Opens System Settings to grant accessibility permissions")
                .accessibilityIdentifier("OpenSystemSettingsButton")
            }
            .padding()
            .background(Color.red.opacity(0.1))
            .cornerRadius(8)
        }
    }
    
    private func checkPermissionStatus() {
        let hasPermission = globalAccessibilityManager.checkAccessibilityPermission()
        let status: PermissionStatus = hasPermission ? .granted : .denied
        appSettings.updatePermissionStatus(status)
    }
    
    private func openSystemSettings() {
        let url = URL(string: "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility")!
        NSWorkspace.shared.open(url)
    }
}

struct PermissionStatisticsCard: View {
    @ObservedObject var appSettings: AppSettings
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            headerView
            statisticsContent
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Permission Statistics Card")
        .accessibilityIdentifier("PermissionStatisticsCard")
    }
    
    private var headerView: some View {
        HStack {
            Image(systemName: "chart.bar")
                .font(.title2)
                .foregroundColor(.blue)
                .accessibilityHidden(true)
            
            Text("Permission Statistics")
                .font(.headline)
                .fontWeight(.semibold)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("StatisticsHeader")
            
            Spacer()
            
            Button("Reset") {
                appSettings.resetPermissionStatistics()
            }
            .buttonStyle(.bordered)
            .foregroundColor(.red)
            .accessibilityLabel("Reset Statistics")
            .accessibilityHint("Reset all permission statistics to zero")
            .accessibilityIdentifier("ResetStatisticsButton")
        }
    }
    
    @ViewBuilder
    private var statisticsContent: some View {
        let stats = appSettings.getPermissionStatistics()
        VStack(spacing: 12) {
            HStack {
                PermissionStatItem(title: "Requests", value: "\(stats.requestCount)", color: .blue)
                PermissionStatItem(title: "Granted", value: "\(stats.grantedCount)", color: .green)
                PermissionStatItem(title: "Denied", value: "\(stats.deniedCount)", color: .red)
            }
            
            if stats.requestCount > 0 {
                HStack {
                    PermissionStatItem(title: "Success Rate", value: String(format: "%.1f%%", stats.successRate), color: .green)
                    PermissionStatItem(title: "Denial Rate", value: String(format: "%.1f%%", stats.denialRate), color: .red)
                }
            }
        }
    }
}

struct PermissionStatItem: View {
    let title: String
    let value: String
    let color: Color
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
                .accessibilityLabel("\(title): \(value)")
                .accessibilityIdentifier("StatValue_\(title)")
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
                .accessibilityHidden(true)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 8)
        .background(color.opacity(0.1))
        .cornerRadius(8)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title) statistic")
        .accessibilityIdentifier("StatItem_\(title)")
    }
}

struct PermissionSettingsCard: View {
    @ObservedObject var appSettings: AppSettings
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            headerView
            settingsContent
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Permission Settings Card")
        .accessibilityIdentifier("PermissionSettingsCard")
        .onChange(of: appSettings.showPermissionStatusInSettings) { _ in
            appSettings.saveSettings()
        }
        .onChange(of: appSettings.autoCheckPermissionsOnLaunch) { _ in
            appSettings.saveSettings()
        }
        .onChange(of: appSettings.showPermissionNotifications) { _ in
            appSettings.saveSettings()
        }
        .onChange(of: appSettings.permissionCheckInterval) { _ in
            appSettings.saveSettings()
        }
    }
    
    private var headerView: some View {
        HStack {
            Image(systemName: "gear")
                .font(.title2)
                .foregroundColor(.blue)
                .accessibilityHidden(true)
            
            Text("Permission Settings")
                .font(.headline)
                .fontWeight(.semibold)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("PermissionSettingsHeader")
        }
    }
    
    private var settingsContent: some View {
        VStack(spacing: 12) {
            showPermissionStatusToggle
            autoCheckPermissionsToggle
            showPermissionNotificationsToggle
            permissionCheckIntervalSection
        }
    }
    
    private var showPermissionStatusToggle: some View {
        Toggle("Show permission status in settings", isOn: $appSettings.showPermissionStatusInSettings)
            .accessibilityLabel("Show permission status in settings")
            .accessibilityHint("Display permission status in the settings interface")
            .accessibilityIdentifier("ShowPermissionStatusToggle")
    }
    
    private var autoCheckPermissionsToggle: some View {
        Toggle("Auto-check permissions on launch", isOn: $appSettings.autoCheckPermissionsOnLaunch)
            .accessibilityLabel("Auto-check permissions on launch")
            .accessibilityHint("Automatically check permissions when the app launches")
            .accessibilityIdentifier("AutoCheckPermissionsToggle")
    }
    
    private var showPermissionNotificationsToggle: some View {
        Toggle("Show permission notifications", isOn: $appSettings.showPermissionNotifications)
            .accessibilityLabel("Show permission notifications")
            .accessibilityHint("Display notifications about permission status changes")
            .accessibilityIdentifier("ShowPermissionNotificationsToggle")
    }
    
    private var permissionCheckIntervalSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Permission check interval")
                .font(.subheadline)
                .fontWeight(.medium)
                .accessibilityLabel("Permission check interval")
                .accessibilityIdentifier("CheckIntervalLabel")
            
            HStack {
                Slider(value: $appSettings.permissionCheckInterval, in: 1...30, step: 1)
                    .accessibilityLabel("Permission check interval slider")
                    .accessibilityHint("Adjust how often to check permission status")
                    .accessibilityIdentifier("CheckIntervalSlider")
                Text("\(Int(appSettings.permissionCheckInterval))s")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(width: 40)
                    .accessibilityLabel("\(Int(appSettings.permissionCheckInterval)) seconds")
                    .accessibilityIdentifier("CheckIntervalValue")
            }
        }
    }
}

// MARK: - Accessibility Settings View

struct AccessibilitySettingsView: View {
    @StateObject private var appSettings = AppSettings.shared
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                VStack(alignment: .leading, spacing: 8) {
                    Text("Global Accessibility")
                        .font(.title)
                        .fontWeight(.bold)
                        .accessibilityAddTraits(.isHeader)
                        .accessibilityIdentifier("AccessibilityHeader")
                    
                    Text("Configure global hotkey and floating menu settings")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .accessibilityLabel("Accessibility settings description")
                        .accessibilityIdentifier("AccessibilityDescription")
                }
                
                VStack(spacing: 12) {
                    Toggle("Enable global hotkey", isOn: $appSettings.globalHotkeyEnabled)
                        .accessibilityLabel("Enable global hotkey")
                        .accessibilityHint("Enable or disable the global hotkey for quick access")
                        .accessibilityIdentifier("GlobalHotkeyToggle")
                    
                    Toggle("Enable floating menu", isOn: $appSettings.floatingMenuEnabled)
                        .accessibilityLabel("Enable floating menu")
                        .accessibilityHint("Enable or disable the floating menu interface")
                        .accessibilityIdentifier("FloatingMenuToggle")
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Menu animation duration")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .accessibilityLabel("Menu animation duration")
                            .accessibilityIdentifier("AnimationDurationLabel")
                        
                        HStack {
                            Slider(value: $appSettings.menuAnimationDuration, in: 0.1...1.0, step: 0.1)
                                .accessibilityLabel("Menu animation duration slider")
                                .accessibilityHint("Adjust the speed of menu animations")
                                .accessibilityIdentifier("AnimationDurationSlider")
                            Text("\(appSettings.menuAnimationDuration, specifier: "%.1f")s")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .frame(width: 40)
                                .accessibilityLabel("\(appSettings.menuAnimationDuration, specifier: "%.1f") seconds")
                                .accessibilityIdentifier("AnimationDurationValue")
                        }
                    }
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Menu auto-hide delay")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .accessibilityLabel("Menu auto-hide delay")
                            .accessibilityIdentifier("AutoHideDelayLabel")
                        
                        HStack {
                            Slider(value: $appSettings.menuAutoHideDelay, in: 1...10, step: 1)
                                .accessibilityLabel("Menu auto-hide delay slider")
                                .accessibilityHint("Adjust how long the menu stays visible before hiding")
                                .accessibilityIdentifier("AutoHideDelaySlider")
                            Text("\(Int(appSettings.menuAutoHideDelay))s")
                                .font(.caption)
                                .foregroundColor(.secondary)
                                .frame(width: 40)
                                .accessibilityLabel("\(Int(appSettings.menuAutoHideDelay)) seconds")
                                .accessibilityIdentifier("AutoHideDelayValue")
                        }
                    }
                }
                .padding()
                .background(Color(NSColor.controlBackgroundColor))
                .cornerRadius(12)
                .overlay(
                    RoundedRectangle(cornerRadius: 12)
                        .stroke(Color.gray.opacity(0.2), lineWidth: 1)
                )
                .accessibilityElement(children: .combine)
                .accessibilityLabel("Accessibility Settings Panel")
                .accessibilityIdentifier("AccessibilitySettingsPanel")
                .onChange(of: appSettings.globalHotkeyEnabled) { _ in
                    appSettings.saveSettings()
                }
                .onChange(of: appSettings.floatingMenuEnabled) { _ in
                    appSettings.saveSettings()
                }
                .onChange(of: appSettings.menuAnimationDuration) { _ in
                    appSettings.saveSettings()
                }
                .onChange(of: appSettings.menuAutoHideDelay) { _ in
                    appSettings.saveSettings()
                }
                
                Spacer()
            }
            .padding()
        }
        .accessibilityIdentifier("AccessibilitySettingsView")
    }
}

// MARK: - UI Settings View

struct UISettingsView: View {
    @StateObject private var appSettings = AppSettings.shared
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                headerSection
                appearanceSettingsPanel
                Spacer()
            }
            .padding()
        }
        .accessibilityIdentifier("UISettingsView")
    }
    
    // MARK: - View Components
    
    private var headerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Appearance")
                .font(.title)
                .fontWeight(.bold)
                .accessibilityAddTraits(.isHeader)
                .accessibilityIdentifier("AppearanceHeader")
            
            Text("Customize the app's appearance and behavior")
                .font(.subheadline)
                .foregroundColor(.secondary)
                .accessibilityLabel("Appearance settings description")
                .accessibilityIdentifier("AppearanceDescription")
        }
    }
    
    private var appearanceSettingsPanel: some View {
        VStack(spacing: 12) {
            themePickerSection
            accentColorSection
            showStatusBarToggle
            enableAnimationsToggle
            windowOpacitySection
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
        .accessibilityElement(children: .combine)
        .accessibilityLabel("Appearance Settings Panel")
        .accessibilityIdentifier("AppearanceSettingsPanel")
        .onChange(of: appSettings.theme) { _ in
            appSettings.saveSettings()
        }
        .onChange(of: appSettings.accentColor) { _ in
            appSettings.saveSettings()
        }
        .onChange(of: appSettings.showStatusBar) { _ in
            appSettings.saveSettings()
        }
        .onChange(of: appSettings.enableAnimations) { _ in
            appSettings.saveSettings()
        }
        .onChange(of: appSettings.windowOpacity) { _ in
            appSettings.saveSettings()
        }
    }
    
    private var themePickerSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Theme")
                .font(.subheadline)
                .fontWeight(.medium)
                .accessibilityLabel("Theme selection")
                .accessibilityIdentifier("ThemeLabel")
            
            Picker("Theme", selection: $appSettings.theme) {
                ForEach(AppTheme.allCases, id: \.self) { theme in
                    Text(theme.displayName).tag(theme)
                        .accessibilityLabel(theme.displayName)
                }
            }
            .pickerStyle(SegmentedPickerStyle())
            .accessibilityLabel("Theme picker")
            .accessibilityHint("Choose the app's visual theme")
            .accessibilityIdentifier("ThemePicker")
        }
    }
    
    private var accentColorSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Accent Color")
                .font(.subheadline)
                .fontWeight(.medium)
                .accessibilityLabel("Accent color selection")
                .accessibilityIdentifier("AccentColorLabel")
            
            accentColorGrid
        }
    }
    
    private var accentColorGrid: some View {
        LazyVGrid(columns: Array(repeating: GridItem(.flexible()), count: 3), spacing: 8) {
            ForEach(AccentColor.allCases, id: \.self) { color in
                accentColorButton(color: color)
            }
        }
        .accessibilityElement(children: .contain)
        .accessibilityLabel("Accent color grid")
        .accessibilityIdentifier("AccentColorGrid")
    }
    
    private func accentColorButton(color: AccentColor) -> some View {
        Button(action: {
            appSettings.accentColor = color
        }) {
            Circle()
                .fill(color.color)
                .frame(width: 30, height: 30)
                .overlay(
                    Circle()
                        .stroke(Color.primary, lineWidth: appSettings.accentColor == color ? 2 : 0)
                )
        }
        .buttonStyle(PlainButtonStyle())
        .accessibilityLabel("\(color.displayName) accent color")
        .accessibilityHint("Select \(color.displayName) as the accent color")
        .accessibilityIdentifier("AccentColorButton_\(color.rawValue)")
    }
    
    private var showStatusBarToggle: some View {
        Toggle("Show status bar", isOn: $appSettings.showStatusBar)
            .accessibilityLabel("Show status bar")
            .accessibilityHint("Show or hide the status bar at the top of the window")
            .accessibilityIdentifier("ShowStatusBarToggle")
    }
    
    private var enableAnimationsToggle: some View {
        Toggle("Enable animations", isOn: $appSettings.enableAnimations)
            .accessibilityLabel("Enable animations")
            .accessibilityHint("Enable or disable UI animations")
            .accessibilityIdentifier("EnableAnimationsToggle")
    }
    
    private var windowOpacitySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Window opacity")
                .font(.subheadline)
                .fontWeight(.medium)
                .accessibilityLabel("Window opacity")
                .accessibilityIdentifier("WindowOpacityLabel")
            
            HStack {
                Slider(value: $appSettings.windowOpacity, in: 0.5...1.0, step: 0.1)
                    .accessibilityLabel("Window opacity slider")
                    .accessibilityHint("Adjust the transparency of the app window")
                    .accessibilityIdentifier("WindowOpacitySlider")
                Text("\(appSettings.windowOpacity, specifier: "%.1f")")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .frame(width: 40)
                    .accessibilityLabel("\(appSettings.windowOpacity, specifier: "%.1f") opacity")
                    .accessibilityIdentifier("WindowOpacityValue")
            }
        }
    }
}

// MARK: - Privacy Settings View

// PrivacySettingsView has been moved to SettingsWindow.swift (Task 4.4 refactoring)
// Use the version in SettingsUI/SettingsWindow.swift which includes validation and enhanced features

#Preview {
    SettingsView()
        .environmentObject(GlobalAccessibilityManager())
} 