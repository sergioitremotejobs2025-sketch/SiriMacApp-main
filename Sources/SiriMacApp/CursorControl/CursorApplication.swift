import Foundation
import AppKit

/// Represents the Cursor application instance and its state
public struct CursorApplication: Codable, Equatable, Sendable {
    /// Cursor's bundle identifier
    public let bundleIdentifier: String
    
    /// Path to the Cursor.app bundle
    public let applicationPath: String
    
    /// Cursor application version (e.g., "1.2.3")
    public let version: String?
    
    /// Whether Cursor is currently running
    public var isRunning: Bool
    
    /// Whether Cursor is the active application
    public var isActive: Bool
    
    /// Number of open windows
    public var windowCount: Int
    
    /// Default bundle identifier for Cursor
    public static let defaultBundleIdentifier = "com.todesktop.230313mzl4w4u92"
    
    /// Default application path for Cursor
    public static let defaultApplicationPath = "/Applications/Cursor.app"
    
    /// Initialize a CursorApplication instance
    /// - Parameters:
    ///   - bundleIdentifier: The bundle identifier (defaults to Cursor's known identifier)
    ///   - applicationPath: The path to the application bundle
    ///   - version: Optional version string (will be read from bundle if nil and path exists)
    ///   - isRunning: Whether the application is running (defaults to false)
    ///   - isActive: Whether the application is active (defaults to false)
    ///   - windowCount: Number of open windows (defaults to 0)
    public init(
        bundleIdentifier: String = CursorApplication.defaultBundleIdentifier,
        applicationPath: String = CursorApplication.defaultApplicationPath,
        version: String? = nil,
        isRunning: Bool = false,
        isActive: Bool = false,
        windowCount: Int = 0
    ) {
        self.bundleIdentifier = bundleIdentifier
        self.applicationPath = applicationPath
        self.version = version ?? CursorApplication.readVersion(from: applicationPath)
        self.isRunning = isRunning
        self.isActive = isRunning ? isActive : false // Active must be false if not running
        self.windowCount = windowCount
    }
    
    /// Path to the executable within the application bundle
    public var executablePath: String {
        return "\(applicationPath)/Contents/MacOS/Cursor"
    }
    
    /// Check if Cursor is installed at the specified path
    public var isInstalled: Bool {
        return FileManager.default.fileExists(atPath: applicationPath)
    }
    
    /// Read version from application bundle's Info.plist
    /// - Parameter path: Path to the application bundle
    /// - Returns: Version string if found, nil otherwise
    private static func readVersion(from path: String) -> String? {
        let infoPlistPath = "\(path)/Contents/Info.plist"
        
        guard FileManager.default.fileExists(atPath: infoPlistPath) else {
            return nil
        }
        
        // Try reading via NSBundle first
        if let bundle = Bundle(path: path),
           let version = bundle.infoDictionary?["CFBundleShortVersionString"] as? String {
            return version
        }
        
        // Fallback: read plist directly
        if let plist = NSDictionary(contentsOfFile: infoPlistPath),
           let version = plist["CFBundleShortVersionString"] as? String {
            return version
        }
        
        return nil
    }
    
    /// Create a CursorApplication instance by detecting it on the system
    /// - Returns: CursorApplication if found, nil otherwise
    public static func detect() -> CursorApplication? {
        let workspace = NSWorkspace.shared
        
        // Try to find application by bundle identifier
        if let appURL = workspace.urlForApplication(withBundleIdentifier: defaultBundleIdentifier) {
            let path = appURL.path
            return CursorApplication(
                bundleIdentifier: defaultBundleIdentifier,
                applicationPath: path,
                version: readVersion(from: path)
            )
        }
        
        // Fallback: check default path
        if FileManager.default.fileExists(atPath: defaultApplicationPath) {
            return CursorApplication(
                bundleIdentifier: defaultBundleIdentifier,
                applicationPath: defaultApplicationPath,
                version: readVersion(from: defaultApplicationPath)
            )
        }
        
        return nil
    }
    
    // MARK: - Codable
    
    enum CodingKeys: String, CodingKey {
        case bundleIdentifier
        case applicationPath
        case version
        case isRunning
        case isActive
        case windowCount
    }
    
    public init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        bundleIdentifier = try container.decode(String.self, forKey: .bundleIdentifier)
        applicationPath = try container.decode(String.self, forKey: .applicationPath)
        version = try container.decodeIfPresent(String.self, forKey: .version)
        isRunning = try container.decode(Bool.self, forKey: .isRunning)
        isActive = try container.decode(Bool.self, forKey: .isActive)
        windowCount = try container.decode(Int.self, forKey: .windowCount)
    }
    
    public func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(bundleIdentifier, forKey: .bundleIdentifier)
        try container.encode(applicationPath, forKey: .applicationPath)
        try container.encodeIfPresent(version, forKey: .version)
        try container.encode(isRunning, forKey: .isRunning)
        try container.encode(isActive, forKey: .isActive)
        try container.encode(windowCount, forKey: .windowCount)
    }
}

