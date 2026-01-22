import SwiftUI

struct TextSummarizationView: View {
    @StateObject private var summarizationManager = TextSummarizationManager.shared
    @State private var inputText = ""
    @State private var selectedMethod: SummarizationMethod = .extractive
    @State private var maxLength: Int = 100
    @State private var isProcessing = false
    @State private var showingComparison = false
    @State private var errorMessage = ""
    @State private var showingError = false
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Text("Text Summarization")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Spacer()
                Button("Compare Methods") {
                    showingComparison = true
                }
                .buttonStyle(.borderedProminent)
                .disabled(inputText.count < 10)
                .accessibilityIdentifier("Compare Methods")
            }
            
            // Method Selection
            VStack(alignment: .leading, spacing: 10) {
                Text("Summarization Method")
                    .font(.headline)
                
                HStack(spacing: 15) {
                    ForEach(SummarizationMethod.allCases, id: \.self) { method in
                        MethodSelectionCard(
                            method: method,
                            isSelected: selectedMethod == method,
                            onTap: { selectedMethod = method }
                        )
                        .accessibilityIdentifier(method.rawValue.capitalized)
                    }
                }
                .accessibilityIdentifier("MethodSelection")
                
                Text(selectedMethod.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .padding(.horizontal)
            }
            
            // Input Section
            VStack(alignment: .leading, spacing: 10) {
                Text("Text to Summarize")
                    .font(.headline)
                
                TextEditor(text: $inputText)
                    .frame(height: 120)
                    .border(Color.gray.opacity(0.3), width: 1)
                    .cornerRadius(8)
                    .accessibilityIdentifier("SummarizationInput")
                    .accessibilityLabel("Text input for summarization")
                
                HStack {
                    Text("\(inputText.count) characters")
                        .font(.caption)
                        .foregroundColor(.secondary)
                    
                    Spacer()
                    
                    if inputText.count < 10 {
                        Text("Minimum 10 characters required")
                            .font(.caption)
                            .foregroundColor(.red)
                            .accessibilityIdentifier("ShortTextWarning")
                    }
                }
            }
            
            // Length Control
            VStack(alignment: .leading, spacing: 10) {
                Text("Maximum Length")
                    .font(.headline)
                
                HStack {
                    Slider(value: Binding(
                        get: { Double(maxLength) },
                        set: { maxLength = Int($0) }
                    ), in: 50...500, step: 10)
                    
                    Text("\(maxLength)")
                        .font(.caption)
                        .frame(width: 50)
                }
            }
            
            // Process Button
            Button(action: processSummarization) {
                HStack {
                    if isProcessing {
                        ProgressView()
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "text.bubble")
                    }
                    Text(isProcessing ? "Processing..." : "Generate Summary")
                }
                .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .disabled(inputText.count < 10 || isProcessing)
            .accessibilityIdentifier("Process")
            .accessibilityLabel("Generate summary button")
            
            // Results Section
            if !summarizationManager.summaries.isEmpty {
                VStack(alignment: .leading, spacing: 15) {
                    Text("Recent Summaries")
                        .font(.headline)
                    
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(summarizationManager.summaries.reversed().prefix(5), id: \.createdAt) { summary in
                                SummaryResultCard(summary: summary)
                            }
                        }
                    }
                    .frame(maxHeight: 300)
                    .accessibilityIdentifier("SummarizationResults")
                }
            }
            
            Spacer()
        }
        .padding()
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("TextSummarizationView")
        .sheet(isPresented: $showingComparison) {
            SummaryComparisonView(inputText: inputText, maxLength: maxLength)
        }
        .alert("Error", isPresented: $showingError) {
            Button("OK") { }
        } message: {
            Text(errorMessage)
        }
    }
    
    private func processSummarization() {
        guard inputText.count >= 10 else {
            errorMessage = "Text must be at least 10 characters long"
            showingError = true
            return
        }
        
        isProcessing = true
        
        Task {
            let summary = summarizationManager.generateSummary(
                text: inputText,
                method: selectedMethod,
                maxLength: maxLength
            )
            
            await MainActor.run {
                isProcessing = false
                if summary == nil {
                    errorMessage = "Failed to generate summary"
                    showingError = true
                }
            }
        }
    }
}

struct MethodSelectionCard: View {
    let method: SummarizationMethod
    let isSelected: Bool
    let onTap: () -> Void
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: methodIcon)
                .font(.title2)
                .foregroundColor(isSelected ? .white : .blue)
            
            Text(method.rawValue)
                .font(.caption)
                .fontWeight(.medium)
                .multilineTextAlignment(.center)
                .foregroundColor(isSelected ? .white : .primary)
        }
        .frame(width: 100, height: 70)
        .background(isSelected ? Color.blue : Color.blue.opacity(0.1))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
        )
        .onTapGesture {
            onTap()
        }
        .accessibilityLabel("\(method.rawValue) summarization method")
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
    
    private var methodIcon: String {
        switch method {
        case .extractive:
            return "doc.text.magnifyingglass"
        case .abstractive:
            return "brain.head.profile"
        case .hybrid:
            return "arrow.triangle.2.circlepath"
        }
    }
}

struct SummaryResultCard: View {
    let summary: SummaryResult
    
    var methodLabel: some View {
        Text(summary.method.rawValue)
            .font(.caption)
            .fontWeight(.semibold)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(methodColor.opacity(0.2))
            .foregroundColor(methodColor)
            .cornerRadius(6)
    }
    
    var dateLabel: some View {
        Text(summary.createdAt.formatted(date: .abbreviated, time: .shortened))
            .font(.caption2)
            .foregroundColor(.secondary)
    }
    
    var summaryText: some View {
        Text(summary.summary)
            .font(.body)
            .lineLimit(4)
    }
    
    var metricsRow: some View {
        HStack {
            processingTimeColumn
            Spacer()
            compressionColumn
            Spacer()
            lengthColumn
        }
    }
    
    private var processingTimeColumn: some View {
        VStack(alignment: .leading, spacing: 2) {
            Text("Processing Time")
                .font(.caption2)
                .foregroundColor(.secondary)
            Text(processingTimeFormatted)
                .font(.caption)
                .fontWeight(.medium)
        }
    }
    
    private var compressionColumn: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text("Compression")
                .font(.caption2)
                .foregroundColor(.secondary)
            Text(compressionPercentageFormatted)
                .font(.caption)
                .fontWeight(.medium)
        }
    }
    
    private var lengthColumn: some View {
        VStack(alignment: .trailing, spacing: 2) {
            Text("Length")
                .font(.caption2)
                .foregroundColor(.secondary)
            Text(lengthFormatted)
                .font(.caption)
                .fontWeight(.medium)
        }
    }
    
    private var processingTimeFormatted: String {
        String(format: "%.2f seconds", summary.processingTime)
    }
    
    private var compressionPercentageFormatted: String {
        let compression = Int((1.0 - Double(summary.actualLength) / Double(summary.originalText.count)) * 100)
        return "\(compression)%"
    }
    
    private var lengthFormatted: String {
        "\(summary.actualLength)/\(summary.maxLength)"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                methodLabel
                Spacer()
                dateLabel
            }
            summaryText
            metricsRow
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(Color.gray.opacity(0.2), lineWidth: 1)
        )
    }
    
    private var methodColor: Color {
        switch summary.method {
        case .extractive:
            return .blue
        case .abstractive:
            return .green
        case .hybrid:
            return .purple
        }
    }
}

struct SummaryComparisonView: View {
    let inputText: String
    let maxLength: Int
    @StateObject private var summarizationManager = TextSummarizationManager.shared
    @State private var comparison: SummaryComparison?
    @State private var isProcessing = false
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        VStack(spacing: 20) {
            // Header
            HStack {
                Text("Method Comparison")
                    .font(.title)
                    .fontWeight(.bold)
                Spacer()
                Button("Close") {
                    dismiss()
                }
                .buttonStyle(.bordered)
            }
            .padding()
            
            if isProcessing {
                VStack(spacing: 15) {
                    ProgressView()
                        .scaleEffect(1.5)
                    Text("Generating comparison...")
                        .font(.headline)
                    Text("This may take a few moments")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            } else if let comparison = comparison {
                ScrollView {
                    VStack(spacing: 20) {
                        // Metrics Section
                        MetricsSection(comparison: comparison)
                        
                        // Summaries Section
                        SummariesSection(comparison: comparison)
                    }
                    .padding()
                }
            } else {
                VStack(spacing: 15) {
                    Image(systemName: "chart.bar.doc.horizontal")
                        .font(.system(size: 50))
                        .foregroundColor(.blue)
                    Text("No comparison available")
                        .font(.headline)
                    Text("Tap 'Generate Comparison' to compare all methods")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    
                    Button("Generate") {
                        generateComparison()
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(inputText.count < 10 || isProcessing)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
            
            Spacer()
        }
        .onAppear {
            if inputText.count >= 10 {
                generateComparison()
            }
        }
    }
    
    private func generateComparison() {
        guard inputText.count >= 10 else { return }
        
        isProcessing = true
        
        Task {
            let result = summarizationManager.compareSummarizationMethods(
                text: inputText,
                maxLength: maxLength
            )
            
            await MainActor.run {
                comparison = result
                isProcessing = false
            }
        }
    }
}

struct MetricsSection: View {
    let comparison: SummaryComparison
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Evaluation Metrics")
                .font(.headline)
            
            HStack(spacing: 20) {
                MetricCard(
                    title: "ROUGE Score",
                    value: comparison.rougeScore,
                    color: .blue
                )
                
                MetricCard(
                    title: "BLEU Score",
                    value: comparison.bleuScore,
                    color: .green
                )
                
                MetricCard(
                    title: "BERT Score",
                    value: comparison.bertScore,
                    color: .purple
                )
            }
        }
    }
}

struct MetricCard: View {
    let title: String
    let value: Double
    let color: Color
    
    var body: some View {
        VStack(spacing: 8) {
            Text(title)
                .font(.caption)
                .fontWeight(.medium)
                .foregroundColor(.secondary)
            
            Text(String(format: "%.3f", value))
                .font(.title2)
                .fontWeight(.bold)
                .foregroundColor(color)
            
            ProgressView(value: value, total: 1.0)
                .progressViewStyle(LinearProgressViewStyle(tint: color))
                .frame(width: 60)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(color.opacity(0.1))
        .cornerRadius(12)
    }
}

struct SummariesSection: View {
    let comparison: SummaryComparison
    
    var body: some View {
        VStack(alignment: .leading, spacing: 15) {
            Text("Generated Summaries")
                .font(.headline)
            
            VStack(spacing: 12) {
                SummaryComparisonCard(
                    title: "Extractive",
                    summary: comparison.extractiveSummary,
                    color: .blue
                )
                
                SummaryComparisonCard(
                    title: "Abstractive",
                    summary: comparison.abstractiveSummary,
                    color: .green
                )
                
                SummaryComparisonCard(
                    title: "Hybrid",
                    summary: comparison.hybridSummary,
                    color: .purple
                )
            }
        }
    }
}

struct SummaryComparisonCard: View {
    let title: String
    let summary: SummaryResult
    let color: Color
    
    var titleLabel: some View {
        Text(title)
            .font(.subheadline)
            .fontWeight(.semibold)
            .foregroundColor(color)
    }
    
    var charsLabel: some View {
        Text("\(summary.actualLength) chars")
            .font(.caption)
            .foregroundColor(.secondary)
    }
    
    var summaryText: some View {
        Text(summary.summary)
            .font(.body)
            .lineLimit(6)
    }
    
    var metricsRow: some View {
        HStack {
            processingTimeLabel
            Spacer()
            compressionLabel
        }
    }
    
    private var processingTimeLabel: some View {
        Label(
            processingTimeText,
            systemImage: "clock"
        )
        .font(.caption)
        .foregroundColor(.secondary)
    }
    
    private var compressionLabel: some View {
        Label(
            compressionPercentageText,
            systemImage: "arrow.down.circle"
        )
        .font(.caption)
        .foregroundColor(.secondary)
    }
    
    private var processingTimeText: String {
        String(format: "%.2fs", summary.processingTime)
    }
    
    private var compressionPercentageText: String {
        let compression = Int((1.0 - Double(summary.actualLength) / Double(summary.originalText.count)) * 100)
        return "\(compression)%"
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack {
                titleLabel
                Spacer()
                charsLabel
            }
            summaryText
            metricsRow
        }
        .padding()
        .background(color.opacity(0.05))
        .cornerRadius(12)
        .overlay(
            RoundedRectangle(cornerRadius: 12)
                .stroke(color.opacity(0.3), lineWidth: 1)
        )
    }
}

#Preview {
    TextSummarizationView()
} 