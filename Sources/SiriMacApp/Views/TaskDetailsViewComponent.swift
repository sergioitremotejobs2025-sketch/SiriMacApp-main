import SwiftUI

struct TaskDetailsViewComponent: View {
    let task: UserTask
    let project: Project?
    
    @EnvironmentObject var taskManager: TaskManager
    @EnvironmentObject var projectManager: ProjectManager
    @EnvironmentObject var subtaskManager: SubtaskManager
    @EnvironmentObject var timeTrackingManager: TimeTrackingManager
    
    @State private var showTaskDetails: Bool = false
    @State private var showTaskDetail: Bool = false
    
    var body: some View {
        VStack(spacing: 16) {
            // Task Details Section
            VStack(alignment: .leading, spacing: 12) {
                HStack {
                    Text("Project:")
                        .bold()
                    if let project = project {
                        Text(project.name)
                            .accessibilityIdentifier("TaskDetailsProject")
                    } else {
                        Text("No Project Assigned")
                            .italic()
                            .foregroundColor(.secondary)
                    }
                }
            }
            .accessibilityIdentifier("TaskDetailsSection")
            
            // Quick Actions
            VStack(alignment: .leading, spacing: 12) {
                Text("Quick Actions")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                HStack(spacing: 12) {
                    Button(action: {
                        taskManager.toggleTaskCompletion(task)
                    }) {
                        Label(
                            task.isCompleted ? "Mark Incomplete" : "Mark Complete",
                            systemImage: task.isCompleted ? "xmark.circle" : "checkmark.circle"
                        )
                    }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("ToggleTaskCompletionButton")
                    
                    Button(action: {
                        showTaskDetails = true
                    }) {
                        Label("Edit Details", systemImage: "pencil")
                    }
                    .buttonStyle(.bordered)
                    .accessibilityIdentifier("EditTaskDetailsButton")
                }
            }
            .padding()
            .background(Color(NSColor.controlBackgroundColor))
            .cornerRadius(8)
            .accessibilityIdentifier("QuickActionsSection")
        }
        .padding()
        .frame(maxWidth: 500)
        .sheet(isPresented: $showTaskDetails) {
            TaskDetailsView(task: task, project: project)
                .environmentObject(projectManager)
        }
        .sheet(isPresented: $showTaskDetail) {
            TaskDetailView(task: task)
                .environmentObject(projectManager)
                .environmentObject(subtaskManager)
                .environmentObject(timeTrackingManager)
        }
    }
}

#if DEBUG
struct TaskDetailsViewComponent_Previews: PreviewProvider {
    static var previews: some View {
        TaskDetailsViewComponent(
            task: UserTask(title: "Sample Task", priority: .medium),
            project: Project(name: "Sample Project", description: "A sample project")
        )
        .environmentObject(TaskManager.shared)
        .environmentObject(NoteManager.shared)
        .environmentObject(ProjectManager.shared)
        .environmentObject(FileAttachmentManager.shared)
        .environmentObject(SubtaskManager.shared)
        .environmentObject(TimeTrackingManager.shared)
    }
}
#endif
