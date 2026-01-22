// Subtask 3.7: Animation Feedback Submission Interface
import SwiftUI

struct AnimationFeedbackView: View {
    @ObservedObject var feedbackCollector: AnimationFeedbackCollector
    @State private var selectedType: FeedbackType = .general
    @State private var selectedSeverity: FeedbackSeverity = .medium
    @State private var title: String = ""
    @State private var description: String = ""
    @State private var isAnonymous: Bool = true
    @State private var showingConfirmation = false
    @State private var showingHistory = false
    @State private var showingAnalytics = false
    
    var body: some View {
        NavigationView {
            VStack(alignment: .leading, spacing: 20) {
                headerView
                feedbackTypeSection
                severitySection
                titleSection
                descriptionSection
                privacySection
                actionButtonsSection
                analyticsButton
                Spacer()
            }
            .padding()
            .alert("Feedback Submitted", isPresented: $showingConfirmation) {
                Button("OK") {
                    clearForm()
                }
            } message: {
                Text("Thank you for your feedback! We'll review it and use it to improve the animation system.")
            }
            .alert("Submission Error", isPresented: .constant(feedbackCollector.submissionError != nil)) {
                Button("OK") {
                    feedbackCollector.submissionError = nil
                }
            } message: {
                Text(feedbackCollector.submissionError ?? "Unknown error")
            }
        }
        .navigationTitle("Animation Feedback")
    }
    
    private var headerView: some View {
        Text("Animation Feedback")
            .font(.title)
            .accessibilityAddTraits(.isHeader)
    }
    
    private var feedbackTypeSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Feedback Type")
                .font(.headline)
                .accessibilityLabel("Select feedback type")
            
            Picker("Feedback Type", selection: $selectedType) {
                ForEach(FeedbackType.allCases, id: \.self) { type in
                    Text(type.rawValue).tag(type)
                }
            }
            .pickerStyle(MenuPickerStyle())
            .accessibilityLabel("Feedback type: \(selectedType.rawValue)")
            
            let description = selectedType.description
            Text(description)
                .font(.caption)
                .foregroundColor(.secondary)
                .accessibilityLabel("Description: \(description)")
        }
    }
    
    private var severitySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Severity")
                .font(.headline)
                .accessibilityLabel("Select severity level")
            
            HStack {
                ForEach(FeedbackSeverity.allCases, id: \.self) { severity in
                    Button(action: {
                        selectedSeverity = severity
                    }) {
                        Text(severity.rawValue)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 6)
                            .background(selectedSeverity == severity ? severity.color : Color(NSColor.controlBackgroundColor))
                            .foregroundColor(selectedSeverity == severity ? .white : .primary)
                            .cornerRadius(8)
                    }
                    .accessibilityLabel("Severity: \(severity.rawValue)")
                    .accessibilityAddTraits(selectedSeverity == severity ? .isSelected : [])
                }
            }
        }
    }
    
    private var titleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Title")
                .font(.headline)
                .accessibilityLabel("Enter feedback title")
            
            TextField("Brief description of the issue", text: $title)
                .textFieldStyle(RoundedBorderTextFieldStyle())
                .accessibilityLabel("Feedback title: \(title)")
        }
    }
    
    private var descriptionSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Description")
                .font(.headline)
                .accessibilityLabel("Enter detailed description")
            
            TextEditor(text: $description)
                .frame(minHeight: 100)
                .overlay(
                    RoundedRectangle(cornerRadius: 8)
                        .stroke(Color(NSColor.controlBackgroundColor), lineWidth: 1)
                )
                .accessibilityLabel("Feedback description: \(description)")
        }
    }
    
    private var privacySection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Privacy")
                .font(.headline)
                .accessibilityLabel("Privacy settings")
            
            Toggle("Submit anonymously", isOn: $isAnonymous)
                .accessibilityLabel("Submit feedback anonymously: \(isAnonymous ? "enabled" : "disabled")")
            
            if !isAnonymous {
                Text("Your feedback will include system information to help with debugging.")
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .accessibilityLabel("Note: Non-anonymous feedback includes system information")
            }
        }
    }
    
    private var actionButtonsSection: some View {
        HStack {
            Button(action: submitFeedback) {
                HStack {
                    if feedbackCollector.isSubmittingFeedback {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "paperplane")
                    }
                    Text("Submit Feedback")
                }
                .padding()
                .background(Color.accentColor)
                .foregroundColor(.white)
                .cornerRadius(8)
            }
            .disabled(title.isEmpty || description.isEmpty || feedbackCollector.isSubmittingFeedback)
            .accessibilityLabel("Submit feedback")
            .accessibilityHint("Double tap to submit your feedback")
            
            Spacer()
            
            Button(action: { showingHistory = true }) {
                Label("History", systemImage: "clock")
                    .padding()
                    .background(Color(NSColor.controlBackgroundColor))
                    .cornerRadius(8)
            }
            .accessibilityLabel("View feedback history")
            .sheet(isPresented: $showingHistory) {
                FeedbackHistoryView(feedbackCollector: feedbackCollector)
            }
        }
    }
    
    private var analyticsButton: some View {
        Group {
            if feedbackCollector.analyticsEnabled {
                Button(action: { showingAnalytics = true }) {
                    Label("View Analytics", systemImage: "chart.bar")
                        .padding()
                        .background(Color(NSColor.controlBackgroundColor))
                        .cornerRadius(8)
                }
                .accessibilityLabel("View feedback analytics")
                .sheet(isPresented: $showingAnalytics) {
                    FeedbackAnalyticsView(feedbackCollector: feedbackCollector)
                }
            }
        }
    }
    
    private func submitFeedback() {
        Task {
            let success = await feedbackCollector.submitFeedback(
                type: selectedType,
                severity: selectedSeverity,
                title: title,
                description: description,
                rating: 3, // Default rating
                comment: "", // Default empty comment
                isAnonymous: isAnonymous
            )
            
            if success {
                showingConfirmation = true
            }
        }
    }
    
    private func clearForm() {
        title = ""
        description = ""
        selectedType = .general
        selectedSeverity = .medium
        isAnonymous = true
    }
}

// MARK: - Feedback History View

struct FeedbackHistoryView: View {
    @ObservedObject var feedbackCollector: AnimationFeedbackCollector
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                LazyVStack(spacing: 16) {
                    ForEach(feedbackCollector.getFeedbackHistory()) { feedback in
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Text(feedback.title)
                                    .font(.headline)
                                Spacer()
                                Text(feedback.severity.rawValue)
                                    .font(.caption)
                                    .padding(.horizontal, 8)
                                    .padding(.vertical, 4)
                                    .background(feedback.severity.color)
                                    .foregroundColor(.white)
                                    .cornerRadius(4)
                            }
                            
                            Text(feedback.type.rawValue)
                                .font(.caption)
                                .foregroundColor(.secondary)
                            
                            Text(feedback.description)
                                .font(.body)
                                .lineLimit(3)
                            
                            Text(feedback.timestamp, style: .date)
                                .font(.caption)
                                .foregroundColor(.secondary)
                        }
                        .padding(.vertical, 4)
                        .accessibilityElement(children: .combine)
                        .accessibilityLabel("Feedback: \(feedback.title), Type: \(feedback.type.rawValue), Severity: \(feedback.severity.rawValue)")
                    }
                }
                .padding()
            }
            .navigationTitle("Feedback History")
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

// MARK: - Feedback Analytics View

struct FeedbackAnalyticsView: View {
    @ObservedObject var feedbackCollector: AnimationFeedbackCollector
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationView {
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    let analytics = feedbackCollector.analyzeFeedback()
                    
                    Text("Feedback Analytics")
                        .font(.title)
                        .accessibilityAddTraits(.isHeader)
                    
                    // Summary Cards
                    LazyVGrid(columns: [
                        GridItem(.flexible()),
                        GridItem(.flexible())
                    ], spacing: 16) {
                        AnalyticsCard(
                            title: "Total Submissions",
                            value: "\(analytics.totalSubmissions)",
                            icon: "doc.text"
                        )
                        
                        AnalyticsCard(
                            title: "Avg Performance Score",
                            value: String(format: "%.1f", analytics.averagePerformanceScore),
                            icon: "chart.line.uptrend.xyaxis"
                        )
                    }
                    
                    // Feedback by Type
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Feedback by Type")
                            .font(.headline)
                        
                        ForEach(FeedbackType.allCases, id: \.self) { type in
                            HStack {
                                Text(type.rawValue)
                                Spacer()
                                Text("\(analytics.submissionsByType[type] ?? 0)")
                                    .fontWeight(.semibold)
                            }
                            .padding(.vertical, 4)
                        }
                    }
                    .padding()
                    .background(Color(NSColor.controlBackgroundColor))
                    .cornerRadius(8)
                    
                    // Common Issues
                    if !analytics.commonIssues.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Common Issues")
                                .font(.headline)
                            
                            ForEach(Array(analytics.commonIssues.sorted { $0.value > $1.value }.prefix(5)), id: \.key) { issue, count in
                                HStack {
                                    Text(issue)
                                        .lineLimit(2)
                                    Spacer()
                                    Text("\(count)")
                                        .fontWeight(.semibold)
                                }
                                .padding(.vertical, 4)
                            }
                        }
                        .padding()
                        .background(Color(NSColor.controlBackgroundColor))
                        .cornerRadius(8)
                    }
                }
                .padding()
            }
            .navigationTitle("Analytics")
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
}

// MARK: - Analytics Card

struct AnalyticsCard: View {
    let title: String
    let value: String
    let icon: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.accentColor)
                Spacer()
            }
            
            Text(value)
                .font(.title2)
                .fontWeight(.bold)
            
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .cornerRadius(8)
        .accessibilityElement(children: .combine)
        .accessibilityLabel("\(title): \(value)")
    }
}

// MARK: - Preview

#Preview {
    let mockVoiceOverManager = VoiceOverManager()
    let mockPerformanceMonitor = AnimationPerformanceMonitor(voiceOverManager: mockVoiceOverManager)
    let feedbackCollector = AnimationFeedbackCollector(voiceOverManager: mockVoiceOverManager, performanceMonitor: mockPerformanceMonitor)
    
    AnimationFeedbackView(feedbackCollector: feedbackCollector)
} 