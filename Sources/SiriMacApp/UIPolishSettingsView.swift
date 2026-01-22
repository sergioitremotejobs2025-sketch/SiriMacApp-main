import SwiftUI

// MARK: - UI Polish Settings View
// Project 3 Task 3.0.3: UI Polish and Refinements (TDD)
// This view provides settings for configuring UI polish features including
// visual feedback, haptic feedback, smooth transitions, and micro-interactions.

struct UIPolishSettingsView: View {
    @StateObject private var uiPolishManager = UIPolishAndRefinementsManager()
    @State private var selectedConfiguration: UIPolishConfiguration = .default
    @State private var showingQualityReport = false
    @State private var showingTestView = false
    
    var body: some View {
        NavigationView {
            Form {
                // MARK: - Configuration Section
                Section(header: Text("UI Polish Configuration")) {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Choose a configuration preset or customize individual settings")
                            .font(.caption)
                            .foregroundColor(.secondary)
                        
                        Picker("Configuration Preset", selection: $selectedConfiguration) {
                            Text("Default").tag(UIPolishConfiguration.default)
                            Text("Minimal").tag(UIPolishConfiguration.minimal)
                            Text("Performance").tag(UIPolishConfiguration.performance)
                        }
                        .pickerStyle(SegmentedPickerStyle())
                        .onChange(of: selectedConfiguration) { newValue in
                            updateConfiguration(newValue)
                        }
                    }
                }
                
                // MARK: - Individual Settings Section
                Section(header: Text("Individual Settings")) {
                    Toggle("Visual Feedback", isOn: $uiPolishManager.isVisualFeedbackEnabled)
                        .onChange(of: uiPolishManager.isVisualFeedbackEnabled) { _ in
                            updateIndividualSettings()
                        }
                    
                    Toggle("Haptic Feedback", isOn: $uiPolishManager.isHapticFeedbackEnabled)
                        .onChange(of: uiPolishManager.isHapticFeedbackEnabled) { _ in
                            updateIndividualSettings()
                        }
                    
                    Toggle("Smooth Transitions", isOn: $uiPolishManager.isSmoothTransitionsEnabled)
                        .onChange(of: uiPolishManager.isSmoothTransitionsEnabled) { _ in
                            updateIndividualSettings()
                        }
                    
                    Toggle("Micro-Interactions", isOn: $uiPolishManager.isMicroInteractionsEnabled)
                        .onChange(of: uiPolishManager.isMicroInteractionsEnabled) { _ in
                            updateIndividualSettings()
                        }
                }
                
                // MARK: - Status Section
                Section(header: Text("Current Status")) {
                    HStack {
                        Text("Status")
                        Spacer()
                        StatusBadge(state: uiPolishManager.currentPolishState)
                    }
                    
                    HStack {
                        Text("Success Rate")
                        Spacer()
                        Text("\(Int(uiPolishManager.qualityMetrics.successRate * 100))%")
                            .foregroundColor(.secondary)
                    }
                    
                    HStack {
                        Text("Total Operations")
                        Spacer()
                        Text("\(uiPolishManager.qualityMetrics.totalOperations)")
                            .foregroundColor(.secondary)
                    }
                }
                
                // MARK: - Quality Metrics Section
                Section(header: Text("Quality Metrics")) {
                    QualityMetricsRow(
                        title: "Visual Feedback",
                        successRate: uiPolishManager.qualityMetrics.visualFeedbackSuccessRate,
                        operations: uiPolishManager.qualityMetrics.visualFeedbackOperations
                    )
                    
                    QualityMetricsRow(
                        title: "Haptic Feedback",
                        successRate: uiPolishManager.qualityMetrics.hapticFeedbackSuccessRate,
                        operations: uiPolishManager.qualityMetrics.hapticFeedbackOperations
                    )
                    
                    QualityMetricsRow(
                        title: "State Transitions",
                        successRate: uiPolishManager.qualityMetrics.transitionSuccessRate,
                        operations: uiPolishManager.qualityMetrics.transitionOperations
                    )
                    
                    QualityMetricsRow(
                        title: "Micro-Interactions",
                        successRate: uiPolishManager.qualityMetrics.microInteractionSuccessRate,
                        operations: uiPolishManager.qualityMetrics.microInteractionOperations
                    )
                }
                
                // MARK: - Actions Section
                Section(header: Text("Actions")) {
                    Button("Test UI Polish") {
                        showingTestView = true
                    }
                    .buttonStyle(.borderedProminent)
                    
                    Button("View Quality Report") {
                        showingQualityReport = true
                    }
                    .buttonStyle(.bordered)
                    
                    Button("Reset Metrics") {
                        uiPolishManager.resetUIPolishState()
                    }
                    .buttonStyle(.bordered)
                    .foregroundColor(.orange)
                }
            }
            .navigationTitle("UI Polish Settings")
            // .navigationBarTitleDisplayMode(.large) // Not available on macOS
            .sheet(isPresented: $showingTestView) {
                UIPolishTestView(uiPolishManager: uiPolishManager)
            }
            .sheet(isPresented: $showingQualityReport) {
                UIPolishQualityReportView(uiPolishManager: uiPolishManager)
            }
        }
    }
    
    private func updateConfiguration(_ configuration: UIPolishConfiguration) {
        uiPolishManager.isVisualFeedbackEnabled = configuration.visualFeedback
        uiPolishManager.isHapticFeedbackEnabled = configuration.hapticFeedback
        uiPolishManager.isSmoothTransitionsEnabled = configuration.smoothTransitions
        uiPolishManager.isMicroInteractionsEnabled = configuration.microInteractions
    }
    
    private func updateIndividualSettings() {
        selectedConfiguration = UIPolishConfiguration(
            visualFeedback: uiPolishManager.isVisualFeedbackEnabled,
            hapticFeedback: uiPolishManager.isHapticFeedbackEnabled,
            smoothTransitions: uiPolishManager.isSmoothTransitionsEnabled,
            microInteractions: uiPolishManager.isMicroInteractionsEnabled
        )
    }
}

// MARK: - Supporting Views

struct StatusBadge: View {
    let state: UIPolishState
    
    var body: some View {
        Text(state.displayText)
            .font(.caption)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(state.color.opacity(0.2))
            .foregroundColor(state.color)
            .clipShape(Capsule())
    }
}

struct QualityMetricsRow: View {
    let title: String
    let successRate: Double
    let operations: Int
    
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            VStack(alignment: .trailing, spacing: 2) {
                Text("\(Int(successRate * 100))%")
                    .font(.caption)
                    .foregroundColor(successRateColor)
                Text("\(operations) ops")
                    .font(.caption2)
                    .foregroundColor(.secondary)
            }
        }
    }
    
    private var successRateColor: Color {
        if successRate >= 0.9 {
            return .green
        } else if successRate >= 0.7 {
            return .orange
        } else {
            return .red
        }
    }
}

struct UIPolishTestView: View {
    @ObservedObject var uiPolishManager: UIPolishAndRefinementsManager
    @Environment(\.dismiss) private var dismiss
    @State private var testResults: [String: Bool] = [:]
    @State private var isRunningTests = false
    
    var body: some View {
        NavigationView {
            VStack(spacing: 20) {
                // Test Status
                VStack {
                    Text("UI Polish Test")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    if isRunningTests {
                        ProgressView("Running tests...")
                            .progressViewStyle(CircularProgressViewStyle())
                    } else {
                        Text("Ready to test")
                            .foregroundColor(.secondary)
                    }
                }
                
                // Test Results
                if !testResults.isEmpty {
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Test Results")
                            .font(.headline)
                        
                        ForEach(Array(testResults.keys.sorted()), id: \.self) { testName in
                            HStack {
                                Text(testName)
                                Spacer()
                                Image(systemName: testResults[testName] == true ? "checkmark.circle.fill" : "xmark.circle.fill")
                                    .foregroundColor(testResults[testName] == true ? .green : .red)
                            }
                        }
                    }
                    .padding()
                    .background(Color(NSColor.controlBackgroundColor))
                    .cornerRadius(8)
                }
                
                // Test Buttons
                VStack(spacing: 12) {
                    Button("Run Visual Feedback Test") {
                        runVisualFeedbackTest()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(isRunningTests)
                    
                    Button("Run Haptic Feedback Test") {
                        runHapticFeedbackTest()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(isRunningTests)
                    
                    Button("Run State Transition Test") {
                        runStateTransitionTest()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(isRunningTests)
                    
                    Button("Run Micro-Interaction Test") {
                        runMicroInteractionTest()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(isRunningTests)
                    
                    Button("Run Complete Test Suite") {
                        runCompleteTestSuite()
                    }
                    .buttonStyle(.bordered)
                    .disabled(isRunningTests)
                }
                
                Spacer()
            }
            .padding()
            .navigationTitle("UI Polish Test")
            // .navigationBarTitleDisplayMode(.inline) // Not available on macOS
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
    
    private func runVisualFeedbackTest() {
        isRunningTests = true
        Task {
            let testView = Text("Test View")
            let result = await uiPolishManager.applyVisualFeedback(to: testView)
            await MainActor.run {
                testResults["Visual Feedback"] = result
                isRunningTests = false
            }
        }
    }
    
    private func runHapticFeedbackTest() {
        isRunningTests = true
        Task {
            let testView = Text("Test View")
            let result = await uiPolishManager.applyHapticFeedback(to: testView)
            await MainActor.run {
                testResults["Haptic Feedback"] = result
                isRunningTests = false
            }
        }
    }
    
    private func runStateTransitionTest() {
        isRunningTests = true
        Task {
            let testView = Text("Test View")
            let result = await uiPolishManager.applySmoothTransitions(to: testView)
            await MainActor.run {
                testResults["State Transitions"] = result
                isRunningTests = false
            }
        }
    }
    
    private func runMicroInteractionTest() {
        isRunningTests = true
        Task {
            let testView = Text("Test View")
            let result = await uiPolishManager.applyMicroInteractions(to: testView)
            await MainActor.run {
                testResults["Micro-Interactions"] = result
                isRunningTests = false
            }
        }
    }
    
    private func runCompleteTestSuite() {
        isRunningTests = true
        Task {
            let testView = Text("Test View")
            let result = await uiPolishManager.applyCompletePolish(
                to: testView,
                configuration: UIPolishConfiguration.default
            )
            await MainActor.run {
                testResults["Complete Test Suite"] = result
                isRunningTests = false
            }
        }
    }
}

struct UIPolishQualityReportView: View {
    @ObservedObject var uiPolishManager: UIPolishAndRefinementsManager
    @Environment(\.dismiss) private var dismiss
    @State private var qualityResult: UIPolishQualityResult?
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    if let qualityResult = qualityResult {
                        // Quality Overview
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Quality Overview")
                                .font(.title2)
                                .fontWeight(.semibold)
                            
                            HStack {
                                Text("Overall Quality")
                                Spacer()
                                Text(qualityResult.isHighQuality ? "High" : "Needs Improvement")
                                    .foregroundColor(qualityResult.isHighQuality ? .green : .orange)
                                    .fontWeight(.semibold)
                            }
                        }
                        .padding()
                        .background(Color(NSColor.controlBackgroundColor))
                        .cornerRadius(8)
                        
                        // Component Quality
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Component Quality")
                                .font(.title2)
                                .fontWeight(.semibold)
                            
                            QualityComponentRow(
                                title: "Visual Feedback",
                                isHighQuality: qualityResult.visualFeedbackQuality
                            )
                            
                            QualityComponentRow(
                                title: "Haptic Feedback",
                                isHighQuality: qualityResult.hapticFeedbackQuality
                            )
                            
                            QualityComponentRow(
                                title: "State Transitions",
                                isHighQuality: qualityResult.transitionQuality
                            )
                            
                            QualityComponentRow(
                                title: "Micro-Interactions",
                                isHighQuality: qualityResult.microInteractionQuality
                            )
                        }
                        .padding()
                        .background(Color(NSColor.controlBackgroundColor))
                        .cornerRadius(8)
                        
                        // Issues
                        if !qualityResult.issues.isEmpty {
                            VStack(alignment: .leading, spacing: 12) {
                                Text("Issues Found")
                                    .font(.title2)
                                    .fontWeight(.semibold)
                                    .foregroundColor(.red)
                                
                                ForEach(qualityResult.issues, id: \.self) { issue in
                                    HStack {
                                        Image(systemName: "exclamationmark.triangle.fill")
                                            .foregroundColor(.red)
                                        Text(issue)
                                    }
                                }
                            }
                            .padding()
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                        }
                    } else {
                        ProgressView("Generating quality report...")
                            .progressViewStyle(CircularProgressViewStyle())
                    }
                }
                .padding()
            }
            .navigationTitle("Quality Report")
            // .navigationBarTitleDisplayMode(.inline) // Not available on macOS
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
            .onAppear {
                generateQualityReport()
            }
        }
    }
    
    private func generateQualityReport() {
        Task {
            let testView = Text("Test View")
            let result = await uiPolishManager.validateUIPolishQuality(for: testView)
            await MainActor.run {
                qualityResult = result
            }
        }
    }
}

struct QualityComponentRow: View {
    let title: String
    let isHighQuality: Bool
    
    var body: some View {
        HStack {
            Text(title)
            Spacer()
            Image(systemName: isHighQuality ? "checkmark.circle.fill" : "xmark.circle.fill")
                .foregroundColor(isHighQuality ? .green : .red)
        }
    }
}

// MARK: - Extensions

extension UIPolishState {
    var displayText: String {
        switch self {
        case .idle:
            return "Idle"
        case .applying:
            return "Applying"
        case .completed:
            return "Completed"
        case .failed:
            return "Failed"
        case .partial:
            return "Partial"
        }
    }
    
    var color: Color {
        switch self {
        case .idle:
            return .gray
        case .applying:
            return .blue
        case .completed:
            return .green
        case .failed:
            return .red
        case .partial:
            return .orange
        }
    }
}

// MARK: - Preview

struct UIPolishSettingsView_Previews: PreviewProvider {
    static var previews: some View {
        UIPolishSettingsView()
    }
} 