import SwiftUI

struct TaskDetailsView: View {
    let task: UserTask
    let project: Project?
    @EnvironmentObject var fileAttachmentManager: FileAttachmentManager
    @EnvironmentObject var projectManager: ProjectManager
    @State private var showingFilePicker = false
    @State private var selectedProjectForTask: Project? = nil
    @State private var previousProjectForTask: Project? = nil
    
    var attachments: [FileAttachment] {
        fileAttachmentManager.getAttachmentsForTask(task)
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Task Details")
                .font(.largeTitle)
                .bold()
            
            Text(task.title)
                .font(.title2)
                .accessibilityIdentifier("TaskDetailsTitle")
            
            HStack {
                Text("Priority:")
                    .bold()
                Text(task.priority.displayName)
                    .accessibilityIdentifier("TaskDetailsPriority")
            }
            
            HStack {
                Text("Project:")
                    .bold()
                Picker("Project", selection: $selectedProjectForTask) {
                    Text("No Project").tag(nil as Project?)
                    ForEach(projectManager.getActiveProjects()) { project in
                        Text(project.name).tag(project as Project?)
                    }
                }
                .pickerStyle(MenuPickerStyle())
                .frame(minWidth: 150, maxWidth: 250)
                .onChange(of: selectedProjectForTask) { newValue in
                    // Only call if the value actually changed
                    if previousProjectForTask?.id != newValue?.id {
                        projectManager.editTaskProject(task, newProject: newValue)
                        print("Project changed for task \(task.title): \(previousProjectForTask?.name ?? "nil") -> \(newValue?.name ?? "nil")")
                        previousProjectForTask = newValue
                    }
                }
                .accessibilityIdentifier("TaskDetailsProjectPicker")
            }
            .onAppear {
                // Initialize picker with current project
                let currentProject = projectManager.getProjectForTask(task)
                selectedProjectForTask = currentProject
                previousProjectForTask = currentProject
            }
            
            HStack {
                Text("Status:")
                    .bold()
                Text(task.isCompleted ? "Completed" : "Incomplete")
                    .foregroundColor(task.isCompleted ? .green : .primary)
                    .accessibilityIdentifier("TaskDetailsStatus")
            }
            
            HStack {
                Text("Created:")
                    .bold()
                Text(task.createdAt, style: .date)
                    .accessibilityIdentifier("TaskDetailsCreatedDate")
            }
            
            // Attachment section
            VStack(alignment: .leading, spacing: 8) {
                HStack {
                    Text("Attachments")
                        .font(.headline)
                    Spacer()
                    Button(action: { showingFilePicker = true }) {
                        Label("Attach file", systemImage: "paperclip")
                    }
                    .accessibilityIdentifier("Attach file")
                }
                if attachments.isEmpty {
                    Text("No files attached.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                } else {
                    ForEach(attachments, id: \ .id) { attachment in
                        HStack {
                            Image(systemName: "doc")
                            Text(attachment.fileName)
                                .lineLimit(1)
                            Spacer()
                            Text(formatFileSize(attachment.fileSize))
                                .font(.caption2)
                                .foregroundColor(.secondary)
                        }
                    }
                }
            }
            .padding()
            .background(Color.gray.opacity(0.07))
            .cornerRadius(8)
            .accessibilityIdentifier("AttachmentSection")
            .fileImporter(
                isPresented: $showingFilePicker,
                allowedContentTypes: [.data],
                allowsMultipleSelection: true
            ) { result in
                handleFileImport(result)
            }
            
            Spacer()
        }
        .padding()
        .frame(maxWidth: 400)
    }
    
    private func formatFileSize(_ size: Int) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(size))
    }
    
    private func handleFileImport(_ result: Result<[URL], Error>) {
        switch result {
        case .success(let urls):
            for url in urls {
                let fileName = url.lastPathComponent
                let fileSize = (try? url.resourceValues(forKeys: [.fileSizeKey]).fileSize) ?? 0
                fileAttachmentManager.addFileToTask(fileName: fileName, filePath: url.path, fileSize: fileSize, task: task)
            }
        case .failure:
            break
        }
    }
}

#if DEBUG
struct TaskDetailsView_Previews: PreviewProvider {
    static var previews: some View {
        TaskDetailsView(
            task: UserTask(title: "Sample Task", priority: .medium),
            project: Project(name: "Sample Project", description: "A sample project")
        )
        .environmentObject(FileAttachmentManager.shared)
        .environmentObject(ProjectManager.shared)
    }
}
#endif 