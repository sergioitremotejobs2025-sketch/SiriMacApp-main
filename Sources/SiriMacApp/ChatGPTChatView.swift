import SwiftUI

struct ChatGPTChatView: View {
    @ObservedObject var chatManager = ChatGPTManager.shared
    @State private var userInput: String = ""
    @State private var errorMessage: String? = nil
    @State private var isSending: Bool = false
    @State private var selectedConversation: Conversation? = nil
    @State private var isAPIKeyModalPresented: Bool = false
    @State private var apiKeyInput: String = ""
    
    // Project and Task Creation States
    @State private var isProjectCreationModalPresented: Bool = false
    @State private var projectDescription: String = ""
    @State private var isCreatingProject: Bool = false
    @State private var projectCreationMessage: String? = nil
    @State private var createdProject: Project? = nil
    @State private var createdTasks: [UserTask] = []

    var body: some View {
        VStack(spacing: 0) {
            // Top Controls Bar
            HStack {
                // Project Creation Button
                Button("Create Project") {
                    projectDescription = ""
                    isProjectCreationModalPresented = true
                }
                .buttonStyle(.bordered)
                .disabled(isSending)
                
                Spacer()
                
                // API Key Button
                Button("Set API Key") {
                    apiKeyInput = chatManager.getAPIKey()
                    isAPIKeyModalPresented = true
                }
                .buttonStyle(.bordered)
            }
            .padding([.top, .horizontal])

            // Conversation Picker (if multiple)
            if chatManager.getConversationHistory().count > 1 {
                Picker("Conversation", selection: $selectedConversation) {
                    ForEach(chatManager.getConversationHistory()) { convo in
                        Text(convo.messages.first?.content.prefix(20) ?? "New Conversation").tag(convo as Conversation?)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .padding([.top, .horizontal])
            }

            // Chat history
            ScrollViewReader { scrollProxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 12) {
                        ForEach((selectedConversation ?? chatManager.getConversationHistory().last)?.messages ?? []) { message in
                            HStack(alignment: .top) {
                                if message.role == .user {
                                    Spacer()
                                }
                                VStack(alignment: message.role == .user ? .trailing : .leading) {
                                    Text(message.role.displayName)
                                        .font(.caption2)
                                        .foregroundColor(.secondary)
                                    Text(message.content)
                                        .padding(10)
                                        .background(message.role == .user ? Color.blue.opacity(0.15) : Color.gray.opacity(0.1))
                                        .cornerRadius(10)
                                }
                                if message.role == .assistant {
                                    Spacer()
                                }
                            }
                            .id(message.id)
                        }
                    }
                    .padding()
                }
                .background(Color(NSColor.textBackgroundColor))
                .onChange(of: (selectedConversation ?? chatManager.getConversationHistory().last)?.messages.count) { _ in
                    if let lastMsg = (selectedConversation ?? chatManager.getConversationHistory().last)?.messages.last {
                        withAnimation {
                            scrollProxy.scrollTo(lastMsg.id, anchor: .bottom)
                        }
                    }
                }
            }

            Divider()

            // Error message
            if let errorMessage = errorMessage {
                Text(errorMessage)
                    .foregroundColor(.red)
                    .padding(.horizontal)
            }

            // Input bar
            HStack {
                TextField("Type your message...", text: $userInput, axis: .vertical)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .lineLimit(1...4)
                    .disabled(isSending)
                Button(action: sendMessage) {
                    if isSending {
                        ProgressView()
                    } else {
                        Image(systemName: "paperplane.fill")
                    }
                }
                .disabled(userInput.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isSending)
            }
            .padding()
        }
        .sheet(isPresented: $isAPIKeyModalPresented) {
            VStack(spacing: 20) {
                Text("Enter API Key")
                    .font(.headline)
                SecureField("API Key", text: $apiKeyInput)
                    .textFieldStyle(RoundedBorderTextFieldStyle())
                    .frame(width: 300)
                HStack {
                    Button("Cancel") {
                        isAPIKeyModalPresented = false
                    }
                    Button("Save") {
                        chatManager.updateAPIKey(apiKeyInput)
                        isAPIKeyModalPresented = false
                    }
                    .keyboardShortcut(.defaultAction)
                }
            }
            .padding()
        }
        .sheet(isPresented: $isProjectCreationModalPresented) {
            ProjectCreationModalView(
                projectDescription: $projectDescription,
                isCreatingProject: $isCreatingProject,
                projectCreationMessage: $projectCreationMessage,
                createdProject: $createdProject,
                createdTasks: $createdTasks,
                onDismiss: {
                    isProjectCreationModalPresented = false
                }
            )
        }
        .navigationTitle("ChatGPT")
    }

    private func sendMessage() {
        let message = userInput.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !message.isEmpty else { return }
        errorMessage = nil
        isSending = true
        Task {
            do {
                if let convo = selectedConversation {
                    _ = try await chatManager.continueConversation(convo, with: message)
                } else {
                    _ = try await chatManager.startNewConversation(with: message)
                    selectedConversation = chatManager.getConversationHistory().last
                }
                userInput = ""
            } catch {
                if let chatError = error as? ChatGPTError {
                    errorMessage = chatError.errorDescription
                } else {
                    errorMessage = error.localizedDescription
                }
            }
            isSending = false
        }
    }
}

// MARK: - Project Creation Modal View
struct ProjectCreationModalView: View {
    @Binding var projectDescription: String
    @Binding var isCreatingProject: Bool
    @Binding var projectCreationMessage: String?
    @Binding var createdProject: Project?
    @Binding var createdTasks: [UserTask]
    let onDismiss: () -> Void
    
    @ObservedObject var chatManager = ChatGPTManager.shared
    
    var body: some View {
        VStack(spacing: 20) {
            Text("Create Project with ChatGPT")
                .font(.headline)
            
            VStack(alignment: .leading, spacing: 8) {
                Text("Project Description")
                    .font(.subheadline)
                    .fontWeight(.medium)
                
                TextEditor(text: $projectDescription)
                    .frame(height: 100)
                    .border(Color.gray.opacity(0.3), width: 1)
                    .cornerRadius(8)
                    .disabled(isCreatingProject)
                
                Text("Describe the project you want to create. ChatGPT will generate a project name and relevant tasks.")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            if isCreatingProject {
                VStack(spacing: 12) {
                    ProgressView()
                        .scaleEffect(1.2)
                    Text("Creating project and tasks...")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                }
            }
            
            if let message = projectCreationMessage {
                Text(message)
                    .font(.subheadline)
                    .foregroundColor(.green)
                    .multilineTextAlignment(.center)
            }
            
            if let project = createdProject {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Created Project:")
                        .font(.subheadline)
                        .fontWeight(.medium)
                    
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Name: \(project.name)")
                            .font(.subheadline)
                        Text("Description: \(project.description)")
                            .font(.caption)
                            .foregroundColor(.secondary)
                    }
                    .padding()
                    .background(Color.green.opacity(0.1))
                    .cornerRadius(8)
                    
                    if !createdTasks.isEmpty {
                        Text("Created Tasks (\(createdTasks.count)):")
                            .font(.subheadline)
                            .fontWeight(.medium)
                        
                        ScrollView {
                            VStack(alignment: .leading, spacing: 4) {
                                ForEach(createdTasks, id: \.id) { task in
                                    HStack {
                                        Text("• \(task.title)")
                                            .font(.caption)
                                        Spacer()
                                        Text(task.priority.rawValue.capitalized)
                                            .font(.caption2)
                                            .padding(.horizontal, 6)
                                            .padding(.vertical, 2)
                                            .background(priorityColor(for: task.priority))
                                            .cornerRadius(4)
                                    }
                                }
                            }
                        }
                        .frame(maxHeight: 150)
                        .padding()
                        .background(Color.blue.opacity(0.1))
                        .cornerRadius(8)
                    }
                }
            }
            
            HStack {
                Button("Cancel") {
                    onDismiss()
                }
                .disabled(isCreatingProject)
                
                Button("Create Project") {
                    createProjectWithTasks()
                }
                .disabled(projectDescription.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || isCreatingProject)
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding()
        .frame(width: 500, height: 600)
    }
    
    private func createProjectWithTasks() {
        let description = projectDescription.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !description.isEmpty else { return }
        
        isCreatingProject = true
        projectCreationMessage = nil
        createdProject = nil
        createdTasks = []
        
        Task {
            do {
                let result = try await chatManager.createProjectWithTasks(description)
                await MainActor.run {
                    createdProject = result.project
                    createdTasks = result.tasks
                    projectCreationMessage = "Project and tasks created successfully!"
                    isCreatingProject = false
                }
            } catch {
                await MainActor.run {
                    if let chatError = error as? ChatGPTError {
                        projectCreationMessage = "Error: \(chatError.errorDescription ?? "Unknown error")"
                    } else {
                        projectCreationMessage = "Error: \(error.localizedDescription)"
                    }
                    isCreatingProject = false
                }
            }
        }
    }
    
    private func priorityColor(for priority: TaskPriority) -> Color {
        switch priority {
        case .low:
            return .green.opacity(0.3)
        case .medium:
            return .orange.opacity(0.3)
        case .high:
            return .red.opacity(0.3)
        }
    }
} 