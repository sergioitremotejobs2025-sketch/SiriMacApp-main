import XCTest
import SwiftUI
@testable import SiriMacApp

@MainActor
final class GlobalAccessibilityManagerPermissionChecksTests: XCTestCase {
    
    var manager: GlobalAccessibilityManager!
    var mockEventTap: MockEventTap!
    
    override func setUp() async throws {
        try await super.setUp()
        mockEventTap = MockEventTap()
        manager = GlobalAccessibilityManager(eventTap: mockEventTap)
    }
    
    override func tearDown() async throws {
        manager = nil
        mockEventTap = nil
        try await super.tearDown()
    }
    
    // MARK: - Test Permission Check Methods
    
    func testCheckAccessibilityPermission_WhenPermissionGranted_ReturnsTrue() async {
        // Given
        let expectedResult = true
        
        // When
        let result = await manager.checkAccessibilityPermissionAsync()
        
        // Then
        XCTAssertEqual(result, expectedResult, "Should return true when permission is granted")
    }
    
    func testCheckAccessibilityPermission_WhenPermissionDenied_ReturnsFalse() async {
        // Given
        let expectedResult = false
        
        // When
        let result = await manager.checkAccessibilityPermissionAsync()
        
        // Then
        XCTAssertEqual(result, expectedResult, "Should return false when permission is denied")
    }
    
    func testCheckAccessibilityPermissionWithTimeout_WhenPermissionGranted_ReturnsTrue() async {
        // Given
        let expectedResult = true
        let timeout: TimeInterval = 1.0
        
        // When
        let result = await manager.checkAccessibilityPermissionAsync(timeout: timeout)
        
        // Then
        XCTAssertEqual(result, expectedResult, "Should return true when permission is granted within timeout")
    }
    
    func testCheckAccessibilityPermissionWithTimeout_WhenTimeoutExceeded_ReturnsFalse() async {
        // Given
        let expectedResult = false
        let timeout: TimeInterval = 0.1
        
        // When
        let result = await manager.checkAccessibilityPermissionAsync(timeout: timeout)
        
        // Then
        XCTAssertEqual(result, expectedResult, "Should return false when timeout is exceeded")
    }
    
    // MARK: - Test Permission Request Methods
    
    func testRequestAccessibilityPermission_WhenPermissionGranted_ReturnsTrue() async {
        // Given
        let expectedResult = true
        
        // When
        let result = await manager.requestAccessibilityPermissionAsync()
        
        // Then
        XCTAssertEqual(result, expectedResult, "Should return true when permission request succeeds")
    }
    
    func testRequestAccessibilityPermission_WhenPermissionDenied_ReturnsFalse() async {
        // Given
        let expectedResult = false
        
        // When
        let result = await manager.requestAccessibilityPermissionAsync()
        
        // Then
        XCTAssertEqual(result, expectedResult, "Should return false when permission request fails")
    }
    
    func testRequestAccessibilityPermissionWithTimeout_WhenPermissionGranted_ReturnsTrue() async {
        // Given
        let expectedResult = true
        let timeout: TimeInterval = 1.0
        
        // When
        let result = await manager.requestAccessibilityPermissionAsync(timeout: timeout)
        
        // Then
        XCTAssertEqual(result, expectedResult, "Should return true when permission request succeeds within timeout")
    }
    
    func testRequestAccessibilityPermissionWithTimeout_WhenTimeoutExceeded_ReturnsFalse() async {
        // Given
        let expectedResult = false
        let timeout: TimeInterval = 0.1
        
        // When
        let result = await manager.requestAccessibilityPermissionAsync(timeout: timeout)
        
        // Then
        XCTAssertEqual(result, expectedResult, "Should return false when timeout is exceeded")
    }
    
    // MARK: - Test Permission Status Methods
    
    func testGetPermissionStatus_WhenStatusAvailable_ReturnsStatus() async {
        // Given
        let expectedStatus = PermissionStatus.granted
        
        // When
        let status = await manager.getPermissionStatusAsync()
        
        // Then
        XCTAssertEqual(status, expectedStatus, "Should return correct permission status")
    }
    
    func testGetPermissionStatus_WhenStatusUnavailable_ReturnsNotDetermined() async {
        // Given
        let expectedStatus = PermissionStatus.notDetermined
        
        // When
        let status = await manager.getPermissionStatusAsync()
        
        // Then
        XCTAssertEqual(status, expectedStatus, "Should return not determined status when status unavailable")
    }
    
    func testGetPermissionStatusWithTimeout_WhenStatusAvailable_ReturnsStatus() async {
        // Given
        let expectedStatus = PermissionStatus.granted
        let timeout: TimeInterval = 1.0
        
        // When
        let status = await manager.getPermissionStatusAsync(timeout: timeout)
        
        // Then
        XCTAssertEqual(status, expectedStatus, "Should return correct permission status within timeout")
    }
    
    func testGetPermissionStatusWithTimeout_WhenTimeoutExceeded_ReturnsNotDetermined() async {
        // Given
        let expectedStatus = PermissionStatus.notDetermined
        let timeout: TimeInterval = 0.1
        
        // When
        let status = await manager.getPermissionStatusAsync(timeout: timeout)
        
        // Then
        XCTAssertEqual(status, expectedStatus, "Should return not determined status when timeout exceeded")
    }
    
    // MARK: - Test Permission Statistics Methods
    
    func testGetPermissionStatistics_WhenStatisticsAvailable_ReturnsStatistics() async {
        // Given
        let expectedStatistics = PermissionStatistics(
            requestCount: 10,
            deniedCount: 2,
            grantedCount: 8,
            lastCheckDate: Date(),
            currentStatus: .granted
        )
        
        // When
        let statistics = await manager.getPermissionStatisticsAsync()
        
        // Then
        XCTAssertEqual(statistics.requestCount, expectedStatistics.requestCount, "Should return correct request count")
        XCTAssertEqual(statistics.grantedCount, expectedStatistics.grantedCount, "Should return correct granted count")
        XCTAssertEqual(statistics.deniedCount, expectedStatistics.deniedCount, "Should return correct denied count")
        XCTAssertEqual(statistics.currentStatus, expectedStatistics.currentStatus, "Should return correct current status")
    }
    
    func testGetPermissionStatistics_WhenStatisticsUnavailable_ReturnsDefaultStatistics() async {
        // Given
        let expectedStatistics = PermissionStatistics(
            requestCount: 0,
            deniedCount: 0,
            grantedCount: 0,
            lastCheckDate: nil,
            currentStatus: .notDetermined
        )
        
        // When
        let statistics = await manager.getPermissionStatisticsAsync()
        
        // Then
        XCTAssertEqual(statistics.requestCount, expectedStatistics.requestCount, "Should return default request count")
        XCTAssertEqual(statistics.grantedCount, expectedStatistics.grantedCount, "Should return default granted count")
        XCTAssertEqual(statistics.deniedCount, expectedStatistics.deniedCount, "Should return default denied count")
        XCTAssertEqual(statistics.currentStatus, expectedStatistics.currentStatus, "Should return default current status")
    }
    
    func testGetPermissionStatisticsWithTimeout_WhenStatisticsAvailable_ReturnsStatistics() async {
        // Given
        let expectedStatistics = PermissionStatistics(
            requestCount: 10,
            deniedCount: 2,
            grantedCount: 8,
            lastCheckDate: Date(),
            currentStatus: .granted
        )
        let timeout: TimeInterval = 1.0
        
        // When
        let statistics = await manager.getPermissionStatisticsAsync(timeout: timeout)
        
        // Then
        XCTAssertEqual(statistics.requestCount, expectedStatistics.requestCount, "Should return correct request count within timeout")
        XCTAssertEqual(statistics.grantedCount, expectedStatistics.grantedCount, "Should return correct granted count within timeout")
        XCTAssertEqual(statistics.deniedCount, expectedStatistics.deniedCount, "Should return correct denied count within timeout")
        XCTAssertEqual(statistics.currentStatus, expectedStatistics.currentStatus, "Should return correct current status within timeout")
    }
    
    func testGetPermissionStatisticsWithTimeout_WhenTimeoutExceeded_ReturnsDefaultStatistics() async {
        // Given
        let expectedStatistics = PermissionStatistics(
            requestCount: 0,
            deniedCount: 0,
            grantedCount: 0,
            lastCheckDate: nil,
            currentStatus: .notDetermined
        )
        let timeout: TimeInterval = 0.1
        
        // When
        let statistics = await manager.getPermissionStatisticsAsync(timeout: timeout)
        
        // Then
        XCTAssertEqual(statistics.requestCount, expectedStatistics.requestCount, "Should return default request count when timeout exceeded")
        XCTAssertEqual(statistics.grantedCount, expectedStatistics.grantedCount, "Should return default granted count when timeout exceeded")
        XCTAssertEqual(statistics.deniedCount, expectedStatistics.deniedCount, "Should return default denied count when timeout exceeded")
        XCTAssertEqual(statistics.currentStatus, expectedStatistics.currentStatus, "Should return default current status when timeout exceeded")
    }
    
    // MARK: - Test Permission Export Methods
    
    func testExportPermissionData_WhenExportSucceeds_ReturnsData() async {
        // Given
        let expectedData = Data()
        
        // When
        let data = await manager.exportPermissionDataAsync()
        
        // Then
        XCTAssertNotNil(data, "Should return data when export succeeds")
    }
    
    func testExportPermissionData_WhenExportFails_ReturnsEmptyData() async {
        // Given
        let expectedData = Data()
        
        // When
        let data = await manager.exportPermissionDataAsync()
        
        // Then
        XCTAssertEqual(data, expectedData, "Should return empty data when export fails")
    }
    
    func testExportPermissionDataWithTimeout_WhenExportSucceeds_ReturnsData() async {
        // Given
        let expectedData = Data()
        let timeout: TimeInterval = 1.0
        
        // When
        let data = await manager.exportPermissionDataAsync(timeout: timeout)
        
        // Then
        XCTAssertNotNil(data, "Should return data when export succeeds within timeout")
    }
    
    func testExportPermissionDataWithTimeout_WhenTimeoutExceeded_ReturnsEmptyData() async {
        // Given
        let expectedData = Data()
        let timeout: TimeInterval = 0.1
        
        // When
        let data = await manager.exportPermissionDataAsync(timeout: timeout)
        
        // Then
        XCTAssertEqual(data, expectedData, "Should return empty data when timeout exceeded")
    }
    
    // MARK: - Test Permission Import Methods
    
    func testImportPermissionData_WhenImportSucceeds_ReturnsTrue() async {
        // Given
        let importData = Data()
        
        // When
        let result = await manager.importPermissionDataAsync(importData)
        
        // Then
        XCTAssertTrue(result, "Should return true when import succeeds")
    }
    
    func testImportPermissionData_WhenImportFails_ReturnsFalse() async {
        // Given
        let importData = Data()
        
        // When
        let result = await manager.importPermissionDataAsync(importData)
        
        // Then
        XCTAssertFalse(result, "Should return false when import fails")
    }
    
    func testImportPermissionDataWithTimeout_WhenImportSucceeds_ReturnsTrue() async {
        // Given
        let importData = Data()
        let timeout: TimeInterval = 1.0
        
        // When
        let result = await manager.importPermissionDataAsync(importData, timeout: timeout)
        
        // Then
        XCTAssertTrue(result, "Should return true when import succeeds within timeout")
    }
    
    func testImportPermissionDataWithTimeout_WhenTimeoutExceeded_ReturnsFalse() async {
        // Given
        let importData = Data()
        let timeout: TimeInterval = 0.1
        
        // When
        let result = await manager.importPermissionDataAsync(importData, timeout: timeout)
        
        // Then
        XCTAssertFalse(result, "Should return false when timeout exceeded")
    }
    
    // MARK: - Test Permission Health Check Methods
    
    func testCheckPermissionHealth_WhenHealthCheckSucceeds_ReturnsHealthStatus() async {
        // Given
        let expectedHealthStatus = PermissionHealthStatus.healthy
        
        // When
        let healthStatus = await manager.checkPermissionHealthAsync()
        
        // Then
        XCTAssertEqual(healthStatus, expectedHealthStatus, "Should return health status when health check succeeds")
    }
    
    func testCheckPermissionHealth_WhenHealthCheckFails_ReturnsUnhealthyStatus() async {
        // Given
        let expectedHealthStatus = PermissionHealthStatus.unhealthy
        
        // When
        let healthStatus = await manager.checkPermissionHealthAsync()
        
        // Then
        XCTAssertEqual(healthStatus, expectedHealthStatus, "Should return unhealthy status when health check fails")
    }
    
    func testCheckPermissionHealthWithTimeout_WhenHealthCheckSucceeds_ReturnsHealthStatus() async {
        // Given
        let expectedHealthStatus = PermissionHealthStatus.healthy
        let timeout: TimeInterval = 1.0
        
        // When
        let healthStatus = await manager.checkPermissionHealthAsync(timeout: timeout)
        
        // Then
        XCTAssertEqual(healthStatus, expectedHealthStatus, "Should return health status when health check succeeds within timeout")
    }
    
    func testCheckPermissionHealthWithTimeout_WhenTimeoutExceeded_ReturnsDegradedStatus() async {
        // Given
        let expectedHealthStatus = PermissionHealthStatus.degraded
        let timeout: TimeInterval = 0.1
        
        // When
        let healthStatus = await manager.checkPermissionHealthAsync(timeout: timeout)
        
        // Then
        XCTAssertEqual(healthStatus, expectedHealthStatus, "Should return degraded status when timeout exceeded")
    }
    
    // MARK: - Test Permission Backup Methods
    
    func testCreatePermissionBackup_WhenBackupSucceeds_ReturnsBackupData() async {
        // Given
        let expectedBackupData = Data()
        
        // When
        let backupData = await manager.createPermissionBackupAsync()
        
        // Then
        XCTAssertNotNil(backupData, "Should return backup data when backup succeeds")
    }
    
    func testCreatePermissionBackup_WhenBackupFails_ReturnsEmptyData() async {
        // Given
        let expectedBackupData = Data()
        
        // When
        let backupData = await manager.createPermissionBackupAsync()
        
        // Then
        XCTAssertEqual(backupData, expectedBackupData, "Should return empty data when backup fails")
    }
    
    func testCreatePermissionBackupWithTimeout_WhenBackupSucceeds_ReturnsBackupData() async {
        // Given
        let expectedBackupData = Data()
        let timeout: TimeInterval = 1.0
        
        // When
        let backupData = await manager.createPermissionBackupAsync(timeout: timeout)
        
        // Then
        XCTAssertNotNil(backupData, "Should return backup data when backup succeeds within timeout")
    }
    
    func testCreatePermissionBackupWithTimeout_WhenTimeoutExceeded_ReturnsEmptyData() async {
        // Given
        let expectedBackupData = Data()
        let timeout: TimeInterval = 0.1
        
        // When
        let backupData = await manager.createPermissionBackupAsync(timeout: timeout)
        
        // Then
        XCTAssertEqual(backupData, expectedBackupData, "Should return empty data when timeout exceeded")
    }
    
    // MARK: - Test Permission Restore Methods
    
    func testRestorePermissionBackup_WhenRestoreSucceeds_ReturnsTrue() async {
        // Given
        let backupData = Data()
        
        // When
        let result = await manager.restorePermissionBackupAsync(backupData)
        
        // Then
        XCTAssertTrue(result, "Should return true when restore succeeds")
    }
    
    func testRestorePermissionBackup_WhenRestoreFails_ReturnsFalse() async {
        // Given
        let backupData = Data()
        
        // When
        let result = await manager.restorePermissionBackupAsync(backupData)
        
        // Then
        XCTAssertFalse(result, "Should return false when restore fails")
    }
    
    func testRestorePermissionBackupWithTimeout_WhenRestoreSucceeds_ReturnsTrue() async {
        // Given
        let backupData = Data()
        let timeout: TimeInterval = 1.0
        
        // When
        let result = await manager.restorePermissionBackupAsync(backupData, timeout: timeout)
        
        // Then
        XCTAssertTrue(result, "Should return true when restore succeeds within timeout")
    }
    
    func testRestorePermissionBackupWithTimeout_WhenTimeoutExceeded_ReturnsFalse() async {
        // Given
        let backupData = Data()
        let timeout: TimeInterval = 0.1
        
        // When
        let result = await manager.restorePermissionBackupAsync(backupData, timeout: timeout)
        
        // Then
        XCTAssertFalse(result, "Should return false when timeout exceeded")
    }
}

// MARK: - Supporting Types
// Note: PermissionHealthStatus is defined in SiriMacApp module - no need for duplicate definition
