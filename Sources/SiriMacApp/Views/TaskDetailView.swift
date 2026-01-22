import SwiftUI

struct TaskDetailView: View {
    let task: UserTask
    @EnvironmentObject var projectManager: ProjectManager
    @EnvironmentObject var subtaskManager: SubtaskManager
    @EnvironmentObject var timeTrackingManager: TimeTrackingManager
    @Environment(\.dismiss) private var dismiss
    
    // State for managing nested subtasks collapse
    @State private var collapsedSubtaskIds: Set<String> = []
    
    // Timer for updating current session display
    @State private var currentSessionTimer: Timer?
    
    // Fallback time tracking manager in case environment object is not available
    private var safeTimeTrackingManager: TimeTrackingManager {
        return timeTrackingManager
    }
    
    var body: some View {
        VStack(spacing: 0) {
            headerView
            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    taskTitleSection
                    taskDescriptionSection
                    projectSection
                    timeTrackingSection
                    timeHistorySection
                    subtasksSection
                    Spacer(minLength: 40)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical)
            }
            .frame(maxWidth: .infinity)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier("TaskDetailView")
        .onAppear {
            startCurrentSessionTimer()
        }
        .onDisappear {
            stopCurrentSessionTimer()
        }
    }
    
    // MARK: - View Components
    
    private var headerView: some View {
        HStack {
            Button("Back") {
                dismiss()
            }
            .accessibilityIdentifier("BackButton")
            
            Spacer()
            
            Text("Task Details")
                .font(.title)
                .fontWeight(.bold)
                .accessibilityIdentifier("TaskDetailTitle")
            
            Spacer()
        }
        .padding()
        .background(Color(NSColor.controlBackgroundColor))
        .border(Color(NSColor.separatorColor), width: 0.5)
    }
    
    private var taskTitleSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(task.title)
                .font(.largeTitle)
                .fontWeight(.bold)
                .foregroundColor(.primary)
                .lineLimit(nil)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
    }
    
    private var taskDescriptionSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Description")
                .font(.headline)
                .fontWeight(.semibold)
            
            if let description = task.description, !description.isEmpty {
                Text(description)
                    .font(.body)
                    .foregroundColor(.primary)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .lineLimit(nil)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityIdentifier("TaskDescription")
            } else {
                Text("No description provided")
                    .font(.body)
                    .foregroundColor(.secondary)
                    .italic()
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .accessibilityIdentifier("TaskDescription")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
    }
    
    private var projectSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Project")
                .font(.headline)
                .fontWeight(.semibold)
            
            if let assignedProject = projectManager.getProjectForTask(task) {
                HStack {
                    Image(systemName: "folder.fill")
                        .foregroundColor(.blue)
                    Text(assignedProject.name)
                        .font(.body)
                        .foregroundColor(.primary)
                    Spacer()
                }
                .padding()
                .background(Color.blue.opacity(0.1))
                .cornerRadius(8)
                .accessibilityIdentifier("ProjectName")
            } else {
                HStack {
                    Image(systemName: "folder")
                        .foregroundColor(.gray)
                    Text("No Project Assigned")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .italic()
                    Spacer()
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
                .accessibilityIdentifier("NoProjectMessage")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .accessibilityIdentifier("ProjectSection")
    }
    
    private var timeTrackingSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Time Tracking")
                .font(.headline)
                .fontWeight(.semibold)
            
            timeTrackingControls
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .accessibilityIdentifier("TimeTrackingSection")
    }
    
    @ViewBuilder
    private var timeTrackingControls: some View {
        let isActive = safeTimeTrackingManager.isTimeTrackingActive(for: task.id)
        let totalTime = safeTimeTrackingManager.getTotalTime(for: task.id)
        
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                if isActive {
                    timeTrackingActiveView
                } else {
                    timeTrackingInactiveView(totalTime: totalTime)
                }
            }
            
            if totalTime > 0 {
                resetTimeButton
            }
        }
        .padding()
        .background(Color.gray.opacity(0.05))
        .cornerRadius(8)
    }
    
    private var timeTrackingActiveView: some View {
        Group {
            Button(action: {
                safeTimeTrackingManager.stopTimeTracking(for: task.id)
            }) {
                HStack {
                    Image(systemName: "stop.fill")
                    Text("Stop")
                }
                .foregroundColor(.white)
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(Color.red)
                .cornerRadius(8)
            }
            .accessibilityIdentifier("StopTimeTracking")
            
            VStack(alignment: .leading, spacing: 4) {
                Text("Current Session:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(safeTimeTrackingManager.getCurrentSessionDuration(for: task.id).formattedTime)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    .accessibilityIdentifier("CurrentSessionTime")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    
    @ViewBuilder
    private func timeTrackingInactiveView(totalTime: TimeInterval) -> some View {
        Button(action: {
            safeTimeTrackingManager.startTimeTracking(for: task.id)
        }) {
            HStack {
                Image(systemName: "play.fill")
                Text("Start")
            }
            .foregroundColor(.white)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.green)
            .cornerRadius(8)
        }
        .accessibilityIdentifier("StartStopTimeTracking")
        
        if totalTime > 0 {
            VStack(alignment: .leading, spacing: 4) {
                Text("Total Time:")
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(totalTime.formattedTime)
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                    .accessibilityIdentifier("TotalTimeDisplay")
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
    
    private var resetTimeButton: some View {
        Button(action: {
            safeTimeTrackingManager.resetTimeTracking(for: task.id)
        }) {
            HStack {
                Image(systemName: "arrow.clockwise")
                Text("Reset")
            }
            .foregroundColor(.orange)
            .padding(.horizontal, 16)
            .padding(.vertical, 8)
            .background(Color.orange.opacity(0.1))
            .cornerRadius(8)
        }
        .accessibilityIdentifier("ResetTimeTracking")
    }
    
    @ViewBuilder
    private var timeHistorySection: some View {
        let timeRecords = safeTimeTrackingManager.getTimeRecords(for: task.id)
        if !timeRecords.isEmpty {
            VStack(alignment: .leading, spacing: 12) {
                Text("Time History")
                    .font(.headline)
                    .fontWeight(.semibold)
                
                LazyVStack(alignment: .leading, spacing: 8) {
                    ForEach(timeRecords.reversed()) { record in
                        timeHistoryRow(record: record)
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 20)
            .accessibilityIdentifier("TimeHistorySection")
        }
    }
    
    private func timeHistoryRow(record: TimeTrackingRecord) -> some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(record.formattedStartTime)
                    .font(.caption)
                    .foregroundColor(.secondary)
                Text(record.formattedEndTime)
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            Text(record.formattedDuration)
                .font(.body)
                .fontWeight(.semibold)
                .foregroundColor(.primary)
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .background(Color.gray.opacity(0.03))
        .cornerRadius(6)
    }
    
    private var subtasksSection: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Subtasks")
                .font(.headline)
                .fontWeight(.semibold)
            
            let subtasks = subtaskManager.getSubtasks(for: task)
            if !subtasks.isEmpty {
                LazyVStack(alignment: .leading, spacing: 8) {
                    ForEach(subtasks) { subtask in
                        subtaskRow(subtask: subtask)
                    }
                }
            } else {
                HStack {
                    Image(systemName: "list.bullet")
                        .foregroundColor(.gray)
                    Text("No Subtasks")
                        .font(.body)
                        .foregroundColor(.secondary)
                        .italic()
                    Spacer()
                }
                .padding()
                .background(Color.gray.opacity(0.1))
                .cornerRadius(8)
                .accessibilityIdentifier("NoSubtasksMessage")
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(.horizontal, 20)
        .accessibilityIdentifier("SubtasksSection")
    }
    
    @ViewBuilder
    private func subtaskRow(subtask: Subtask) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            HStack {
                Button(action: {
                    subtaskManager.toggleSubtaskCompletion(subtask, for: task)
                }) {
                    Image(systemName: subtask.isCompleted ? "checkmark.square.fill" : "square")
                        .foregroundColor(subtask.isCompleted ? .green : .gray)
                }
                .buttonStyle(PlainButtonStyle())
                
                Text(subtask.title)
                    .font(.body)
                    .strikethrough(subtask.isCompleted)
                    .foregroundColor(subtask.isCompleted ? .secondary : .primary)
                
                Spacer()
                
                let nestedSubtasks = subtaskManager.getNestedSubtasks(for: subtask, in: task)
                if !nestedSubtasks.isEmpty {
                    Button(action: {
                        toggleNestedSubtasksCollapse(for: subtask.id)
                    }) {
                        Image(systemName: isNestedSubtasksCollapsed(subtask.id) ? "chevron.right" : "chevron.down")
                            .foregroundColor(.blue)
                            .font(.caption)
                    }
                    .buttonStyle(PlainButtonStyle())
                    .accessibilityIdentifier(isNestedSubtasksCollapsed(subtask.id) ? "ExpandNestedSubtasks_\(subtask.title)" : "CollapseNestedSubtasks_\(subtask.title)")
                }
            }
            .padding(.vertical, 4)
            .padding(.horizontal, 8)
            .background(Color.gray.opacity(0.05))
            .cornerRadius(6)
            
            let nestedSubtasks = subtaskManager.getNestedSubtasks(for: subtask, in: task)
            if !nestedSubtasks.isEmpty && !isNestedSubtasksCollapsed(subtask.id) {
                nestedSubtasksView(nestedSubtasks: nestedSubtasks, parentSubtask: subtask)
            }
        }
    }
    
    private func nestedSubtasksView(nestedSubtasks: [Subtask], parentSubtask: Subtask) -> some View {
        LazyVStack(alignment: .leading, spacing: 4) {
            ForEach(nestedSubtasks) { nestedSubtask in
                HStack {
                    Rectangle()
                        .fill(Color.gray.opacity(0.3))
                        .frame(width: 2)
                        .frame(height: 20)
                    
                    Button(action: {
                        subtaskManager.toggleNestedSubtaskCompletion(nestedSubtask, for: parentSubtask, in: task)
                    }) {
                        Image(systemName: nestedSubtask.isCompleted ? "checkmark.circle.fill" : "circle")
                            .foregroundColor(nestedSubtask.isCompleted ? .green : .gray)
                            .font(.caption)
                    }
                    .buttonStyle(PlainButtonStyle())
                    
                    Text(nestedSubtask.title)
                        .font(.caption)
                        .strikethrough(nestedSubtask.isCompleted)
                        .foregroundColor(nestedSubtask.isCompleted ? .secondary : .primary)
                    
                    Spacer()
                }
                .padding(.vertical, 2)
                .padding(.horizontal, 8)
                .background(Color.gray.opacity(0.03))
                .cornerRadius(4)
                .accessibilityIdentifier("NestedSubtask_\(nestedSubtask.id)")
            }
        }
        .padding(.leading, 20)
    }
    
    // MARK: - Helper Methods
    
    private func isNestedSubtasksCollapsed(_ subtaskId: String) -> Bool {
        return collapsedSubtaskIds.contains(subtaskId)
    }
    
    private func toggleNestedSubtasksCollapse(for subtaskId: String) {
        if collapsedSubtaskIds.contains(subtaskId) {
            collapsedSubtaskIds.remove(subtaskId)
        } else {
            collapsedSubtaskIds.insert(subtaskId)
        }
    }
    
    private func startCurrentSessionTimer() {
        // Start a timer to update the current session display every second
        currentSessionTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { _ in
            // This will trigger a UI update when the timer fires
            // The TimeTrackingManager handles the actual timer logic
        }
    }
    
    private func stopCurrentSessionTimer() {
        currentSessionTimer?.invalidate()
        currentSessionTimer = nil
    }
}

#Preview {
    TaskDetailView(task: UserTask(
        id: "preview-task",
        title: "Sample Task",
        description: "This is a sample task description for preview purposes.",
        priority: .medium,
        createdAt: Date(),
        isCompleted: false
    ))
    .environmentObject(ProjectManager.shared)
    .environmentObject(SubtaskManager.shared)
    .environmentObject(TimeTrackingManager.shared)
}
