import SwiftUI
import AVFoundation

struct SpeechSettingsView: View {
    @EnvironmentObject var speechSettingsManager: SpeechSettingsManager
    @EnvironmentObject var speechFilterManager: SpeechFilterManager
    @Environment(\.dismiss) private var dismiss
    @State private var newProjectFilter = ""
    
    var body: some View {
        VStack(alignment: .leading, spacing: 24) {
            Text("Speech Settings")
                .font(.title)
                .fontWeight(.bold)
                .padding(.top)
            
            Toggle(isOn: $speechSettingsManager.isEnabled) {
                Text("Enable Speech")
            }
            .onChange(of: speechSettingsManager.isEnabled) { _ in
                speechSettingsManager.applySettingsToSpeechManager()
            }
            .accessibilityIdentifier("SpeechEnabledToggle")
            
            VStack(alignment: .leading, spacing: 12) {
                Text(speechSettingsManager.getRateDisplayText())
                Slider(value: Binding(
                    get: { speechSettingsManager.speechRate },
                    set: { newValue in
                        speechSettingsManager.setSpeechRate(newValue)
                        speechSettingsManager.applySettingsToSpeechManager()
                    }
                ), in: 0.1...1.0, step: 0.01)
                .accessibilityIdentifier("SpeechRateSlider")
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text(speechSettingsManager.getVolumeDisplayText())
                Slider(value: Binding(
                    get: { speechSettingsManager.speechVolume },
                    set: { newValue in
                        speechSettingsManager.setSpeechVolume(newValue)
                        speechSettingsManager.applySettingsToSpeechManager()
                    }
                ), in: 0.0...1.0, step: 0.01)
                .accessibilityIdentifier("SpeechVolumeSlider")
            }
            
            VStack(alignment: .leading, spacing: 12) {
                Text("Voice")
                Picker("Voice", selection: Binding(
                    get: { speechSettingsManager.selectedVoice ?? AVSpeechSynthesisVoice(language: "en-US")! },
                    set: { newVoice in
                        speechSettingsManager.setVoice(newVoice)
                        speechSettingsManager.applySettingsToSpeechManager()
                    }
                )) {
                    ForEach(speechSettingsManager.getAvailableVoices(), id: \.identifier) { voice in
                        Text(speechSettingsManager.getVoiceDisplayName(voice))
                            .tag(voice)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .accessibilityIdentifier("VoicePicker")
            }
            
            // MARK: - Speech Filters Section
            VStack(alignment: .leading, spacing: 16) {
                Text("Speech Filters")
                    .font(.headline)
                    .accessibilityIdentifier("FilterSectionTitle")
                
                Toggle(isOn: $speechFilterManager.filters.isEnabled) {
                    Text("Enable Filters")
                }
                .accessibilityIdentifier("FilterEnabledToggle")
                
                if speechFilterManager.filters.isEnabled {
                    // Priority Filter
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Priority")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .accessibilityIdentifier("PriorityFilterSection")
                        
                        HStack {
                            ForEach(TaskPriority.allCases, id: \.self) { priority in
                                Button(action: {
                                    speechFilterManager.togglePriorityFilter(priority)
                                }) {
                                    HStack {
                                        Image(systemName: speechFilterManager.filters.priorityFilter.contains(priority) ? "checkmark.square.fill" : "square")
                                        Text(priority.displayName)
                                    }
                                }
                                .buttonStyle(PlainButtonStyle())
                                .accessibilityIdentifier("\(priority.displayName)PriorityCheckbox")
                            }
                        }
                    }
                    
                    // Project Filter
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Projects")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .accessibilityIdentifier("ProjectFilterSection")
                        
                        HStack {
                            TextField("Add project filter", text: $newProjectFilter)
                                .textFieldStyle(RoundedBorderTextFieldStyle())
                                .accessibilityIdentifier("ProjectFilterTextField")
                            
                            Button("Add") {
                                speechFilterManager.addProjectFilter(newProjectFilter)
                                newProjectFilter = ""
                            }
                            .disabled(newProjectFilter.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                            .accessibilityIdentifier("AddProjectButton")
                        }
                        
                        if !speechFilterManager.filters.projectFilter.isEmpty {
                            LazyVGrid(columns: [GridItem(.adaptive(minimum: 100))], spacing: 4) {
                                ForEach(Array(speechFilterManager.filters.projectFilter.sorted()), id: \.self) { project in
                                    HStack {
                                        Text(project)
                                            .font(.caption)
                                            .padding(.horizontal, 8)
                                            .padding(.vertical, 4)
                                            .background(Color.blue.opacity(0.1))
                                            .cornerRadius(4)
                                            .accessibilityIdentifier(project)
                                        
                                        Button(action: {
                                            speechFilterManager.removeProjectFilter(project)
                                        }) {
                                            Image(systemName: "xmark.circle.fill")
                                                .foregroundColor(.red)
                                                .font(.caption)
                                        }
                                        .buttonStyle(PlainButtonStyle())
                                    }
                                }
                            }
                        }
                    }
                    
                    // Completion Filter
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Completion Status")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .accessibilityIdentifier("CompletionFilterSection")
                        
                        HStack {
                            ForEach(SpeechCompletionFilter.allCases, id: \.self) { completion in
                                Button(action: {
                                    speechFilterManager.toggleCompletionFilter(completion)
                                }) {
                                    HStack {
                                        Image(systemName: speechFilterManager.filters.completionFilter.contains(completion) ? "checkmark.square.fill" : "square")
                                        Text(completion.displayName)
                                    }
                                }
                                .buttonStyle(PlainButtonStyle())
                                .accessibilityIdentifier("\(completion.displayName)Checkbox")
                            }
                        }
                    }
                    
                    // Date Filter
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Due Date")
                            .font(.subheadline)
                            .fontWeight(.medium)
                            .accessibilityIdentifier("DateFilterSection")
                        
                        Picker("Date Filter", selection: $speechFilterManager.filters.dateFilter) {
                            ForEach(SpeechDateFilter.allCases, id: \.self) { dateFilter in
                                Text(dateFilter.displayName).tag(dateFilter)
                            }
                        }
                        .pickerStyle(MenuPickerStyle())
                        .accessibilityIdentifier("DateFilterPicker")
                    }
                    
                    // Filter Summary
                    Text("Filter: \(speechFilterManager.getFilterSummary())")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .accessibilityIdentifier("FilterSummary")
                }
            }
            
            HStack {
                Button("Restore Defaults") {
                    speechSettingsManager.resetToDefaults()
                    speechSettingsManager.applySettingsToSpeechManager()
                }
                .accessibilityIdentifier("RestoreDefaultsButton")
                
                Button("Reset Filters") {
                    speechFilterManager.resetToDefaults()
                }
                .accessibilityIdentifier("ResetFiltersButton")
                
                Spacer()
                Button("Done") {
                    dismiss()
                }
                .keyboardShortcut(.defaultAction)
                .accessibilityIdentifier("DoneButton")
            }
            .padding(.top)
            
            Divider()
            Text("Current Settings: \(speechSettingsManager.getSettingsSummary())")
                .font(.footnote)
                .foregroundColor(.secondary)
                .accessibilityIdentifier("SettingsSummary")
            Spacer()
        }
        .padding()
        .frame(width: 400)
    }
} 