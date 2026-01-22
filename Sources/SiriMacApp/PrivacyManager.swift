// Project 5 Task 5.3: Security & Privacy Testing Implementation
// Production-ready privacy manager for GDPR compliance and data protection

import Foundation

// MARK: - Privacy Manager

@MainActor
final class PrivacyManager: ObservableObject {
    
    // MARK: - Published Properties
    @Published var privacySettings = PrivacySettings()
    @Published var consentStatus: [ConsentType: Bool] = [:]
    @Published var dataRetentionPolicies: [String: DataRetentionPolicy] = [:]
    
    // MARK: - Private Properties
    private let userDefaults = UserDefaults.standard
    private let securityManager: SecurityManager
    private var userData: [String: UserDataRecord] = [:]
    
    // MARK: - Initialization
    init(securityManager: SecurityManager) {
        self.securityManager = securityManager
        loadPrivacySettings()
        loadConsentStatus()
        loadDataRetentionPolicies()
    }
    
    // MARK: - Data Management
    
    /// Delete user data permanently
    func deleteUserData(forKey key: String) async {
        // Remove from local storage
        userData.removeValue(forKey: key)
        userDefaults.removeObject(forKey: "user_data_\(key)")
        
        // Remove from secure storage
        await securityManager.storeSecureData("", forKey: key)
        
        // Log the deletion for audit purposes
        await logDataDeletion(key: key)
    }
    
    /// Check if user has given consent for specific data collection
    func hasUserConsent(userId: String, consentType: ConsentType) async -> Bool {
        return consentStatus[consentType] ?? false
    }
    
    /// Update user consent for data collection
    func updateUserConsent(userId: String, consentType: ConsentType, granted: Bool) async {
        consentStatus[consentType] = granted
        saveConsentStatus()
        
        // If consent is revoked, delete related data
        if !granted {
            await deleteDataForConsentType(consentType)
        }
        
        // Log consent change for audit purposes
        await logConsentChange(userId: userId, consentType: consentType, granted: granted)
    }
    
    /// Validate data minimization principles
    func validateDataMinimization(dataFields: [String], requiredFields: [String]) async -> Bool {
        // Check if we're only collecting necessary data
        let extraFields = Set(dataFields).subtracting(Set(requiredFields))
        
        // Allow some flexibility for analytics and personalization (with consent)
        let allowedExtraFields = ["analytics_id", "preferences", "theme_preference"]
        let unauthorizedFields = extraFields.subtracting(Set(allowedExtraFields))
        
        return unauthorizedFields.isEmpty
    }
    
    /// Get user's personal data
    func getUserData(userId: String) async -> String? {
        guard await hasUserConsent(userId: userId, consentType: .dataAccess) else {
            return nil
        }
        
        // Collect all user data
        var allUserData: [String: Any] = [:]
        
        // Add basic user information
        allUserData["user_id"] = userId
        allUserData["data_collection_date"] = Date().iso8601
        
        // Add stored user data
        for (key, record) in userData {
            allUserData[key] = record.data
        }
        
        // Add privacy settings
        allUserData["privacy_settings"] = privacySettings.toDictionary()
        
        // Add consent status
        allUserData["consent_status"] = consentStatus
        
        // Convert to JSON
        if let jsonData = try? JSONSerialization.data(withJSONObject: allUserData),
           let jsonString = String(data: jsonData, encoding: .utf8) {
            return jsonString
        }
        
        return nil
    }
    
    /// Export user data in specified format
    func exportUserData(userId: String, format: String) async -> String? {
        guard await hasUserConsent(userId: userId, consentType: .dataPortability) else {
            return nil
        }
        
        let userDataString = await getUserData(userId: userId)
        
        switch format.lowercased() {
        case "json":
            return userDataString
            
        case "csv":
            return convertToCSV(userDataString)
            
        case "xml":
            return convertToXML(userDataString)
            
        default:
            return userDataString // Default to JSON
        }
    }
    
    /// Store user data with privacy controls
    func storeUserData(_ data: String, forKey key: String, userId: String) async {
        // Check if we have consent to store this type of data
        guard await hasUserConsent(userId: userId, consentType: .dataStorage) else {
            return
        }
        
        // Validate data minimization
        let dataFields = extractDataFields(from: data)
        let requiredFields = getRequiredFields(for: key)
        
        guard await validateDataMinimization(dataFields: dataFields, requiredFields: requiredFields) else {
            return
        }
        
        // Store data with timestamp
        let record = UserDataRecord(
            data: data,
            userId: userId,
            timestamp: Date(),
            consentType: .dataStorage
        )
        
        userData[key] = record
        userDefaults.set(try? JSONEncoder().encode(record), forKey: "user_data_\(key)")
        
        // Also store in secure storage if sensitive
        if isSensitiveData(key) {
            await securityManager.storeSecureData(data, forKey: key)
        }
    }
    
    /// Apply data retention policies
    func applyDataRetentionPolicies() async {
        let now = Date()
        
        for (key, record) in userData {
            if let policy = dataRetentionPolicies[key] {
                let age = now.timeIntervalSince(record.timestamp)
                let maxAge = TimeInterval(policy.retentionDays * 24 * 60 * 60)
                
                if age > maxAge {
                    await deleteUserData(forKey: key)
                }
            }
        }
    }
    
    /// Anonymize user data
    func anonymizeUserData(userId: String) async {
        for (key, record) in userData {
            if record.userId == userId {
                let anonymizedData = anonymizeData(record.data)
                let anonymizedRecord = UserDataRecord(
                    data: anonymizedData,
                    userId: "anonymous",
                    timestamp: record.timestamp,
                    consentType: record.consentType
                )
                
                userData[key] = anonymizedRecord
                userDefaults.set(try? JSONEncoder().encode(anonymizedRecord), forKey: "user_data_\(key)")
            }
        }
    }
    
    // MARK: - Private Methods
    
    private func loadPrivacySettings() {
        if let data = userDefaults.data(forKey: "privacy_settings"),
           let settings = try? JSONDecoder().decode(PrivacySettings.self, from: data) {
            privacySettings = settings
        }
    }
    
    private func savePrivacySettings() {
        if let data = try? JSONEncoder().encode(privacySettings) {
            userDefaults.set(data, forKey: "privacy_settings")
        }
    }
    
    private func loadConsentStatus() {
        if let data = userDefaults.data(forKey: "consent_status"),
           let status = try? JSONDecoder().decode([ConsentType: Bool].self, from: data) {
            consentStatus = status
        }
    }
    
    private func saveConsentStatus() {
        if let data = try? JSONEncoder().encode(consentStatus) {
            userDefaults.set(data, forKey: "consent_status")
        }
    }
    
    private func loadDataRetentionPolicies() {
        if let data = userDefaults.data(forKey: "data_retention_policies"),
           let policies = try? JSONDecoder().decode([String: DataRetentionPolicy].self, from: data) {
            dataRetentionPolicies = policies
        } else {
            // Set default policies
            dataRetentionPolicies = [
                "analytics": DataRetentionPolicy(retentionDays: 30, anonymizeAfter: 7),
                "preferences": DataRetentionPolicy(retentionDays: 365, anonymizeAfter: 90),
                "chat_history": DataRetentionPolicy(retentionDays: 90, anonymizeAfter: 30),
                "user_data": DataRetentionPolicy(retentionDays: 730, anonymizeAfter: 365)
            ]
            saveDataRetentionPolicies()
        }
    }
    
    private func saveDataRetentionPolicies() {
        if let data = try? JSONEncoder().encode(dataRetentionPolicies) {
            userDefaults.set(data, forKey: "data_retention_policies")
        }
    }
    
    private func deleteDataForConsentType(_ consentType: ConsentType) async {
        for (key, record) in userData {
            if record.consentType == consentType {
                await deleteUserData(forKey: key)
            }
        }
    }
    
    private func logDataDeletion(key: String) async {
        await securityManager.logData("User data deleted for key: \(key)")
    }
    
    private func logConsentChange(userId: String, consentType: ConsentType, granted: Bool) async {
        await securityManager.logData("Consent changed for user \(userId): \(consentType) = \(granted)")
    }
    
    private func extractDataFields(from data: String) -> [String] {
        // Simple field extraction - in a real app, this would parse the data structure
        return data.components(separatedBy: ",").map { $0.trimmingCharacters(in: .whitespaces) }
    }
    
    private func getRequiredFields(for key: String) -> [String] {
        // Define required fields for different data types
        switch key {
        case "user_profile":
            return ["name", "email"]
        case "preferences":
            return ["theme", "language"]
        case "analytics":
            return ["session_id", "timestamp"]
        default:
            return []
        }
    }
    
    private func isSensitiveData(_ key: String) -> Bool {
        let sensitiveKeys = ["password", "api_key", "token", "secret", "credential"]
        return sensitiveKeys.contains { key.lowercased().contains($0) }
    }
    
    private func anonymizeData(_ data: String) -> String {
        // Simple anonymization - in a real app, this would be more sophisticated
        return data.replacingOccurrences(of: "[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\\.[a-zA-Z]{2,}", with: "[EMAIL]", options: .regularExpression)
    }
    
    private func convertToCSV(_ jsonString: String?) -> String? {
        guard let jsonString = jsonString,
              let data = jsonString.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        
        var csv = "Key,Value\n"
        for (key, value) in json {
            csv += "\"\(key)\",\"\(value)\"\n"
        }
        
        return csv
    }
    
    private func convertToXML(_ jsonString: String?) -> String? {
        guard let jsonString = jsonString,
              let data = jsonString.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any] else {
            return nil
        }
        
        var xml = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<userData>\n"
        for (key, value) in json {
            xml += "  <\(key)>\(value)</\(key)>\n"
        }
        xml += "</userData>"
        
        return xml
    }
}

// MARK: - Supporting Types

struct PrivacySettings: Codable {
    var isDataCollectionEnabled = false
    var isAnalyticsEnabled = false
    var isPersonalizationEnabled = false
    var dataRetentionDays = 30
    var allowDataSharing = false
    var requireExplicitConsent = true
    
    func toDictionary() -> [String: Any] {
        return [
            "isDataCollectionEnabled": isDataCollectionEnabled,
            "isAnalyticsEnabled": isAnalyticsEnabled,
            "isPersonalizationEnabled": isPersonalizationEnabled,
            "dataRetentionDays": dataRetentionDays,
            "allowDataSharing": allowDataSharing,
            "requireExplicitConsent": requireExplicitConsent
        ]
    }
}

enum ConsentType: String, Codable, CaseIterable {
    case dataCollection = "data_collection"
    case dataStorage = "data_storage"
    case dataAccess = "data_access"
    case dataPortability = "data_portability"
    case analytics = "analytics"
    case personalization = "personalization"
    case dataSharing = "data_sharing"
}

struct DataRetentionPolicy: Codable {
    let retentionDays: Int
    let anonymizeAfter: Int
}

struct UserDataRecord: Codable {
    let data: String
    let userId: String
    let timestamp: Date
    let consentType: ConsentType
}

extension Date {
    var iso8601: String {
        let formatter = ISO8601DateFormatter()
        return formatter.string(from: self)
    }
} 