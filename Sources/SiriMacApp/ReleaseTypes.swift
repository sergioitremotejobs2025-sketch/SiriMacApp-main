import Foundation
import SwiftUI

// MARK: - Release Types

public enum ReleaseType: Equatable, Sendable {
    case major
    case minor
    case patch
    case preRelease(String)
}

public enum ChangelogEntryType: String, CaseIterable {
    case feature = "feature"
    case bugfix = "bugfix"
    case performance = "performance"
    case breaking = "breaking"
    case documentation = "documentation"
    case security = "security"
}

// MARK: - Release Configuration

public struct ReleaseConfiguration {
    public let version: String
    public let buildNumber: String
    public let releaseType: ReleaseType
    public let releaseNotes: String
    public let changelog: [ChangelogEntry]
    public let artifacts: [ReleaseArtifact]
    public let deploymentTargets: [DeploymentTarget]
    
    public init(
        version: String,
        buildNumber: String,
        releaseType: ReleaseType,
        releaseNotes: String,
        changelog: [ChangelogEntry],
        artifacts: [ReleaseArtifact] = [],
        deploymentTargets: [DeploymentTarget] = []
    ) {
        self.version = version
        self.buildNumber = buildNumber
        self.releaseType = releaseType
        self.releaseNotes = releaseNotes
        self.changelog = changelog
        self.artifacts = artifacts
        self.deploymentTargets = deploymentTargets
    }
}

// MARK: - Changelog Entry

public struct ChangelogEntry {
    public let type: ChangelogEntryType
    public let title: String
    public let description: String
    public let author: String
    public let date: Date
    public let issueNumber: String
    public let breaking: Bool
    
    public init(
        type: ChangelogEntryType,
        title: String,
        description: String,
        author: String,
        date: Date,
        issueNumber: String,
        breaking: Bool = false
    ) {
        self.type = type
        self.title = title
        self.description = description
        self.author = author
        self.date = date
        self.issueNumber = issueNumber
        self.breaking = breaking
    }
}

// MARK: - Deployment Target

public struct DeploymentTarget {
    public let environment: DeploymentEnvironment
    public let configuration: DeploymentConfiguration
    public let autoDeploy: Bool
    
    public init(
        environment: DeploymentEnvironment,
        configuration: DeploymentConfiguration,
        autoDeploy: Bool = false
    ) {
        self.environment = environment
        self.configuration = configuration
        self.autoDeploy = autoDeploy
    }
}

public enum DeploymentEnvironment: String, CaseIterable, Sendable {
    case development = "development"
    case staging = "staging"
    case production = "production"
}

// MARK: - Deployment Strategy

public enum DeploymentStrategy: String, CaseIterable {
    case blueGreen = "blueGreen"
    case rolling = "rolling"
    case canary = "canary"
    case standard = "standard"
}

// MARK: - Deployment Configuration

public struct DeploymentConfiguration {
    public let enableAutoDeployment: Bool
    public let enableRollback: Bool
    public let deploymentStrategy: DeploymentStrategy
    public let healthCheckTimeout: Double
    public let maxDeploymentAttempts: Int
    
    public init(
        enableAutoDeployment: Bool = false,
        enableRollback: Bool = false,
        deploymentStrategy: DeploymentStrategy = .standard,
        healthCheckTimeout: Double = 60.0,
        maxDeploymentAttempts: Int = 3
    ) {
        self.enableAutoDeployment = enableAutoDeployment
        self.enableRollback = enableRollback
        self.deploymentStrategy = deploymentStrategy
        self.healthCheckTimeout = healthCheckTimeout
        self.maxDeploymentAttempts = maxDeploymentAttempts
    }
}

// MARK: - Deployment Environment Display Name

public extension DeploymentEnvironment {
    var displayName: String {
        switch self {
        case .development: return "Development"
        case .staging: return "Staging"
        case .production: return "Production"
        }
    }
}

// MARK: - Deployment Results

public struct DeploymentResults: Sendable {
    public var success: Bool = false
    public var startTime: Date? = nil
    public var endTime: Date? = nil
    public var failureReason: String? = nil
    public var environment: DeploymentEnvironment? = nil
    // Add more properties as needed for build, signing, archive, export, upload, etc.
    public var preDeploymentValidation: Bool? = nil
    public var buildApplication: Bool? = nil
    public var codeSigning: Bool? = nil
    public var createArchive: Bool? = nil
    public var exportApplication: Bool? = nil
    public var uploadApplication: Bool? = nil
    public var postDeploymentSetup: Bool? = nil
    // ...
    public init() {}
}

// MARK: - Deployment Checks

public struct DeploymentChecks {
    public let success: Bool
    public let issues: [String]
    
    public init(success: Bool, issues: [String] = []) {
        self.success = success
        self.issues = issues
    }
}

// MARK: - Release Artifact

public struct ReleaseArtifact: Sendable {
    public let type: ArtifactType
    public let name: String
    public let path: String
    public let size: Int64
    public let checksum: String
    
    public init(
        type: ArtifactType,
        name: String,
        path: String,
        size: Int64,
        checksum: String
    ) {
        self.type = type
        self.name = name
        self.path = path
        self.size = size
        self.checksum = checksum
    }
}

public enum ArtifactType: String, CaseIterable, Sendable {
    case app = "app"
    case dSYM = "dSYM"
    case documentation = "documentation"
    case releaseNotes = "releaseNotes"
    case changelog = "changelog"
}

// MARK: - Result Types

public struct PreReleaseValidationResult: Sendable {
    public let success: Bool
    public let stagingValidation: Bool
    public let productionValidation: Bool
    public let developmentValidation: Bool
    public let buildConfigurationValid: Bool
    public let signingConfigurationValid: Bool
    public let breakingChangesIdentified: Bool
    public let error: String?
    
    public init(
        success: Bool,
        stagingValidation: Bool = false,
        productionValidation: Bool = false,
        developmentValidation: Bool = false,
        buildConfigurationValid: Bool = false,
        signingConfigurationValid: Bool = false,
        breakingChangesIdentified: Bool = false,
        error: String? = nil
    ) {
        self.success = success
        self.stagingValidation = stagingValidation
        self.productionValidation = productionValidation
        self.developmentValidation = developmentValidation
        self.buildConfigurationValid = buildConfigurationValid
        self.signingConfigurationValid = signingConfigurationValid
        self.breakingChangesIdentified = breakingChangesIdentified
        self.error = error
    }
}

public struct VersionManagementResult: Sendable {
    public let success: Bool
    public let version: String
    public let buildNumber: String
    public let tagName: String
    public let error: String?
    
    public init(
        success: Bool,
        version: String,
        buildNumber: String,
        tagName: String,
        error: String? = nil
    ) {
        self.success = success
        self.version = version
        self.buildNumber = buildNumber
        self.tagName = tagName
        self.error = error
    }
}

public struct GenerateReleaseNotesResult: Sendable {
    public let success: Bool
    public let releaseNotes: String
    public let releaseNotesPath: String
    public let error: String?
    
    public init(
        success: Bool,
        releaseNotes: String,
        releaseNotesPath: String,
        error: String? = nil
    ) {
        self.success = success
        self.releaseNotes = releaseNotes
        self.releaseNotesPath = releaseNotesPath
        self.error = error
    }
}

public struct GenerateChangelogResult: Sendable {
    public let success: Bool
    public let changelog: String
    public let changelogPath: String
    public let error: String?
    
    public init(
        success: Bool,
        changelog: String,
        changelogPath: String,
        error: String? = nil
    ) {
        self.success = success
        self.changelog = changelog
        self.changelogPath = changelogPath
        self.error = error
    }
}

public struct CreateArtifactsResult: Sendable {
    public let success: Bool
    public let artifacts: [ReleaseArtifact]
    public let totalSize: Int64
    public let error: String?
    
    public init(
        success: Bool,
        artifacts: [ReleaseArtifact],
        totalSize: Int64,
        error: String? = nil
    ) {
        self.success = success
        self.artifacts = artifacts
        self.totalSize = totalSize
        self.error = error
    }
}

public struct DeployToTargetsResult: Sendable {
    public let success: Bool
    public let deploymentResults: [DeploymentResult]
    public let successfulDeployments: Int
    public let failedDeployments: Int
    public let error: String?
    
    public init(
        success: Bool,
        deploymentResults: [DeploymentResult],
        successfulDeployments: Int,
        failedDeployments: Int,
        error: String? = nil
    ) {
        self.success = success
        self.deploymentResults = deploymentResults
        self.successfulDeployments = successfulDeployments
        self.failedDeployments = failedDeployments
        self.error = error
    }
}

public struct DeploymentResult: Sendable {
    public let success: Bool
    public let deploymentId: String?
    public let deploymentUrl: String?
    public let message: String?
    public let error: String?
    
    public init(
        success: Bool,
        deploymentId: String? = nil,
        deploymentUrl: String? = nil,
        message: String? = nil,
        error: String? = nil
    ) {
        self.success = success
        self.deploymentId = deploymentId
        self.deploymentUrl = deploymentUrl
        self.message = message
        self.error = error
    }
}

public struct CreateGitHubReleaseResult: Sendable {
    public let success: Bool
    public let releaseId: String
    public let releaseUrl: String
    public let tagName: String
    public let error: String?
    
    public init(
        success: Bool,
        releaseId: String,
        releaseUrl: String,
        tagName: String,
        error: String? = nil
    ) {
        self.success = success
        self.releaseId = releaseId
        self.releaseUrl = releaseUrl
        self.tagName = tagName
        self.error = error
    }
}

// MARK: - Release Log

public struct ReleaseLog: Identifiable {
    public let id = UUID()
    public let timestamp: Date
    public let message: String
    public let level: LogLevel
    
    public init(timestamp: Date, message: String, level: LogLevel) {
        self.timestamp = timestamp
        self.message = message
        self.level = level
    }
}

public enum LogLevel: String, CaseIterable {
    case info = "info"
    case success = "success"
    case warning = "warning"
    case error = "error"
    
    var color: Color {
        switch self {
        case .info: return .blue
        case .success: return .green
        case .warning: return .orange
        case .error: return .red
        }
    }
}

// MARK: - Release Results

public struct ReleaseResults: Sendable {
    public let success: Bool
    public let startTime: Date
    public let endTime: Date
    public let failureReason: String?
    public let version: String
    public let buildNumber: String
    public let releaseType: ReleaseType
    public let preReleaseValidation: PreReleaseValidationResult?
    public let versionManagement: VersionManagementResult?
    public let generateReleaseNotes: GenerateReleaseNotesResult?
    public let generateChangelog: GenerateChangelogResult?
    public let createArtifacts: CreateArtifactsResult?
    public let deployToTargets: DeployToTargetsResult?
    public let createGitHubRelease: CreateGitHubReleaseResult?
    
    public init(
        success: Bool,
        startTime: Date,
        endTime: Date,
        failureReason: String? = nil,
        version: String,
        buildNumber: String,
        releaseType: ReleaseType,
        preReleaseValidation: PreReleaseValidationResult? = nil,
        versionManagement: VersionManagementResult? = nil,
        generateReleaseNotes: GenerateReleaseNotesResult? = nil,
        generateChangelog: GenerateChangelogResult? = nil,
        createArtifacts: CreateArtifactsResult? = nil,
        deployToTargets: DeployToTargetsResult? = nil,
        createGitHubRelease: CreateGitHubReleaseResult? = nil
    ) {
        self.success = success
        self.startTime = startTime
        self.endTime = endTime
        self.failureReason = failureReason
        self.version = version
        self.buildNumber = buildNumber
        self.releaseType = releaseType
        self.preReleaseValidation = preReleaseValidation
        self.versionManagement = versionManagement
        self.generateReleaseNotes = generateReleaseNotes
        self.generateChangelog = generateChangelog
        self.createArtifacts = createArtifacts
        self.deployToTargets = deployToTargets
        self.createGitHubRelease = createGitHubRelease
    }
}

// MARK: - Release Step

public enum ReleaseStep: String, CaseIterable {
    case preReleaseValidation = "Pre-release Validation"
    case versionManagement = "Version Management"
    case generateReleaseNotes = "Generate Release Notes"
    case generateChangelog = "Generate Changelog"
    case createArtifacts = "Create Artifacts"
    case deployToTargets = "Deploy to Targets"
    case createGitHubRelease = "Create GitHub Release"
    
    var displayName: String {
        return self.rawValue
    }
}

// MARK: - Release Log Level

public enum ReleaseLogLevel: String, CaseIterable {
    case info = "INFO"
    case success = "SUCCESS"
    case warning = "WARNING"
    case error = "ERROR"
    
    var color: Color {
        switch self {
        case .info: return .blue
        case .success: return .green
        case .warning: return .orange
        case .error: return .red
        }
    }
} 