import XCTest
@testable import SiriMacApp

@MainActor
final class TaskManagerTests: XCTestCase {
    var taskManager: TaskManager!

    override func setUp() async throws {
        // try await super.setUp() // Not needed, causes Sendable issues
        taskManager = TaskManager.shared
        taskManager.tasks.removeAll() // Clean state for each test
    }

    func testEditTaskName_Succeeds() async throws {
        let task = taskManager.createTask(title: "Original Name", priority: .medium)
        let success = taskManager.editTaskName(task: task, newName: "Updated Name")
        XCTAssertTrue(success)
        XCTAssertEqual(taskManager.tasks.first?.title, "Updated Name")
    }

    func testEditTaskName_EmptyName_Fails() async throws {
        let task = taskManager.createTask(title: "Original Name", priority: .medium)
        let success = taskManager.editTaskName(task: task, newName: "")
        XCTAssertFalse(success)
        XCTAssertEqual(taskManager.tasks.first?.title, "Original Name")
    }

    func testEditTaskName_WhitespaceName_Fails() async throws {
        let task = taskManager.createTask(title: "Original Name", priority: .medium)
        let success = taskManager.editTaskName(task: task, newName: "   ")
        XCTAssertFalse(success)
        XCTAssertEqual(taskManager.tasks.first?.title, "Original Name")
    }
    
    func testEditTaskName_TaskNotFound_Fails() async throws {
        // Create a task but don't add it to the manager
        let task = UserTask(title: "Original Name", priority: .medium)
        let success = taskManager.editTaskName(task: task, newName: "Updated Name")
        XCTAssertFalse(success)
    }
    
    func testEditTaskName_TrimsWhitespace() async throws {
        let task = taskManager.createTask(title: "Original Name", priority: .medium)
        let success = taskManager.editTaskName(task: task, newName: "  Updated Name  ")
        XCTAssertTrue(success)
        XCTAssertEqual(taskManager.tasks.first?.title, "Updated Name")
    }
    
    func testEditTaskName_PreservesOtherProperties() async throws {
        let task = taskManager.createTask(title: "Original Name", priority: .high)
        taskManager.toggleTaskCompletion(task) // Mark as completed
        
        // Fetch the updated task from the manager
        guard let completedTask = taskManager.tasks.first(where: { $0.id == task.id }) else {
            XCTFail("Task not found after completion toggle")
            return
        }
        
        let success = taskManager.editTaskName(task: completedTask, newName: "Updated Name")
        XCTAssertTrue(success)
        
        let updatedTask = taskManager.tasks.first
        XCTAssertEqual(updatedTask?.title, "Updated Name")
        XCTAssertEqual(updatedTask?.priority, .high)
        XCTAssertTrue(updatedTask?.isCompleted ?? false)
        XCTAssertEqual(updatedTask?.id, task.id)
        XCTAssertEqual(updatedTask?.createdAt, task.createdAt)
    }
} 

extension TaskManagerTests {
    func testCreateTaskAddsTaskAndPersists() async throws {
        taskManager.tasks.removeAll()
        taskManager.saveTasks()

        let initialCount = taskManager.tasks.count
        let task = taskManager.createTask(title: "New Task", priority: .high)
        XCTAssertEqual(taskManager.tasks.count, initialCount + 1)
        XCTAssertEqual(task.title, "New Task")
        XCTAssertEqual(task.priority, .high)

        // Verify persisted
        taskManager.tasks.removeAll()
        if let data = UserDefaults.standard.data(forKey: "tasks"),
           let decoded = try? JSONDecoder().decode([UserTask].self, from: data) {
            XCTAssertTrue(decoded.contains(where: { $0.id == task.id && $0.title == "New Task" }))
        } else {
            XCTFail("Tasks not persisted")
        }
    }
}