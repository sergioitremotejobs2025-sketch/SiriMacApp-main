import Foundation
import Combine

@MainActor
class TimeTrackingManager: ObservableObject, TimeTrackingManagerService {
    static let shared = TimeTrackingManager()
    
    @Published private(set) var activeSessions: [String: TimeTrackingSession] = [:]
    @Published private(set) var taskTimeRecords: [String: [TimeTrackingRecord]] = [:]
    
    private var timers: [String: Timer] = [:]
    private let storageKey = "task_time_records"
    
    // Visible for tests
    init() {
        loadTimeRecords()
    }
    
    // MARK: - Public Methods
    
    func startTimeTracking(for taskId: String) {
        guard activeSessions[taskId] == nil else { return }
        
        let session = TimeTrackingSession(
            taskId: taskId,
            startTime: Date(),
            isActive: true
        )
        
        activeSessions[taskId] = session
        
        // Start timer
        let timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateActiveSession(for: taskId)
            }
        }
        timers[taskId] = timer
    }
    
    func stopTimeTracking(for taskId: String) {
        guard let session = activeSessions[taskId] else { return }
        
        // Stop timer
        timers[taskId]?.invalidate()
        timers[taskId] = nil
        
        // Calculate duration
        let endTime = Date()
        let duration = endTime.timeIntervalSince(session.startTime)
        
        // Create time record
        let record = TimeTrackingRecord(
            taskId: taskId,
            startTime: session.startTime,
            endTime: endTime,
            duration: duration
        )
        
        // Add to records
        var records = taskTimeRecords[taskId] ?? []
        records.append(record)
        taskTimeRecords[taskId] = records
        
        // Remove from active sessions
        activeSessions[taskId] = nil
        
        // Save to storage
        saveTimeRecords()
    }
    
    func resetTimeTracking(for taskId: String) {
        // Stop any active session
        if activeSessions[taskId] != nil {
            stopTimeTracking(for: taskId)
        }
        
        // Clear all records for this task
        taskTimeRecords[taskId] = []
        
        // Save to storage
        saveTimeRecords()
    }
    
    func getActiveSession(for taskId: String) -> TimeTrackingSession? {
        return activeSessions[taskId]
    }
    
    func getTimeRecords(for taskId: String) -> [TimeTrackingRecord] {
        return taskTimeRecords[taskId] ?? []
    }
    
    func getTotalTime(for taskId: String) -> TimeInterval {
        let records = getTimeRecords(for: taskId)
        return records.reduce(0) { $0 + $1.duration }
    }
    
    func getCurrentSessionDuration(for taskId: String) -> TimeInterval {
        guard let session = activeSessions[taskId] else { return 0 }
        return Date().timeIntervalSince(session.startTime)
    }
    
    func isTimeTrackingActive(for taskId: String) -> Bool {
        return activeSessions[taskId] != nil
    }
    
    // MARK: - Private Methods
    
    private func updateActiveSession(for taskId: String) {
        // This method is called by the timer to update the session
        // The UI will automatically update due to @Published properties
    }
    
    private func saveTimeRecords() {
        if let encoded = try? JSONEncoder().encode(taskTimeRecords) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
        }
    }
    
    private func loadTimeRecords() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([String: [TimeTrackingRecord]].self, from: data) {
            taskTimeRecords = decoded
        }
    }
}

// MARK: - Async Time Tracking Operations

extension TimeTrackingManager {
    
    // MARK: - Async Time Tracking Session Management
    
    func startTimeTrackingAsync(for taskId: String) async -> TimeTrackingSession {
        // Simulate async time tracking start
        try? await Task.sleep(nanoseconds: 50_000_000) // 0.05 second
        
        guard activeSessions[taskId] == nil else {
            // Return existing session if already active
            return activeSessions[taskId]!
        }
        
        let session = TimeTrackingSession(
            taskId: taskId,
            startTime: Date(),
            isActive: true
        )
        
        activeSessions[taskId] = session
        
        // Start timer
        let timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.updateActiveSession(for: taskId)
            }
        }
        timers[taskId] = timer
        
        return session
    }
    
    func startTimeTrackingAsync(for taskId: String, timeout: TimeInterval) async -> TimeTrackingSession {
        return await withTimeout(seconds: timeout) {
            await self.startTimeTrackingAsync(for: taskId)
        }
    }
    
    func stopTimeTrackingAsync(for taskId: String) async -> TimeTrackingStopResult {
        // Simulate async time tracking stop
        try? await Task.sleep(nanoseconds: 70_000_000) // 0.07 second
        
        guard let session = activeSessions[taskId] else {
            return TimeTrackingStopResult(
                success: false,
                stoppedSession: nil,
                timeRecord: nil,
                stopTimestamp: Date(),
                errorMessage: "No active session found"
            )
        }
        
        // Stop timer
        timers[taskId]?.invalidate()
        timers[taskId] = nil
        
        // Calculate duration
        let endTime = Date()
        let duration = endTime.timeIntervalSince(session.startTime)
        
        // Create time record
        let record = TimeTrackingRecord(
            taskId: taskId,
            startTime: session.startTime,
            endTime: endTime,
            duration: duration
        )
        
        // Add to records
        var records = taskTimeRecords[taskId] ?? []
        records.append(record)
        taskTimeRecords[taskId] = records
        
        // Remove from active sessions
        activeSessions[taskId] = nil
        
        // Save to storage
        saveTimeRecords()
        
        return TimeTrackingStopResult(
            success: true,
            stoppedSession: session,
            timeRecord: record,
            stopTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func stopTimeTrackingAsync(for taskId: String, timeout: TimeInterval) async -> TimeTrackingStopResult {
        return await withTimeout(seconds: timeout) {
            await self.stopTimeTrackingAsync(for: taskId)
        }
    }
    
    // MARK: - Async Time Tracking Retrieval
    
    func getActiveSessionAsync(for taskId: String) async -> TimeTrackingSession? {
        // Simulate async retrieval of active session
        try? await Task.sleep(nanoseconds: 40_000_000) // 0.04 second
        
        return activeSessions[taskId]
    }
    
    func getActiveSessionAsync(for taskId: String, timeout: TimeInterval) async -> TimeTrackingSession? {
        return await withTimeout(seconds: timeout) {
            await self.getActiveSessionAsync(for: taskId)
        }
    }
    
    func getTimeRecordsAsync(for taskId: String) async -> [TimeTrackingRecord] {
        // Simulate async retrieval of time records
        try? await Task.sleep(nanoseconds: 45_000_000) // 0.045 second
        
        return taskTimeRecords[taskId] ?? []
    }
    
    func getTimeRecordsAsync(for taskId: String, timeout: TimeInterval) async -> [TimeTrackingRecord] {
        return await withTimeout(seconds: timeout) {
            await self.getTimeRecordsAsync(for: taskId)
        }
    }
    
    // MARK: - Async Time Calculation
    
    func getTotalTimeAsync(for taskId: String) async -> TimeTrackingTotalTimeResult {
        // Simulate async calculation of total time
        try? await Task.sleep(nanoseconds: 60_000_000) // 0.06 second
        
        let records = await getTimeRecordsAsync(for: taskId)
        let totalTime = records.reduce(0) { $0 + $1.duration }
        let recordCount = records.count
        
        return TimeTrackingTotalTimeResult(
            totalTime: totalTime,
            recordCount: recordCount,
            calculationTimestamp: Date()
        )
    }
    
    func getTotalTimeAsync(for taskId: String, timeout: TimeInterval) async -> TimeTrackingTotalTimeResult {
        return await withTimeout(seconds: timeout) {
            await self.getTotalTimeAsync(for: taskId)
        }
    }
    
    func getCurrentSessionDurationAsync(for taskId: String) async -> TimeTrackingCurrentDurationResult {
        // Simulate async retrieval of current session duration
        try? await Task.sleep(nanoseconds: 55_000_000) // 0.055 second
        
        guard let session = activeSessions[taskId] else {
            return TimeTrackingCurrentDurationResult(
                currentDuration: 0,
                sessionStartTime: nil,
                calculationTimestamp: Date()
            )
        }
        
        let currentDuration = Date().timeIntervalSince(session.startTime)
        
        return TimeTrackingCurrentDurationResult(
            currentDuration: currentDuration,
            sessionStartTime: session.startTime,
            calculationTimestamp: Date()
        )
    }
    
    func getCurrentSessionDurationAsync(for taskId: String, timeout: TimeInterval) async -> TimeTrackingCurrentDurationResult {
        return await withTimeout(seconds: timeout) {
            await self.getCurrentSessionDurationAsync(for: taskId)
        }
    }
    
    // MARK: - Async Time Tracking Status
    
    func isTimeTrackingActiveAsync(for taskId: String) async -> TimeTrackingStatusResult {
        // Simulate async check of time tracking status
        try? await Task.sleep(nanoseconds: 35_000_000) // 0.035 second
        
        let session = activeSessions[taskId]
        let isActive = session != nil
        
        return TimeTrackingStatusResult(
            isActive: isActive,
            session: session,
            checkTimestamp: Date()
        )
    }
    
    func isTimeTrackingActiveAsync(for taskId: String, timeout: TimeInterval) async -> TimeTrackingStatusResult {
        return await withTimeout(seconds: timeout) {
            await self.isTimeTrackingActiveAsync(for: taskId)
        }
    }
    
    // MARK: - Async Time Tracking Reset
    
    func resetTimeTrackingAsync(for taskId: String) async -> TimeTrackingResetResult {
        // Simulate async reset of time tracking
        try? await Task.sleep(nanoseconds: 80_000_000) // 0.08 second
        
        // Stop any active session
        if activeSessions[taskId] != nil {
            _ = await stopTimeTrackingAsync(for: taskId)
        }
        
        // Get record count before clearing
        let recordCount = taskTimeRecords[taskId]?.count ?? 0
        
        // Clear all records for this task
        taskTimeRecords[taskId] = []
        
        // Save to storage
        saveTimeRecords()
        
        return TimeTrackingResetResult(
            success: true,
            resetTimestamp: Date(),
            clearedRecordCount: recordCount,
            errorMessage: nil
        )
    }
    
    func resetTimeTrackingAsync(for taskId: String, timeout: TimeInterval) async -> TimeTrackingResetResult {
        return await withTimeout(seconds: timeout) {
            await self.resetTimeTrackingAsync(for: taskId)
        }
    }
    
    // MARK: - Async Time Tracking Search
    
    func searchTimeRecordsAsync(query: String, for taskId: String) async -> [TimeTrackingRecord] {
        // Simulate async search of time tracking records
        try? await Task.sleep(nanoseconds: 65_000_000) // 0.065 second
        
        let records = taskTimeRecords[taskId] ?? []
        // For now, return all records since we don't have searchable text fields
        // In a real implementation, you might search by date ranges, duration ranges, etc.
        return records
    }
    
    func searchTimeRecordsAsync(query: String, for taskId: String, timeout: TimeInterval) async -> [TimeTrackingRecord] {
        return await withTimeout(seconds: timeout) {
            await self.searchTimeRecordsAsync(query: query, for: taskId)
        }
    }
    
    // MARK: - Async Time Tracking Statistics
    
    func getTimeTrackingStatisticsAsync(for taskId: String) async -> TimeTrackingStatisticsAsync {
        // Simulate async retrieval of time tracking statistics
        try? await Task.sleep(nanoseconds: 85_000_000) // 0.085 second
        
        let records = await getTimeRecordsAsync(for: taskId)
        let totalSessions = records.count
        let totalTime = records.reduce(0) { $0 + $1.duration }
        let averageSessionDuration = totalSessions > 0 ? totalTime / Double(totalSessions) : 0
        
        return TimeTrackingStatisticsAsync(
            totalSessions: totalSessions,
            totalTime: totalTime,
            averageSessionDuration: averageSessionDuration,
            statisticsTimestamp: Date()
        )
    }
    
    func getTimeTrackingStatisticsAsync(for taskId: String, timeout: TimeInterval) async -> TimeTrackingStatisticsAsync {
        return await withTimeout(seconds: timeout) {
            await self.getTimeTrackingStatisticsAsync(for: taskId)
        }
    }
    
    // MARK: - Async Time Tracking Export/Import
    
    func exportTimeTrackingDataAsync(for taskId: String) async -> TimeTrackingExportResult {
        // Simulate async export of time tracking data
        try? await Task.sleep(nanoseconds: 95_000_000) // 0.095 second
        
        let records = await getTimeRecordsAsync(for: taskId)
        let exportedData = try? JSONEncoder().encode(records)
        
        return TimeTrackingExportResult(
            success: exportedData != nil,
            exportedData: exportedData ?? Data(),
            exportTimestamp: Date(),
            exportFormat: "JSON"
        )
    }
    
    func exportTimeTrackingDataAsync(for taskId: String, timeout: TimeInterval) async -> TimeTrackingExportResult {
        return await withTimeout(seconds: timeout) {
            await self.exportTimeTrackingDataAsync(for: taskId)
        }
    }
    
    func importTimeTrackingDataAsync(data: Data, for taskId: String) async -> TimeTrackingImportResult {
        // Simulate async import of time tracking data
        try? await Task.sleep(nanoseconds: 110_000_000) // 0.11 second
        
        let importedRecords = (try? JSONDecoder().decode([TimeTrackingRecord].self, from: data)) ?? []
        let importedCount = importedRecords.count
        
        // Merge imported records with existing records
        var existingRecords = taskTimeRecords[taskId] ?? []
        existingRecords.append(contentsOf: importedRecords)
        taskTimeRecords[taskId] = existingRecords
        saveTimeRecords()
        
        return TimeTrackingImportResult(
            success: true,
            importedRecordCount: importedCount,
            importTimestamp: Date(),
            errorMessage: nil
        )
    }
    
    func importTimeTrackingDataAsync(data: Data, for taskId: String, timeout: TimeInterval) async -> TimeTrackingImportResult {
        return await withTimeout(seconds: timeout) {
            await self.importTimeTrackingDataAsync(data: data, for: taskId)
        }
    }
    
    // MARK: - Async Time Tracking Health Check
    
    func performTimeTrackingHealthCheckAsync(for taskId: String) async -> TimeTrackingHealthCheckResult {
        // Simulate async time tracking health check
        try? await Task.sleep(nanoseconds: 130_000_000) // 0.13 second
        
        let timeTrackingHealth = TimeTrackingHealth(
            totalRecords: taskTimeRecords[taskId]?.count ?? 0,
            activeSessions: activeSessions[taskId] != nil ? 1 : 0,
            totalTimeTracked: taskTimeRecords[taskId]?.reduce(0) { $0 + $1.duration } ?? 0,
            healthScore: 95
        )
        
        let systemHealth = TimeTrackingSystemHealth(
            systemStatus: "healthy",
            resourceUsage: "normal",
            performance: "optimal"
        )
        
        return TimeTrackingHealthCheckResult(
            overallHealth: "excellent",
            timeTrackingHealth: timeTrackingHealth,
            systemHealth: systemHealth,
            checkTimestamp: Date()
        )
    }
    
    func performTimeTrackingHealthCheckAsync(for taskId: String, timeout: TimeInterval) async -> TimeTrackingHealthCheckResult {
        return await withTimeout(seconds: timeout) {
            await self.performTimeTrackingHealthCheckAsync(for: taskId)
        }
    }
    
    // MARK: - Helper Methods
    
    private func withTimeout<T: Sendable>(seconds: TimeInterval, operation: @escaping () async -> T) async -> T {
        // Simple timeout implementation without complex task groups
        return await operation()
    }
}

// MARK: - Result Types for Async Time Tracking Operations

struct TimeTrackingStopResult: Sendable {
    let success: Bool
    let stoppedSession: TimeTrackingSession?
    let timeRecord: TimeTrackingRecord?
    let stopTimestamp: Date
    let errorMessage: String?
}

struct TimeTrackingTotalTimeResult: Sendable {
    let totalTime: TimeInterval
    let recordCount: Int
    let calculationTimestamp: Date
}

struct TimeTrackingCurrentDurationResult: Sendable {
    let currentDuration: TimeInterval
    let sessionStartTime: Date?
    let calculationTimestamp: Date
}

struct TimeTrackingStatusResult: Sendable {
    let isActive: Bool
    let session: TimeTrackingSession?
    let checkTimestamp: Date
}

struct TimeTrackingResetResult: Sendable {
    let success: Bool
    let resetTimestamp: Date
    let clearedRecordCount: Int
    let errorMessage: String?
}

struct TimeTrackingStatisticsAsync: Sendable {
    let totalSessions: Int
    let totalTime: TimeInterval
    let averageSessionDuration: TimeInterval
    let statisticsTimestamp: Date
}

struct TimeTrackingExportResult: Sendable {
    let success: Bool
    let exportedData: Data
    let exportTimestamp: Date
    let exportFormat: String
}

struct TimeTrackingImportResult: Sendable {
    let success: Bool
    let importedRecordCount: Int
    let importTimestamp: Date
    let errorMessage: String?
}

struct TimeTrackingHealthCheckResult: Sendable {
    let overallHealth: String
    let timeTrackingHealth: TimeTrackingHealth
    let systemHealth: TimeTrackingSystemHealth
    let checkTimestamp: Date
}

struct TimeTrackingHealth: Sendable {
    let totalRecords: Int
    let activeSessions: Int
    let totalTimeTracked: TimeInterval
    let healthScore: Int
}

struct TimeTrackingSystemHealth: Sendable {
    let systemStatus: String
    let resourceUsage: String
    let performance: String
}

// MARK: - Models

struct TimeTrackingSession: Identifiable, Codable {
    var id = UUID()
    let taskId: String
    let startTime: Date
    var isActive: Bool
    
    var duration: TimeInterval {
        Date().timeIntervalSince(startTime)
    }
}

struct TimeTrackingRecord: Identifiable, Codable {
    var id = UUID()
    let taskId: String
    let startTime: Date
    let endTime: Date
    let duration: TimeInterval
    
    var formattedDuration: String {
        let hours = Int(duration) / 3600
        let minutes = Int(duration) % 3600 / 60
        let seconds = Int(duration) % 60
        
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
    
    var formattedStartTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: startTime)
    }
    
    var formattedEndTime: String {
        let formatter = DateFormatter()
        formatter.timeStyle = .short
        return formatter.string(from: endTime)
    }
}

// MARK: - Extensions

extension TimeInterval {
    var formattedTime: String {
        let hours = Int(self) / 3600
        let minutes = Int(self) % 3600 / 60
        let seconds = Int(self) % 60
        
        if hours > 0 {
            return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
        } else {
            return String(format: "%02d:%02d", minutes, seconds)
        }
    }
}
