// Project 3 Task 3.0.6: Animation System Integration Testing and Quality Assurance
// Quality dashboard view

import SwiftUI

struct AnimationQualityDashboardView: View {
    @StateObject private var qualityManager: AnimationQualityGateManager
    @State private var selectedCategory: AnimationQualityGate.QualityGateCategory?
    
    init(analyticsManager: AnimationAnalyticsManager, themeManager: AnimationThemeManager, uiPolishManager: UIPolishAndRefinementsManager) {
        _qualityManager = StateObject(wrappedValue: AnimationQualityGateManager())
    }
    
    var body: some View {
        VStack(spacing: 20) {
            headerView
            overallScoreView
            categoryFilterView
            qualityGatesView
            reportView
        }
        .padding()
        .navigationTitle("Animation Quality Dashboard")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button("Run Quality Check") {
                    Task {
                        await qualityManager.runQualityChecks()
                    }
                }
                .disabled(qualityManager.isRunningQualityCheck)
            }
        }
    }
    
    private var headerView: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("Animation System Quality Assurance")
                .font(.title2)
                .fontWeight(.bold)
            
            Text("Comprehensive testing and monitoring of animation system performance, accessibility, and reliability")
                .font(.caption)
                .foregroundColor(.secondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
    
    private var overallScoreView: some View {
        VStack(spacing: 16) {
            if let report = qualityManager.currentReport {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Overall Quality Score")
                            .font(.headline)
                        Text("\(String(format: "%.1f", report.overallScore))%")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                            .foregroundColor(scoreColor(report.overallScore))
                    }
                    
                    Spacer()
                    
                    VStack(alignment: .trailing, spacing: 4) {
                        Text("Quality Gates")
                            .font(.headline)
                        Text("\(report.passedGates)/\(report.totalGates) Passed")
                            .font(.title2)
                            .foregroundColor(report.passedGates == report.totalGates ? .green : .orange)
                    }
                }
                .padding()
                .background(Color(NSColor.controlBackgroundColor))
                .cornerRadius(12)
            } else {
                Text("Run quality check to see overall score")
                    .font(.headline)
                    .foregroundColor(.secondary)
                    .padding()
                    .frame(maxWidth: .infinity)
                    .background(Color(NSColor.controlBackgroundColor))
                    .cornerRadius(12)
            }
        }
    }
    
    private var categoryFilterView: some View {
        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 12) {
                categoryButton(nil, "All")
                
                ForEach([
                    AnimationQualityGate.QualityGateCategory.performance,
                    .accessibility,
                    .stability,
                    .userSatisfaction
                ], id: \.self) { category in
                    categoryButton(category, categoryName(category))
                }
            }
            .padding(.horizontal)
        }
    }
    
    private func categoryButton(_ category: AnimationQualityGate.QualityGateCategory?, _ title: String) -> some View {
        Button(title) {
            selectedCategory = category
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 8)
        .background(selectedCategory == category ? Color.accentColor : Color(NSColor.controlBackgroundColor))
        .foregroundColor(selectedCategory == category ? .white : .primary)
        .cornerRadius(20)
    }
    
    private func categoryName(_ category: AnimationQualityGate.QualityGateCategory) -> String {
        switch category {
        case .performance: return "Performance"
        case .accessibility: return "Accessibility"
        case .stability: return "Stability"
        case .userSatisfaction: return "User Satisfaction"
        case .quality: return "Quality"
        case .compliance: return "Compliance"
        }
    }
    
    private var qualityGatesView: some View {
        LazyVStack(spacing: 12) {
            ForEach(filteredQualityGates, id: \.id) { gate in
                QualityGateRow(gate: gate)
            }
        }
    }
    
    private var filteredQualityGates: [AnimationQualityGate] {
        if let selectedCategory = selectedCategory {
            return qualityManager.qualityGates.filter { $0.category == selectedCategory }
        } else {
            return qualityManager.qualityGates
        }
    }
    
    private var reportView: some View {
        Group {
            if let report = qualityManager.currentReport {
                VStack(alignment: .leading, spacing: 16) {
                    Text("Quality Report")
                        .font(.headline)
                    
                    if !report.recommendations.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Recommendations")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            
                            ForEach(report.recommendations, id: \.self) { recommendation in
                                HStack(alignment: .top, spacing: 8) {
                                    Image(systemName: "lightbulb.fill")
                                        .foregroundColor(.yellow)
                                        .font(.caption)
                                    
                                    Text(recommendation)
                                        .font(.caption)
                                        .foregroundColor(.secondary)
                                }
                            }
                        }
                        .padding()
                        .background(Color(NSColor.controlBackgroundColor))
                        .cornerRadius(8)
                    }
                    
                    HStack {
                        VStack(alignment: .leading, spacing: 4) {
                            Text("Quality Checks")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            
                            Text("Passed: \(report.passedGates)")
                                .font(.caption)
                            Text("Failed: \(report.failedGates.count)")
                                .font(.caption)
                            Text("Total: \(report.totalGates)")
                                .font(.caption)
                        }
                        
                        Spacer()
                        
                        VStack(alignment: .trailing, spacing: 4) {
                            Text("Overall Score")
                                .font(.subheadline)
                                .fontWeight(.semibold)
                            
                            Text("\(String(format: "%.1f", report.overallScore * 100))%")
                                .font(.caption)
                                .fontWeight(.bold)
                        }
                    }
                    .padding()
                    .background(Color(NSColor.controlBackgroundColor))
                    .cornerRadius(8)
                }
            }
        }
    }
    
    private func scoreColor(_ score: Double) -> Color {
        if score >= 90 {
            return .green
        } else if score >= 70 {
            return .orange
        } else {
            return .red
        }
    }
}

struct QualityGateRow: View {
    let gate: AnimationQualityGate
    
    var body: some View {
        HStack(spacing: 12) {
            statusIcon
            
            VStack(alignment: .leading, spacing: 4) {
                Text(gate.name)
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text(gate.description)
                    .font(.caption)
                    .foregroundColor(.secondary)
                    .lineLimit(2)
            }
            
            Spacer()
            
            VStack(alignment: .trailing, spacing: 4) {
                Text("Threshold: \(String(format: "%.1f", gate.threshold))")
                    .font(.subheadline)
                    .fontWeight(.semibold)
                
                Text("Weight: \(String(format: "%.1f", gate.weight))")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding()
        .background(backgroundColor)
        .cornerRadius(8)
    }
    
    private var statusIcon: some View {
        Image(systemName: "circle.fill")
            .foregroundColor(.gray)
            .font(.title3)
    }
    
    private var backgroundColor: Color {
        Color(NSColor.controlBackgroundColor)
    }
}

#Preview {
    NavigationView {
        AnimationQualityDashboardView(
            analyticsManager: AnimationAnalyticsManager(),
            themeManager: AnimationThemeManager(),
            uiPolishManager: UIPolishAndRefinementsManager()
        )
    }
} 