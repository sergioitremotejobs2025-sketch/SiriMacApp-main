import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class TimeTrackingManagerSwiftConcurrencyTests: XCTestCase {
    
    var timeTrackingManager: TimeTrackingManager!
    var taskManager: TaskManager!
    
    override func setUp() async throws {
        timeTrackingManager = TimeTrackingManager()
        taskManager = TaskManager()
    }
    
    override func tearDown() async throws {
        timeTrackingManager = nil
        taskManager = nil
    }
    
    // MARK: - Async Time Tracking Session Tests
    
    func testStartTimeTrackingAsync() async throws {
        // Test that time tracking can be started asynchronously
        let task = await taskManager.createTaskAsync(title: "Test Task", description: "Test Description", priority: .medium)
        let session = await timeTrackingManager.startTimeTrackingAsync(for: task.id)
        
        XCTAssertNotNil(session)
        XCTAssertEqual(session.taskId, task.id)
        XCTAssertNotNil(session.startTime)
        XCTAssertTrue(session.isActive)
        XCTAssertNotNil(session.id)
    }
    
    func testStartTimeTrackingAsyncWithTimeout() async throws {
        // Test time tracking start with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task Timeout", description: "Test Description Timeout", priority: .medium)
        let session = await timeTrackingManager.startTimeTrackingAsync(for: task.id, timeout: 5.0)
        
        XCTAssertNotNil(session)
        XCTAssertEqual(session.taskId, task.id)
        XCTAssertTrue(session.isActive)
    }
    
    func testStopTimeTrackingAsync() async throws {
        // Test that time tracking can be stopped asynchronously
        let task = await taskManager.createTaskAsync(title: "Test Task for Stop", description: "Test Description for Stop", priority: .medium)
        _ = await timeTrackingManager.startTimeTrackingAsync(for: task.id)
        
        // Wait a bit to simulate some tracking time
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        
        let stopResult = await timeTrackingManager.stopTimeTrackingAsync(for: task.id)
        XCTAssertTrue(stopResult.success)
        XCTAssertNotNil(stopResult.stoppedSession)
        XCTAssertNotNil(stopResult.timeRecord)
        XCTAssertNotNil(stopResult.stopTimestamp)
        if let timeRecord = stopResult.timeRecord {
            XCTAssertGreaterThan(timeRecord.duration, 0)
        } else {
            XCTFail("timeRecord should not be nil")
        }
    }
    
    func testStopTimeTrackingAsyncWithTimeout() async throws {
        // Test time tracking stop with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Stop Timeout", description: "Test Description for Stop Timeout", priority: .medium)
        _ = await timeTrackingManager.startTimeTrackingAsync(for: task.id)
        
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        
        let stopResult = await timeTrackingManager.stopTimeTrackingAsync(for: task.id, timeout: 2.0)
        XCTAssertTrue(stopResult.success)
        XCTAssertNotNil(stopResult.stoppedSession)
        XCTAssertNotNil(stopResult.timeRecord)
    }
    
    // MARK: - Async Time Tracking Retrieval Tests
    
    func testGetActiveSessionAsync() async throws {
        // Test async retrieval of active time tracking session
        let task = await taskManager.createTaskAsync(title: "Test Task for Active Session", description: "Test Description for Active Session", priority: .medium)
        let session = await timeTrackingManager.startTimeTrackingAsync(for: task.id)
        
        let activeSession = await timeTrackingManager.getActiveSessionAsync(for: task.id)
        XCTAssertNotNil(activeSession)
        XCTAssertEqual(activeSession?.id, session.id)
        XCTAssertEqual(activeSession?.taskId, task.id)
        if let activeSession = activeSession {
            XCTAssertTrue(activeSession.isActive)
        } else {
            XCTFail("activeSession should not be nil")
        }
    }
    
    func testGetActiveSessionAsyncWithTimeout() async throws {
        // Test async retrieval of active time tracking session with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Active Session Timeout", description: "Test Description for Active Session Timeout", priority: .medium)
        let activeSession = await timeTrackingManager.getActiveSessionAsync(for: task.id, timeout: 2.0)
        XCTAssertNotNil(activeSession)
    }
    
    func testGetTimeRecordsAsync() async throws {
        // Test async retrieval of time tracking records
        let task = await taskManager.createTaskAsync(title: "Test Task for Records", description: "Test Description for Records", priority: .medium)
        _ = await timeTrackingManager.startTimeTrackingAsync(for: task.id)
        
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        
        let stopResult = await timeTrackingManager.stopTimeTrackingAsync(for: task.id)
        XCTAssertTrue(stopResult.success)
        
        let records = await timeTrackingManager.getTimeRecordsAsync(for: task.id)
        XCTAssertNotNil(records)
        XCTAssertEqual(records.count, 1)
        XCTAssertEqual(records.first?.taskId, task.id)
    }
    
    func testGetTimeRecordsAsyncWithTimeout() async throws {
        // Test async retrieval of time tracking records with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Records Timeout", description: "Test Description for Records Timeout", priority: .medium)
        let records = await timeTrackingManager.getTimeRecordsAsync(for: task.id, timeout: 2.0)
        XCTAssertNotNil(records)
    }
    
    // MARK: - Async Time Calculation Tests
    
    func testGetTotalTimeAsync() async throws {
        // Test async calculation of total time for a task
        let task = await taskManager.createTaskAsync(title: "Test Task for Total Time", description: "Test Description for Total Time", priority: .medium)
        
        // Start and stop tracking multiple times
        for _ in 1...3 {
            _ = await timeTrackingManager.startTimeTrackingAsync(for: task.id)
            try await Task.sleep(nanoseconds: 50_000_000) // 0.05 second
            let stopResult = await timeTrackingManager.stopTimeTrackingAsync(for: task.id)
            XCTAssertTrue(stopResult.success)
        }
        
        let totalTime = await timeTrackingManager.getTotalTimeAsync(for: task.id)
        XCTAssertNotNil(totalTime)
        XCTAssertGreaterThan(totalTime.totalTime, 0)
        XCTAssertNotNil(totalTime.totalTime)
        XCTAssertNotNil(totalTime.recordCount)
        XCTAssertNotNil(totalTime.calculationTimestamp)
    }
    
    func testGetTotalTimeAsyncWithTimeout() async throws {
        // Test async calculation of total time for a task with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Total Time Timeout", description: "Test Description for Total Time Timeout", priority: .medium)
        let totalTime = await timeTrackingManager.getTotalTimeAsync(for: task.id, timeout: 2.0)
        XCTAssertNotNil(totalTime)
        XCTAssertNotNil(totalTime.totalTime)
    }
    
    func testGetCurrentSessionDurationAsync() async throws {
        // Test async retrieval of current session duration
        let task = await taskManager.createTaskAsync(title: "Test Task for Current Duration", description: "Test Description for Current Duration", priority: .medium)
        _ = await timeTrackingManager.startTimeTrackingAsync(for: task.id)
        
        try await Task.sleep(nanoseconds: 100_000_000) // 0.1 second
        
        let duration = await timeTrackingManager.getCurrentSessionDurationAsync(for: task.id)
        XCTAssertNotNil(duration)
        XCTAssertNotNil(duration.currentDuration)
        XCTAssertNotNil(duration.sessionStartTime)
        XCTAssertNotNil(duration.calculationTimestamp)
        XCTAssertGreaterThan(duration.currentDuration, 0)
    }
    
    func testGetCurrentSessionDurationAsyncWithTimeout() async throws {
        // Test async retrieval of current session duration with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Current Duration Timeout", description: "Test Description for Current Duration Timeout", priority: .medium)
        let duration = await timeTrackingManager.getCurrentSessionDurationAsync(for: task.id, timeout: 2.0)
        XCTAssertNotNil(duration)
        XCTAssertNotNil(duration.currentDuration)
    }
    
    // MARK: - Async Time Tracking Status Tests
    
    func testIsTimeTrackingActiveAsync() async throws {
        // Test async check of time tracking status
        let task = await taskManager.createTaskAsync(title: "Test Task for Status", description: "Test Description for Status", priority: .medium)
        
        // Check before starting
        let statusBefore = await timeTrackingManager.isTimeTrackingActiveAsync(for: task.id)
        XCTAssertFalse(statusBefore.isActive)
        
        // Start tracking
        _ = await timeTrackingManager.startTimeTrackingAsync(for: task.id)
        
        // Check after starting
        let statusAfter = await timeTrackingManager.isTimeTrackingActiveAsync(for: task.id)
        XCTAssertTrue(statusAfter.isActive)
        XCTAssertNotNil(statusAfter.session)
        XCTAssertNotNil(statusAfter.checkTimestamp)
    }
    
    func testIsTimeTrackingActiveAsyncWithTimeout() async throws {
        // Test async check of time tracking status with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Status Timeout", description: "Test Description for Status Timeout", priority: .medium)
        let status = await timeTrackingManager.isTimeTrackingActiveAsync(for: task.id, timeout: 2.0)
        XCTAssertNotNil(status.isActive)
        XCTAssertNotNil(status.session)
    }
    
    // MARK: - Async Time Tracking Reset Tests
    
    func testResetTimeTrackingAsync() async throws {
        // Test async reset of time tracking for a task
        let task = await taskManager.createTaskAsync(title: "Test Task for Reset", description: "Test Description for Reset", priority: .medium)
        
        // Start tracking and create some records
        _ = await timeTrackingManager.startTimeTrackingAsync(for: task.id)
        try await Task.sleep(nanoseconds: 50_000_000) // 0.05 second
        let stopResult = await timeTrackingManager.stopTimeTrackingAsync(for: task.id)
        XCTAssertTrue(stopResult.success)
        
        // Reset tracking
        let resetResult = await timeTrackingManager.resetTimeTrackingAsync(for: task.id)
        XCTAssertTrue(resetResult.success)
        XCTAssertNotNil(resetResult.resetTimestamp)
        XCTAssertNotNil(resetResult.clearedRecordCount)
        
        // Verify records are cleared
        let records = await timeTrackingManager.getTimeRecordsAsync(for: task.id)
        XCTAssertEqual(records.count, 0)
    }
    
    func testResetTimeTrackingAsyncWithTimeout() async throws {
        // Test async reset of time tracking for a task with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Reset Timeout", description: "Test Description for Reset Timeout", priority: .medium)
        let resetResult = await timeTrackingManager.resetTimeTrackingAsync(for: task.id, timeout: 2.0)
        XCTAssertTrue(resetResult.success)
        XCTAssertNotNil(resetResult.resetTimestamp)
    }
    
    // MARK: - Async Time Tracking Search Tests
    
    func testSearchTimeRecordsAsync() async throws {
        // Test async search of time tracking records
        let task = await taskManager.createTaskAsync(title: "Test Task for Search", description: "Test Description for Search", priority: .medium)
        
        // Create some time records
        for _ in 1...3 {
            _ = await timeTrackingManager.startTimeTrackingAsync(for: task.id)
            try await Task.sleep(nanoseconds: 50_000_000) // 0.05 second
            let stopResult = await timeTrackingManager.stopTimeTrackingAsync(for: task.id)
            XCTAssertTrue(stopResult.success)
        }
        
        let searchResults = await timeTrackingManager.searchTimeRecordsAsync(query: "test", for: task.id)
        XCTAssertNotNil(searchResults)
        XCTAssertGreaterThan(searchResults.count, 0)
    }
    
    func testSearchTimeRecordsAsyncWithTimeout() async throws {
        // Test async search of time tracking records with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Search Timeout", description: "Test Description for Search Timeout", priority: .medium)
        let searchResults = await timeTrackingManager.searchTimeRecordsAsync(query: "test", for: task.id, timeout: 2.0)
        XCTAssertNotNil(searchResults)
    }
    
    // MARK: - Async Time Tracking Statistics Tests
    
    func testGetTimeTrackingStatisticsAsync() async throws {
        // Test async retrieval of time tracking statistics
        let task = await taskManager.createTaskAsync(title: "Test Task for Statistics", description: "Test Description for Statistics", priority: .medium)
        
        // Create some time records
        for _ in 1...3 {
            _ = await timeTrackingManager.startTimeTrackingAsync(for: task.id)
            try await Task.sleep(nanoseconds: 50_000_000) // 0.05 second
            let stopResult = await timeTrackingManager.stopTimeTrackingAsync(for: task.id)
            XCTAssertTrue(stopResult.success)
        }
        
        let statistics = await timeTrackingManager.getTimeTrackingStatisticsAsync(for: task.id)
        XCTAssertNotNil(statistics)
        XCTAssertNotNil(statistics.totalSessions)
        XCTAssertNotNil(statistics.totalTime)
        XCTAssertNotNil(statistics.averageSessionDuration)
        XCTAssertNotNil(statistics.statisticsTimestamp)
    }
    
    func testGetTimeTrackingStatisticsAsyncWithTimeout() async throws {
        // Test async retrieval of time tracking statistics with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Statistics Timeout", description: "Test Description for Statistics Timeout", priority: .medium)
        let statistics = await timeTrackingManager.getTimeTrackingStatisticsAsync(for: task.id, timeout: 2.0)
        XCTAssertNotNil(statistics)
        XCTAssertNotNil(statistics.totalSessions)
    }
    
    // MARK: - Async Time Tracking Export/Import Tests
    
    func testExportTimeTrackingDataAsync() async throws {
        // Test async export of time tracking data
        let task = await taskManager.createTaskAsync(title: "Test Task for Export", description: "Test Description for Export", priority: .medium)
        let exportResult = await timeTrackingManager.exportTimeTrackingDataAsync(for: task.id)
        XCTAssertTrue(exportResult.success)
        XCTAssertNotNil(exportResult.exportedData)
        XCTAssertNotNil(exportResult.exportTimestamp)
        XCTAssertNotNil(exportResult.exportFormat)
    }
    
    func testExportTimeTrackingDataAsyncWithTimeout() async throws {
        // Test async export of time tracking data with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Export Timeout", description: "Test Description for Export Timeout", priority: .medium)
        let exportResult = await timeTrackingManager.exportTimeTrackingDataAsync(for: task.id, timeout: 2.0)
        XCTAssertTrue(exportResult.success)
        XCTAssertNotNil(exportResult.exportedData)
    }
    
    func testImportTimeTrackingDataAsync() async throws {
        // Test async import of time tracking data
        let task = await taskManager.createTaskAsync(title: "Test Task for Import", description: "Test Description for Import", priority: .medium)
        let sampleData = Data("sample time tracking data".utf8)
        let importResult = await timeTrackingManager.importTimeTrackingDataAsync(data: sampleData, for: task.id)
        XCTAssertTrue(importResult.success)
        XCTAssertNotNil(importResult.importedRecordCount)
        XCTAssertNotNil(importResult.importTimestamp)
    }
    
    func testImportTimeTrackingDataAsyncWithTimeout() async throws {
        // Test async import of time tracking data with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Import Timeout", description: "Test Description for Import Timeout", priority: .medium)
        let sampleData = Data("sample time tracking data timeout".utf8)
        let importResult = await timeTrackingManager.importTimeTrackingDataAsync(data: sampleData, for: task.id, timeout: 2.5)
        XCTAssertTrue(importResult.success)
        XCTAssertNotNil(importResult.importedRecordCount)
    }
    
    // MARK: - Async Time Tracking Health Check Tests
    
    func testPerformTimeTrackingHealthCheckAsync() async throws {
        // Test async time tracking health check
        let task = await taskManager.createTaskAsync(title: "Test Task for Health Check", description: "Test Description for Health Check", priority: .medium)
        let healthCheck = await timeTrackingManager.performTimeTrackingHealthCheckAsync(for: task.id)
        XCTAssertNotNil(healthCheck)
        XCTAssertNotNil(healthCheck.overallHealth)
        XCTAssertNotNil(healthCheck.timeTrackingHealth)
        XCTAssertNotNil(healthCheck.systemHealth)
        XCTAssertNotNil(healthCheck.checkTimestamp)
    }
    
    func testPerformTimeTrackingHealthCheckAsyncWithTimeout() async throws {
        // Test async time tracking health check with timeout
        let task = await taskManager.createTaskAsync(title: "Test Task for Health Check Timeout", description: "Test Description for Health Check Timeout", priority: .medium)
        let healthCheck = await timeTrackingManager.performTimeTrackingHealthCheckAsync(for: task.id, timeout: 3.0)
        XCTAssertNotNil(healthCheck)
        XCTAssertNotNil(healthCheck.overallHealth)
    }
}
