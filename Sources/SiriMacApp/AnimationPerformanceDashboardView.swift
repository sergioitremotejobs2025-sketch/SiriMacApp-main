// Subtask 3.6: Animation Performance Analytics Dashboard
import SwiftUI

struct AnimationPerformanceDashboardView: View {
    @ObservedObject var performanceMonitor: AnimationPerformanceMonitor
    @State private var selectedTimeRange: TimeInterval = 3600 // 1 hour
    @State private var showExportSheet = false
    @State private var exportData: String = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Animation Performance Dashboard")
                .font(.title)
                .accessibilityAddTraits(.isHeader)
                .accessibilityLabel("Animation Performance Dashboard")
            
            HStack(spacing: 24) {
                metricView(title: "Frame Rate", value: String(format: "%.1f FPS", performanceMonitor.lastMetrics?.frameRate ?? 0))
                metricView(title: "CPU Usage", value: String(format: "%.1f%%", performanceMonitor.lastMetrics?.cpuUsage ?? 0))
                metricView(title: "Memory Usage", value: String(format: "%.1f%%", performanceMonitor.lastMetrics?.memoryUsage ?? 0))
                metricView(title: "Quality Level", value: performanceMonitor.currentQualityLevel.rawValue)
            }
            .accessibilityElement(children: .contain)
            
            HStack {
                Text("Time Range:")
                Picker("Time Range", selection: $selectedTimeRange) {
                    Text("1h").tag(3600.0)
                    Text("6h").tag(21600.0)
                    Text("24h").tag(86400.0)
                }
                .pickerStyle(SegmentedPickerStyle())
                .accessibilityLabel("Select time range for performance history")
            }
            
            PerformanceHistoryChart(metrics: filteredMetrics)
                .frame(height: 180)
                .accessibilityLabel("Performance history chart")
            
            Text("Recent Alerts")
                .font(.headline)
                .accessibilityAddTraits(.isHeader)
            if performanceMonitor.getPerformanceAlerts().isEmpty {
                Text("No recent performance alerts.")
                    .foregroundColor(.secondary)
            } else {
                ForEach(performanceMonitor.getPerformanceAlerts().suffix(5), id: \ .self) { alert in
                    Text(alert)
                        .foregroundColor(.red)
                        .accessibilityLabel("Performance alert: \(alert)")
                }
            }
            
            HStack {
                Button(action: exportReport) {
                    Label("Export Report", systemImage: "square.and.arrow.up")
                }
                .accessibilityLabel("Export performance report")
                .sheet(isPresented: $showExportSheet) {
                    ExportSheet(exportData: exportData)
                }
                Spacer()
                Button(action: performanceMonitor.clearHistory) {
                    Label("Clear History", systemImage: "trash")
                }
                .accessibilityLabel("Clear performance history")
            }
        }
        .padding()
        .accessibilityElement(children: .contain)
    }
    
    private var filteredMetrics: [AnimationPerformanceMetrics] {
        let cutoff = Date().addingTimeInterval(-selectedTimeRange)
        return performanceMonitor.getPerformanceHistory().filter { $0.timestamp >= cutoff }
    }
    
    private func metricView(title: String, value: String) -> some View {
        VStack(alignment: .leading) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondary)
            Text(value)
                .font(.headline)
                .accessibilityLabel("\(title): \(value)")
        }
        .padding(8)
        .background(RoundedRectangle(cornerRadius: 8).fill(Color(NSColor.controlBackgroundColor)))
    }
    
    private func exportReport() {
        let report = performanceMonitor.generatePerformanceReport(for: Date().addingTimeInterval(-selectedTimeRange)...Date())
        exportData = "Performance Report\n\n" +
            "Average Frame Rate: \(String(format: "%.1f", report.averageFrameRate)) FPS\n" +
            "Average CPU Usage: \(String(format: "%.1f", report.averageCPUUsage))%\n" +
            "Average Memory Usage: \(String(format: "%.1f", report.averageMemoryUsage))%\n" +
            "Total Animations: \(report.totalAnimations)\n" +
            "Failed Animations: \(report.failedAnimations)\n" +
            "Optimization Events: \(report.optimizationEvents)\n" +
            "Success Rate: \(String(format: "%.1f", report.successRate))%\n" +
            "Recommendations: \(report.recommendations.joined(separator: "; "))\n"
        showExportSheet = true
    }
}

// MARK: - Performance History Chart

struct PerformanceHistoryChart: View {
    let metrics: [AnimationPerformanceMetrics]
    
    var body: some View {
        GeometryReader { geometry in
            Path { path in
                guard metrics.count > 1 else { return }
                let width = geometry.size.width
                let height = geometry.size.height
                let maxFrameRate = metrics.map { $0.frameRate }.max() ?? 60.0
                let minFrameRate = metrics.map { $0.frameRate }.min() ?? 0.0
                let step = width / CGFloat(metrics.count - 1)
                for (i, metric) in metrics.enumerated() {
                    let x = CGFloat(i) * step
                    let y = height - CGFloat((metric.frameRate - minFrameRate) / max(1, maxFrameRate - minFrameRate)) * height
                    if i == 0 {
                        path.move(to: CGPoint(x: x, y: y))
                    } else {
                        path.addLine(to: CGPoint(x: x, y: y))
                    }
                }
            }
            .stroke(Color.accentColor, lineWidth: 2)
        }
    }
}

// MARK: - Export Sheet

struct ExportSheet: View {
    let exportData: String
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Exported Performance Report")
                .font(.headline)
            ScrollView {
                Text(exportData)
                    .font(.system(.body, design: .monospaced))
                    .padding()
                    .background(Color(NSColor.controlBackgroundColor))
                    .cornerRadius(8)
            }
            HStack {
                Button("Copy to Clipboard") {
                    NSPasteboard.general.clearContents()
                    NSPasteboard.general.setString(exportData, forType: .string)
                    dismiss()
                }
                Spacer()
                Button("Close") {
                    dismiss()
                }
            }
        }
        .padding()
        .frame(minWidth: 400, minHeight: 300)
    }
}

// MARK: - Preview

#Preview {
            let mockMonitor = AnimationPerformanceMonitor(voiceOverManager: VoiceOverManager())
    return AnimationPerformanceDashboardView(performanceMonitor: mockMonitor)
} 