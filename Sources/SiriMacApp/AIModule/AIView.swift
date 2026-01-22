import SwiftUI

struct AIView: View {
    @StateObject private var aiManager = AIManager.shared
    @EnvironmentObject var taskManager: TaskManager
    @EnvironmentObject var noteManager: NoteManager
    
    @State private var textToProcess = ""
    @State private var contextForSuggestions = ""
    @State private var taskDescription = ""
    @State private var noteContent = ""
    @State private var userInput = ""
    @State private var longDescription = ""
    @State private var selectedAIFunction: AIFunction = .advancedSummarization
    @State private var resultText = ""
    @State private var suggestions: [String] = []
    @State private var generatedTitle = ""
    @State private var suggestedCategory = ""
    @State private var suggestedReminder = ""
    @State private var conversationalResponse = ""
    @State private var showingAdvancedSummarization = false
    
    var body: some View {
        VStack(spacing: 20) {
            HStack {
                Text("AI Assistant")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                Spacer()
            }
            
            // AI Function Selector
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: 12) {
                    ForEach(AIFunction.allCases, id: \.self) { function in
                        VStack(spacing: 8) {
                            Image(systemName: function.icon)
                                .font(.title2)
                                .foregroundColor(selectedAIFunction == function ? .white : .blue)
                            
                            Text(function.rawValue)
                                .font(.caption)
                                .multilineTextAlignment(.center)
                                .foregroundColor(selectedAIFunction == function ? .white : .primary)
                        }
                        .frame(width: 80, height: 60)
                        .background(selectedAIFunction == function ? Color.blue : Color.blue.opacity(0.1))
                        .cornerRadius(12)
                        .accessibilityIdentifier(function.rawValue)
                        .onTapGesture {
                            selectedAIFunction = function
                            clearResults()
                        }
                    }
                }
                .padding(.horizontal)
            }
            .accessibilityIdentifier("AI Functions")
            
            // Function Description
            Text(selectedAIFunction.description)
                .font(.caption)
                .foregroundColor(.secondary)
                .padding(.horizontal)
            
            // Special handling for advanced summarization
            if selectedAIFunction == .advancedSummarization {
                VStack(spacing: 15) {
                    Text("Advanced Text Summarization")
                        .font(.headline)
                        .fontWeight(.semibold)
                    
                    Text("Compare extractive, abstractive, and hybrid summarization methods with evaluation metrics including ROUGE, BLEU, and BERT scores.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .accessibilityIdentifier("AdvancedSummarizationDescription")
                    
                    Button("Open Advanced Summarization") {
                        showingAdvancedSummarization = true
                    }
                    .buttonStyle(.borderedProminent)
                    .frame(maxWidth: .infinity)
                    .accessibilityIdentifier("Advanced Summarization")
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(12)
            } else {
                // Input Section
                VStack(alignment: .leading, spacing: 10) {
                    switch selectedAIFunction {
                    case .suggestions:
                        Text("Context for Task Suggestions")
                            .font(.headline)
                        TextField("e.g., I have a meeting tomorrow morning", text: $contextForSuggestions)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                        
                    case .smartTask:
                        Text("Task Description")
                            .font(.headline)
                        TextField("e.g., Urgent project deadline next week", text: $taskDescription)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    case .categorizeTask:
                        Text("Task Description")
                            .font(.headline)
                        TextField("e.g., Finish quarterly report for finance department", text: $taskDescription)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    case .suggestReminder:
                        Text("Content for Reminder")
                            .font(.headline)
                        TextField("e.g., Doctor appointment tomorrow at 9am", text: $textToProcess)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    
                    
                    case .generateTitle:
                        Text("Long Description")
                            .font(.headline)
                        TextField("e.g., Prepare detailed financial report for Q2 board meeting", text: $longDescription)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    
                    case .advancedSummarization:
                        EmptyView()
                    }
                }
                
                // Process Button
                Button(action: processAIFunction) {
                    HStack {
                        if aiManager.isProcessing {
                            ProgressView()
                                .scaleEffect(0.8)
                        } else {
                            Image(systemName: selectedAIFunction.icon)
                        }
                        Text(aiManager.isProcessing ? "Processing..." : "Process with AI")
                    }
                    .frame(maxWidth: .infinity)
                }
                .buttonStyle(.borderedProminent)
                .accessibilityIdentifier("ProcessAIButton")
                .accessibilityLabel("Process with AI")
                .accessibilityHint(aiManager.isProcessing ? "Currently processing request" : isInputEmpty ? "Enter input first" : "Tap to process with AI")
                .accessibilityValue(aiManager.isProcessing ? "Processing" : isInputEmpty ? "Input required" : "Ready")
                .disabled(isInputEmpty || aiManager.isProcessing)
                
                // Results Section
                if !resultText.isEmpty || !suggestions.isEmpty || !generatedTitle.isEmpty || !suggestedCategory.isEmpty || !suggestedReminder.isEmpty || !conversationalResponse.isEmpty {
                    VStack(alignment: .leading, spacing: 10) {
                        Text("AI Results")
                            .font(.headline)
                        
                        if !resultText.isEmpty {
                            Text(resultText)
                                .padding()
                                .background(Color.blue.opacity(0.1))
                                .cornerRadius(8)
                        }
                        
                        if !generatedTitle.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Generated Title:")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                Text(generatedTitle)
                                    .padding()
                                    .background(Color.green.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        }
                        
                        if !suggestedCategory.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Suggested Category:")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                Text(suggestedCategory)
                                    .padding()
                                    .background(Color.orange.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        }
                        
                        if !suggestedReminder.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Suggested Reminder:")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                Text(suggestedReminder)
                                    .padding()
                                    .background(Color.purple.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        }
                        
                        if !conversationalResponse.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("AI Response:")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                Text(conversationalResponse)
                                    .padding()
                                    .background(Color.indigo.opacity(0.1))
                                    .cornerRadius(8)
                            }
                        }
                        
                        if !suggestions.isEmpty {
                            VStack(alignment: .leading, spacing: 8) {
                                Text("Suggested Tasks:")
                                    .font(.subheadline)
                                    .fontWeight(.semibold)
                                
                                ForEach(suggestions, id: \.self) { suggestion in
                                    HStack {
                                        Text("• \(suggestion)")
                                        Spacer()
                                        Button("Add") {
                                            let _ = taskManager.createTask(title: suggestion, priority: .medium)
                                        }
                                        .buttonStyle(.bordered)
                                        .controlSize(.small)
                                    }
                                }
                            }
                            .padding()
                            .background(Color.green.opacity(0.1))
                            .cornerRadius(8)
                        }
                    }
                }
            }
            
            Spacer()
        }
        .padding()
        .sheet(isPresented: $showingAdvancedSummarization) {
            TextSummarizationView()
        }
    }
    
    private var isInputEmpty: Bool {
        switch selectedAIFunction {
        case .suggestReminder:
            return textToProcess.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .suggestions:
            return contextForSuggestions.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .smartTask, .categorizeTask:
            return taskDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        
        
        case .generateTitle:
            return longDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        case .advancedSummarization:
            return false // Handled separately
        }
    }
    
    private func clearResults() {
        resultText = ""
        suggestions = []
        generatedTitle = ""
        suggestedCategory = ""
        suggestedReminder = ""
        conversationalResponse = ""
    }
    
    private func processAIFunction() {
        Task {
            do {
                switch selectedAIFunction {
                case .advancedSummarization:
                    // Handled by sheet
                    break
                    
                case .suggestions:
                    let taskSuggestions = try await aiManager.generateTaskSuggestions(context: contextForSuggestions)
                    await MainActor.run {
                        suggestions = taskSuggestions
                        clearOtherResults()
                    }
                    
                case .smartTask:
                    let smartTask = try await aiManager.createSmartTask(from: taskDescription)
                    await MainActor.run {
                        let _ = taskManager.createTask(title: smartTask.title, priority: smartTask.priority)
                        resultText = "Created smart task: \(smartTask.title) with \(smartTask.priority.displayName) priority"
                        taskDescription = ""
                        clearOtherResults()
                    }
                
                case .categorizeTask:
                    let category = try await aiManager.categorizeTask(taskDescription)
                    await MainActor.run {
                        suggestedCategory = category
                        clearOtherResults()
                    }
                
                case .suggestReminder:
                    let reminder = try await aiManager.suggestReminderTime(textToProcess)
                    await MainActor.run {
                        suggestedReminder = reminder
                        clearOtherResults()
                    }
                
                
                
                case .generateTitle:
                    let title = try await aiManager.generateTaskTitle(longDescription)
                    await MainActor.run {
                        generatedTitle = title
                        clearOtherResults()
                    }
                }
            } catch {
                await MainActor.run {
                    resultText = "Error: \(error.localizedDescription)"
                    clearOtherResults()
                }
            }
        }
    }
    
    private func clearOtherResults() {
        suggestions = []
        generatedTitle = ""
        suggestedCategory = ""
        suggestedReminder = ""
        conversationalResponse = ""
    }
}

#Preview {
    AIView()
        .environmentObject(AIManager.shared)
        .environmentObject(TaskManager.shared)
        .environmentObject(NoteManager.shared)
} 